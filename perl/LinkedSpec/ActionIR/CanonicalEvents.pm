#------------------------------------------------------------------------------
# Package: LinkedSpec::ActionIR::CanonicalEvents
# Purpose: Canonical ActionIR event owner for helper-hit normalization and
#          fallback event assembly.
#------------------------------------------------------------------------------
package LinkedSpec::ActionIR::CanonicalEvents;

use 5.010;
BEGIN {
 require File::Basename;
 my $module_dir = (File::Basename::fileparse(__FILE__))[1];
 my $linked_spec_dir = File::Basename::dirname($module_dir);
 my $perl_root = File::Basename::dirname($linked_spec_dir);
 unshift @INC, $perl_root unless grep { defined($_) && $_ eq $perl_root } @INC;
}

use LinkedSpec::OwnerDispatch ();
use LinkedSpec::ActionIR::Trace ();
use LinkedSpec::ActionIR::SourceOrigins ();

sub default_deps_for_package {
 my ($pkg) = @_;
 return LinkedSpec::OwnerDispatch::build_dep_map(
  __PACKAGE__,
  $pkg,
  [
   'trim_action_ir_value',
   'split_action_ir_statements',
  ],
 )
}

sub _canonicalize_helper_action_ir_event {
 my ($label, $event, $deps) = @_;
 return LinkedSpec::OwnerDispatch::call_preserving_err(sub {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::CanonicalEvents::Core');
  return LinkedSpec::ActionIR::CanonicalEvents::Core::canonicalize_helper_action_ir_event($label, $event)
 })
}

sub _user_function_registry_by_name {
 my ($deps) = @_;
 return undef unless ref($deps) eq 'HASH';
 my $registry = $deps->{user_function_registry};
 return undef unless ref($registry) eq 'HASH';
 return ref($registry->{by_name}) eq 'HASH' ? $registry->{by_name} : undef
}

