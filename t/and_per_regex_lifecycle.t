#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use Test::More;
use LinkedSpec ();
use JSON::PP ();
use File::Path qw(make_path);
use File::Temp qw(tempdir);
use IPC::Open3 ();
use IO::Select ();
use Symbol qw(gensym);

my $single_end = 'E { return(["END_VALUE",match_text(),cursor_pos()]) }';
my @end_cases = (
 ['E after a single structural slot', "Top::AND\n /x/\n $single_end\n",
  'Top', 'AND_SINGLE_ACODE', 'x', ['END_VALUE','x',1], 'y', 0],
 ['E before a single structural slot', "Top::AND\n $single_end\n /x/\n",
  'Top', 'AND_SINGLE_ACODE', 'x', ['END_VALUE','x',1], 'y', 0],
 ['E after ordered structural slots', <<'SPEC',
Top::AND
 I { seen = [] }
 LE { push(seen,match_text()) }
 /x/
 /y/
 E { return([copy(seen),match_text(),cursor_pos()]) }
SPEC
  'Top', 'AND_ACODE', 'xy', [['x','y'],'y',2], 'x', 0],
 ['E keeps action ownership', "Top::AND\n /a/\n /b/\n $single_end\n"
  . " -> Top[0] { length(input_text()) }\n -> Top[1] { length(input_text()) }\n",
  'Top', 'AND_ACODE', 'ab', ['END_VALUE','b',2], 'a', 2],
 ['E follows per-regex I', <<'SPEC',
Top::AND
 /a/ I { set(seen,entry_text()); return("slot") }
 /b/
 E { return([seen,match_text(),cursor_pos()]) }
SPEC
  'Top', 'AND_ACODE', 'ab', ['a','b',2], 'a', 0],
 ['effects-only E falls through to null', "Top::AND\n /x/\n E { set(out, \"CURRENT_VALUE\") }\n",
  'Top', 'AND_SINGLE_ACODE', 'x', undef, 'y', 0],
 ['compact AND E keeps an explicit zero', "Top::&\n /x/\n E { return(0) }\n",
  'Top', 'AND_SINGLE_ACODE', 'x', 0, 'y', 0],
);

my @cases = (
 ['single child', "Top:: I { return(call(Child)) }\nChild:AND\n /x/ I { return(7) }\n",
  'Child', 'AND_SINGLE_ACODE', 'x', [7], 'y', 0],
 ['single entry', "Top::AND\n /x/ I { return(7) }\n",
  'Top', 'AND_SINGLE_ACODE', 'x', [7], 'y', 0],
 ['sparse lifecycle', "Top::AND\n /a/\n /(b)/ I { return(entry_group(0)) }\n /c/\n",
  'Top', 'AND_ACODE', 'abc', ['b'], 'ac', 0],
 ['distinct lifecycle slots', "Top::AND\n /(a)/ I { return(array(1,entry_group(0))) }\n /(b)/ I { return(array(2,entry_group(0))) }\n",
  'Top', 'AND_ACODE', 'ab', [[1,'a'],[2,'b']], 'ac', 0],
 ['duplicate regex identity', "Top::AND\n /a/ I { return(1) }\n /a/ I { return(2) }\n",
  'Top', 'AND_ACODE', 'aa', [1,2], 'a', 0],
 ['matched null payload', "Top::AND\n /x/ I { return(undef) }\n",
  'Top', 'AND_SINGLE_ACODE', 'x', [undef], 'y', 0],
 ['empty lifecycle still matches', "Top::AND\n /x/ I { }\n",
  'Top', 'AND_SINGLE_ACODE', 'x', [undef], 'y', 0],
 ['sparse authored action', "Top::AND\n /a/ I { return(11) }\n /b/ I { return(22) }\n -> Top[1] { set(seen,1) }\n",
  'Top', 'AND_ACODE', 'ab', [11,22], 'ac', 1],
 @end_cases,
);

for my $case (@cases) {
 subtest $case->[0] => sub {
  my ($name,$source,$rule,$variant,$input,$expected,$miss,$actions)=@$case;
  my %ctx;
  my $descriptor=LinkedSpec::Get(\$source,return_descriptor=>1,runtime_ctx_ref=>\%ctx,trace_level=>-1);
  is(ref($descriptor),'HASH','descriptor admits the authored form') or diag explain $ctx{last_error};
  return unless ref($descriptor) eq 'HASH';
  my $meta=$descriptor->{spec}{$rule}{meta};
  is($meta->{handler_variant},$variant,'planner selects the structural handler');
  is($meta->{selected_handler_variant},$variant,'emitter selects the planned handler');
  is($meta->{acode_count},$actions,'only authored action edges are counted');
  is($meta->{bcode_count},0,'no blind edge is invented');
  is($meta->{action_mode},$actions?'action':'none','lifecycle payload is not an action edge');
  is(scalar(@{$descriptor->{spec}{$rule}{dependency_refs}}),$actions,'authored dependency list stays exact');
  is(scalar(@{$meta->{resolved_edges}}),$actions,'public edge records stay exact');
  my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%ctx,trace_level=>-1);
  is(ref($parser),'CODE','normal parser compiles') or diag explain $ctx{last_error};
  return unless ref($parser) eq 'CODE';
  for(1..2) {
   for my $trial ([$input,$expected,length($input)],[$miss,undef]) {
    my $text=$trial->[0];
    my $value=eval{$parser->(\$text)};
    is($@,'','normal invocation does not throw');
    is_deeply($ctx{last_error}//{},{},'no hidden handler error');
    is_deeply($value,$trial->[1],'matched values and misses survive parser reuse');
    is(pos($text),$trial->[2],'successful path consumes every structural slot') if defined($trial->[2]);
   }
  }
 };
}

subtest 'planning uses lifecycle presence without synthetic action counts' => sub {
 require LinkedSpec::RuleIR;
 for my $count(1,2) {
  my $meta=LinkedSpec::RuleIR::_build_rule_execution_meta(
   label=>'Top',node_type=>'AND_EXPLICIT',regex_count=>$count,
   acode_count=>0,bcode_count=>0,and_icode_count=>1,
  );
  is($meta->{handler_variant},$count==1?'AND_SINGLE_ACODE':'AND_ACODE','presence selects the existing AND family');
  is($meta->{acode_count},0,'planning retains zero authored actions');
  is($meta->{action_mode},'none','planning retains no action ownership');
 }
};

