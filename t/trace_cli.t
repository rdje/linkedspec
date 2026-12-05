#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;
use Encode qw(encode);

use File::Basename qw(dirname);
use File::Spec;
use File::Temp qw(tempdir);
use IPC::Open3;
use Symbol qw(gensym);

sub _slurp {
 my ($path) = @_;
 open(my $fh, '<:raw', $path) or die "cannot read '$path': $!";
 local $/;
 my $content = <$fh>;
 close($fh);
 return defined($content) ? $content : '';
}

sub _capture_native_console {
 my ($layer, $work) = @_;
 my ($bytes, @warnings) = ('');
 open my $console, '>' . $layer, \$bytes or die "Cannot open trace console: $!";
 my $previous = select $console;
 my ($ok, $error);
 {
  local $^W = 1;
  local $SIG{__WARN__} = sub { push @warnings, @_ };
  $ok = eval { $work->(); 1 };
  $error = $@;
 }
 select $previous;
 close $console or die "Cannot close trace console: $!";
 die $error unless $ok;
 return ($bytes, \@warnings);
}

sub _write_text {
 my ($path, $content) = @_;
 open(my $fh, '>', $path) or die "cannot write '$path': $!";
 print {$fh} $content;
 close($fh);
 return 1;
}

sub _run_cmd {
 my (@cmd) = @_;
 my $err = gensym();
 my $pid = open3(undef, my $out, $err, @cmd);
 my ($stdout, $stderr);
 {
  local $/;
  $stdout = <$out>;
 }
 {
  local $/;
  $stderr = <$err>;
 }
 waitpid($pid, 0);
 return ($? >> 8, $stdout // '', $stderr // '');
}

my $repo_root = File::Spec->rel2abs(File::Spec->catdir(dirname(__FILE__), '..'));
my $cli = File::Spec->catfile($repo_root, 'bin', 'linkedspec');
my $perl_lib = File::Spec->catdir($repo_root, 'perl');
my @cli = ($^X, '-I', $perl_lib, $cli);

subtest 'warning-enabled Perl loads the compiler module quietly' => sub {
 my ($exit, $stdout, $stderr) = _run_cmd($^X, '-w', '-I', $perl_lib,
  '-MLinkedSpec::SpecEntry', '-e', '1');
 is($exit, 0, 'the compiler module loads with global warnings enabled');
 is($stdout, '', 'module load has no stdout output');
 is($stderr, '', 'module load has no Perl warnings');
};

subtest 'help documents trace flags' => sub {
 my ($exit, $stdout, $stderr) = _run_cmd(@cli, '--help');
 is($exit, 0, '--help exits successfully');
 is($stderr, '', '--help does not write stderr');
 like($stdout, qr/--trace LEVEL/, 'help documents --trace');
 like($stdout, qr/--trace-file PATH/, 'help documents --trace-file');
 like($stdout, qr/--trace-mode MODE/, 'help documents --trace-mode');
};

subtest 'trace can be routed to a file without changing parser JSON stdout' => sub {
 my $tmp = tempdir(CLEANUP => 1);
 my $spec_path = File::Spec->catfile($tmp, 'trace_cli.spec');
 my $input_path = File::Spec->catfile($tmp, 'input.txt');
 my $trace_path = File::Spec->catfile($tmp, 'trace.log');

 my $spec = <<'SPEC';
top::
 -> word .push
LX { return(copy(top)) }

word:
 /(\w+)/ I { return(entry_text()) }
SPEC

 _write_text($spec_path, $spec);
 _write_text($input_path, 'alpha beta');

 my ($exit, $stdout, $stderr) = _run_cmd(
  @cli,
  '--spec-file', $spec_path,
  '--input-file', $input_path,
  '--trace', 'high',
  '--trace-file', $trace_path,
  '--trace-mode', 'route',
  '--trace-reset',
 );

 is($exit, 0, 'CLI parse with routed trace exits successfully');
 is($stderr, '', 'successful routed trace parse does not write stderr');
 is($stdout, qq{["alpha","beta"]\n}, 'stdout remains canonical parser JSON');
 ok(-s $trace_path, 'trace file is created and non-empty');
 my $trace = _slurp($trace_path);
 like($trace, qr/^\[linkedspec\]\[low\] compile:start$/m, 'trace file includes canonical compile start');
 like($trace, qr/^\[linkedspec\]\[low\] invoke:start$/m, 'trace file includes canonical invocation start');
 unlike($trace, qr/\[20\d\d-\d\d-\d\d|\.pm\]\[/, 'canonical CLI trace has no timestamp or host source location');
 unlike($stdout, qr/^\[linkedspec\]/m, 'routed trace does not pollute stdout');
};

subtest 'unselected ambient trace cannot pollute operational failure channels' => sub {
 my $tmp = tempdir(CLEANUP => 1);
 my $trace_path = File::Spec->catfile($tmp, 'ambient.trace.log');
 my $missing_input = File::Spec->catfile($tmp, 'missing-input.txt');

 local $ENV{LINKEDSPEC_TRACE_LEVEL} = 'debug';
 local $ENV{LINKEDSPEC_TRACE_FILE} = $trace_path;
 local $ENV{LINKEDSPEC_TRACE_RESET_FILE} = 1;
 local $ENV{LINKEDSPEC_TRACE_EMOJI} = 1;

 my ($exit, $stdout, $stderr) = _run_cmd(
  @cli,
  '--inline-spec', 'not a spec',
  '--input-file', $missing_input,
 );

 is($exit, 1, 'compilation failure exits one before missing input is loaded');
 is($stdout, '', 'unselected ambient trace does not pollute failure stdout');
 is($stderr, "linkedspec: parser compilation failed\n", 'failure stderr is the exact stable heading');
 ok(!-e $trace_path, 'unselected ambient trace does not create or reset a trace file');
};

subtest 'context-reported handler failures use the invocation-failure protocol' => sub {
 my @actions = (
  'items=[10,20,30]; items[1.5]=99; return(items)',
  'items=[10,20,30]; cb={|| items[1.5]=99; return(items) }; return(cb())',
  'items=[10]; items["x"]=99; return(items)',
 );
 for my $action (@actions) {
  my ($exit, $stdout, $stderr) = _run_cmd(
   @cli, '--inline-spec', "Top: /x/\n I { $action }\n", '--input', 'x',
  );
  is($exit, 1, 'recorded handler failure exits one');
  is($stdout, '', 'recorded handler failure writes no JSON result');
  is($stderr, "linkedspec: parser invocation failed\n", 'recorded failure has the stable invocation heading');
 }
};

subtest 'context failure has the canonical routed error trace' => sub {
 my $tmp = tempdir(CLEANUP => 1);
 my $trace_path = File::Spec->catfile($tmp, 'handler.trace.log');
 my ($exit, $stdout, $stderr) = _run_cmd(
  @cli,
  '--inline-spec', "Top: /x/\n I { items=[10]; items[1.5]=99; return(items) }\n",
  '--input', 'x', '--trace', 'low', '--trace-file', $trace_path,
  '--trace-mode', 'route', '--trace-reset',
 );
 is($exit, 1, 'routed handler failure exits one');
 is($stdout, '', 'routed handler failure leaves stdout empty');
 is($stderr, "linkedspec: parser invocation failed\n", 'routed failure keeps the stable stderr heading');
 is(_slurp($trace_path), join('', map { "[linkedspec][low] $_\n" }
  qw(compile:start compile:ok input:start input:ok invoke:start invoke:error)),
  'context error emits the exact existing invocation-error phase sequence');
};

subtest 'falsey successful values and no-match remain successful' => sub {
 my @cases = (
  ["Top: /x/\n I { return(undef) }\n", 'x', "null\n"],
  ["Top: /x/\n I { return(false) }\n", 'x', "false\n"],
  ["Top: /x/\n I { return(0) }\n", 'x', "0\n"],
  ["Top: /x/\n I { return(42) }\n", 'y', "42\n"],
  ["Top::AND\n /x/ -> Top[0] { return(42) }\n", 'y', "null\n"],
  ["Top::AND\n /x/ -> Top[0] { return(42) }\n", 'x', "42\n"],
 );
 for my $case (@cases) {
  my ($source, $input, $expected) = @$case;
  my ($exit, $stdout, $stderr) = _run_cmd(
   @cli, '--inline-spec', $source, '--input', $input,
  );
  is($exit, 0, 'falsey, initializer or matched/no-match result exits zero');
  is($stdout, $expected, 'result retains its canonical JSON value');
  is($stderr, '', 'successful result has no error heading');
 }
};

subtest 'native trace preserves Unicode across route and mirror sinks' => sub {
 local @INC = ($perl_lib, @INC);
 require LinkedSpec;

 my $temporary = tempdir(CLEANUP => 1);
 my $trace_path = File::Spec->catfile($temporary, 'unicode.trace');
 my $unicode = "wide \x{6f22} \x{1f642}";
 my $accent = "accent \x{e9}";
 utf8::upgrade($accent);
 my $wide_bytes = encode('UTF-8', $unicode);
 my $accent_bytes = encode('UTF-8', $accent);

 for my $case (['route', ':raw'], ['mirror', ':raw'], ['mirror', ':encoding(UTF-8)']) {
  my ($mode, $layer) = @$case;
  subtest "$mode with $layer console" => sub {
   LinkedSpec::configure_trace(
    trace_level => 'high', trace_emoji => 0, trace_log_file => $trace_path,
    trace_log_mode => $mode, trace_reset_log => 1);
   my ($console, $warnings) = _capture_native_console($layer, sub {
    LinkedSpec::log_output('high', $unicode);
    LinkedSpec::log_output('high', $accent);
   });
   my $file = _slurp($trace_path);
   is_deeply($warnings, [], 'trace output emits no wide character warning');
   like($file, qr/\Q$wide_bytes\E\n/, 'file contains the exact wide UTF-8 bytes');
   like($file, qr/\Q$accent_bytes\E\n/, 'file encodes decoded Latin text as UTF-8');
   is($console, $mode eq 'mirror' ? $file : '', 'selected console follows the configured route');
  };
 }

 subtest 'byte payloads append without re-encoding' => sub {
  my $before = _slurp($trace_path);
  LinkedSpec::configure_trace(trace_log_mode => 'route', trace_emoji => 0);
  my ($console, $warnings) = _capture_native_console(':raw', sub {
   LinkedSpec::log_dump($wide_bytes, {level => 'high'});
   LinkedSpec::log_output('high', 'ASCII tail');
  });
  my $file = _slurp($trace_path);
  is(substr($file, 0, length($before)), $before, 'the previous trace bytes remain in place');
  my $appended = substr($file, length($before));
  like($appended, qr/\Q$wide_bytes\E\n/, 'pre-encoded text keeps its original bytes');
  like($appended, qr/ASCII tail\n\z/, 'ASCII output keeps its trailing newline');
  is($console, '', 'appending to a routed trace stays off the console');
  is_deeply($warnings, [], 'append emits no warning');
 };

 subtest 'console emoji and quiet reset' => sub {
  LinkedSpec::configure_trace(trace_log_mode => 'stdout', trace_emoji => 1);
  my $before = _slurp($trace_path);
  my ($console, $warnings) = _capture_native_console(':raw', sub {
   LinkedSpec::log_output('high', 'trace compass');
  });
  my $compass_bytes = encode('UTF-8', "\x{1f9ed} trace compass");
  like($console, qr/\Q$compass_bytes\E\n\z/, 'console encodes the trace emoji');
  is_deeply($warnings, [], 'stdout emits no warning');
  is(_slurp($trace_path), $before, 'stdout mode leaves the trace file alone');

  LinkedSpec::configure_trace(quiet => 1, trace_log_mode => 'mirror', trace_reset_log => 1);
  ($console, $warnings) = _capture_native_console(':raw', sub {
   LinkedSpec::log_output('high', $unicode);
  });
  is($console, '', 'quiet does not mirror a suppressed event');
  is(_slurp($trace_path), '', 'reset truncates the file even when quiet');
  is_deeply($warnings, [], 'quiet emits no warning');
 };

};

done_testing();
