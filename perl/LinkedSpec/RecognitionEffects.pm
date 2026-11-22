package LinkedSpec::RecognitionEffects;

use 5.010;
use strict;
use warnings;
use LinkedSpec::ActionIR::AST ();
use LinkedSpec::CallableContract ();
use LinkedSpec::UnicodeXIDContinue ();

# Authored closed-vocabulary assignments. The consumer checks all 250 neutral
# rows; adding an ordinary helper never grants recognition safety implicitly.
my %HELPERS = (
 pure_value => [qw(
 != % * + - / < <= = == > >= abs add and array avg cat ceil clamp coalesce
 coalesce_nonempty concat_arrays contains contains_substr copy count count_keys
 div drop_back drop_front drop_keys ends_with eq filter_match filter_nonempty
 first flat flat_array flat_hash floor ge gt has_key hash index_of is_defined
 is_empty is_nonempty is_undefined join_values last le length lowercase
 lowercase_each lt matches max median merge_hash min mod mul ne not num_abs
 num_add num_avg num_ceil num_clamp num_div num_eq num_floor num_ge num_gt num_le
 num_lt num_max num_median num_min num_mod num_mul num_ne num_range num_round
 num_sub num_sum or pick_keys range rename_key replace_substr reversed rm_prefix
 rm_suffix round slice sorted sorted_keys sorted_values split_each
 split_tagged_records starts_with str_eq str_ge str_gt str_le str_lt str_ne sub
 substr sum take take_last trim trim_each uniq uppercase uppercase_each
 )],
 source_read => [qw(
 capture_between capture_from capture_len_between capture_len_from capture_rest
 capture_rest_from capture_rest_len capture_rest_len_from capture_slice
 capture_slice_col capture_slice_len capture_slice_line capture_slice_pos
 capture_slice_until_cursor capture_slice_until_cursor_len capture_until_boundary
 capture_until_cursor_from capture_until_cursor_len_from cursor_col cursor_line
 cursor_pos cursor_rest cursor_rest_len entry_col entry_end_col entry_end_line
 entry_end_pos entry_group entry_groups entry_has entry_len entry_line entry_map
 entry_named entry_slot entry_start_col entry_start_line entry_start_pos entry_text
 gap_kind gap_span gap_text input_end_col input_end_line input_end_pos input_len
 input_slice input_text mark_col mark_exists mark_line mark_pos match_col
 match_end_col match_end_line match_end_pos match_group match_groups match_has
 match_len match_line match_map match_named match_start_col match_start_line
 match_start_pos match_text
 )],
 structured_control => [qw(case default elif else elseif endcase endif endswitch i if otherwise switch when)],
 rule_recognition => ['call'],
 capture_boundary_write => [qw(
 capture_take capture_take_between capture_take_between_len capture_take_len
 capture_take_len_from capture_take_rest capture_take_rest_from
 capture_take_rest_len capture_take_rest_len_from capture_take_until_cursor
 capture_take_until_cursor_from capture_take_until_cursor_len
 capture_take_until_cursor_len_from mark_capture_slice start_capture_slice
 start_capture_slice_from
 )],
 invocation_mark_write => [qw(clear_mark mark_copy mark_entry_end mark_entry_start mark_here mark_input_end mark_input_start mark_match_end mark_match_start)],
 staged_return => [qw(return return_undef)],
 binding_write => ['set'],
 aggregate_write => [qw(pop_back pop_front push push_back push_front set_key split)],
 compatibility_cursor_control => [qw(restore_cursor rewind_entry_start rewind_match_start save_cursor)],
 output => [qw(print print_each say)],
 exit_or_unbounded_control => [qw(exit_now next while)],
 dynamic_callable => [qw(map_leaves reduce_leaves walk_leaves with)],
);
my %HELPER_EFFECT = map {
 my $effect = $_;
 map { $_ => $effect } @{$HELPERS{$effect}}
} keys %HELPERS;