my $transaction='tx=recognition_checkpoint(); matched=recognize_once(tx,call(Probe));';
my $probe="\nProbe:AND I { return(7) }\n /p/\n";
my @invalid=(
 ['missing terminal',"Top::AND\n /x/ I { $transaction return(7) }\n",'recognition_terminal_required'],
 ['later slot unsafe effect',"Top::AND\n /x/ I { return(1) }\n /y/ I { $transaction set(seen,1); recognition_rollback(tx); return(2) }\n",'recognition_effect_forbidden'],
);
subtest 'lifecycle-only recognition keeps terminal and cursor state' => sub {
 my $source="Top::AND\n /x/ I { $transaction recognition_rollback(tx); return(matched) }\n".$probe;
 my %ctx;
 my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%ctx,trace_level=>-1);
 is(ref($parser),'CODE','safe lifecycle-only transaction admits') or diag explain $ctx{last_error};
 return unless ref($parser) eq 'CODE';
 for(1..2) {
  for my $trial(['xp',1],['xy',0]) {
   my $text=$trial->[0];my $value=eval{$parser->(\$text)};
   is($@,'','transaction does not throw');
   is_deeply($ctx{last_error}//{},{},'transaction leaves no hidden diagnostic');
   is_deeply($value,[$trial->[1]],'recognition match result is retained');
   is(pos($text),1,'rollback restores the boundary after the structural slot');
  }
 }
};
for my $case(@invalid) {
 subtest $case->[0] => sub {
  my $source=$case->[1].$probe;
  for my $descriptor(0,1) {
   my %ctx;
   my $result=eval{LinkedSpec::Get(\$source,return_descriptor=>$descriptor,runtime_ctx_ref=>\%ctx,trace_level=>-1)};
   is($@,'','invalid source rejects without throwing');
   ok(!defined($result),'invalid selected lifecycle cannot admit');
   is($ctx{last_error}{code},$case->[2],'actual selected lifecycle owns the diagnostic');
  }
 };
}

subtest 'missing or malformed lifecycle slot authority fails closed' => sub {
 my $original=\&LinkedSpec::SpecEntry::_build_handler_variants;
 for my $mutation('missing','invalid_slot') {
  no warnings 'redefine';
  local *LinkedSpec::SpecEntry::_build_handler_variants=sub {
   my %args=@_;
   my $result=$original->(%args);
   my $shape=$args{recognition_shapes}{AND_ACODE};
   if(ref($shape) eq 'HASH') {
    if($mutation eq 'missing'){delete $shape->{and_icode_slots}}
    elsif(ref($shape->{and_icode_slots}) eq 'ARRAY'){$shape->{and_icode_slots}[0]{regex_index}=99}
   }
   return $result;
  };
  my $source=$invalid[1][1].$probe;
  my %ctx;
  my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%ctx,trace_level=>-1);
  ok(!defined($parser),"$mutation producer snapshot cannot admit");
  is($ctx{last_error}{code},'recognition_unknown_effect',"$mutation authority has an explicit diagnostic");
 }
};

sub run_child {
 my ($program,@command)=@_;
 my ($stdin,$stdout);my $stderr=gensym;
 my $pid=IPC::Open3::open3($stdin,$stdout,$stderr,@command);
 print {$stdin} $program if defined $program;
 close $stdin or die $!;
 my ($out_fd,$err_fd)=(fileno($stdout),fileno($stderr));
 my %output=($out_fd=>'', $err_fd=>'');
 my $select=IO::Select->new($stdout,$stderr);
 while($select->count) {
  for my $stream($select->can_read) {
   my $read=sysread($stream,my $chunk,65536);die $! unless defined $read;
   if($read){$output{fileno($stream)}.=$chunk}
   else{$select->remove($stream);close $stream}
  }
 }
 waitpid($pid,0);
 return ($?,$output{$out_fd},$output{$err_fd});
}

subtest 'fresh emitted lifecycle-only and sparse-action handlers' => sub {
 for my $case ($cases[0],$cases[3],$cases[7],@end_cases) {
  my $source=$case->[1];
  my $emitted=eval{LinkedSpec::emit_generated_source(\$source,trace_level=>-1,source_identity=>'and-per-regex.spec')};
  is($@,'','valid lifecycle emits') or diag explain $@;
  ok(defined($emitted)&&length($emitted),'standalone source is available');
  next unless defined($emitted)&&length($emitted);
  my $inputs=JSON::PP->new->encode([$case->[4],$case->[6]]);
  my $program="package FreshAndLifecycle;\n".$emitted."\npackage main;\nuse JSON::PP ();\n".
   'FreshAndLifecycle::ValidateGeneratedPlan(); my $inputs=JSON::PP->new->decode(q{'.$inputs.'});'.
   'my @values; my $ok=eval {for(1..2){for my $input(@$inputs){push @values,FreshAndLifecycle::Execute(\$input)}}; 1};'.
   'die JSON::PP->new->canonical->allow_nonref->encode($@) unless $ok;'.
   'print JSON::PP->new->canonical->encode(\@values);';
  my($status,$out,$err)=run_child($program,$^X,'-I'.$Bin.'/../perl','-');
  is($status,0,'independent emitted module executes') or diag $err;
  is($err,'','fresh execution has no diagnostics');
  my $values=eval{JSON::PP->new->decode($out)};
  is($@,'','fresh results are JSON');
  is_deeply($values,[$case->[5],undef,$case->[5],undef],'fresh result/miss state resets between calls');
 }
};

subtest 'action result storage is private to the handler invocation' => sub {
 for my $case (
  ['per-regex AND', "Top::AND\n /x/ I { return(\"hit\") }\n", 'x', ['hit']],
  ['repeated action', "Top::OR{2,2}\n /x/ -> Top { return(\"hit\") }\n", 'xx', ['hit','hit']],
 ) {
  my ($label, $source, $input, $expected) = @$case;
  my $parser = LinkedSpec::Get(\$source, trace_level => -1);
  ok(ref($parser) eq 'CODE', "$label compiles") or next;
  for my $seed ('previous result', 'caller value') {
   local $LinkedSpec::SpecEntry::Top = $seed;
   my $text = $input;
   is_deeply($parser->(\$text), $expected, "$label collects the native result");
   is(pos($text), length($input), "$label preserves the native cursor");
   is($LinkedSpec::SpecEntry::Top, $seed, "$label preserves the native package scalar");
  }

  my $emitted = LinkedSpec::emit_generated_source(\$source, trace_level => -1);
  ok(defined($emitted) && length($emitted), "$label emits") or next;
  my $program = "package FreshActionScope;\n".$emitted."\npackage main;\n". <<'PERL';
use JSON::PP ();
my ($input, @seeds) = @ARGV;
my @results;
for my $seed (@seeds) {
 local $FreshActionScope::Top = $seed;
 my $text = $input;
 my $value = FreshActionScope::Execute(\$text);
 push @results, [$value, pos($text), $FreshActionScope::Top];
}
print JSON::PP->new->canonical->encode(\@results);
PERL
  my @seeds = ('previous result', 'caller value');
  my ($status, $out, $err) = run_child($program, $^X, '-I'.$Bin.'/../perl', '-', $input, @seeds);
  is($status, 0, "$label emitted code executes") or diag $err;
  is($err, '', "$label emitted code has no diagnostics");
  my $results = eval { JSON::PP->new->decode($out) };
  is_deeply($results, [map { [$expected, length($input), $_] } @seeds],
   "$label preserves emitted results, cursors and package scalars");
 }
};

