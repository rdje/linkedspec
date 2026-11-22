use strict;
use warnings;
use utf8;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use Test::More;
use JSON::PP ();
use IPC::Open3 qw(open3);
use IO::Select;
use Symbol qw(gensym);
use LinkedSpec ();

sub source_for {
 my ($body) = @_;
 return "Top::\n /x/ -> Top { $body }\n";
}

sub fresh_values {
 my ($source, $input) = @_;
 my $error = gensym;
 my $pid = open3(my $stdin, my $stdout, $error,
  $^X, '-I'.$Bin.'/../perl', '-e', <<'CHILD');
use strict;
use warnings;
use JSON::PP ();
binmode STDIN, ':raw';
binmode STDOUT, ':raw';
my $codec = JSON::PP->new->utf8;
my $request = $codec->decode(do { local $/; <STDIN> });
my $loaded = eval "package PrimaryRewriteLocation::Fresh; $request->{source}; 1";
die $@ unless $loaded;
my @values;
for (1 .. 2) {
 my $input = $request->{input};
 push @values, PrimaryRewriteLocation::Fresh::Execute(\$input);
}
print $codec->encode(\@values);
CHILD
 binmode $_, ':raw' for ($stdin, $stdout, $error);
 # The child reads the complete request before compiling or writing output.
 print {$stdin} JSON::PP->new->utf8->encode({source => $source, input => $input});
 close $stdin or die "close child input: $!";
 my ($out_number, $err_number) = (fileno($stdout), fileno($error));
 my %bytes = ($out_number => '', $err_number => '');
 my $select = IO::Select->new($stdout, $error);
 while ($select->count) {
  for my $handle ($select->can_read) {
   my $length = sysread($handle, my $buffer, 65536);
   die "read child output: $!" unless defined $length;
   if ($length) { $bytes{fileno($handle)} .= $buffer }
   else { $select->remove($handle); close $handle }
  }
 }
 waitpid($pid, 0);
 return {status => $?, stdout => $bytes{$out_number}, stderr => $bytes{$err_number}};
}

my @cases = (
 ['helper_before_else', source_for(q{normalized = replace_substr("a-b", "-", "_"); if(true); return(normalized); else; return("other"); endif()}), 'x', 'a_b'],
 ['helper_inside_condition', source_for(q{if(str_eq(replace_substr("a-b", "-", "_"), "other")); return(7); else; return(9); endif()}), 'x', 9],
 ['quoted_unicode_marker', source_for(q{message = "😀 else"; if(true); return(message); else; return("other"); endif()}), 'x', '😀 else'],
 ['quoted_helper_first', source_for(q{quoted='out=matches("x", /x/)'; out=matches("x", /x/); return([quoted,out])}), 'x', ['out=matches("x", /x/)', 1]],
 ['quoted_helper_last', source_for(q{out=matches("x", /x/); quoted='out=matches("x", /x/)'; return([quoted,out])}), 'x', ['out=matches("x", /x/)', 1]],
 ['repeated_primary', source_for(q{out=matches("x", /x/); first=out; out=matches("x", /x/); return([first,out])}), 'x', [1, 1]],
 ['value_block_once', source_for(q{trace = ""; normalized = replace_substr({ trace = cat(trace, "V"); return("a-b") }, "-", "_"); return([normalized,trace])}), 'x', ['a_b', 'V']],
 ['nested_capture_continuation', <<'SPEC', 'a,b', [['a']]],
Top::AND I.set(items, array())
 /a/
 -> Top[0] { }
 /,/
 /b/
 -> Top[1] { if(is_nonempty(trim(capture_slice()))); push(items, trim(capture_slice())); endif() }
 -> Top[2] { return(array(copy(items))) }
SPEC
);