sub helper_effect { return $HELPER_EFFECT{$_[0] // ''} // 'unknown_or_raw' }

sub source_effects {
 my ($units, $registry) = @_;
 my $effects = {base => {}, calls => {}, blocks => [], events => [], initial_transactions_only => 1};
 return {base => {unknown_or_raw => 1}, calls => {}} unless ref($units) eq 'ARRAY';
 # Match ordinary lowering's contextual final-argument parse, without retaining
 # an execution environment or changing the authored/descriptor source.
 no warnings 'once';
 local $LinkedSpec::ActionIR::AST::Parser::_registered_function_registry = $registry;
 my $invalid = 0;
 for my $unit (@$units) {
  unless (ref($unit) eq 'HASH' && defined($unit->{source}) && !ref($unit->{source})) {
   $effects->{base}{unknown_or_raw} = 1;
   $invalid = 1;
   next;
  }
  my $block = LinkedSpec::ActionIR::AST::parse_action_block($unit->{source});
  push @{$effects->{blocks}}, {%$unit, block => $block};
  _block($block, $effects, $registry, 0, 0);
 }
 if ($invalid) {
  $effects->{blocks} = undef;
  $effects->{initial_transactions_only} = 0;
  return $effects;
 }
 # Initial code always precedes handler dispatch. Later-phase token shapes keep
 # their existing validator until the separate lifecycle-sequencing repair.
 for my $unit (sort { (($a->{kind} // '') ne 'icode') <=> (($b->{kind} // '') ne 'icode') }
     @{$effects->{blocks}}) {
  my @events;
  _token_block($unit->{block}, \@events, $registry);
  $effects->{initial_transactions_only} = 0
   if ($unit->{kind} // '') ne 'icode' && grep { ($_->{kind} // '') =~ /\ARECOGN/ } @events;
  push @{$effects->{events}}, @events;
 }
 return $effects;
}

sub direct_effects {
 my ($expr, $registry, $void, $receiver) = @_;
 my $effects = {base => {}, calls => {}};
 $receiver ? _call($expr, $effects, $registry, $void, 1, 1)
  : _visit($expr, $effects, $registry, $void, 0, 1);
 return $effects;
}

sub _block {
 my ($block, $effects, $registry, $value_scope, $final_yields) = @_;
 unless (ref($block) eq 'HASH' && ref($block->{statements}) eq 'ARRAY') {
  $effects->{base}{unknown_or_raw} = 1;
  return;
 }
 my $statements = $block->{statements};
 for my $index (0 .. $#$statements) {
  my $statement = $statements->[$index];
  my $void = $value_scope ? !($final_yields && $index == $#$statements) : $statement->{drops_value};
  _visit($statement->{expr}, $effects, $registry, $void, $value_scope);
 }
}

sub _static_target {
 my ($call) = @_;
 return undef unless ref($call) eq 'HASH' && ($call->{kind} // '') eq 'call'
  && ($call->{name} // '') eq 'call' && !$call->{trailing_block_arg}
  && ref($call->{args}) eq 'ARRAY' && @{$call->{args}} == 1;
 my $arg = $call->{args}[0];
 return undef unless ref($arg) eq 'HASH';
 my $label = ($arg->{kind} // '') eq 'variable' ? $arg->{name} : $arg->{source};
 return undef unless defined($label) && !ref($label);
 $label =~ s/\A\s+|\s+\z//g;
 return LinkedSpec::UnicodeXIDContinue::is_xid_continue_string($label) ? $label : undef;
}

sub _intrinsic {
 my ($expr) = @_;
 return ref($expr) eq 'HASH' && ($expr->{kind} // '') eq 'call'
  && ($expr->{name} // '') =~ /\A(?:recognition_checkpoint|recognize_once|recognition_commit|recognition_rollback)\z/;
}

sub _dispatch_call {
 my ($expr) = @_;
 return ref($expr) eq 'HASH' && ($expr->{kind} // '') eq 'call'
  && !ref($expr->{name})
  && ($expr->{name} // '') =~ /\A(?:parse_job|dispatch_span)\z/;
}

sub _exclusive_dispatch_assignment {
 my ($expr) = @_;
 return 0 unless ($expr->{kind} // '') eq 'assign_scalar'
  && _dispatch_call($expr->{value});
 my $call_name = $expr->{value}{name};
 my $target = $expr->{name};
 my $source = $expr->{source};
 return 0 unless defined($target) && !ref($target)
  && $target =~ /\A[A-Za-z_][A-Za-z0-9_]*\z/
  && defined($source) && !ref($source);
 return $source =~ /\A\s*\Q$target\E\s*=\s*\Q$call_name\E\s*\(/s;
}

sub _call {
 my ($call, $effects, $registry, $void, $receiver, $shallow) = @_;
 my $name = $receiver ? $call->{method} : $call->{name};
 my $args = ref($call->{args}) eq 'ARRAY' ? $call->{args} : [];
 if (!$receiver && _intrinsic($call)) {
  $effects->{base}{transaction_state} = 1;
  if ($name eq 'recognize_once') {
   my $target = @$args == 2 ? _static_target($args->[1]) : undef;
   defined($target) ? $effects->{calls}{$target} = 1 : $effects->{base}{unknown_or_raw} = 1;
  }
  return; # Intrinsic operands are static structure, never eager calls.
 }
 my $effect = helper_effect($name);
 my $definition = !$receiver && ref($registry) eq 'HASH' && ref($registry->{by_name}) eq 'HASH'
  ? $registry->{by_name}{$name} : undef;
 $effect = 'dynamic_callable' if $effect eq 'unknown_or_raw' && ref($definition) eq 'HASH';
 $effect = 'binding_write' if !$receiver && ($name // '') eq 'observe_recognition';
 $effect = 'parser_registry_or_staged_dispatch' if !$receiver && _dispatch_call($call);
 $effects->{base}{$effect} = 1;
 if ($effect eq 'rule_recognition') {
  my $target = !$receiver ? _static_target($call) : undef;
  defined($target) ? $effects->{calls}{$target} = 1 : $effects->{base}{unknown_or_raw} = 1;
  return;
 }
 if ($void && !$receiver && @$args && ($args->[0]{kind} // '') eq 'variable') {
  my %arity = (trim_each => 1, filter_nonempty => 1, lowercase_each => 1, uppercase_each => 1,
   uniq => 1, split_each => 2, filter_match => 2);
  $effects->{base}{aggregate_write} = 1 if exists($arity{$name}) && @$args == $arity{$name};
 }
 if ($void && !$receiver && @$args >= 3 && ($name eq 'substr' || $name eq 'regex_subst')) {
  my $target = $args->[0];
  $effects->{base}{binding_write} = 1
   if ($target->{kind} // '') eq 'variable'
    || (($target->{kind} // '') eq 'call' && ($target->{name} // '') eq 'scalar'
        && @{$target->{args} || []} == 1 && ($target->{args}[0]{kind} // '') eq 'variable');
 }
 return if $shallow;
 _visit($_, $effects, $registry, 0, 0) for @{evaluated_arguments($call, $registry, $receiver)};
}

sub evaluated_arguments {
 my ($call, $registry, $receiver) = @_;
 return [] if !$receiver && (_intrinsic($call) || ($call->{name} // '') eq 'call');
 my $name = $receiver ? $call->{method} : $call->{name};
 my $args = ref($call->{args}) eq 'ARRAY' ? $call->{args} : [];
 my $definition = !$receiver && ref($registry) eq 'HASH' && ref($registry->{by_name}) eq 'HASH'
  ? $registry->{by_name}{$name} : undef;
 my $contract = LinkedSpec::CallableContract::builtin_contract($receiver ? 'receiver' : 'helper', $name);
 $contract = LinkedSpec::CallableContract::user_function_contract($definition)
  if !ref($contract) && ref($definition) eq 'HASH';
 my @evaluated;
 for my $index (0 .. $#$args) {
  my $arg = $args->[$index];
  next if $index == $#$args && ref($arg) eq 'HASH' && ($arg->{kind} // '') eq 'block_value'
   && LinkedSpec::CallableContract::accepts_argument_count($contract, $index);
  push @evaluated, $arg;
 }
 return \@evaluated;
}

sub _visit {
 my ($expr, $effects, $registry, $void, $value_scope, $shallow) = @_;
 unless (ref($expr) eq 'HASH') { $effects->{base}{unknown_or_raw} = 1; return }
 my $kind = $expr->{kind} // '';
 if ($kind eq 'call') { _call($expr, $effects, $registry, $void, 0, $shallow); return }
 if ($kind eq 'codeblock_literal' || $kind eq 'codeblock_argument') {
  $effects->{base}{pure_value} = 1;
  return; # Body/signature/source fields are inert data.
 }
 if ($kind eq 'block_value') {
  $shallow ? $effects->{base}{pure_value} = 1 : _block($expr->{block}, $effects, $registry, 1, 1);
  return;
 }
 if ($kind eq 'fluent_chain') {
  if ($shallow) { $effects->{base}{pure_value} = 1; return }
  _visit($expr->{receiver}, $effects, $registry, 0, 0);
  _call($_, $effects, $registry, 0, 1) for @{$expr->{calls} || []};
  return;
 }
 my %base = (
  (map { $_ => 'pure_value' } qw(variable binding_reference string number boolean regex undef array_literal hash_literal indexed_var nested_access value_access)),
  (map { $_ => 'structured_control' } qw(control_if control_else control_switch control_case control_default control_endif control_endcase control_endswitch)),
  control_while => 'exit_or_unbounded_control',
  assign_scalar => 'binding_write', assign_hash_index => 'binding_write', assign_nested_access => 'binding_write',
  assign_array_append => 'aggregate_write', receiver_mutation_chain => 'ast_or_object_write',
 );
 my $effect = $base{$kind} // 'unknown_or_raw';
 $effect = 'transaction_state' if $kind eq 'assign_scalar' && _intrinsic($expr->{value});
 # These reserved assignments lower to one exclusive node, not ASSIGN plus call.
 # Its owner validates operands; wrapped/non-scalar writes stay ordinary.
 $effect = 'parser_registry_or_staged_dispatch' if _exclusive_dispatch_assignment($expr);
 $effects->{base}{$effect} = 1;
 return if $shallow;
 _visit($_, $effects, $registry, 0, 0) for @{expression_children($expr)};
 if ($kind =~ /\Acontrol_/ && ref($expr->{body}) eq 'HASH') {
  _block($expr->{body}, $effects, $registry, $value_scope, 0);
 }
}

sub expression_children {
 my ($expr) = @_;
 my $kind = $expr->{kind} // '';
 my @children;
 push @children, $expr->{index} if $kind eq 'indexed_var';
 push @children, $expr->{receiver} if $kind eq 'value_access';
 if ($kind eq 'nested_access' || $kind eq 'value_access' || $kind eq 'assign_nested_access') {
  push @children, map { $_->{expr} } grep { ($_->{kind} // '') eq 'index' } @{$expr->{segments} || []};
 }
 push @children, @{$expr->{items} || []} if $kind eq 'array_literal';
 push @children, map { ($_->{key}, $_->{value}) } @{$expr->{entries} || []} if $kind eq 'hash_literal';
 push @children, $expr->{value} if $kind =~ /\Aassign_/;
 push @children, $expr->{key} if $kind eq 'assign_hash_index';
 push @children, $expr->{condition} if $kind eq 'control_if' || $kind eq 'control_while';
 push @children, $expr->{source_expr} if $kind eq 'control_switch';
 push @children, $expr->{match} if $kind eq 'control_case';
 return \@children;
}

sub _token_block {
 my ($block, $events, $registry, $nested) = @_;
 _token_expression($_->{expr}, $events, $registry, undef, $nested) for @{$block->{statements} || []};
}

sub _token_expression {
 my ($expr, $events, $registry, $target, $nested) = @_;
 return unless ref($expr) eq 'HASH';
 my $kind = $expr->{kind} // '';
 return if $kind eq 'codeblock_literal' || $kind eq 'codeblock_argument';
 if ($kind eq 'assign_scalar' && _intrinsic($expr->{value})) {
  _token_expression($expr->{value}, $events, $registry, $expr->{name}, $nested);
  return;
 }
 if ($kind eq 'call') {
  my $name = $expr->{name} // '';
  my $args = $expr->{args} || [];
  my %ops = (recognition_checkpoint => 'RECOGNITION_CHECKPOINT', recognize_once => 'RECOGNIZE_ONCE',
   recognition_commit => 'RECOGNITION_COMMIT', recognition_rollback => 'RECOGNITION_ROLLBACK');
  if (exists $ops{$name}) {
   # Private diagnostic precedence only; this marker grants no token authority.
   my %profile = $nested || ($name eq 'recognize_once' && !defined($target))
    ? (extended_form => 1) : ();
   my $valid_target = $name eq 'recognition_rollback' ? !defined($target)
    : $name eq 'recognize_once' ? 1 : defined($target);
   my $arity = $name eq 'recognition_checkpoint' ? 0 : $name eq 'recognize_once' ? 2 : 1;
   unless ($valid_target && @$args == $arity) {
    push @$events, {kind => 'RECOGNITION_INVALID', raw => $expr->{source}, %profile};
    return;
   }
   my $token = $name eq 'recognition_checkpoint' ? $target
    : @$args && ($args->[0]{kind} // '') eq 'variable' ? $args->[0]{name} : undef;
   my %fields = (token => $token);
   if ($name eq 'recognize_once') {
    $fields{callee} = _static_target($args->[1]);
    $fields{operand} = $args->[1]{source};
    $fields{matched} = $target if defined($target);
   }
   push @$events, {kind => $ops{$name}, args => \%fields, raw => $expr->{source}, %profile};
   return;
  }
  push @$events, {kind => 'VALUE_DROP', raw => $name};
  if ($name eq 'call') {
   push @$events, {kind => 'VALUE_DROP', raw => $expr->{source}};
  } else {
   _token_expression($_, $events, $registry, undef, 1) for @{evaluated_arguments($expr, $registry, 0)};
  }
  return;
 }
 if ($kind eq 'block_value') { _token_block($expr->{block}, $events, $registry, 1); return }
 if ($kind eq 'fluent_chain') {
  _token_expression($expr->{receiver}, $events, $registry, undef, 1);
  for my $call (@{$expr->{calls} || []}) {
   push @$events, {kind => 'VALUE_DROP', raw => $call->{method}};
   _token_expression($_, $events, $registry, undef, 1) for @{evaluated_arguments($call, $registry, 1)};
  }
  return;
 }
 # Containers and controls delegate raw token-use checks to evaluated leaves;
 # their full source also contains exempt intrinsic operands and inert bodies.
 my $raw = $kind eq 'assign_scalar' || $kind eq 'assign_array_append' || $kind eq 'assign_hash_index'
  ? $expr->{name} : $kind eq 'assign_nested_access' ? $expr->{base}
  : $kind =~ /\A(?:variable|string|number|boolean|regex|undef|raw_perl)\z/ ? $expr->{source} : undef;
 push @$events, {kind => 'VALUE_DROP', raw => $raw} if defined($raw);
 _token_expression($_, $events, $registry, undef, 1) for @{expression_children($expr)};
 _token_block($expr->{body}, $events, $registry, 1) if $kind =~ /\Acontrol_/ && ref($expr->{body}) eq 'HASH';
}

1;
