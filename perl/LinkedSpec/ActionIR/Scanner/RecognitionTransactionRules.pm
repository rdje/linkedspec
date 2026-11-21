#------------------------------------------------------------------------------
# Package: LinkedSpec::ActionIR::Scanner::RecognitionTransactionRules
# Purpose: Scan recognition forms and evaluated nested transaction operations.
#------------------------------------------------------------------------------
package LinkedSpec::ActionIR::Scanner::RecognitionTransactionRules;

use 5.010;
use strict;
use warnings;

use LinkedSpec::UnicodeXIDContinue ();

sub try_scan_contract_ir_events {
 my ($id, $code) = @_;
 my %dispatch = (
  observe_recognition    => \&_scan_observation,
  recognition_checkpoint => \&_scan_checkpoint,
  recognize_once         => \&_scan_attempt,
  recognition_commit     => \&_scan_commit,
  recognition_rollback   => \&_scan_rollback,
 );
 my $scanner = $dispatch{$id};
 return undef unless ref($scanner) eq 'CODE';
 return $scanner->($code)
}

# Only the unevaluated call's rule label uses the pinned rule-name class.
# Result, token and observation-target variables keep their own grammar.
sub _static_rule_callee {
 my ($operand) = @_;
 return undef unless defined($operand) && !ref($operand)
  && $operand =~ /\Acall\s*\(\s*(.*?)\s*\)\z/s;
 my $callee = $1;
 return LinkedSpec::UnicodeXIDContinue::is_xid_continue_string($callee)
  ? $callee : undef
}

