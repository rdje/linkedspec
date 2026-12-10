use strict;
use warnings;

use FindBin qw($Bin);
use lib "$Bin/../perl";
use File::Spec ();
use IPC::Open2 qw(open2);
use JSON::PP ();
use Scalar::Util qw(refaddr);
use Test::More;

use LinkedSpec ();

sub slurp {
 my ($path) = @_;
 open my $fh, '<', $path or die "Could not read '$path': $!";
 local $/;
 return <$fh>
}

my $contract_path = File::Spec->catfile(
 $Bin,
 '..',
 'capability_conformance',
 'callable_signature_contract.json',
);
my $descriptor_contract_path = File::Spec->catfile(
 $Bin,
 '..',
 'capability_conformance',
 'outward_descriptor_contract.json',
);
my $json = JSON::PP->new->canonical(1)->allow_nonref(1);
my $contract = $json->decode(slurp($contract_path));
my $descriptor_contract = $json->decode(slurp($descriptor_contract_path));

is($contract->{contract_id}, 'linkedspec-callable-signature-v1', 'loads the adopted callable-signature contract');

my $self_hosted_source = slurp(File::Spec->catfile($Bin, '..', 'specs', 'spec.spec'));
my $self_hosted_parser = LinkedSpec::Get(\$self_hosted_source, top_rule => 'spec_file');
ok(ref($self_hosted_parser) eq 'CODE', 'permanent self-hosted grammar compiles with variadic definition ownership');
my $self_hosted_input = $contract->{fixture}{spec_source};
my $self_hosted_ast = $self_hosted_parser->(\$self_hosted_input);
my @self_hosted_functions = grep {
 ref($_) eq 'HASH' && ($_->{type} // '') eq 'function_definition'
} map { ref($_) eq 'ARRAY' ? @$_ : () } @{ref($self_hosted_ast) eq 'ARRAY' ? $self_hosted_ast : []};
is_deeply(
 [map { $_->{name} } @self_hosted_functions],
 [qw(pair all_values collect)],
 'self-hosted grammar preserves fixed and variadic definitions in source order',
);
is_deeply(
 [map { [$_->{version}, $_->{signature}, $_->{body}] } @self_hosted_functions[1, 2]],
 [
  [2, $contract->{definitions}[1]{signature}, '{ return(items) }'],
  [2, $contract->{definitions}[2]{signature}, '{ return({ "prefix" : prefix, "items" : items }) }'],
 ],
 'self-hosted grammar preserves both variadic signatures and complete bodies',
);

subtest 'self-hosted variadic definitions accept spaces inside parentheses' => sub {
 my $program = <<'SPEC';
fn collect_all(  ...items  ) { return(items) }
Top::
 I { return(collect_all()) }
fn collect_with( left , right , ...items ) { return([left, right, items]) }
SPEC
 my @definitions = grep { $_->{type} eq 'function_definition' }
  map { @$_ } @{$self_hosted_parser->(\$program)};
 my $dedicated = LinkedSpec::get_parser('user_function_definition')->(\$program);
 is_deeply(
  [map { [@{$_}{qw(name version signature)}, $_->{body}] } @definitions],
  [map { [@{$_}{qw(name version signature)}, '{' . $_->{body_source} . '}'] } @$dedicated],
  'self-hosted nodes agree with the dedicated shell across a neighboring rule',
 );
};

subtest 'self-hosted fixed definitions keep empty parameters separate from their bodies' => sub {
 my $program = <<'SPEC';
fn zero() { return(1) }
fn padded(  ) { return("}") }
Top::
 I { return([zero(), padded(), pair_values("a", "b")]) }
fn pair_values(left, right) { return(cat(left, right)) }
SPEC
 my @definitions = grep { $_->{type} eq 'function_definition' }
  map { @$_ } @{$self_hosted_parser->(\$program)};
 is_deeply(
  \@definitions,
  [
   {type => 'function_definition', name => 'zero', params => undef, body => '{ return(1) }'},
   {type => 'function_definition', name => 'padded', params => undef, body => '{ return("}") }'},
   {type => 'function_definition', name => 'pair_values', params => 'left, right', body => '{ return(cat(left, right)) }'},
  ],
  'fixed definitions preserve both empty signatures, the nonempty list, and complete block text',
 );

 my $dedicated = LinkedSpec::get_parser('user_function_definition')->(\$program);
 is_deeply(
  [map { [$_->{name}, $_->{params}, $_->{arity}] } @$dedicated],
  [['zero', [], 0], ['padded', [], 0], ['pair_values', [qw(left right)], 2]],
  'the dedicated definition shell returns the corresponding positional lists',
 );
 my $descriptor = LinkedSpec::Get(\$program, return_descriptor => 1);
 is_deeply($descriptor->{functions}{zero}{params}, [], 'primary registration retains the zero-argument signature');
 my $runtime = LinkedSpec::Get(\$program);
 my $input = '';
 is_deeply($runtime->(\$input), [1, '}', 'ab'], 'the primary compiler executes all three registered functions');
};

subtest 'self-hosted function bodies preserve braces inside regex literals' => sub {
 my $program = <<'SPEC';
Top::
fn fixed(value) { return(matches(value, /}/)) }
fn variadic(value, ...rest) {
 # An apparent close } stays inside the comment.
 return(if(1) { return(matches(value, /\/[}]/i)) })
}
fn quoted() { return("}") }
fn divide() { return(/(8, 2)) }
Next: /x/
SPEC
 my $ast = $self_hosted_parser->(\$program);
 my @definitions = grep { $_->{type} eq 'function_definition' } map { @$_ } @$ast;
 my $dedicated = LinkedSpec::get_parser('user_function_definition')->(\$program);
 is_deeply(
  [map { [$_->{name}, $_->{body}] } @definitions],
  [map { [$_->{name}, '{' . $_->{body_source} . '}'] } @$dedicated],
  'complete fixed and variadic bodies match the dedicated shell',
 );
 is_deeply([map { $_->[0]{label} } @$ast], [qw(Top Next)], 'the following rule is independent');

 my $unclosed = <<'SPEC';
