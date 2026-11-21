#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../perl";
use Test::More;
use File::Path qw(make_path);
use File::Spec ();
use File::Temp qw(tempdir);
use IPC::Open3 ();
use IO::Select ();
use JSON::PP ();
use Symbol qw(gensym);
use LinkedSpec ();

my $root = File::Spec->rel2abs("$Bin/..");
my $scratch = File::Spec->catdir($root, '.linkedspec-data', 'scratch');
make_path($scratch);
my $fixtures = tempdir('recognition-carriers-XXXXXX', DIR => $scratch, CLEANUP => 1);
my $json = JSON::PP->new->canonical->allow_nonref;
my $open = 'tx=recognition_checkpoint(); matched=recognize_once(tx,call(Probe));';
my $close = 'recognition_rollback(tx);';
my $probe = "\nProbe:AND\n I { return(7) }\n /p/\n";

sub run_child {
 my ($input, @command) = @_;
 my ($stdin, $stdout); my $stderr = gensym;
 my $pid = IPC::Open3::open3($stdin, $stdout, $stderr, @command);
 print {$stdin} $input if defined($input);
 close $stdin or die "close child input: $!";
 my $selector = IO::Select->new($stdout, $stderr);
 my %output = (fileno($stdout) => '', fileno($stderr) => '');
 my ($out_fd, $err_fd) = (fileno($stdout), fileno($stderr));
 while (my @ready = $selector->can_read) {
  for my $stream (@ready) {
   my $read = sysread($stream, my $chunk, 65536);
   die "read child output: $!" unless defined($read);
   if ($read) { $output{fileno($stream)} .= $chunk }
   else { $selector->remove($stream); close $stream }
  }
 }
 waitpid($pid, 0);
 return ($?, $output{$out_fd}, $output{$err_fd});
}

sub write_spec {
 my ($name, $source) = @_;
 my $path = File::Spec->catfile($fixtures, "$name.spec");
 open my $fh, '>:raw', $path or die "$path: $!";
 print {$fh} $source;
 close $fh or die "$path: $!";
 return $path;
}

my @positive = (
 ['falsey_payload_and_ordinary_work', <<'SPEC', '<none>', 'default', 'x', [1,0,7,[' a ','b']]],
fn ident(value) { return(value) }
Top:: I {
 seen=3; items=[" a "]; cb={|| print("NEVER") };
 tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child));
 length(input_text()); if(is_defined(cb)) { length(input_text()) };
 payload=recognition_commit(tx);
 seen=ident(add(seen,4)); items.push_back("b");
 return(array(matched,payload,seen,items))
}
Child:AND
 I { return(0) }
 /x/
SPEC
 ['iteration_results', "Top::AND{0,1}\n /x/\n -> Top[0] { $open return(7) }\n IT { payload=recognition_commit(tx) }\n E { return(array(matched,payload)) }".$probe,
  'REP_AND_ACODE', 'rep_and_acode', 'xp', [1,7]],
 ['action_to_LE', "Top::AND\n /x/\n -> Top[0] { $open length(input_text()) }\n LE { $close set(done,7); return(array(matched,done)) }".$probe,
  'AND_SINGLE_ACODE', 'and_single_acode', 'xp', [1,7]],
);

