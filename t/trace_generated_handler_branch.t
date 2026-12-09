#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;

use File::Basename qw(dirname);
use File::Spec;
use File::Temp qw(tempdir);
use Scalar::Util qw(refaddr);

BEGIN {
 my $repo_root = File::Spec->rel2abs(File::Spec->catdir(dirname(__FILE__), '..'));
 my $perl_lib = File::Spec->catdir($repo_root, 'perl');
 unshift @INC, $perl_lib unless grep { defined($_) && $_ eq $perl_lib } @INC;
}

use LinkedSpec::Trace;

sub _slurp {
 my ($path) = @_;
 open(my $fh, '<', $path) or die "cannot read '$path': $!";
 local $/;
 my $content = <$fh>;
 close($fh);
 return defined($content) ? $content : '';
}

subtest 'generated handler branch helper is quiet and lazy when trace is disabled' => sub {
 plan tests => 4;

 my $tmp = tempdir(CLEANUP => 1);
 my $trace_path = File::Spec->catfile($tmp, 'trace.log');
 LinkedSpec::Trace::configure_trace(
  trace_level => 'none',
  trace_log_file => $trace_path,
  trace_log_mode => 'route',
  trace_reset_log => 1,
  trace_topic_spacing => 0,
 );

 my $details_called = 0;
 my $taken = LinkedSpec::Trace::trace_generated_handler_branch(
  rule_label => 'Top',
  handler_kind => 'default',
  branch => 'match',
  taken => 1,
  details => sub {
   ++$details_called;
   return 'expensive_details=1';
  },
 );

 is($taken, 1, 'helper returns the original true branch decision');
 is($details_called, 0, 'lazy details are not evaluated when trace is disabled');
 ok(-f $trace_path, 'trace file exists after reset');
 is(_slurp($trace_path), '', 'trace file remains empty when trace is disabled');
};

subtest 'generated handler branch helper emits structured decisions when enabled' => sub {
 plan tests => 8;

 my $tmp = tempdir(CLEANUP => 1);
 my $trace_path = File::Spec->catfile($tmp, 'trace.log');
 LinkedSpec::Trace::configure_trace(
  trace_level => 'debug',
  trace_log_file => $trace_path,
  trace_log_mode => 'route',
  trace_reset_log => 1,
  trace_topic_spacing => 0,
 );

 my $details_called = 0;
 my $taken = LinkedSpec::Trace::trace_generated_handler_branch(
  rule_label => 'Top',
  handler_kind => 'default',
  branch => 'acode_index',
  taken => 0,
  match_index => 2,
  pos => 7,
  details => sub {
   ++$details_called;
   return 'expected_index=0';
  },
 );

 my $trace = _slurp($trace_path);
 is($taken, 0, 'helper returns the original false branch decision');
 is($details_called, 1, 'lazy details are evaluated when trace is enabled');
 like($trace, qr/DECISION generated_handler_branch:default:Top:acode_index => SKIPPED/, 'trace includes the generated-handler branch decision name');
 like($trace, qr/rule=Top/, 'trace context includes the rule label');
 like($trace, qr/handler_kind=default/, 'trace context includes the handler kind');
 like($trace, qr/branch=acode_index/, 'trace context includes the branch name');
 like($trace, qr/match_index=2/, 'trace context includes emitted-handler branch metadata');
 like($trace, qr/expected_index=0/, 'trace context includes lazy details');
};

subtest 'generated handler branch details errors do not perturb branch result' => sub {
 plan tests => 4;

 my $tmp = tempdir(CLEANUP => 1);
 my $trace_path = File::Spec->catfile($tmp, 'trace.log');
 LinkedSpec::Trace::configure_trace(
  trace_level => 'debug',
  trace_log_file => $trace_path,
  trace_log_mode => 'route',
  trace_reset_log => 1,
  trace_topic_spacing => 0,
 );

 my $taken = eval {
  LinkedSpec::Trace::trace_generated_handler_branch(
   rule_label => 'Child',
   handler_kind => 'or_bcode',
   branch => 'child_call',
   taken => 1,
   call => 'atom',
   details => sub { die "detail boom\n" },
  );
 };
 my $err = $@ // '';
 my $trace = _slurp($trace_path);

 is($err, '', 'details errors are captured instead of escaping');
 is($taken, 1, 'helper still returns the original true branch decision');
 like($trace, qr/DECISION generated_handler_branch:or_bcode:Child:child_call => TAKEN/, 'trace still emits the branch decision');
 like($trace, qr/details_error=detail boom/, 'trace records the captured details error');
};

subtest 'generated branch details preserve the caller exception' => sub {
 my $incoming_object = bless { message => 'incoming' }, 'LinkedSpecTest::TraceException';
 for my $incoming ("incoming exception\n", $incoming_object) {
  for my $case (qw(quiet plain successful throwing nested)) {
   LinkedSpec::Trace::configure_trace(
    trace_level => $case eq 'quiet' ? 'none' : 'debug',
    trace_log_file => '',
    trace_log_mode => 'stdout',
    trace_topic_spacing => 0,
   );

   my ($calls, $trace) = (0, '');
   my $nested_exception = bless {}, 'LinkedSpecTest::TraceException';
   my ($after, $nested_after, $taken);
   my $details = $case eq 'plain' ? 'plain details' : sub {
    ++$calls;
    die "detail failure\n" if $case eq 'throwing';
    if ($case eq 'nested') {
     local $@ = $nested_exception;
     LinkedSpec::Trace::trace_generated_handler_branch(
      rule_label => 'Child', branch => 'match', taken => 1,
      details => sub { return 'nested details' },
     );
     $nested_after = $@;
    }
    return 'lazy details';
   };

   {
    open my $trace_handle, '>', \$trace or die "cannot capture trace: $!";
    local *STDOUT = $trace_handle;
    local $@ = $incoming;
    $taken = LinkedSpec::Trace::trace_generated_handler_branch(
     rule_label => 'Top', branch => $case, taken => 1, details => $details,
    );
    $after = $@;
   }
   my $kind = ref($incoming) ? 'object' : 'string';
   my $label = "$case detail with an incoming $kind exception";
   if (ref($incoming)) {
    is(refaddr($after), refaddr($incoming_object), "$label preserves identity");
   } else {
    is($after, $incoming, "$label preserves the exception text");
   }
   is($taken, 1, "$label retains the branch result");
   is($calls, $case eq 'quiet' || $case eq 'plain' ? 0 : 1, "$label preserves laziness");
   if ($case eq 'quiet') {
    is($trace, '', "$label emits no trace");
   } elsif ($case eq 'throwing') {
    like($trace, qr/details_error=detail failure/, "$label still reports the callback error");
   } elsif ($case eq 'nested') {
    is(refaddr($nested_after), refaddr($nested_exception), "$label preserves the nested exception");
    like($trace, qr/generated_handler_branch:Child:match => TAKEN/, "$label emits the nested branch");
   }
  }
 }
 done_testing();
};

LinkedSpec::Trace::configure_trace(trace_level => 'none', trace_log_file => '', trace_log_mode => 'stdout');

done_testing();