Top::
fn broken(value) { return(matches(value, /}/))
Next: /x/
SPEC
 my $broken_ast = $self_hosted_parser->(\$unclosed);
 is_deeply([grep { $_->{type} eq 'function_definition' } map { @$_ } @$broken_ast], [],
  'a regex brace does not close an unbalanced declaration');
 is_deeply([map { $_->[0]{label} } @$broken_ast], [qw(Top Next)], 'the malformed body leaves the next rule visible');
};

subtest 'division cannot consume the opening slash of a later pattern' => sub {
 my $program = <<'SPEC';
Top::
 I { return([divide_then_match("word}"), divide_nested("]}", "extra"), grouped("a,b,c}"), quantified("}")]) }
fn divide_then_match(value) { return([/(8, 2), matches(value, /word}/)]) }
fn divide_nested(value, ...rest) { return([/(num_add(4, 4), 2), matches(value, /]}/)]) }
fn grouped(value) { return(matches(value, /(a,b),c}/)) }
fn quantified(value) { return(matches(value, /(?:}){1}/)) }
fn pattern_last() { pattern = /(})/ } /y/
Next: /x/
SPEC
 my @expected = (
  ['divide_then_match', ' return([/(8, 2), matches(value, /word}/)]) '],
  ['divide_nested', ' return([/(num_add(4, 4), 2), matches(value, /]}/)]) '],
  ['grouped', ' return(matches(value, /(a,b),c}/)) '],
  ['quantified', ' return(matches(value, /(?:}){1}/)) '],
  ['pattern_last', ' pattern = /(})/ '],
 );
 my $dedicated = LinkedSpec::get_parser('user_function_definition')->(\$program);
 is_deeply([map { [$_->{name}, $_->{body_source}] } @$dedicated], \@expected,
  'the dedicated grammar preserves division calls and grouped regexes');
 my $ast = $self_hosted_parser->(\$program);
 my @definitions = grep { $_->{type} eq 'function_definition' } map { @$_ } @$ast;
 is_deeply([map { [$_->{name}, $_->{body}] } @definitions],
  [map { [$_->[0], '{' . $_->[1] . '}'] } @expected], 'the comparison grammar preserves the same bodies');
 is_deeply([map { $_->[0]{label} } @$ast], [qw(Top Next)], 'the following rule is independent');
 my $parser = LinkedSpec::Get(\$program);
 ok(ref($parser) eq 'CODE', 'the primary path compiles the complete declarations');
 SKIP: {
  skip 'requires a compiled parser', 1 unless ref($parser) eq 'CODE';
  my $input = '';
  is_deeply($parser->(\$input), [[4, 1], [4, 1], 1, 1], 'division and grouped patterns execute');
 }
};