for my $case (@cases) {
 my ($name, $source, $input, $expected) = @$case;
 subtest $name => sub {
  my $original = $source;
  my (%context, $parser);
  my $built = eval { $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context); 1 };
  my $error = $@;
  is($source, $original, 'authored source is unchanged');
  ok($built && ref($parser) eq 'CODE', 'normal Get builds') or do {
   diag($error || JSON::PP->new->canonical->encode($context{last_error}));
   return;
  };
  for (1 .. 2) {
   my $text = $input;
   my $value = eval { $parser->(\$text) };
   is($@, '', "native invocation $_ has no outer error");
   is_deeply($value, $expected, "native invocation $_ preserves the authored value");
   is($context{last_error}, undef, "native invocation $_ has no recorded error");
  }
  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, source_identity => "$name.spec") };
  ok(!$@ && defined($emitted) && length($emitted), 'source emits') or do { diag($@); return };
  my $fresh = fresh_values($emitted, $input);
  is($fresh->{status}, 0, 'fresh emitted process succeeds') or diag($fresh->{stderr});
  is($fresh->{stderr}, '', 'fresh emitted process has quiet stderr');
  my $values = eval { JSON::PP->new->utf8->decode($fresh->{stdout}) };
  is($@, '', 'fresh output is JSON');
  is_deeply($values, [$expected, $expected], 'fresh module preserves values on reuse');
 };
}

subtest 'equal nested markers keep the outer primary occurrence' => sub {
 require LinkedSpec::ActionIR::RewritePipeline;
 require LinkedSpec::ActionIR::SourceOrigins;
 for my $case (['outer', 7], ['missing', 10]) {
  my ($selector, $expected) = @$case;
  my $prefix = join "\n", 'switch("'.$selector.'")', 'case("outer")',
   'if(true, {', ' switch("inner")', ' case("inner")', ' return(7)',
   ' default()', ' return(8)', ' endswitch()', '}, else({ return(9) }))';
  my $default = 'default()';
  my $between = "\nreturn(10)\n";
  my $close = 'endswitch()';
  my $body = $prefix."\n".$default.$between.$close;
  my $default_start = length($prefix) + 1;
  my $close_start = $default_start + length($default) + length($between);
  my (@spans, @public_events);
  my $seen = 0;
  my $real = \&LinkedSpec::ActionIR::RewritePipeline::_lower_action_code_from_canonical_ir;
  {
   no warnings 'redefine';
   local *LinkedSpec::ActionIR::RewritePipeline::_lower_action_code_from_canonical_ir = sub {
    my ($label, $code, $rules, $diagnostics) = @_;
    if ($code eq $body) {
     ++$seen;
     for my $event (@{$diagnostics->{canonical_action_ir_events}}) {
      next if ($event->{source} // '') eq 'unmatched_helper_scan_event';
      next unless ($event->{contract_id} // '') =~ /\A(?:default|endswitch)_flow\z/;
      my $origin = LinkedSpec::ActionIR::SourceOrigins::_origin_for($event);
      push @spans, [$event->{contract_id}, $origin ? $origin->{source_span} : undef];
      push @public_events, $event;
     }
    }
    return $real->(@_);
   };
   LinkedSpec::call_spec_handler_subst('Top', $body);
  }
  is($seen, 1, "$selector observes the actual public rewrite once");
  is_deeply(\@spans, [
   ['default_flow', {start => $default_start, end => $default_start + length($default)}],
   ['endswitch_flow', {start => $close_start, end => $close_start + length($close)}],
  ], "$selector uses independently authored outer coordinates");
  ok(!grep({ exists($_->{source_span}) || exists($_->{source_origins}) } @public_events),
   "$selector keeps origins private");
  my $source = source_for($body);
  my $original = $source;
  my %context;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
  is($source, $original, "$selector preserves source");
  ok(ref($parser) eq 'CODE', "$selector builds nested control") or do {
   diag(JSON::PP->new->canonical->encode($context{last_error}));
   next;
  };
  for (1 .. 2) {
   my $input = 'x';
   is($parser->(\$input), $expected, "$selector native reuse $_");
   is($context{last_error}, undef, "$selector has no runtime error $_");
  }
  my $emitted = LinkedSpec::emit_generated_source(\$source, source_identity => "nested_$selector.spec");
  my $fresh = fresh_values($emitted, 'x');
  is($fresh->{status}, 0, "$selector fresh process succeeds") or diag($fresh->{stderr});
  is($fresh->{stderr}, '', "$selector fresh process is quiet");
  my $values = eval { JSON::PP->new->utf8->decode($fresh->{stdout}) };
  is($@, '', "$selector fresh output is JSON");
  is_deeply($values, [$expected, $expected], "$selector fresh nested values");
 }
};

done_testing();