sub _registered_user_function_definition_for_name {
 my ($deps, $name) = @_;
 return undef unless defined($name) && $name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 my $by_name = _user_function_registry_by_name($deps);
 return undef unless ref($by_name) eq 'HASH';
 my $definition = $by_name->{$name};
 return undef unless ref($definition) eq 'HASH'
              && ($definition->{kind} // '') eq 'user_function_definition';
 return $definition
}

sub _statement_is_registered_user_function_value_drop {
 my ($statement, $deps) = @_;
 return 0 unless defined($statement) && length($statement);
 return 0 unless ref(_user_function_registry_by_name($deps)) eq 'HASH';

 my $node = eval {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::AST::Parser');
  LinkedSpec::ActionIR::AST::Parser::parse_action_expr($statement, { deps => $deps });
 };
 return 0 unless ref($node) eq 'HASH';
 my $kind = $node->{kind} // '';

 if ($kind eq 'call') {
  return ref(_registered_user_function_definition_for_name($deps, $node->{name})) eq 'HASH' ? 1 : 0
 }

 if ($kind eq 'fluent_chain') {
  my $receiver = $node->{receiver};
  return 0 unless ref($receiver) eq 'HASH' && ($receiver->{kind} // '') eq 'call';
  return ref(_registered_user_function_definition_for_name($deps, $receiver->{name})) eq 'HASH' ? 1 : 0
 }

 return 0
}

sub _statement_is_bound_codeblock_value_drop {
 my ($statement, $deps) = @_;
 return 0 unless defined($statement) && length($statement);
 return 0 unless ref($deps) eq 'HASH' && ref($deps->{bare_symbol_kind}) eq 'CODE';

 my $node = eval {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::AST::Parser');
  LinkedSpec::ActionIR::AST::Parser::parse_action_expr($statement, { deps => $deps });
 };
 return 0 unless ref($node) eq 'HASH';
 my $kind = $node->{kind} // '';
 my $call = $kind eq 'call' ? $node
  : $kind eq 'fluent_chain' && ref($node->{receiver}) eq 'HASH'
  && ($node->{receiver}{kind} // '') eq 'call' ? $node->{receiver}
  : undef;
 return 0 unless ref($call) eq 'HASH';
 my $name = $call->{name};
 return 0 unless defined($name) && $name =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/o;
 return (($deps->{bare_symbol_kind}->($name) // '') eq 'scalar') ? 1 : 0
}

sub _statement_is_receiver_mutation_value_drop {
 my ($statement, $deps) = @_;
 return 0 unless defined($statement) && length($statement);
 my $node = eval {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::AST::Parser');
  LinkedSpec::ActionIR::AST::Parser::parse_action_expr($statement, { deps => $deps });
 };
 return 0 unless ref($node) eq 'HASH';
 return (($node->{kind} // '') eq 'receiver_mutation_chain') ? 1 : 0
}

sub _registered_user_function_value_drop_event {
 my ($statement) = @_;
 return {
  kind        => 'VALUE_DROP',
  source      => 'registered_user_function_value_drop',
  contract_id => 'value_drop_statement',
  raw         => $statement,
  args        => { value => $statement },
 }
}

sub _helper_can_match_statement {
 my ($event, $frame, $code, $statement) = @_;
 # Unknown/custom splitter results keep the existing opaque queue behavior.
 return 1 unless ref($frame) eq 'HASH' && defined($frame->{source})
  && !ref($frame->{source}) && defined($code) && !ref($code)
  && $frame->{source} eq $code && defined($frame->{raw})
  && !ref($frame->{raw}) && $frame->{raw} eq $statement;
 my $span = $frame->{source_span};
 return 1 unless ref($span) eq 'HASH' && defined($span->{start}) && defined($span->{end})
  && !ref($span->{start}) && !ref($span->{end})
  && $span->{start} =~ /\A[0-9]+\z/o && $span->{end} =~ /\A[0-9]+\z/o
  && $span->{start} <= $span->{end} && $span->{end} <= length($code)
  && substr($code, $span->{start}, $span->{end} - $span->{start}) eq $statement;
 my $origin = LinkedSpec::ActionIR::SourceOrigins::_origin_for($event);
 # A frame cannot grant missing helper authority or reinterpret custom trimming.
 return 1 unless $origin && $origin->{raw} eq $statement;
 return $origin->{source} eq $code
  && $origin->{source_span}{start} == $span->{start}
  && $origin->{source_span}{end} == $span->{end}
}

sub _build_canonical_action_ir_events {
 my ($label, $code, $helper_events, $deps) = @_;
 $deps = {} unless ref($deps) eq 'HASH';
 my $scope = LinkedSpec::ActionIR::Trace::enter(
  package => __PACKAGE__,
  owner => 'canonical_events',
  phase => 'build_canonical_action_ir_events',
  label => $label,
  details => {
   label => defined($label) ? $label : '<undef>',
   code_len => defined($code) ? length($code) : 0,
   helper_event_count => ref($helper_events) eq 'ARRAY' ? scalar(@$helper_events) : 0,
  },
 );
 my $trim_action_ir_value = (ref($deps->{trim_action_ir_value}) eq 'CODE')
  ? $deps->{trim_action_ir_value}
  : undef;
 die "(LinkedSpec::ActionIR::CanonicalEvents::_require_dep) -E- missing dependency callback 'trim_action_ir_value'"
  unless ref($trim_action_ir_value) eq 'CODE';
 my $split_action_ir_statements = (ref($deps->{split_action_ir_statements}) eq 'CODE')
  ? $deps->{split_action_ir_statements}
  : undef;
 die "(LinkedSpec::ActionIR::CanonicalEvents::_require_dep) -E- missing dependency callback 'split_action_ir_statements'"
  unless ref($split_action_ir_statements) eq 'CODE';

 my %helper_event_queue;
 my @helper_event_order;
 foreach my $helper_event (@$helper_events) {
  my $raw_key = $trim_action_ir_value->($helper_event->{raw});
  next unless defined($raw_key) && length($raw_key);
  my $canonical_event = _canonicalize_helper_action_ir_event($label, $helper_event, $deps);
  push @{$helper_event_queue{$raw_key}}, $canonical_event;
  push @helper_event_order, [$raw_key, $canonical_event];
  LinkedSpec::ActionIR::Trace::decision(
   owner => 'canonical_events',
   phase => 'build_canonical_action_ir_events',
   label => $label,
   decision => 'queue_helper_event',
   taken => 1,
   context => {
    raw => $raw_key,
    kind => ref($canonical_event) eq 'HASH' ? ($canonical_event->{kind} // '') : '',
    contract_id => ref($canonical_event) eq 'HASH' ? ($canonical_event->{contract_id} // '') : '',
   },
  );
 }

 my @canonical_events;
 my $fallback_count = 0;
 my ($statements, $source_frames);
 if (LinkedSpec::ActionIR::SourceOrigins::_is_active_for($code)) {
  LinkedSpec::OwnerDispatch::require_pkg(__PACKAGE__, 'LinkedSpec::ActionIR::StatementSplit::Core');
  my $callback_error;
  my $split = LinkedSpec::ActionIR::StatementSplit::Core::_split_with_source_frames(sub {
   my $result = $split_action_ir_statements->(@_);
   $callback_error = $@;
   return $result
  }, $code);
  # The frame collector preserves its caller's error. This dependency used to
  # be called directly, so retain the dependency's own successful error effect.
  $@ = $callback_error;
  ($statements, $source_frames) = @{$split}{qw(statements source_frames)};
 }
 else {
  $statements = $split_action_ir_statements->($code);
 }
 my $statement_index = 0;
 foreach my $statement (@$statements) {
  my $frame = $source_frames ? $source_frames->[$statement_index] : undef;
  ++$statement_index;
  my $matched_helper = 0;
  my $queue = $helper_event_queue{$statement};
  my $matched_index;
  if (ref($queue) eq 'ARRAY' && @$queue) {
   for my $index (0 .. $#$queue) {
    next unless _helper_can_match_statement($queue->[$index], $frame, $code, $statement);
    $matched_index = $index;
    last;
   }
  }
  if (defined($matched_index)) {
   $matched_helper = 1;
   my ($event) = splice(@$queue, $matched_index, 1);
   my $exclusive_statement = delete $event->{_exclusive_statement};
   delete $helper_event_queue{$statement} if $exclusive_statement;
   push @canonical_events, $event;
   LinkedSpec::ActionIR::Trace::decision(
    owner => 'canonical_events',
    phase => 'build_canonical_action_ir_events',
    label => $label,
    decision => 'statement_queue_match',
    taken => 1,
    context => {
     raw => $statement,
     kind => ref($event) eq 'HASH' ? ($event->{kind} // '') : '',
     contract_id => ref($event) eq 'HASH' ? ($event->{contract_id} // '') : '',
    },
   );
  } elsif (_statement_is_receiver_mutation_value_drop($statement, $deps)) {
   push @canonical_events, _registered_user_function_value_drop_event($statement);
   $canonical_events[-1]{source} = 'receiver_mutation_value_drop';
   LinkedSpec::ActionIR::Trace::decision(
    owner => 'canonical_events',
    phase => 'build_canonical_action_ir_events',
    label => $label,
    decision => 'receiver_mutation_value_drop',
    taken => 1,
    context => { raw => $statement },
   );
  } elsif (_statement_is_registered_user_function_value_drop($statement, $deps)) {
   push @canonical_events, _registered_user_function_value_drop_event($statement);
   LinkedSpec::ActionIR::Trace::decision(
    owner => 'canonical_events',
    phase => 'build_canonical_action_ir_events',
    label => $label,
    decision => 'registered_value_drop',
    taken => 1,
    context => {
     raw => $statement,
    },
   );
  } elsif (_statement_is_bound_codeblock_value_drop($statement, $deps)) {
   push @canonical_events, _registered_user_function_value_drop_event($statement);
   $canonical_events[-1]{source} = 'bound_codeblock_value_drop';
   LinkedSpec::ActionIR::Trace::decision(
    owner => 'canonical_events',
    phase => 'build_canonical_action_ir_events',
    label => $label,
    decision => 'bound_codeblock_value_drop',
    taken => 1,
    context => { raw => $statement },
   );
  } else {
   push @canonical_events, {
    kind        => 'RAW_PERL',
    source      => 'fallback_non_helper_statement',
    contract_id => undef,
    raw         => $statement,
    args        => {code => $statement},
   };
   ++$fallback_count;
   LinkedSpec::ActionIR::Trace::decision(
    owner => 'canonical_events',
    phase => 'build_canonical_action_ir_events',
    label => $label,
    decision => 'raw_perl_fallback',
    taken => 1,
    context => {
     raw => $statement,
     fallback_count => $fallback_count,
    },
   );
  }
  LinkedSpec::ActionIR::SourceOrigins::_remember_statement_origin($canonical_events[-1], $frame)
   unless $matched_helper;
 }

 # Replay pending occurrences, including equal-text events interleaved across keys.
 foreach my $queued_event (@helper_event_order) {
  my ($raw_key, $event) = @$queued_event;
  my $pending = $helper_event_queue{$raw_key};
  next unless ref($pending) eq 'ARRAY' && @$pending && $pending->[0] == $event;
  shift @$pending;
  delete $event->{_exclusive_statement};
  $event->{source} = 'unmatched_helper_scan_event';
  push @canonical_events, $event;
  LinkedSpec::ActionIR::Trace::decision(
   owner => 'canonical_events',
   phase => 'build_canonical_action_ir_events',
   label => $label,
   decision => 'unmatched_helper_event',
   taken => 1,
   context => {
    raw => $raw_key,
    kind => ref($event) eq 'HASH' ? ($event->{kind} // '') : '',
    contract_id => ref($event) eq 'HASH' ? ($event->{contract_id} // '') : '',
   },
  );
 }

 my %hits;
 my $count = 0;
 foreach my $event (@canonical_events) {
  my $kind = $event->{kind} // 'UNKNOWN';
  $hits{$kind} += 1;
  ++$count;
 }

 my $diag = {
  canonical_action_ir_count => $count,
  canonical_action_ir_hits  => \%hits,
  canonical_action_ir_nodes => [sort keys %hits],
  canonical_action_ir_events => \@canonical_events,
  canonical_action_ir_fallback_count => $fallback_count,
 };
 LinkedSpec::ActionIR::Trace::exit_scope(
  $scope,
  {
   status => 'ok',
   label => defined($label) ? $label : '<undef>',
   canonical_action_ir_count => $count,
   fallback_count => $fallback_count,
  },
 );
 return $diag
}

1;