subtest 'direct function controls preserve caller and value-block return boundaries' => sub {
 my $program = <<'SPEC';
fn branch_only(value) { if (value) { return("taken") } }
fn branch_tail(value) {
 if (value) { return("taken") }
 return("tail")
}
fn choose_value(value) {
 return({ if (num_eq(value, 1)) { return("taken") }
          elseif (num_eq(value, 2)) { return(undef) }
          "tail" })
}
Top::
 -> Early { return(["left", branch_only(1), "right"]) }
 -> Tail { value = branch_tail(0); return(["left", value, "right"]) }
 -> Values { return(["left", choose_value(1), choose_value(0), choose_value(2), "right"]) }
Early: /early/
Tail: /tail/
Values: /values/
SPEC

 my @cases = (
  ['early', ['left', undef, 'right']],
  ['tail', ['left', undef, 'right']],
  ['values', ['left', 'taken', 'tail', undef, 'right']],
 );
 my $descriptor = LinkedSpec::Get(\$program, return_descriptor => 1);
 my $rewrite = $descriptor->{spec}{Top}{meta}{action_rewriter};
 is_deeply([sort @{$rewrite->{unresolved_helpers}}], [qw(branch_only branch_tail)], 'direct statement calls retain the established unsupported diagnostics');
 is($rewrite->{raw_perl_dependency_count}, 0, 'direct statement calls produce no host fallback');
 my $parser = LinkedSpec::Get(\$program);
 for my $case (@cases) {
  my ($input, $expected) = @$case;
  is_deeply($parser->(\$input), $expected, "native $input retains caller continuation");
 }

 my $emitted = LinkedSpec::emit_generated_source(\$program, source_identity => 'conditional-function-return.spec');
 my @inputs = map { $_->[0] } @cases;
 my $pid = open2(my $reader, my $writer, $^X, '-I', "$Bin/../perl", '-', @inputs);
 print {$writer} "package ConditionalFunctionReturnFixture;\n", $emitted, <<'FRESH_PERL';
package main;
use JSON::PP ();
my @results;
for my $input (@ARGV) {
 push @results, ConditionalFunctionReturnFixture::Execute(\$input);
}
print JSON::PP->new->canonical->encode(\@results), "\n";
FRESH_PERL
 close $writer or die "closing generated program: $!";
 my $observed = do { local $/; <$reader> };
 close $reader or die "closing generated output: $!";
 waitpid $pid, 0;
 is($?, 0, 'fresh emitted program exits successfully');
 is_deeply($json->decode($observed), [map { $_->[1] } @cases], 'fresh emitted calls preserve the same return boundaries');
};

subtest 'self-hosted final-codeblock declarations retain staged definition records' => sub {
 my $with_fixed_body = <<'BODY';

 // A closing brace } in a slash comment
 # Another closing brace } in a hash comment
 if (match(value, /}/)) { return(callback()) }
 return(cat("}", '{'))