subtest 'action result capture preserves literals and authored scope' => sub {
 my @cases = (
  ['single AND return word', q{value = "return"; return(value)}, ['return']],
  ['single AND escaped string', q{return("he said \"return\"")}, ['he said "return"']],
  ['single AND single-quoted string', q{return('return value')}, ['return value']],
  ['single AND regex', q{return(matches("return", /return\b/))}, [1]],
  ['single AND identifier', q{set(returning,"ok"); return(returning)}, ['ok']],
  ['single AND hash key', q{my %values = (return => "return"); return $values{return};}, ['return']],
  ['single AND nested return', q{my $reader = sub { return "early"; "late" }; return $reader->()}, ['early']],
  ['single AND lvalue sub', q{my $value = "return"; my $reader = sub :lvalue { return $value }; return $reader->();}, ['return']],
  ['single AND branch', q{if (true) { return("return value") }}, ['return value']],
  ['single AND host quote', q{my $value = q{return value}; return $value}, ['return value']],
  ['single AND defined-or', q{my $value = undef // "return"; return $value}, ['return']],
 );
 @cases = map { [$_->[0], "Top::AND\n /x/ I { $_->[1] }\n", 'x', $_->[2]] } @cases;
 push @cases,
  ['ordered AND slots', <<'SPEC', 'xy', ['returning', ['return value','y']]],
Top::AND
 /x/ I { return("returning") }
 /(y)/ I { return(array("return value",entry_group(0))) }
SPEC
  ['repeated action', <<'SPEC', 'xx', ['return value','return value']],
Top::OR{2,2}
 /x/ -> Top { return("fallthrough"); return("return value") }
SPEC
  ['ordinary explicit edge', <<'SPEC', 'x', 'return value'],
Top::
 /x/ -> Top { return("return value") }
SPEC
  ['comment', <<'SPEC', 'x', ['kept'], qr/\# preserve return in this comment/];
Top::AND
 /x/ I { value = "kept"; # preserve return in this comment
         return(value) }
SPEC

 push @cases,
  ['AND end reads authored rule-name variable', <<'SPEC', 'x', 'authored'],
Top::AND I { set(Top,"authored") }
 /x/ I { return("captured") }
 E { return(Top) }
SPEC
  ['AND edge reads authored rule-name variable', <<'SPEC', 'x', 'authored'],
Top::AND I { set(Top,"authored") }
 /x/ I { return("captured") }
 -> Top { return(Top) }
SPEC
  ['AND capture avoids authored Perl array', <<'SPEC', 'x', ['chosen']],
Top::AND I { set(Top,"authored") }
 /x/ I { my @__ls_action_capture = ("chosen"); return $__ls_action_capture[0] }
SPEC
  ['AND effects-only block preserves collection fallback', <<'SPEC', 'x', ['authored']],
Top::AND I { set(Top,"authored") }
 /x/ I { set(seen,1) }
SPEC
  ['repeat reads authored rule-name variable each time', <<'SPEC', 'xx', ['step:authored','step:authored']],
Top::OR{2,2} I { set(Top,"authored") }
 /x/ -> Top { return(cat("step:", Top)) }
SPEC
  ['repeat collects explicit nulls', <<'SPEC', 'xx', [undef,undef]],
Top::OR{2,2} I { set(Top,"authored") }
 /x/ -> Top { return(undef) }
SPEC
  ['repeat effects-only action preserves collection fallback', <<'SPEC', 'xx', ['authored','authored']],
Top::OR{2,2} I { set(Top,"authored") }
 /x/ -> Top { set(seen,1) }
SPEC
  ['repeat iteration reads authored rule-name variable', <<'SPEC', 'xx', ['authored','authored']];
Top::OR{2,2} I { set(Top,"authored"); set(output,array()) }
 /x/ -> Top { return("captured") }
 IT { push(output,Top) }
 E { return(output) }
SPEC

 for my $case (@cases) {
  my ($name, $spec, $input, $expected, $source_pattern) = @$case;
  my $parser = LinkedSpec::Get(\$spec, trace_level => -1);
  ok(ref($parser) eq 'CODE', "$name compiles");
  if (ref($parser) eq 'CODE') {
   my $text = $input;
   is_deeply($parser->(\$text), $expected, "$name native result");
   is(pos($text), length($input), "$name native cursor");
  }
  my $emitted = eval { LinkedSpec::emit_generated_source(\$spec, trace_level => -1) };
  unless (ok(defined($emitted) && length($emitted), "$name emits")) {
   diag $@ if $@;
   next;
  }
  like($emitted, $source_pattern, "$name emitted text is preserved") if $source_pattern;
  my $program = "package FreshReturnCapture;\n".$emitted."\npackage main;\n". <<'PERL';
use JSON::PP ();
my $input = shift @ARGV;
my $result = FreshReturnCapture::Execute(\$input);
print JSON::PP->new->canonical->encode([$result, pos($input)]);
PERL
  my ($status, $out, $err) = run_child($program, $^X, '-I'.$Bin.'/../perl', '-', $input);
  is($status, 0, "$name emitted source executes") or diag $err;
  is($err, '', "$name emitted source has no diagnostics");
  my $result = eval { JSON::PP->new->decode($out) };
  is_deeply($result, [$expected, length($input)], "$name emitted result and cursor");
 }
};

subtest 'standalone Perl source declares UTF-8 when it emits Unicode text' => sub {
 my $and_body = "::AND\n /x/ I { return(\"hit\") }\n";
 for my $case (
  ['ASCII', 'Top', 'ascii-source.spec', "::\n /x/ -> Top { return(\"hit\") }\n", 'hit'],
  ['Unicode rule label', "T\x{F6}p", 'unicode-label.spec', $and_body, ['hit']],
  ['Unicode source identity', 'Top', "identit\x{E9}.spec", $and_body, ['hit']],
 ) {
  my ($name, $label, $identity, $body, $expected) = @$case;
  utf8::upgrade($label);
  utf8::upgrade($identity);
  my $source = $label . $body;
  my $emitted = LinkedSpec::emit_generated_source(\$source,
   trace_level => -1, source_identity => $identity,
  );
  my $captured;
  my $parser = LinkedSpec::Get(\$source,
   trace_level => -1, generated_source_identity => $identity,
   dump_parser_source => 1, parser_source_ref => \$captured,
  );
  ok(ref($parser) eq 'CODE', "$name native parser compiles");
  is($captured, $emitted, "$name capture and emission agree");
  like($emitted, qr/\# source_identity: LINKEDSPEC_GENERATED_SOURCE_IDENTITY\nno strict;\n/,
   'ASCII source retains its preamble') if $name eq 'ASCII';

  my $program = "package FreshUtf8Source;\n".$emitted."\npackage main;\n". <<'PERL';
use JSON::PP ();
my $input = 'x';
my $value = FreshUtf8Source::Execute(\$input);
my $metadata = FreshUtf8Source::LinkedSpecGeneratedMetadata();
print JSON::PP->new->canonical->ascii->encode([
 $value, pos($input), $metadata->{entry_rules}[0]{label}, $metadata->{source_identity},
]);
PERL
  utf8::encode($program);
  my ($status, $out, $err) = run_child($program, $^X, '-I'.$Bin.'/../perl', '-');
  is($status, 0, "$name UTF-8 source executes in a fresh Perl process") or diag $err;
  is($err, '', "$name fresh process has no diagnostics");
  my $result = eval { JSON::PP->new->decode($out) };
  is_deeply($result, [$expected, 1, $label, $identity], "$name result, cursor and identity survive");
 }
};

subtest 'structural handlers preserve labels that cannot name a Perl lexical' => sub {
 no warnings 'once';
 local $LinkedSpec::HandlerVariantEmitter::label = '__ls_rule_storage';
 my $numeric_pair = <<'SPEC';
009::AND
 /x/ I { return("zero-prefixed") }

9:AND
 /x/ I { return("bare") }
SPEC
 my $combining = "\x{0308}Top";
 my $ordered = <<'SPEC';
::AND I { set(__ls_rule_storage_collect, "authored") }
 /(a)/ I { return(array(__ls_rule_storage_collect,entry_group(0))) }
 /(b)/ I { return(array(2,entry_group(0))) }
SPEC
 my $numeric_target = <<'SPEC';
::AND
 /a/ -> 009 { return("009") }

009: /a/
9: /b/
SPEC
 my $numeric_parent = <<'SPEC';
009::AND
 /b/ -> 9 { return("9") }

9: /b/
SPEC
 my $repeat_actions = <<'SPEC';
9Top::+ I { set(__ls_rule_storage, "authored") }
 /a/ -> 9Top[0] { return(__ls_rule_storage) }
 /b/ -> 9Top[1] { return("B") }
SPEC
 my $repeat_regexes = "::+\n /a/\n /b/\n";
 my $repeat_and_action = <<'SPEC';
%s::AND+ I { set(__ls_rule_storage_collect, "authored") }
 /a/ -> %s[0] { return(__ls_rule_storage_collect) }
SPEC
 my $numeric_repeat_and = sprintf($repeat_and_action, '9Top', '9Top');
 my $combining_repeat_and = sprintf($repeat_and_action, $combining, $combining);
 my @cases = (
  ['digit-leading Default', "9Top::\n /x/\n", '', undef, ['9Top']],
  ['digit-leading AND', "9Top::AND\n /x/ I { return(\"hit\") }\n", '', ['hit'], ['9Top']],
  ['zero-prefixed numeric label', $numeric_pair, '009', ['zero-prefixed'], ['009','9']],
  ['bare numeric label', $numeric_pair, '9', ['bare'], ['009','9']],
  ['combining-mark-leading AND', $combining."::AND\n /x/ I { return(\"hit\") }\n",
   '', ['hit'], [$combining]],
  ['authored storage spelling', <<'SPEC', '', ['authored'], ['9Top']],
9Top::AND I { set(__ls_rule_storage, "authored"); set(__ls_rule_storage_1_collect, "other") }
 /x/ I { return(__ls_rule_storage) }
SPEC
  ['digit-leading ordered AND', '9Top'.$ordered, '', [['authored','a'],[2,'b']], ['9Top'], 'ab', 2],
  ['combining-mark-leading ordered AND', $combining.$ordered, '', [['authored','a'],[2,'b']], [$combining], 'ab', 2],
  ['digit-leading ordered AND required miss', '9Top'.$ordered, '', undef, ['9Top'], 'a', 1],
  ['ASCII ordered AND required miss', 'Top9'.$ordered, '', undef, ['Top9'], 'a', 1],
  ['digit-leading AND edge targets zero-prefixed label', '9Top'.$numeric_target, '', '009', ['9Top','009','9'], 'a', 1],
  ['digit-leading AND edge misses the distinct target', '9Top'.$numeric_target, '', undef, ['9Top','009','9'], 'b', 0],
  ['digit-only AND edge targets distinct label', $numeric_parent, '009', '9', ['009','9'], 'b', 1],
  ['ASCII AND edge control targets zero-prefixed label', 'Top9'.$numeric_target, '', '009', ['Top9','009','9'], 'a', 1],
  ['digit-leading repeated actions', $repeat_actions, '', ['authored','B'], ['9Top'], 'ab', 2],
  ['digit-leading regex-only repetition', '9Top'.$repeat_regexes, '', undef, ['9Top'], 'ab', 2],
  ['combining-mark-leading regex-only repetition', $combining.$repeat_regexes, '', undef, [$combining], 'ab', 2],
  ['digit-leading repetition minimum miss', '9Top'.$repeat_regexes, '', undef, ['9Top'], 'z', 0],
  ['ASCII repetition minimum miss', 'Top9'.$repeat_regexes, '', undef, ['Top9'], 'z', 0],
  ['single-underscore Default', "_::\n /x/\n", '', undef, ['_']],
  ['single-underscore structural AND', "_::AND\n /x/ I { return(\"hit\") }\n", '', ['hit'], ['_']],
  ['double-underscore structural AND control', "__::AND\n /x/ I { return(\"hit\") }\n", '', ['hit'], ['__']],
  ['single-underscore repetition', '_'.$repeat_regexes, '', undef, ['_'], 'ab', 2],
  ['digit-leading repeated AND', $numeric_repeat_and, '', ['authored','authored'], ['9Top'], 'aa', 2],
  ['combining-mark-leading repeated AND', $combining_repeat_and, '', ['authored','authored'], [$combining], 'aa', 2],
  ['digit-leading repeated AND minimum miss', $numeric_repeat_and, '', undef, ['9Top'], 'z', 0],
  ['digit-leading repeated AND null actions', "9Top::AND+\n /a/ -> 9Top[0] { return(undef) }\n", '', [undef,undef], ['9Top'], 'aa', 2],
 );

 for my $case (@cases) {
  my ($name, $spec, $selector, $expected, $labels, $input_text, $cursor) = @$case;
  $input_text //= 'x';
  $cursor //= 1;
  utf8::upgrade($spec);
  my %options = length($selector) ? (top_rule => $selector) : ();
  my $parser = LinkedSpec::Get(\$spec, trace_level => -1, %options);
  ok(ref($parser) eq 'CODE', "$name native parser compiles");
  if (ref($parser) eq 'CODE') {
   my $input = $input_text;
   is_deeply($parser->(\$input), $expected, "$name native result");
   is(pos($input), $cursor, "$name native cursor");
  }
  my $emitted = eval { LinkedSpec::emit_generated_source(\$spec, trace_level => -1) };
  ok(defined($emitted) && length($emitted), "$name emits source") or next;
  my $program = "package FreshHostLabel;\n".$emitted."\npackage main;\n". <<'PERL';
use JSON::PP ();
my ($selector, $input) = @ARGV;
my $value = FreshHostLabel::Execute(\$input, length($selector) ? {top_rule => $selector} : {});
my @labels = map { $_->{label} } @{FreshHostLabel::LinkedSpecGeneratedMetadata()->{entry_rules}};
print JSON::PP->new->canonical->ascii->encode([$value, pos($input), \@labels]);
PERL
  utf8::encode($program);
  my ($status, $out, $err) = run_child($program, $^X, '-I'.$Bin.'/../perl', '-', $selector, $input_text);
  is($status, 0, "$name source executes in a fresh Perl process") or diag $err;
  is($err, '', "$name fresh process has no diagnostics");
  my $result = eval { JSON::PP->new->decode($out) };
  is_deeply($result, [$expected, $cursor, $labels], "$name result, cursor and exact labels survive");
 }
};

subtest 'blind-call storage and rule lookup preserve exact labels' => sub {
 my $child = <<'SPEC';
Child:AND
 /x/ -> Child[0] { return("child") }
SPEC
 my @modes = (
  ['AND', 'x', ['child'], 1],
  ['|', 'x', 'child', 1],
  ['AND{2,2}', 'xx', [['child'],['child']], 2],
  ['OR{2,2}', 'xx', ['child','child'], 2],
  ['', 'xx', ['child','child'], 2],
 );
 my @cases;
 for my $mode (@modes) {
  my ($operator, $input, $expected, $cursor) = @$mode;
  for my $label ('Top', '9Top', '_', "\x{0308}Top") {
   push @cases, [$label, "$label\::$operator\n => Child\n$child", $input, $expected, $cursor];
  }
 }
 push @cases, ['9Top', <<'SPEC' . $child, 'x', ['authored','kept','child'], 1];
9Top::AND I { set(__ls_rule_storage, "authored"); set(__ls_rule_storage_1_collect, "kept") }
 => Child { return([__ls_rule_storage,__ls_rule_storage_1_collect,retv]) }
SPEC
 push @cases, ['_', "_::AND{2,2}\n => Child\n$child", 'x', undef, 1];

 my @numeric_labels = ('009', '9', '010', '8');
 my $numeric_children = join('', map { "$_:AND\n /x/ -> ${_}[0] { return(\"$_\") }\n" } @numeric_labels);
 my $numeric_entries = ['Top', @numeric_labels];
 push @cases,
  ['Top', "Top::AND\n => 010\n$numeric_children", 'x', ['010'], 1, $numeric_entries],
  ['Top', "Top::AND\n 010\n$numeric_children", 'x', ['010'], 1, $numeric_entries],
  ['Top', "Top:: I { return(call(010)) }\n$numeric_children", 'x', '010', 1, $numeric_entries],
  ['Top', "Top::AND\n => 009\n$numeric_children", 'x', ['009'], 1, $numeric_entries],
  ['Top', "Top::AND\n => 009\n$numeric_children", 'z', undef, 0, $numeric_entries],
  ['Top', "Top::AND\n => 9\n$numeric_children", 'x', ['9'], 1, $numeric_entries];
 for my $action (q{my $result = call(010); return($result)}, q{my $result; $result = call(010); return($result)}) {
  push @cases, ['Top', "Top:: I { $action }\n$numeric_children", 'x', '010', 1, $numeric_entries];
 }
 my $push_call = q{my @items; push @items, call(010); return([@items])};
 push @cases, ['Top', "Top:: I { $push_call }\n$numeric_children", 'x', ['010'], 1, $numeric_entries];
 my $indexed_child = <<'SPEC';
Top:: I { my @items; push @items, call(010)->[1]; return([@items]) }
010:AND
 /x/ -> 010[0] { return(["chosen", "selected"]) }
8:AND
 /x/ -> 8[0] { return(["neighbor", "wrong"]) }
SPEC
 push @cases, ['Top', $indexed_child, 'x', ['selected'], 1, ['Top', '010', '8']];
 for my $target ('9Child', "\x{0308}Child") {
  my $target_rule = "$target:AND\n /x/ -> ${target}[0] { return(\"target\") }\n";
  push @cases, ['Top', "Top::AND\n => $target\n$target_rule", 'x', ['target'], 1, ['Top', $target]];
 }

 for my $target ('AsciiChild', "Mid\x{00b7}Dot", "\x{1e6c0}Child") {
  my $target_rule = "$target:AND\n /x/ { return([\"first\", \"second\"]) }\n";
  my $child_result = [['first', 'second']];
  my @calls = (
   ['call(LABEL); return("called")', 'called', 1],
   ['return(call(LABEL))', $child_result, 1],
   ['return call(LABEL)', $child_result, 1],
   ['my $item = call(LABEL); return($item)', $child_result, 1],
   ['my $item; $item = call(LABEL); return($item)', $child_result, 1],
   ['retv = call(LABEL); return(retv)', $child_result, 1],
   ['return(call(LABEL)->[0])', ['first', 'second'], 1],
   ['return(call(LABEL)[0][1].uppercase())', 'SECOND', 1],
   ['my @items; push @items, call(LABEL); return([@items])', [$child_result], 1],
   ['my @items; push @items, call(LABEL)->[0]; return([@items])', [['first', 'second']], 1],
   ['return("call(LABEL)")', "call($target)", 0],
  );
  for my $call (@calls) {
   my ($source, $expected, $cursor) = @$call;
   $source =~ s/LABEL/$target/g;
   my $spec = "Top:: I { $source }\n$target_rule";
   utf8::upgrade($spec);
   push @cases, ['Top', $spec, 'x', $expected, $cursor, ['Top', $target]];
  }
 }

 for my $case (@cases) {
  my ($label, $spec, $input_text, $expected, $cursor, $entry_labels) = @$case;
  $entry_labels //= [$label, 'Child'];
  my @first_lines = (split /\n/, $spec)[0,1];
  my $name = JSON::PP->new->ascii->encode([@first_lines, $input_text]);
  my (@warnings, %context);
  local $SIG{__WARN__} = sub { push @warnings, @_ };
  my $parser = LinkedSpec::Get(\$spec, runtime_ctx_ref => \%context, trace_level => -1);
  if (ok(ref($parser) eq 'CODE', "$name native parser compiles")) {
   my $input = $input_text;
   is_deeply($parser->(\$input), $expected, "$name native result");
   is(pos($input), $cursor, "$name native cursor");
   is($context{last_error}, undef, "$name native context is clear");
  }
  my $emitted = eval { LinkedSpec::emit_generated_source(\$spec, trace_level => -1) };
  next unless ok(defined($emitted) && length($emitted), "$name emits source");
  is_deeply(\@warnings, [], "$name compiles and runs without warnings");
  my $program = "package FreshBlindLabel;\n" . $emitted . "\npackage main;\n" . <<'PERL';
use JSON::PP ();
my ($input) = @ARGV;
my $value = FreshBlindLabel::Execute(\$input);
my @labels = map { $_->{label} } @{FreshBlindLabel::LinkedSpecGeneratedMetadata()->{entry_rules}};
print JSON::PP->new->ascii->encode([$value, pos($input), \@labels]);
PERL
  utf8::encode($program);
  my ($status, $out, $err) = run_child($program, $^X, '-I'.$Bin.'/../perl', '-', $input_text);
  is($status, 0, "$name emitted source executes in a fresh Perl process") or diag $err;
  is($err, '', "$name fresh process has no diagnostics");
  my $result = eval { JSON::PP->new->decode($out) };
  is_deeply($result, [$expected, $cursor, $entry_labels], "$name emitted result, cursor and labels");
 }
};

subtest 'invalid Unicode symbolic call does not select a rule' => sub {
 for my $action (
  "return(call(Bad\x{1f600}Tail))",
  "return(call(Bad\x{20dd}Tail))",
  "return(call(Bad\x{20dd}Tail)[0])",
 ) {
  my $spec = "Top:: I { $action }\nBadTail:AND\n /x/ { return(\"wrong child\") }\n";
  my %context;
  my $parser = LinkedSpec::Get(\$spec, runtime_ctx_ref => \%context, trace_level => -1);
  my $name = JSON::PP->new->ascii->encode($action);
  isnt(ref($parser), 'CODE', "$name rejects the whole operand");
  is($context{last_error}{stage}, 'rule_handler_compile', "$name uses the existing handler diagnostic");
 }
};

subtest 'header admission preserves pinned Unicode names in Perl' => sub {
 my $fallback = "Fallback::AND\n /x/ I { return(\"fallback\") }\n";
 my $body = "AND\n /x/ I { return(\"selected\") }\n";
 for my $case (
  ['Top', 0],
  ["\x{00B7}Top", 0],
  ["Mid\x{00B7}Dot", 1],
  ["\x{1E6C0}New", 1],
 ) {
  my ($label, $explicit) = @$case;
  my $source = $explicit ? "$fallback\n$label:$body" : "$label\::$body";
  utf8::upgrade($source);
  my @labels = $explicit ? ('Fallback', $label) : ($label);
  my %options = $explicit ? (top_rule => $label) : ();
  my $name = JSON::PP->new->ascii->allow_nonref->encode($label);
  my %context;
  my $descriptor = LinkedSpec::Get(\$source,
   return_descriptor => 1, runtime_ctx_ref => \%context, trace_level => -1, %options);
  if (ok(ref($descriptor) eq 'HASH', "$name header is admitted")) {
   is_deeply([sort keys %{$descriptor->{spec}}], [sort @labels], "$name native declaration is exact");
  } else {
   diag explain $context{last_error};
  }
  my $parser = LinkedSpec::Get(\$source, trace_level => -1, %options);
  if (ok(ref($parser) eq 'CODE', "$name selects a native rule")) {
   my $input = 'x';
   is_deeply($parser->(\$input), ['selected'], "$name native result");
   is(pos($input), 1, "$name native cursor");
  }

  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, trace_level => -1) };
  next unless ok(defined($emitted) && length($emitted), "$name emits source");
  my $program = "package FreshUnicodeHeader;\n".$emitted."\npackage main;\n". <<'PERL';
use Encode qw(decode FB_CROAK);
use JSON::PP ();
my $selector = decode('UTF-8', $ARGV[0], FB_CROAK);
my $input = 'x';
my $result = FreshUnicodeHeader::Execute(\$input, length($selector) ? {top_rule => $selector} : {});
my @labels = map { $_->{label} } @{FreshUnicodeHeader::LinkedSpecGeneratedMetadata()->{entry_rules}};
print JSON::PP->new->ascii->encode([$result, pos($input), \@labels]);
PERL
  my $selector = $explicit ? $label : '';
  utf8::encode($program);
  utf8::encode($selector);
  my ($status, $out, $err) = run_child($program, $^X, '-I'.$Bin.'/../perl', '-', $selector);
  is($status, 0, "$name runs in a fresh Perl process") or diag $err;
  is($err, '', "$name fresh process has no diagnostics");
  is_deeply(eval { JSON::PP->new->decode($out) }, [['selected'], 1, \@labels],
   "$name fresh result, cursor and declaration");
 }

 for my $case (
  ["Top\x{1F600}\::$body", 'validate_spec_content', 'Spec file must start with a rule definition'],
  ["$fallback\nBad\x{1F600}Tail:$body", 'validate_dsl_syntax', 'Unsupported top-level rule paragraph content'],
 ) {
  my ($source, $stage, $summary) = @$case;
  my %context;
  my $descriptor = LinkedSpec::Get(\$source,
   return_descriptor => 1, runtime_ctx_ref => \%context, trace_level => -1);
  ok(!defined($descriptor), "$stage rejects the nonmember label");
  is_deeply([@{$context{last_error} // {}}{qw/type stage summary/}],
   ['compiler_pipeline', $stage, $summary], "$stage preserves the typed diagnostic");
 }
};

subtest 'declarative edges retain pinned Unicode rule labels' => sub {
 my $middle = "Mid\x{00B7}Dot";
 my $supplementary = "\x{1E6C0}New";
 my $choice_rules = "$middle: slot=/x/\n$supplementary: /y/\n";
 my $blind_rule = "$middle:AND\n /x/ -> ${middle}[0] { return(\"child\") }\n";
 my $bare_rule = "$supplementary:AND\n /x/ -> ${supplementary}[0] { return(\"child\") }\n";
 my $entry_rule = "$middle: /x/\n I { return(entry_text()) }\n";

 for my $case (
  ['grouped explicit action',
   "Top::|\n -> ${middle}[slot] | ${supplementary}[0] { return(match_text()) }\n$choice_rules",
   [[$middle, 'action', 'explicit', 0], [$supplementary, 'action', 'explicit', 0]],
   ['Top', $middle, $supplementary], [['x', 'x'], ['y', 'y']]],
  ['grouped bare action',
   "Top::|\n ${middle}[slot] | ${supplementary}[0] { return(match_text()) }\n$choice_rules",
   [[$middle, 'action', 'bare', 0], [$supplementary, 'action', 'bare', 0]],
   ['Top', $middle, $supplementary], [['x', 'x'], ['y', 'y']]],
  ['explicit blind block',
   "Top::AND\n => $middle { return(\"blind\") }\n$blind_rule",
   [[$middle, 'blind', 'explicit', undef]], ['Top', $middle], [['x', 'blind']]],
  ['bare blind on the header',
   "Top::AND $supplementary # first member\n$bare_rule",
   [[$supplementary, 'blind', 'bare', undef]],
   ['Top', $supplementary], [['x', ['child']]]],
  ['explicit implicit-call action',
   "Top::|\n -> ${middle}[0]\n$entry_rule",
   [[$middle, 'action', 'explicit', 0]], ['Top', $middle], [['x', undef]]],
  ['bare implicit-call action',
   "Top::|\n ${middle}[0]\n$entry_rule",
   [[$middle, 'action', 'bare', 0]], ['Top', $middle], [['x', undef]]],
 ) {
  my ($name, $source, $expected_edges, $labels, $trials) = @$case;
  my %context;
  my $descriptor = LinkedSpec::Get(\$source,
   return_descriptor => 1, runtime_ctx_ref => \%context, trace_level => -1);
  if (ok(ref($descriptor) eq 'HASH', "$name compiles a descriptor")) {
   my $meta = $descriptor->{spec}{Top}{meta};
   is_deeply([map { [@{$_}{qw/target ownership source_form regex_index/}] } @{$meta->{resolved_edges}}],
    $expected_edges, "$name preserves target, ownership and slot");
   if (@$expected_edges > 1) {
    is_deeply([map { [@{$_}{qw/target_rule selector_kind authored_selector/}] } @{$meta->{resolved_slot_edges}}],
     [[$middle, 'named', 'slot'], [$supplementary, 'numeric', 0]], "$name preserves authored selectors");
   }
  } else {
   diag explain $context{last_error};
  }

  my $parser = LinkedSpec::Get(\$source, trace_level => -1);
  if (ok(ref($parser) eq 'CODE', "$name compiles a parser")) {
   for my $trial (@$trials) {
    my ($input, $expected) = @$trial;
    is_deeply($parser->(\$input), $expected, "$name native value for $input");
    is(pos($input), 1, "$name native cursor for $input");
   }
  }

  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, trace_level => -1) };
  next unless ok(defined($emitted) && length($emitted), "$name emits standalone source");
  my $program = "package FreshUnicodeEdges;\n" . $emitted . "\npackage main;\n" . <<'PERL';
use JSON::PP ();
my @labels = map { $_->{label} } @{FreshUnicodeEdges::LinkedSpecGeneratedMetadata()->{entry_rules}};
my @results = map {
 my $input = $_;
 [FreshUnicodeEdges::Execute(\$input), pos($input)]
} @ARGV;
print JSON::PP->new->ascii->encode([\@labels, \@results]);
PERL
  utf8::encode($program);
  my ($status, $out, $err) = run_child($program, $^X, '-I'.$Bin.'/../perl', '-', map { $_->[0] } @$trials);
  is($status, 0, "$name runs in a fresh Perl process") or diag $err;
  is($err, '', "$name fresh process has no diagnostics");
  is_deeply(eval { JSON::PP->new->decode($out) }, [$labels, [map { [$_->[1], 1] } @$trials]],
   "$name fresh labels, values and cursors");
 }

 for my $invalid ("Bad\x{20DD}Tail", "Bad\x{1F600}Tail") {
  for my $edge ("-> ${invalid}[0] { return(0) }", "=> $invalid", "$invalid", "$middle | $invalid { return(0) }") {
   my $source = "Top::AND\n $edge\n$middle: /x/\nBadTail: /x/\n";
   my %context;
   my $name = JSON::PP->new->ascii->allow_nonref->encode($edge);
   my $descriptor = LinkedSpec::Get(\$source,
    return_descriptor => 1, runtime_ctx_ref => \%context, trace_level => -1);
   ok(!defined($descriptor), "$name rejects the whole invalid target");
   is($context{last_error}{stage}, 'validate_dsl_syntax', "$name rejects before lowering");
  }
 }
};

subtest 'choice root entry registers keep the first selected match' => sub {
 my $read = 'return([entry_text(),entry_group(0),entry_named(head),entry_start_pos(),entry_end_pos(),match_text(),cursor_pos()])';
 my $pattern = '/(?<head>[a-z]+|0)/';
 my $accented = "\x{E9}abc";
 my $first = ['abc', 'abc', 'abc', 1, 4, 'abc', 4];
 my $child = "Child:OR\n /(?<head>[bc])/ -> Child[0] { $read }\n";
 my $pipe_match = '/(?<head>A)/ -> Top[0]';
 my $pipe_input = "\x{E9}Abc";
 my $pipe_child = [['A', 'A', 'A', 1, 2, 'b', 3], ['A', 'A', 'A', 1, 2, 'c', 4]];
 my $repeated_child = "Child:\n /[xy]/ -> Child[0] { $read }\n";
 my $tail_child = <<'SPEC';
Tail:
 /[!?]/ -> Tail[0] {
   initial=entry_text();
   mark_entry_start(first); mark_entry_end(last);
   part=capture_take_until_cursor();
   save_cursor(); rewind_entry_start(); restored_start=cursor_pos(); restore_cursor();
   return([initial,entry_text(),entry_group(0),entry_named(head),entry_start_pos(),entry_end_pos(),
           part,mark_pos(first),mark_pos(last),restored_start,match_text(),cursor_pos()]);
 }
SPEC

 for my $case (
  ['default action', "Top::\n $pattern -> Top[0] { $read }\n",
   [[$accented, $first, 4]]],
  ['pipe action on a named child slot', "Top::|\n -> Child[head_slot] { $read }\nChild: /Z/ head_slot=$pattern\n",
   [[$accented, $first, 4], ['Z', undef, 0]]],
  ['repeated action', "Top::OR{1,2}\n $pattern -> Top[0] { $read }\n",
   [["$accented-q", [$first, ['abc', 'abc', 'abc', 1, 4, 'q', 6]], 6],
    ['0-q', [['0', '0', '0', 0, 1, '0', 1], ['0', '0', '0', 0, 1, 'q', 3]], 3]]],
  ['participating empty match', "Top::|\n /(?<head>)/ -> Top[0] { $read }\n",
   [['x', ['', '', '', 0, 0, '', 0], 0]]],
  ['miss with an entry read in LX', "Top::|\n $pattern -> Top[0] { $read }\n LX { return(entry_text()) }\n",
   [['!', undef, 0]]],
  ['child with an incoming match', "Top::\n /(?<head>A)/ -> Top[0] { return(call(Child)) }\n$child",
   [['Abc', [['A', 'A', 'A', 0, 1, 'b', 2], ['A', 'A', 'A', 0, 1, 'c', 3]], 3]]],
  ['pipe child with an incoming match', "Top::|\n $pipe_match { return(call(Child)) }\n$child",
   [[$pipe_input, $pipe_child, 4], ['bc', undef, 0]]],
  ['pipe child when the parent has a finalizer',
   "Top::|\n $pipe_match { result=call(Child) }\n E { return(result) }\n$child",
   [[$pipe_input, $pipe_child, 4]]],
  ['repeated child receives each selected match',
   "Top::OR{1,2}\n /(?<head>[AB])/ -> Top[0] { return(call(Child)) }\n$repeated_child",
   [['AxBy', [['A', 'A', 'A', 0, 1, 'x', 2], ['B', 'B', 'B', 2, 3, 'y', 4]], 4]]],
  ['repeated rule named minfo collects return values',
   "minfo::OR{1,2}\n /(?<head>[AB])/ -> minfo[0] { return(call(Child)) }\n$repeated_child",
   [['AxBy', [['A', 'A', 'A', 0, 1, 'x', 2], ['B', 'B', 'B', 2, 3, 'y', 4]], 4]]],
  ['repeated rule named minfo preserves the selected span in a later child',
   "minfo::OR{1,2}\n I { other=[] }\n /(?<head>[AB])/ -> minfo[0] { return(call(Child)) }\n"
    ." LE { captured=call(Tail); push(other,captured) }\n E { return(other) }\n$repeated_child$tail_child",
   [["\x{E9}Ax!By?", [['A', 'A', 'A', 'A', 1, 2, '!', 1, 2, 1, '!', 4],
                        ['B', 'B', 'B', 'B', 4, 5, '?', 4, 5, 4, '?', 7]], 7]]],
  ['blind child without an incoming match', "Top::AND\n => Child\n$child",
   [['bc', [[[undef, undef, undef, 0, 0, 'b', 1], [undef, undef, undef, 0, 0, 'c', 2]]], 2]]],
 ) {
  my ($name, $spec, $trials) = @$case;
  my %context;
  my $parser = LinkedSpec::Get(\$spec, runtime_ctx_ref => \%context, trace_level => -1);
  if (ok(ref($parser) eq 'CODE', "$name compiles")) {
   for my $trial (@$trials) {
    my ($input, $expected, $cursor) = @$trial;
    is_deeply($parser->(\$input), $expected, "$name returns the exact entry and local values");
    is(pos($input), $cursor, "$name preserves the live cursor");
    is($context{last_error}, undef, "$name completes without a runtime diagnostic");
   }
  } else {
   diag explain $context{last_error};
  }

  my $emitted = eval { LinkedSpec::emit_generated_source(\$spec, trace_level => -1) };
  next unless ok(defined($emitted) && length($emitted), "$name emits standalone source");
  my $program = "package FreshRootEntry;\n" . $emitted . "\npackage main;\n" . <<'PERL';
use JSON::PP ();
my $inputs = JSON::PP->new->decode($ARGV[0]);
my @results = map {
 my $input = $_;
 [FreshRootEntry::Execute(\$input), pos($input)]
} @$inputs;
print JSON::PP->new->ascii->encode(\@results);
PERL
  utf8::encode($program);
  my $inputs = JSON::PP->new->ascii->encode([map { $_->[0] } @$trials]);
  my ($status, $out, $err) = run_child($program, $^X, '-I'.$Bin.'/../perl', '-', $inputs);
  is($status, 0, "$name runs in a fresh Perl process") or diag $err;
  is($err, '', "$name fresh process reports no diagnostics");
  is_deeply(eval { JSON::PP->new->decode($out) }, [map { [$_->[1], $_->[2]] } @$trials],
   "$name fresh entry and local values agree with the native contract");
 }
};

subtest 'normal file CLI preserves collections and policy rejection' => sub {
 my $scratch="$Bin/../.linkedspec-data/scratch";make_path($scratch);
 my $fixtures=tempdir('and-per-regex-XXXXXX',DIR=>$scratch,CLEANUP=>1);
 my @sources=($cases[0][1],$cases[3][1],$invalid[1][1].$probe);
 for my $index(0..2) {
  my $path="$fixtures/$index.spec";
  open my $fh,'>:raw',$path or die $!;print {$fh}$sources[$index];close $fh or die $!;
  my($status,$out,$err)=run_child(undef,$^X,"$Bin/../bin/linkedspec",'--spec-file',$path,'--input',$index==1?'ab':'x');
  is($status,$index==2?256:0,'CLI reports source admission');
  is($out,$index==2?'':JSON::PP->new->canonical->encode($cases[$index==1?3:0][5])."\n",'CLI publishes exact collection or nothing on rejection');
  is($err,$index==2?"linkedspec: parser compilation failed\n":'','CLI retains its diagnostic protocol');
 }
};
done_testing;
