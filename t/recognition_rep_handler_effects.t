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

my $open = 'tx=recognition_checkpoint(); matched=recognize_once(tx,call(Probe));';
my $close = 'recognition_rollback(tx);';
my $tail = "\nProbe:AND\n I { return(7) }\n /p/\nWorker:AND\n /w/\n -> Worker[0] { return(7) }\n";
my @negative = (
 ['choice return becomes assignment', "Top::OR{0,1}\n /x/\n -> Top[0] { $open return(7); set(seen,1); $close }", 'recognition_effect_forbidden'],
 ['iteration return still needs outer terminal', "Top::AND{0,1}\n /x/\n -> Top[0] { $open return(7) }", 'recognition_terminal_required'],
 ['zero-bound ordered rule cannot allocate in LS', "Top::AND{0,0}\n /x/\n -> Top[0] { length(input_text()) }\n LS { $open }\n E { $close }", 'recognition_terminal_required'],
 ['ordered LE return can bypass the E terminal', "Top::AND{0,1} I { $open }\n /x/ -> Top[0] { length(input_text()) }\n LE { return(7) }\n E { $close return(8) }", 'recognition_terminal_required'],
 ['positive minimum miss bypasses EX', "Top::OR{1,2} I { $open }\n /x/\n -> Top[0] { length(input_text()) }\n EX { $close return(0) }", 'recognition_terminal_required'],
 ['second iteration reuses terminal', "Top::OR{0,2} I { $open }\n /x/\n -> Top[0] { $close return(7) }\n EX { $close return(0) }", 'recognition_token_reused'],
 ['zero selected choices cannot close an iteration token', "Top::OR{0,1}\n /x/ -> Top[0] { length(input_text()) }\n IT { $open }\n E { $close return(7) }", 'recognition_terminal_required'],
);
for my $shape (
 ['OR{0,1}', '/x/ -> Top[0] { length(input_text()) }'],
 ['AND{0,1}', '/x/ -> Top[0] { length(input_text()) }'],
 ['OR{0,1}', '=> Worker'], ['AND{0,1}', '=> Worker'],
) {
 push @negative, ["$shape->[0] $shape->[1] IT write", "Top::$shape->[0]\n $shape->[1]\n IT { $open set(seen,1) }\n EX { return(0) }\n E { $close return(7) }", 'recognition_effect_forbidden'];
}
for my $case (@negative) {
 subtest $case->[0] => sub {
  my $source = $case->[1].$tail;
  my %ctx;
  my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1, runtime_ctx_ref => \%ctx);
  ok(!defined($descriptor), 'rejects before execution');
  is($ctx{last_error}{code}, $case->[2], 'selected path diagnostic') or diag explain $ctx{last_error};
 };
}

my @positive;
for my $shape (
 ['OR', '/x/ -> Top[0] { return(7) }', 'REP_ACODE', 'px'],
 ['AND', '/x/ -> Top[0] { return(7) }', 'REP_AND_ACODE', 'px'],
 ['OR', '=> Worker', 'REP_BCODE', 'pw'],
 ['AND', '=> Worker', 'REP_AND_BCODE', 'pw'],
) {
 my ($mode, $body, $tag, $input) = @$shape;
 my $source = "Top::${mode}{0,1} I { $open }\n $body\n EX { $close return(0) }\n E { $close set(seen,7); return(seen) }";
 push @positive, ["$tag maximum", $source, $tag, $input, 7],
  ["$tag satisfied miss", $source, $tag, 'p', 0];
}
push @positive,
 ['one iteration permits separate terminals', "Top::OR{0,1} I { $open }\n /x/\n -> Top[0] { $close return(7) }\n EX { $close return(0) }", 'REP_ACODE', 'px', [7]],
 ['choice return continues until LE', "Top::OR{0,1}\n /x/\n -> Top[0] { $open return(7); $close }\n LE { set(seen,1) }", 'REP_ACODE', 'xp', [7]],
 ['grouped action return ends only iteration', "Top::AND{0,1} I { poison=0 }\n /x/\n -> Top[0] { $open return(7); set(poison,1) }\n IT { $close set(seen,7) }\n E { return(array(seen,poison)) }", 'REP_AND_ACODE', 'xp', [7,0]],
 ['grouped blind return ends only iteration', "Top::AND{0,1} I { poison=0 }\n => Worker { $open return(7); set(poison,1) }\n EX { $close return(0) }\n IT { $close set(seen,7) }\n E { return(array(seen,poison)) }", 'REP_AND_BCODE', 'wp', [7,0]],
 ['ordered group reaches later slot', "Top::AND{0,1}\n /x/ /y/\n -> Top[0] { length(input_text()) }\n -> Top[1] { $open return(7) }\n IT { $close }\n E { return(7) }", 'REP_AND_ACODE', 'xyp', 7],
 ['sparse ordered group', "Top::AND{0,1}\n /x/ /y/ /z/\n -> Top[1] { length(input_text()) }\n IT { $open $close }\n E { return(7) }", 'REP_AND_ACODE', 'xyzp', 7],
 ['large finite bound uses same pure transition', "Top::OR{0,1000000000}\n /x/\n -> Top[0] { return(7) }\n IT { $open $close }", 'REP_ACODE', 'xp', []];