BODY
 my $typed_only_body = ' return(callback()) ';
 my $definitions = "fn apply(value, callback: codeblock) {$with_fixed_body}\n"
  . "Root::\n fn run(callback: codeblock) {$typed_only_body}\n"
  . "Child: /x/\n";

 my $definition_parser = LinkedSpec::get_parser('user_function_definition');
 my $dedicated_ast = $definition_parser->(\$definitions);
 my $paragraphs = $self_hosted_parser->(\$definitions);
 my @parts = map { @$_ } @$paragraphs;
 is_deeply(
  [map { $_->{type} } @parts],
  [qw(function_definition rule function_definition rule regex)],
  'typed definitions in the preamble and after a header preserve adjacent parts',
 );

 my @typed = grep { $_->{type} eq 'function_definition' } @parts;
 is_deeply(\@typed, $dedicated_ast, 'both typed definitions match the dedicated staged shell exactly');
 is_deeply(
  [map { [$_->{name}, $_->{fixed_params}, $_->{parameter_kinds}, $_->{body_source}] } @typed],
  [
   ['apply', ['value'], {callback => 'codeblock'}, $with_fixed_body],
   ['run', [], {callback => 'codeblock'}, $typed_only_body],
  ],
  'accepted signatures and complete inner body text survive independently of the dedicated parser',
 );
 for my $definition (@typed) {
  my $span = $definition->{body_span};
  is(
   substr($definitions, $span->{start}, $span->{end} - $span->{start}),
   $definition->{body_source},
   "$definition->{name} body span addresses the exact input slice",
  );
 }

 my $invalid = "Top::\n"
  . "fn nonfinal(callback: codeblock, value) { return(value) }\n"
  . "fn nested(callback: codeblock(value)) { return(1) }\n"
  . "fn missing(: codeblock) { return(1) }\n"
  . "fn unknown(callback: closure) { return(1) }\n"
  . "Following: /x/\n";
 my @invalid_parts = map { @$_ } @{$self_hosted_parser->(\$invalid)};
 ok(!grep({ $_->{type} eq 'function_definition' } @invalid_parts), 'malformed signatures acquire no function node');
 is($invalid_parts[-2]{label}, 'Following', 'a following rule is still visible');

 my $unbalanced = "Top::\n fn unfinished(callback: codeblock) { if (1) { return(callback()) }\n";
 is_deeply(
  $self_hosted_parser->(\$unbalanced),
  [[{type => 'rule', label => 'Top', top => 1, mode => ''}]],
  'an inner closing brace does not complete an unfinished declaration',
 );

 my $program = <<'SPEC';
fn apply(value, callback: codeblock) { return(callback(value)) }
fn run(callback: codeblock) { return(callback()) }
Top::
 I { return([apply("x", {|item| return(item) }), run() { return("y") }]) }
SPEC
 my $primary = LinkedSpec::Get(\$program, return_descriptor => 1);
 is_deeply(
  [map { [@{$_}{qw(version params arity parameter_kinds)}] } @{$primary->{functions}}{qw(apply run)}],
  [[3, [qw(value callback)], 2, {callback => 'codeblock'}], [3, ['callback'], 1, {callback => 'codeblock'}]],
  'the primary descriptor preserves its normalized version-3 records',
 );
 my $primary_parser = LinkedSpec::Get(\$program);
 my $input = '';
 is_deeply($primary_parser->(\$input), ['x', 'y'], 'the primary runtime still invokes both kinds of declaration');
};

my $spec = $contract->{fixture}{spec_source};
my %ctx;
my $descriptor = LinkedSpec::Get(\$spec, return_descriptor => 1, runtime_ctx_ref => \%ctx);
ok(ref($descriptor) eq 'HASH', 'neutral variadic fixture builds a descriptor');
ok(!exists($ctx{last_error}), 'neutral variadic descriptor build leaves last_error clear');