sub _scan_observation {
 my ($code) = @_;
 my @events;
 my $scan = _statement_scan_input($code);
 my $statement_index = 0;
 for my $statement (@{$scan->{statements}}) {
  my $frame = $scan->{source_frames}[$statement_index++];
  my $raw = _trim_action_ir_value($statement);
  next unless defined($raw)
   && $raw =~ /\A(?<result>[A-Za-z_][A-Za-z0-9_]*)\s*=\s*(?<source>observe_recognition\s*\(.*\))\z/so;
  my ($result, $source) = ($+{result}, $+{source});
  my $call = _parse_method_function_expr($source);
  next unless ref($call) eq 'HASH' && ($call->{method} // '') eq 'observe_recognition';
  my $args = $call->{args};
  my $target = ref($args) eq 'ARRAY' && @$args ? _trim_action_ir_value($args->[0]) : undef;
  my $operand = ref($args) eq 'ARRAY' && @$args > 1 ? _trim_action_ir_value($args->[1]) : undef;
  my $callee = _static_rule_callee($operand);
  my $operand_kind = !defined($operand) ? 'missing'
   : $operand =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o ? 'bare_value'
   : $operand =~ /\Acall\s*\(/o ? 'call_expression'
   : 'value_expression';
  push @events, LinkedSpec::ActionIR::ScannerCore::_record_statement_source_event({
   raw => $raw,
   args => {
    result => $result,
    target => defined($target) ? $target : '',
    operand => defined($operand) ? $operand : '',
    ((ref($args) ne 'ARRAY' || @$args != 2)
     ? (argument_count => ref($args) eq 'ARRAY' ? scalar(@$args) : 0) : ()),
    (!defined($callee) ? (operand_kind => $operand_kind) : ()),
    (defined($callee) ? (callee => $callee) : ()),
   },
  }, $frame);
 }
 return \@events
}

sub _statements {
 my ($code) = @_;
 return @{_split_action_ir_statements($code)}
}

sub _statement_scan_input {
 my ($code) = @_;
 return {statements => [_statements($code)], source_frames => []}
  unless ref($LinkedSpec::ActionIR::ScannerCore::_source_event_recorder) eq 'CODE';
 my $framed = LinkedSpec::ActionIR::ScannerCore::_split_scanner_statements_with_source_frames(
  \&_split_action_ir_statements, $code,
 );
 # Preserve the original list snapshot before any trim/operand callback runs.
 return {statements => [@{$framed->{statements}}], source_frames => $framed->{source_frames}}
}

# Keep the established top-level scans and their exact event shapes. Typed
# traversal supplies only operations nested in evaluated expressions/blocks.
# Inert callable bodies and descriptive control projections are not traversed.
sub _append_nested_transaction_events {
 my ($events, $code, $method, $scan) = @_;
 my $statements = $scan->{statements};
 return $events unless grep {defined($_) && index($_, $method) >= 0} @$statements;
 require LinkedSpec::ActionIR::AST;
 require LinkedSpec::RecognitionEffects;
 my ($source, $frame);
 my $registry;
 { no warnings 'once'; $registry = $LinkedSpec::ActionIR::AST::Parser::_registered_function_registry }
 my ($visit, $visit_block);
 $visit_block = sub {
  my ($body, $root) = @_;
  $visit->($_->{expr}, $root, 1) for @{$body->{statements} || []};
 };
 $visit = sub {
  my ($node, $root, $statement) = @_;
  return unless ref($node) eq 'HASH';
  my $kind = $node->{kind} // '';
  return if $kind eq 'codeblock_literal' || $kind eq 'codeblock_argument';
  my ($whole, $call, $target) = ($node, $node, undef);
  if ($kind eq 'assign_scalar') { $call = $node->{value}; $target = $node->{name} }
  if (ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
      && ($call->{name} // '') =~ /\A(?:recognition_checkpoint|recognize_once|recognition_commit|recognition_rollback)\z/) {
   return unless ($call->{name} // '') eq $method;
   my $bound = defined($target) && !ref($target) && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/;
   # Existing root assignment/rollback events already came from the old scan.
   return if $root && ($bound || $method eq 'recognition_rollback');
   my $args = $call->{args};
   my $arity = $method eq 'recognition_checkpoint' ? 0 : $method eq 'recognize_once' ? 2 : 1;
   return unless ref($args) eq 'ARRAY' && @$args == $arity && !$call->{trailing_block_arg};
   return if defined($target) && !$bound;
   my $valid_target = $method eq 'recognition_rollback' ? ($statement && !$bound)
    : $method eq 'recognize_once' ? 1 : $bound;
   return unless $valid_target;
   my $token = $method eq 'recognition_checkpoint' ? $target
    : ref($args->[0]) eq 'HASH' && ($args->[0]{kind} // '') eq 'variable' ? $args->[0]{name} : undef;
   return unless defined($token) && $token =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/;
   my %fields = (token => $token);
   if ($method eq 'recognize_once') {
    my $operand = $args->[1]{source};
    my $callee = _static_rule_callee($operand);
    $fields{operand} = $operand;
    $fields{callee} = $callee if defined($callee);
    $fields{matched} = $target if $bound;
   } elsif ($method eq 'recognition_commit') { $fields{payload} = $target }
   my $span = $whole->{source_span};
   my $raw = $whole->{source};
   return unless ref($span) eq 'HASH' && defined($raw) && !ref($raw)
    && defined($span->{start}) && defined($span->{end})
    && $span->{start} =~ /\A[0-9]+\z/ && $span->{end} =~ /\A[0-9]+\z/
    && $span->{start} <= $span->{end} && $span->{end} <= length($source)
    && substr($source, $span->{start}, $span->{end} - $span->{start}) eq $raw;
   my $event = {raw => $raw, args => \%fields};
   # A selected callback may return another string. Its event is retained,
   # but only the original matching frame can authorize source coordinates.
   if (ref($frame) eq 'HASH' && ($frame->{source} // '') eq $code
       && ($frame->{raw} // '') eq $source && ref($frame->{source_span}) eq 'HASH') {
    my $base = $frame->{source_span}{start};
    if (defined($base) && $base =~ /\A[0-9]+\z/
        && substr($code, $base + $span->{start}, length($raw)) eq $raw) {
     $event = LinkedSpec::ActionIR::ScannerCore::_record_scanned_source_event(
      $event, $code, $base + $span->{start}, $base + $span->{end},
     );
    }
   }
   push @$events, $event;
   return;
  }
  if ($kind eq 'call') {
   $visit->($_, 0, 0) for @{LinkedSpec::RecognitionEffects::evaluated_arguments($node, $registry, 0)};
   return;
  }
  if ($kind eq 'block_value') { $visit_block->($node->{block}, 0); return }
  if ($kind eq 'fluent_chain') {
   $visit->($node->{receiver}, 0, 0);
   for my $call (@{$node->{calls} || []}) {
    $visit->($_, 0, 0) for @{LinkedSpec::RecognitionEffects::evaluated_arguments($call, $registry, 1)};
   }
   return;
  }
  $visit->($_, 0, 0) for @{LinkedSpec::RecognitionEffects::expression_children($node)};
  $visit_block->($node->{body}, 0) if $kind =~ /\Acontrol_/ && ref($node->{body}) eq 'HASH';
 };
 for my $index (0 .. $#$statements) {
  $source = $statements->[$index];
  next unless defined($source) && index($source, $method) >= 0;
  $frame = $scan->{source_frames}[$index];
  my $block = LinkedSpec::ActionIR::AST::parse_action_block($source);
  $visit_block->($block, 1) if ref($block) eq 'HASH' && ref($block->{statements}) eq 'ARRAY';
 }
 return $events;
}

sub _scan_checkpoint {
 my ($code) = @_;
 my @events;
 my $scan = _statement_scan_input($code);
 my $statement_index = 0;
 for my $statement (@{$scan->{statements}}) {
  my $frame = $scan->{source_frames}[$statement_index++];
  my $raw = _trim_action_ir_value($statement);
  next unless defined($raw) && $raw =~ /\A(?<token>[A-Za-z_][A-Za-z0-9_]*)\s*=\s*recognition_checkpoint\s*\(\s*\)\z/o;
  push @events, LinkedSpec::ActionIR::ScannerCore::_record_statement_source_event(
   {raw => $raw, args => {token => $+{token}}}, $frame,
  );
 }
 return _append_nested_transaction_events(\@events, $code, 'recognition_checkpoint', $scan)
}

sub _scan_attempt {
 my ($code) = @_;
 my @events;
 my $scan = _statement_scan_input($code);
 my $statement_index = 0;
 for my $statement (@{$scan->{statements}}) {
  my $frame = $scan->{source_frames}[$statement_index++];
  my $raw = _trim_action_ir_value($statement);
  next unless defined($raw) && $raw =~ /\A(?<matched>[A-Za-z_][A-Za-z0-9_]*)\s*=\s*recognize_once\s*\(\s*(?<token>[A-Za-z_][A-Za-z0-9_]*)\s*,\s*(?<operand>.+)\s*\)\z/so;
  my ($matched, $token, $raw_operand) = ($+{matched}, $+{token}, $+{operand});
  my $operand = _trim_action_ir_value($raw_operand);
  my $callee = _static_rule_callee($operand);
  push @events, LinkedSpec::ActionIR::ScannerCore::_record_statement_source_event({
   raw => $raw,
   args => {
    matched => $matched,
    token   => $token,
    operand => $operand,
    (defined($callee) ? (callee => $callee) : ()),
   },
  }, $frame);
 }
 return _append_nested_transaction_events(\@events, $code, 'recognize_once', $scan)
}

sub _scan_commit {
 my ($code) = @_;
 my @events;
 my $scan = _statement_scan_input($code);
 my $statement_index = 0;
 for my $statement (@{$scan->{statements}}) {
  my $frame = $scan->{source_frames}[$statement_index++];
  my $raw = _trim_action_ir_value($statement);
  next unless defined($raw) && $raw =~ /\A(?<payload>[A-Za-z_][A-Za-z0-9_]*)\s*=\s*recognition_commit\s*\(\s*(?<token>[A-Za-z_][A-Za-z0-9_]*)\s*\)\z/o;
  push @events, LinkedSpec::ActionIR::ScannerCore::_record_statement_source_event(
   {raw => $raw, args => {payload => $+{payload}, token => $+{token}}}, $frame,
  );
 }
 return _append_nested_transaction_events(\@events, $code, 'recognition_commit', $scan)
}

sub _scan_rollback {
 my ($code) = @_;
 my @events;
 my $scan = _statement_scan_input($code);
 my $statement_index = 0;
 for my $statement (@{$scan->{statements}}) {
  my $frame = $scan->{source_frames}[$statement_index++];
  my $raw = _trim_action_ir_value($statement);
  next unless defined($raw) && $raw =~ /\Arecognition_rollback\s*\(\s*(?<token>[A-Za-z_][A-Za-z0-9_]*)\s*\)\z/o;
  push @events, LinkedSpec::ActionIR::ScannerCore::_record_statement_source_event(
   {raw => $raw, args => {token => $+{token}}}, $frame,
  );
 }
 return _append_nested_transaction_events(\@events, $code, 'recognition_rollback', $scan)
}

1;