my $bounded = "Top::OR{2,3}\n /x/\n -> Top[0] { return(7) }\n IT { $open $close }\n EX { return(8) }\n E { return(7) }";
push @positive,
 ['minimum not reached', $bounded, 'REP_ACODE', 'xp', undef],
 ['minimum reached then miss', $bounded, 'REP_ACODE', 'xpxp', 8],
 ['finite maximum reached', $bounded, 'REP_ACODE', 'xpxpxp', 7],
 ['large exact bound never reaches EX', "Top::OR{1000000000}\n /x/\n -> Top[0] { $open $close }\n EX { $close }\n E { return(7) }", 'REP_ACODE', 'xp', undef],
 ['dedicated result bindings cross iteration boundary', "Top::AND{0,1}\n /x/\n -> Top[0] { $open return(7) }\n IT { payload=recognition_commit(tx) }\n E { return(array(matched,payload)) }", 'REP_AND_ACODE', 'xp', [1,7]];
push @positive, ['single AND action binding reaches LE', "Top::AND\n /x/\n -> Top[0] { $open length(input_text()) }\n LE { $close return(matched) }", 'AND_SINGLE_ACODE', 'xp', 1];
my @finalizers = (
 ['EX fallthrough reaches the single rule E terminal', "Top::OR{0,2} I { $open }\n /x/\n -> Top[0] { length(input_text()) }\n EX { length(input_text()) }\n E { $close return(7) }", 'REP_ACODE', 'px', 7],
 ['zero-bound local choice reaches its rule E terminal', "Top::OR{0,0} I { $open }\n /x/\n E { $close return(7) }", 'REP_ACODE', 'px', 7],
 ['zero-bound choice cannot enter action or IT', "Top::OR{0,0}\n /x/\n -> Top[0] { $open set(seen,1); $close }", 'REP_ACODE', 'xp', []],
 ['EX fallthrough closes without executing a choice', "Top::OR{0,1} I { $open }\n /x/\n -> Top[0] { $close return(7) }\n EX { $close }", 'REP_ACODE', 'p', []],
 ['group exhaustion reaches the rule E terminal', "Top::AND{0,2} I { $open }\n /x/\n -> Top[0] { length(input_text()) }\n E { $close return(7) }", 'REP_AND_ACODE', 'px', 7],
 ['zero-bound ordered choice reaches its rule E terminal', "Top::AND{0,0} I { $open }\n /x/\n E { $close return(7) }", 'REP_AND_ACODE', 'px', 7],
 ['ordered LS can allocate before the group attempt', "Top::AND{0,1}\n LS { $open }\n /x/ -> Top[0] { length(input_text()) }\n E { $close return(matched) }", 'REP_AND_ACODE', 'px', 1],
 ['ordered LE can close and return before E', "Top::AND{1}\n /x/ -> Top[0] { length(input_text()) }\n LE { $open $close return(matched) }\n E { return(7) }", 'REP_AND_ACODE', 'xp', 1],
);
my @fresh_cases = (@positive[0, 2, 4, 6, 10, 11, -2, -1], @finalizers);
push @positive, @finalizers;
for my $case (@positive) {
 subtest $case->[0] => sub {
  my ($name, $source, $tag, $input, $expected) = @$case;
  $source .= $tail;
  my %ctx;
  my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1, runtime_ctx_ref => \%ctx);
  is(ref($descriptor), 'HASH', 'valid paths admit') or diag explain $ctx{last_error};
  return unless ref($descriptor) eq 'HASH';
  is($descriptor->{spec}{Top}{meta}{selected_handler_variant}, $tag, 'actual selected handler') or return;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
  is(ref($parser), 'CODE', 'normal parser compiles');
  is_deeply($ctx{last_error} // {}, {}, 'no hidden handler error') or return;
  return unless ref($parser) eq 'CODE';
  my $value = eval { $parser->(\$input) };
  is($@, '', 'normal execution has no exception');
  is_deeply($value, $expected, 'normal result');
 };
}

subtest 'fresh emitted REP paths' => sub {
 for my $case (@fresh_cases) {
  my (undef, $source, undef, $input, $expected) = @$case;
  $source .= $tail;
  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, source_identity => 'recognition/rep.spec') };
  is($@, '', 'emission succeeds');
  ok(defined($emitted) && length($emitted), 'emits a module');
  next unless defined($emitted) && length($emitted);
  my ($stdin, $stdout); my $stderr = gensym;
  my $pid = IPC::Open3::open3($stdin, $stdout, $stderr, $^X, '-I'.$Bin.'/../perl', '-');
  print {$stdin} "package FreshRep;\n", $emitted,
   "\npackage main; use JSON::PP (); my \$input=", JSON::PP->new->encode($input),
   '; print JSON::PP->new->allow_nonref->encode(FreshRep::Execute(\\$input));';
  close $stdin or die $!;
  my $out = do {local $/; <$stdout>}; my $err = do {local $/; <$stderr>};
  waitpid($pid,0);
  is($?,0,'fresh process succeeds') or diag $err;
  is($err,'','fresh process has no diagnostics');
  my $value = eval {JSON::PP->new->allow_nonref->decode($out)};
  is($@,'','fresh result is JSON');
  is_deeply($value,$expected,'fresh REP result');
 }
 my $source = $negative[0][1].$tail;
 my $emitted = eval { LinkedSpec::emit_generated_source(\$source) };
 my $error = $@;
 ok(!defined($emitted), 'forbidden repeated work emits no module');
 is(ref($error), 'HASH', 'structured rejection');
 if (ref($error) eq 'HASH') {
  is($error->{code}, 'generated_source_emit_failed', 'existing generated wrapper');
  like($error->{detail}, qr/recognition_effect_forbidden/, 'underlying effect diagnostic');
 }
};
done_testing;