my $functions = $descriptor->{functions};
ok(ref($functions) eq 'HASH', 'descriptor exposes the function registry');
is_deeply(
 [sort keys %{$functions->{pair}}],
 [sort @{$descriptor_contract->{function_record_keys}}],
 'fixed function retains the exact version-1 outward record shape',
);
is($functions->{pair}{version}, 1, 'fixed function remains version 1');
is_deeply($functions->{pair}{params}, [qw(left right)], 'fixed function retains ordered params');
is($functions->{pair}{arity}, 2, 'fixed function retains exact arity');
ok(!exists($functions->{pair}{signature}), 'fixed function does not gain a signature field');

my $variadic_fields = $contract->{definition_versions}{variadic}{record_fields};
for my $definition (@{$contract->{definitions}}) {
 next unless $definition->{function_version} == 2;
 my $name = $definition->{name};
 my $record = $functions->{$name};
 ok(ref($record) eq 'HASH', "$name variadic function is exposed");
 is_deeply([sort keys %$record], [sort @$variadic_fields], "$name uses the exact version-2 outward record shape");
 is($record->{version}, 2, "$name function record is version 2");
 is_deeply($record->{signature}, $definition->{signature}, "$name preserves the adopted callable signature");
 ok(!exists($record->{params}) && !exists($record->{arity}), "$name does not reinterpret version-1 params/arity");
 for my $field (qw(body_payload body_parse_job)) {
  my $staged = $record->{$field};
  ok(ref($staged) eq 'HASH', "$name $field is present");
  is_deeply($staged->{signature}, $definition->{signature}, "$name $field preserves the same signature");
  ok(!exists($staged->{params}) && !exists($staged->{arity}), "$name $field uses signature instead of params/arity");
 }
}

