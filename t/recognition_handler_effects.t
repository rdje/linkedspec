#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use Test::More;
use IPC::Open3 ();
use JSON::PP ();
use Symbol qw(gensym);
use LinkedSpec ();

my $checkpoint = 'tx=recognition_checkpoint();';
my $attempt = 'matched=recognize_once(tx,call(Probe));';
my $rollback = 'recognition_rollback(tx);';
my $tail = "\nProbe:AND\n I { return(7) }\n /p/\nWorker: I { return(7) }\n";
my $default_finalizer = [
 'default E closes the transaction',
 "Top:: I { $checkpoint $attempt }\n /x/\n -> Top[0] { length(input_text()) }\n E { $rollback return(7) }",
 '_default', 'px', 7,
];
my $empty_default_finalizer = [
 'empty Default E closes the transaction',
 "Top:: I { $checkpoint $attempt }\n E { $rollback return(7) }",
 '_default', 'p', 7,
];
my $local_default_finalizer = [
 'local Default E closes the transaction',
 "Top:: I { $checkpoint $attempt }\n /x/\n E { $rollback return(7) }",
 '_default', 'px', 7,
];
my $and_lx = "LX { $rollback return(0) }";
my $and_e = "E { $rollback return(7) }";
my $and_single = <<"SPEC";
Top::AND I { $checkpoint $attempt }
 /x/
 -> Top[0] { length(input_text()) }
 $and_lx
 $and_e
SPEC
my $and_ordered_body = <<"SPEC";
Top::AND I { $checkpoint $attempt }
 /[xu]/
 /y/
 -> Top[0] { if(str_eq(match_text(), "u")) { $rollback return(9) } }
 -> Top[1] { length(input_text()) }
 $and_lx