for my $case (@positive) {
 my ($name, $source, $tag, $family, $input, $expected) = @$case;
 subtest $name => sub {
  my %ctx;
  my $descriptor = LinkedSpec::Get(\$source, return_descriptor => 1, runtime_ctx_ref => \%ctx);
  is(ref($descriptor), 'HASH', 'descriptor admits the safe source') or diag explain $ctx{last_error};
  return unless ref($descriptor) eq 'HASH';
  is($descriptor->{spec}{Top}{meta}{selected_handler_variant}, $tag, 'actual handler path is selected') or return;
  my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
  is(ref($parser), 'CODE', 'normal parser compiles');
  is_deeply($ctx{last_error} // {}, {}, 'no hidden handler compilation failure') or return;
  return unless ref($parser) eq 'CODE';
  for (1 .. 2) {
   my $text = $input;
   my $value = eval { $parser->(\$text) };
   is($@, '', 'normal invocation has no exception');
   is_deeply($ctx{last_error} // {}, {}, 'normal invocation leaves diagnostics clear')
    or diag explain $ctx{last_error};
   is_deeply($value, $expected, 'normal repeated invocation preserves the value');
  }

  my $path = write_spec($name, $source);
  my ($status, $out, $err) = run_child(undef, $^X, "$root/bin/linkedspec", '--spec-file', $path, '--input', $input);
  is($status, 0, 'file CLI succeeds');
  is($err, '', 'file CLI has no diagnostics');
  is($out, $json->encode($expected)."\n", 'file CLI preserves exact canonical JSON');

  my $identity = "recognition-carrier/$name.spec";
  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, source_identity => $identity) };
  is($@, '', 'safe source emits');
  ok(defined($emitted) && length($emitted), 'module source is available');
  return unless defined($emitted) && length($emitted);
  my $program = "package FreshCarrier;\n".$emitted.<<'PERL';
package main;
use JSON::PP ();
FreshCarrier::ValidateGeneratedPlan();
my @values;
PERL
  $program .= 'for(1..2) { my $input='.$json->encode($input).'; my $value=eval {FreshCarrier::Execute(\$input)}; my $error=$@; if($error) {die ref($error) eq "HASH" ? JSON::PP->new->canonical->encode($error) : $error}; push @values,$value }';
  $program .= 'print JSON::PP->new->canonical->encode({metadata=>FreshCarrier::LinkedSpecGeneratedMetadata(),plan=>FreshCarrier::LinkedSpecGeneratedPlan(),values=>\@values});';
  ($status, $out, $err) = run_child($program, $^X, '-I'.$root.'/perl', '-');
  is($status, 0, 'fresh emitted process succeeds') or diag $err;
  is($err, '', 'fresh emitted process has no diagnostics');
  my $result = eval { $json->decode($out) };
  is($@, '', 'fresh emitted result is JSON');
  is(ref($result), 'HASH', 'fresh response exposes the named roles') or return;
  is_deeply($result->{values}, [$expected,$expected], 'fresh module reuse preserves both invocations');
  is($result->{metadata}{contract_id}, 'linkedspec-generated-source-v2', 'existing public contract');
  is($result->{metadata}{format_version}, 2, 'existing public format');
  is($result->{metadata}{source_identity}, $identity, 'logical source identity survives');
  is_deeply($result->{metadata}{plan}, $result->{plan}, 'public metadata and plan agree');
  my ($top) = grep { $_->{label} eq 'Top' } @{$result->{plan}};
  is_deeply($top, {label=>'Top',family=>$family}, 'plan retains its minimal family row');
 };
}

my @negative = (
 ['owner_output', "Top:: I { $open print(\"NEVER\"); $close return(7) }".$probe,
  'recognition_effect_forbidden', 'output', 'Top'],
 ['callee_function', "fn ident(value) { return(value) }\nTop:: I { tx=recognition_checkpoint(); matched=recognize_once(tx,call(Child)); $close return(7) }\nChild:AND\n I { return(ident(7)) }\n /p/\n",
  'recognition_effect_forbidden', 'dynamic_callable', 'Child'],
 ['REP_IT_write', "Top::OR{0,1}\n /x/\n -> Top[0] { length(input_text()) }\n IT { $open set(seen,1) }\n E { $close return(7) }".$probe,
  'recognition_effect_forbidden', 'binding_write', 'Top'],
 ['REP_implicit_writer', "Top::AND{0,1} I { $open }\n => Writer\n EX { $close return(0) }\n E { $close return(7) }\nWriter: I { set(seen,1); return(7) }".$probe,
  'recognition_effect_forbidden', 'binding_write', 'Writer'],
 ['unused_E', "Top:: I { $open }\n /x/\n -> Top[0] { length(input_text()) }\n LX { return(0) }\n E { $close }".$probe,
  'recognition_terminal_required', undef, 'Top'],
);
my $active_mutation = $positive[0][1];
$active_mutation =~ s/payload=recognition_commit\(tx\);/items.push_back("b"); payload=recognition_commit(tx);/
 or die 'active-mutation fixture has no commit insertion point';
push @negative, ['owner_aggregate', $active_mutation, 'recognition_effect_forbidden', 'aggregate_write', 'Top'];
for my $case (@negative) {
 my ($name, $source, $code, $effect, $rule) = @$case;
 subtest $name => sub {
  for my $descriptor (0,1) {
   my %ctx;
   my $result = LinkedSpec::Get(\$source, return_descriptor => $descriptor, runtime_ctx_ref => \%ctx);
   ok(!defined($result), 'Get rejects before invocation');
   is($ctx{last_error}{code}, $code, 'structured policy diagnostic');
   is($ctx{last_error}{rule}, $rule, 'effect or terminal owner is retained');
   is($ctx{last_error}{effect}, $effect, 'effect classification survives') if defined($effect);
  }
  my $path = write_spec($name, $source);
  my ($status, $out, $err) = run_child(undef, $^X, "$root/bin/linkedspec", '--spec-file', $path, '--input', 'xp');
  is($status, 256, 'file CLI rejects with exit1');
  is($out, '', 'file CLI publishes no result or forbidden output');
  is($err, "linkedspec: parser compilation failed\n", 'existing CLI failure protocol');
  my $emitted = eval { LinkedSpec::emit_generated_source(\$source, source_identity => "recognition-carrier/$name.spec") };
  my $error = $@;
  ok(!defined($emitted), 'forbidden source produces no module');
  is(ref($error), 'HASH', 'emission rejects structurally');
  return unless ref($error) eq 'HASH';
  is($error->{code}, 'generated_source_emit_failed', 'existing emission envelope');
  like($error->{detail}, qr/\Q$code\E/, 'underlying policy cause remains visible');
 };
}
done_testing;