my $generated_source = '';
my $source_ok = eval {
 LinkedSpec::Get(
  \$spec,
  generate_only => 1,
  dump_parser_source => 1,
  parser_source_ref => \$generated_source,
 );
 1
};
ok($source_ok && length($generated_source), 'variadic fixture generates Perl parser source');
like($generated_source, qr/my \$items = \[/, 'generated source binds extras into a fresh rest array');
unlike($generated_source, qr/LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER/, 'generated source has no unsupported-helper sentinel');

my $parser = LinkedSpec::Get(\$spec);
ok(ref($parser) eq 'CODE', 'neutral variadic fixture compiles to a parser');
my $input = $contract->{fixture}{input};
my $result = $parser->(\$input);
is_deeply($result, $contract->{fixture}{expected}, 'Perl executes every valid neutral variadic call case exactly');
isnt(
 refaddr($result->{rest_only_empty}),
 refaddr($result->{fixed_prefix_empty_rest}{items}),
 'separate invocations receive distinct fresh empty rest arrays',
);

my $ordered_spec = <<'SPEC';
fn all_values(...items) { return(items) }
Top::
 /x/ -> Done {
   value = "";
   set(out, all_values(value = cat(value, "a"), value = cat(value, "b")));
   return([out, value])
 }
Done::
 /x/
SPEC
my $ordered_parser = LinkedSpec::Get(\$ordered_spec);
ok(ref($ordered_parser) eq 'CODE', 'ordered-evaluation fixture compiles');
my $ordered_input = 'xx';
is_deeply(
 $ordered_parser->(\$ordered_input),
 [['a', 'ab'], 'ab'],
 'variadic arguments evaluate exactly once from left to right before rest binding',
);

my %invalid_detail = (
 rest_not_final => qr/invalid user function definition/,
 multiple_rest => qr/invalid user function definition/,
 missing_rest_name => qr/invalid user function definition/,
 suffix_rest_marker => qr/invalid user function definition/,
 rest_marker_name_whitespace => qr/invalid user function definition/,
 duplicate_rest_name => qr/duplicate parameter 'item' in function/,
 reserved_rest_name => qr/parameter 'return' is reserved/,
);
for my $case (@{$contract->{invalid_definition_cases}}) {
 my $bad_spec = 'fn bad('.$case->{signature_source}.") { return(undef) }\nTop::\n /x/\n";
 my %bad_ctx;
 my $bad_descriptor = LinkedSpec::Get(\$bad_spec, return_descriptor => 1, runtime_ctx_ref => \%bad_ctx);
 ok(!defined($bad_descriptor), "$case->{id} definition is rejected");
 is($bad_ctx{last_error}{owner_stage}, 'compiler_pipeline:function_registry', "$case->{id} is owned by function_registry");
 like($bad_ctx{last_error}{detail} // '', $invalid_detail{$case->{id}}, "$case->{id} reports a stable definition diagnostic");
}

subtest 'contextual and diagnostic helper names are reserved at registration' => sub {
 for my $case (['with', ''], ['print_each', ''],
               ['with', 'callback: codeblock'], ['print_each', '...items']) {
  my ($name, $signature) = @$case;
  my $source = "fn $name($signature) { return(\"sentinel\") }\nTop::\n /x/\n";
  my $detail = "User function '$name' collides with built-in helper/control name '$name' at line 1. "
   . "Choose a function name outside the built-in helper surface\n";
  for my $descriptor (0, 1) {
   my %ctx;
   my $result = LinkedSpec::Get(\$source, return_descriptor => $descriptor, runtime_ctx_ref => \%ctx);
   my $route = $descriptor ? 'descriptor' : 'runtime';
   ok(!defined($result), "$route rejects fn $name($signature)");
   my $error = $ctx{last_error} // {};
   is($error->{owner_stage}, 'compiler_pipeline:function_registry', "$route owns rejection in the registry");
   is($error->{detail}, $detail, "$route reports the exact name collision");
  }
  my $emitted = eval { LinkedSpec::emit_generated_source(\$source) };
  my $error = $@;
  ok(!defined($emitted), "emission rejects fn $name($signature)");
  is_deeply(
   ref($error) eq 'HASH' ? [$error->{code}, $error->{detail}] : $error,
   ['generated_source_emit_failed', $detail],
   'source emission preserves the underlying collision detail',
  );
 }
};

subtest 'helper-named parameters and both built-ins remain usable' => sub {
 my $source = <<'SPEC';
fn custom_value(with, print_each) { return([with, print_each]) }
Top::
 I {
  print_each(["base"], "<", ">");
  return([custom_value("left", "right"), with("scoped") { return(value) }])
 }
 /x/ -> Done
Done:
 /[a-z]+/
SPEC
 my %ctx;
 my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
 ok(ref($parser) eq 'CODE', 'the custom declaration and the built-ins compile');
 my $input = 'xhello';
 my @events;
 my $value = ref($parser) eq 'CODE'
  ? $parser->(\$input, {diagnostic_sink => sub { push @events, { %{$_[0]} } }}) : undef;
 is_deeply($value, [['left', 'right'], 'scoped'], 'parameters and contextual with preserve exact results');
 is_deeply(\@events, [{helper_name => 'print_each', rule_label => 'Top', message => '<base>'}],
  'print_each delivers the original diagnostic event');
 is($ctx{last_error}, undef, 'the successful invocation leaves no error');
};

my $wrong_arity_spec = <<'SPEC';
fn pair(left, right) { return([left, right]) }
fn collect(prefix, ...items) { return(items) }
Top::
 /x/ -> Done { return([pair(1, 2, 3), collect()]) }
Done::
 /x/
SPEC
my $wrong_arity_descriptor = LinkedSpec::Get(\$wrong_arity_spec, return_descriptor => 1);
ok(ref($wrong_arity_descriptor) eq 'HASH', 'wrong-arity calls retain the diagnostic descriptor path');
my $wrong_arity_meta = $wrong_arity_descriptor->{spec}{Top}{meta}{action_rewriter};
is($wrong_arity_meta->{raw_perl_dependency_count} || 0, 0, 'wrong arity never falls back to raw Perl');
is_deeply(
 [sort @{$wrong_arity_meta->{unresolved_helpers} || []}],
 [qw(collect pair)],
 'fixed-extra and variadic-missing-prefix calls report their registered callees',
);

done_testing();