SPEC
my $and_ordered = "$and_ordered_body $and_e\n";
my @and_finalizers = (
 ['single AND E closes the transaction', $and_single, 'AND_SINGLE_ACODE', 'px', 7],
 ['ordered AND E closes the transaction', $and_ordered, 'AND_ACODE', 'pxy', 7],
);
my $structural_and_end = "Top::AND I { $checkpoint $attempt }\n $and_lx\n /x/\n $and_e\n";
my $structural_and_finalizer = [
 'structural AND E closes the transaction', $structural_and_end, 'AND_SINGLE_ACODE', 'px', 7,
];
my $local_choice_end = [
 'single-choice E closes the transaction',
 "Top::| I { $checkpoint $attempt }\n /x/\n E { $rollback return(7) }",
 'OR_ACODE', 'px', 7,
];
my @negative = (
 ['unused E terminal', "Top:: I { $checkpoint $attempt }\n -> Top[0] { length(input_text()) }\n /x/\n LX { return(0) }\n E { $rollback }", 'recognition_terminal_required'],
 ['blind failure lacks terminal', "Top::AND I { $checkpoint $attempt }\n => Worker\n E { set(seen,1); $rollback return(7) }", 'recognition_terminal_required'],
 ['default active action', "Top:: I { seen=0 }\n /x/\n LS { $checkpoint $attempt }\n -> Top[0] { set(seen,1) }\n LE { $rollback }\n LX { return(7) }", 'recognition_effect_forbidden'],
 ['ordered action interval', "Top::AND I { seen=0 }\n /x/ /y/\n -> Top[0] { length(input_text()) }\n -> Top[1] { $checkpoint $attempt set(seen,1); $rollback return(seen) }", 'recognition_effect_forbidden'],
 ['sparse action interval', "Top::AND I { out=\"\" }\n /x/ /y/ /p/\n -> Top[1] { $checkpoint $attempt set(out,1); $rollback }", 'recognition_effect_forbidden'],
 ['blind E write', "Top::AND I { seen=0; $checkpoint $attempt }\n => Worker\n LX { $rollback return(0) }\n E { set(seen,1); $rollback return(seen) }", 'recognition_effect_forbidden'],
 ['OR success LX write', "Top::| I { seen=0; $checkpoint $attempt }\n => Worker\n LX { set(seen,1); $rollback return(seen) }\n E { $rollback return(0) }", 'recognition_effect_forbidden'],
 ['blind implicit callee', "Top::AND I { $checkpoint $attempt }\n => Writer\n LX { $rollback return(0) }\n E { $rollback return(7) }\nWriter: I { set(seen,1); return(7) }", 'recognition_effect_forbidden'],
 ['E output', "Top::AND I { $checkpoint $attempt }\n => Worker\n LX { $rollback return(0) }\n E { print(\"NEVER\"); $rollback return(7) }", 'recognition_effect_forbidden', 'output'],
 ['OR LX falls into reused terminal', "Top::| I { $checkpoint $attempt }\n /x/\n -> Top[0] { $rollback return(7) }\n LX { $rollback }", 'recognition_token_reused'],
 ['default E output before terminal', "Top:: I { $checkpoint $attempt }\n /x/\n -> Top[0] { length(input_text()) }\n E { print(\"NEVER\"); $rollback return(7) }", 'recognition_effect_forbidden', 'output'],
 ['empty Default E output before terminal', "Top:: I { $checkpoint $attempt }\n E { print(\"NEVER\"); $rollback return(7) }", 'recognition_effect_forbidden', 'output'],
 ['local Default E output before terminal', "Top:: I { $checkpoint $attempt }\n /x/\n E { print(\"NEVER\"); $rollback return(7) }", 'recognition_effect_forbidden', 'output'],
 ['single-choice E output before terminal', "Top::| I { $checkpoint $attempt }\n /x/\n E { print(\"NEVER\"); $rollback return(7) }", 'recognition_effect_forbidden', 'output'],
 ['ordered AND E output before terminal', "$and_ordered_body E { print(\"NEVER\"); $rollback return(7) }", 'recognition_effect_forbidden', 'output'],
);
for my $case (@negative) {
 my ($name, $source, $code, $effect) = @$case;
 subtest $name => sub {
  my %ctx;
  $source .= $tail;
  my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1, runtime_ctx_ref => \%ctx);
  ok(!defined($descriptor), 'normal descriptor admission rejects before work');
  my $error = $ctx{last_error} // {};
  is($error->{code}, $code, 'actual path diagnostic') or diag explain $error;
  is($error->{effect}, $effect // 'binding_write', 'actual effect classified') if $code eq 'recognition_effect_forbidden';
 };
}
my @positive = (
 ['AND blind exits', "Top::AND I { $checkpoint $attempt }\n => Worker\n LX { $rollback return(0) }\n E { $rollback return(7) }", 'AND_BCODE', 'p', 7],
 ['OR blind alternatives', "Top::| I { $checkpoint $attempt }\n => Worker\n LX { $rollback return(7) }\n E { $rollback return(0) }", 'OR_BCODE', 'p', 7],
 ['OR action alternatives', "Top::| I { $checkpoint $attempt }\n /x/\n -> Top[0] { $rollback return(7) }\n LX { $rollback return(0) }", 'OR_ACODE', 'px', 7],
 ['AND single alternatives', "Top::AND I { $checkpoint $attempt }\n /x/\n -> Top[0] { $rollback return(7) }\n LX { $rollback return(0) }", 'AND_SINGLE_ACODE', 'px', 7],
 ['default repeated intervals', "Top:: I { seen=0 }\n /x/\n LS { $checkpoint $attempt }\n -> Top[0] { length(input_text()) }\n LE { $rollback set(seen,add(seen,1)) }\n LX { return(seen) }", '_default', 'xpxp', 2],
 ['ordered action work', "Top::AND I { seen=0 }\n /x/ /y/\n -> Top[0] { set(seen,1) }\n -> Top[1] { $checkpoint $attempt $rollback set(seen,7); return(seen) }", 'AND_ACODE', 'xyp', 7],
 ['sparse ordered placement', "Top::AND I { out=\"\" }\n /x/ /y/ /p/\n -> Top[1] { $checkpoint $attempt $rollback set(out,cat(out,\":\")) }\n LE { set(out,cat(out,match_text())); if(str_eq(match_text(),\"p\")) { return(out) } }", 'AND_ACODE', 'xyp', 'x:yp'],
 ['initial early exit stays separate', "Top:: I { if(false) { return(0) }; $checkpoint $attempt }\n /x/\n -> Top[0] { $rollback return(7) }\n LX { $rollback return(0) }", '_default', 'px', 7],
 ['per-regex return becomes assignment', "Top:: I { return(call(Child)) }\nChild:AND\n /x/ I { $checkpoint $attempt return(7); $rollback }\n -> Child[0] { length(input_text()) }", 'AND_SINGLE_ACODE', 'xp', [7], 'Child'],
 ['OR custom LX falls through', "Top::| I { seen=0 }\n /x/\n -> Top[0] { set(seen,2); return(seen) }\n LX { set(seen,1) }", 'OR_ACODE', 'p', 2],
 $default_finalizer,
 $empty_default_finalizer,
 $local_default_finalizer,
 $local_choice_end,
 @and_finalizers,
 $structural_and_finalizer,
 ['structural AND miss completes through LX', $structural_and_end, 'AND_SINGLE_ACODE', 'p', 0],
 ['single AND miss completes through LX', $and_single, 'AND_SINGLE_ACODE', 'p', 0],
 ['ordered AND partial miss completes through LX', $and_ordered, 'AND_ACODE', 'px', 0],
 ['ordered AND action return bypasses E', $and_ordered, 'AND_ACODE', 'pu', 9],
);
for my $case (@positive) {
 my ($name, $source, $variant, $input, $expected, $profile_rule) = @$case;
 subtest $name => sub {
  $source .= $tail;
  my %ctx;
  my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1, runtime_ctx_ref => \%ctx);
  is(ref($descriptor), 'HASH', 'valid selected paths admit') or diag explain $ctx{last_error};
  return unless ref($descriptor) eq 'HASH';
  is($descriptor->{spec}{$profile_rule // 'Top'}{meta}{selected_handler_variant}, $variant, 'actual selected handler') or return;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
  is(ref($parser), 'CODE', 'normal parser compiles');
  is_deeply($ctx{last_error} // {}, {}, 'no hidden handler error') or return;
  return unless ref($parser) eq 'CODE';
  my $value = eval { $parser->(\$input) };
  is($@, '', 'normal execution has no exception');
  is_deeply($value, $expected, 'normal execution preserves result');
 };
}

subtest 'private capture and public descriptor boundaries' => sub {
 no warnings 'redefine';
 {
  my $original = \&LinkedSpec::SpecEntry::_build_handler_variants;
  local *LinkedSpec::SpecEntry::_build_handler_variants = sub {
   my %args = @_;
   delete $args{recognition_shapes};
   return $original->(%args);
  };
  my $source = "Top::\n -> Worker\nWorker: /x/ I { return(7) }\n";
  my %ctx;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
  ok(!defined($parser), 'missing producer snapshot cannot admit a parser');
  is($ctx{last_error}{code}, 'recognition_unknown_effect', 'missing shape is explicit');
 }
 {
  my $original = \&LinkedSpec::RecognitionEffects::source_effects;
  local *LinkedSpec::RecognitionEffects::source_effects = sub {
   my ($units, @rest) = @_;
   my @copy = map {my %unit=%$_; delete $unit{implicit_call}; \%unit} @$units;
   return $original->(\@copy, @rest);
  };
  my $source = "Top::AND\n => Worker\nWorker: I { return(7) }\n";
  my %ctx;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
  ok(!defined($parser), 'missing bridge classification cannot admit a parser');
  is($ctx{last_error}{code}, 'recognition_unknown_effect', 'missing bridge classification is explicit');
 }
 {
  my $original = \&LinkedSpec::RecognitionTransactionPolicy::validate_rule_rows;
  local *LinkedSpec::RecognitionTransactionPolicy::validate_rule_rows = sub {
   my ($rows, $options) = @_;
   my %copy = (%$options, handlers => []);
   return $original->($rows, \%copy);
  };
  my $source = "Top::AND\n => Worker\nWorker: I { return(7) }\n";
  my %ctx;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
  ok(!defined($parser), 'malformed declared shape collection cannot fall back');
  is($ctx{last_error}{code}, 'recognition_unknown_effect', 'malformed collection is explicit');
 }
 {
  my $source = "Top:: I { i=2 } => Done { return(i+1) }\nDone: I { return(\"child\") }\n";
  my %ctx;
  my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1, runtime_ctx_ref => \%ctx);
  is(ref($descriptor), 'HASH', 'ordinary raw-expression descriptor still admits');
  return unless ref($descriptor) eq 'HASH';
  my $units = $descriptor->{spec}{Top}{meta}{action_rewriter}{raw_perl_expression_source_units};
  is_deeply($units, [{kind => 'bcode', index => 0, target => 'Done', source => ' return(i+1) '}],
   'public raw provenance retains its exact existing fields and source');
 }
};

subtest 'fresh emitted selected paths' => sub {
 for my $case ($positive[0], $positive[2], $default_finalizer, $empty_default_finalizer,
     $local_default_finalizer, $local_choice_end, @and_finalizers, $structural_and_finalizer) {
  my ($name, $source, undef, $input, $expected) = @$case;
  $source .= $tail;
  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, source_identity => 'recognition/handler.spec') };
  is($@, '', "$name compiles for emission");
  ok(defined($emitted) && length($emitted), "$name emits source");
  next unless defined($emitted) && length($emitted);
  my ($stdin, $stdout); my $stderr = gensym;
  my $pid = IPC::Open3::open3($stdin, $stdout, $stderr, $^X, '-I'.$Bin.'/../perl', '-');
  print {$stdin} "package FreshHandler;\n", $emitted,
   "\npackage main; use JSON::PP (); my \$input=", JSON::PP->new->encode($input),
   '; print JSON::PP->new->allow_nonref->encode(FreshHandler::Execute(\\$input));';
  close $stdin or die $!;
  my $out = do {local $/; <$stdout>}; my $err = do {local $/; <$stderr>};
  waitpid($pid,0);
  is($?,0,'fresh process exits cleanly') or diag $err;
  is($err,'','fresh process has no diagnostics');
  my $value = eval {JSON::PP->new->allow_nonref->decode($out)};
  is($@,'','fresh result is JSON');
  is_deeply($value,$expected,'fresh selected-path result is preserved');
 }
 my $source = $negative[2][1].$tail;
 my $emitted = eval { LinkedSpec::emit_generated_source(\$source) };
 my $error = $@;
 ok(!defined($emitted), 'forbidden handler emits no source');
 is(ref($error), 'HASH', 'emission rejection stays structured');
 if (ref($error) eq 'HASH') {
  is($error->{code}, 'generated_source_emit_failed', 'existing emission wrapper');
  like($error->{detail}, qr/recognition_effect_forbidden/, 'selected-path cause retained');
 }
};
done_testing;
