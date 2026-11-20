package LinkedSpec::RecognitionOwnerEffects;

use 5.010;
use strict;
use warnings;
use LinkedSpec::RecognitionEffects ();
use LinkedSpec::RecognitionHandlerFlow ();

# A set of possible invocation-local token states. Effects are permitted only
# before allocation or after a terminal; matcher input never prunes a branch.
use constant { UNALLOCATED => 1, CHECKPOINT => 2, ATTEMPTED => 4, TERMINAL => 8 };

sub validate_initial {
 my ($blocks, $registry, $owner, $check, %options) = @_;
 my $self = bless {registry => $registry, owner => $owner, check => $check, returns => []}, __PACKAGE__;
 my $ok = eval {
  $self->_reject('recognition_unknown_effect', effect => 'unknown_or_raw') unless ref($blocks) eq 'ARRAY';
  my @initial = map { @{$_->{block}{statements}} }
   grep { ($_->{kind} // '') eq 'icode' } @$blocks;
  my $states = $self->_statements(\@initial, UNALLOCATED, 0, 0, 1);
  $self->_reject('recognition_terminal_required')
   if $options{require_terminal} && ($states & (CHECKPOINT | ATTEMPTED));
  1;
 };
 return undef if $ok;
 my $error = $@;
 return $error->{diagnostic} if ref($error) eq __PACKAGE__.'::Rejected';
 die $error;
}

sub _reject {
 my ($self, $code, %fields) = @_;
 my $origin = $code =~ /effect/ ? 'recognize_once' : 'recognition_transaction';
 die bless {diagnostic => {code => $code, rule => $self->{owner},
  origin => $self->{owner}.':'.$origin, %fields}}, __PACKAGE__.'::Rejected';
}

sub validate_handler {
 my ($blocks, $registry, $owner, $handler, $check) = @_;
 my $self = bless {registry => $registry, owner => $owner, check => $check, returns => []}, __PACKAGE__;
 my $ok = eval {
  my $plan = LinkedSpec::RecognitionHandlerFlow::build($handler, $blocks);
  $self->_reject('recognition_unknown_effect', effect => 'unknown_or_raw') unless ref($plan) eq 'HASH';
  my ($exits) = $self->_handler_paths($plan, $plan->{start}, UNALLOCATED);
  $self->_reject('recognition_terminal_required') if $exits & (CHECKPOINT | ATTEMPTED);
  1;
 };
 return undef if $ok;
 my $error = $@;
 return $error->{diagnostic} if ref($error) eq __PACKAGE__.'::Rejected';
 die $error;
}

sub _handler_paths {
 my ($self, $plan, $start, $incoming, $count) = @_;
 my @pending = ([$start, $incoming]);
 my %seen;
 my $exits = 0;
 my $iteration = 0;
 while (my $item = shift @pending) {
  my ($index, $states) = @$item;
  $states &= ~($seen{$index} // 0);
  next unless $states;
  $seen{$index} |= $states;
  my $node = $plan->{nodes}[$index];
  if ($node->{exit}) { $exits |= $states; next }
  if ($node->{iteration}) { $iteration |= $states; next }
  if (ref($node->{repeat}) eq 'HASH') {
   $exits |= $self->_repeat_paths($plan, $node->{repeat}, $states);
   next;
  }
  if (exists($node->{minimum})) {
   push @pending, [$node->{next}[$count >= $node->{minimum} ? 1 : 0], $states];
   next;
  }
  if (defined($node->{implicit_call}) && ($states & (CHECKPOINT | ATTEMPTED)) && ref($self->{check}) eq 'CODE') {
   my $diagnostic = $self->{check}->({base => {}, calls => {$node->{implicit_call} => 1}});
   die bless {diagnostic => $diagnostic}, __PACKAGE__.'::Rejected' if ref($diagnostic) eq 'HASH';
  }
  if (ref($node->{statements}) eq 'ARRAY') {
   local $self->{rewrite_returns} = $node->{rewrite_returns};
   my $returned = 0;
   $states = $self->_statements($node->{statements}, $states, 0, 0, 0, \$returned);
   if (defined($node->{return_to})) { push @pending, [$node->{return_to}, $returned] }
   else { $exits |= $returned }
  }
  push @pending, map { [$_, $states] } @{$node->{next}} if $states;
 }
 return ($exits, $iteration);
}

sub _repeat_paths {
 my ($self, $plan, $repeat, $states) = @_;
 # The templates enter once before testing maximum, even when max is zero.
 my $limit = $repeat->{max} || 1;
 my ($count, $exits) = (0, 0);
 my %seen;
 while ($states) {
  my $key = ($count >= $repeat->{min} ? 1 : 0).':'.$states;
  if (exists($seen{$key})) {
   # All matcher outcomes remain possible. Repeated incoming state sets give
   # the same transition until a minimum/maximum boundary changes the branch.
   # Skip only whole cycles within that region, retaining its earlier exits.
   my $period = $count - $seen{$key};
   my $boundary = $limit - 1;
   $boundary = $repeat->{min} if $count < $repeat->{min} && $repeat->{min} < $boundary;
   $count += int(($boundary - $count) / $period) * $period if $boundary > $count;
  } else { $seen{$key} = $count }
  my ($finished, $next) = $self->_handler_paths($plan, $repeat->{start}, $states, $count);
  $exits |= $finished;
  $states = $next;
  last unless $states;
  ++$count;
  if ($count >= $limit) {
   my ($finished) = $self->_handler_paths($plan, $repeat->{final}, $states, $count);
   $exits |= $finished;
   last;
  }
 }
 return $exits;
}

sub _guard {
 my ($self, $expr, $states, $void, $receiver) = @_;
 return unless ($states & (CHECKPOINT | ATTEMPTED)) && ref($self->{check}) eq 'CODE';
 my $effects = LinkedSpec::RecognitionEffects::direct_effects($expr, $self->{registry}, $void, $receiver);
 my $diagnostic = $self->{check}->($effects);
 die bless {diagnostic => $diagnostic}, __PACKAGE__.'::Rejected' if ref($diagnostic) eq 'HASH';
}

sub _statements {
 my ($self, $values, $states, $value_scope, $final_yields, $consume_returns, $exits) = @_;
 my $returned = 0;
 push @{$self->{returns}}, \$returned;
 for (my $index = 0; $index < @$values; ++$index) {
  my $expr = $values->[$index]{expr};
  my $region = $self->_marker_region($values, $index, $states, $value_scope);
  if (ref($region) eq 'HASH') { ($states, $index) = @{$region}{qw(states end)}; next }
  if (($expr->{kind} // '') eq 'control_if' && ($expr->{branch_role} // '') eq 'if'
      && ref($expr->{body}) eq 'HASH') {
   my $remaining = $self->_expression($expr->{condition}, $states, 0, 0);
   my $branches = $self->_block($expr->{body}, $remaining, $value_scope);
   my $complete = 0;
   while ($index + 1 < @$values) {
    my $next = $values->[$index + 1]{expr};
    if (($next->{kind} // '') eq 'control_if' && ($next->{branch_role} // '') eq 'elseif'
        && ref($next->{body}) eq 'HASH') {
     ++$index;
     $remaining = $self->_expression($next->{condition}, $remaining, 0, 0);
     $branches |= $self->_block($next->{body}, $remaining, $value_scope);
    } elsif (($next->{kind} // '') eq 'control_else' && ref($next->{body}) eq 'HASH') {
     ++$index;
     $branches |= $self->_block($next->{body}, $remaining, $value_scope);
     $complete = 1;
     last;
    } else { last }
   }
   $states = $branches | ($complete ? 0 : $remaining);
  } else {
   my $void = $value_scope ? !($final_yields && $index == $#$values) : $values->[$index]{drops_value};
   $states = $self->_expression($expr, $states, $void, $value_scope);
  }
 }
 pop @{$self->{returns}};
 $$exits |= $returned if ref($exits) eq 'SCALAR';
 ${$self->{returns}[-1]} |= $returned if !$consume_returns && @{$self->{returns}};
 return $states | ($consume_returns ? $returned : 0);
}

sub _block {
 my ($self, $block, $states, $value_scope, $final_yields, $consume_returns) = @_;
 return $self->_statements($block->{statements}, $states, $value_scope, $final_yields, $consume_returns);
}

sub _opener {
 my ($expr) = @_;
 return undef if ref($expr->{body}) eq 'HASH';
 return 'if' if ($expr->{kind} // '') eq 'control_if' && ($expr->{branch_role} // '') eq 'if';
 return 'switch' if ($expr->{kind} // '') eq 'control_switch';
 return undef;
}

sub _marker_region {
 my ($self, $values, $start, $states, $value_scope) = @_;
 my $first = $values->[$start]{expr};
 my $family = _opener($first);
 return undef unless defined($family);
 my @stack = ($family);
 my @parts;
 my $header = $first;
 my $body_start = $start + 1;
 my $end;
 for (my $cursor = $body_start; $cursor < @$values; ++$cursor) {
  my $expr = $values->[$cursor]{expr};
  my $opening = _opener($expr);
  if (defined($opening)) { push @stack, $opening; next }
  my $kind = $expr->{kind} // '';
  my $closing = $kind eq 'control_endif' ? 'if' : $kind eq 'control_endswitch' ? 'switch' : undef;
  if (defined($closing) && $stack[-1] eq $closing) {
   pop @stack;
   if (!@stack) { $end = $cursor; last }
   next;
  }
  if ($family eq 'if' && @stack == 1 &&
      ($kind eq 'control_else' || ($kind eq 'control_if' && ($expr->{branch_role} // '') eq 'elseif'))) {
   push @parts, {head => $header, body => [@$values[$body_start .. $cursor - 1]]};
   ($header, $body_start) = ($expr, $cursor + 1);
  }
 }
 # The ordinary if lowerer closes an implicit marker scope at payload end.
 $end = scalar(@$values) if !defined($end) && $family eq 'if';
 return undef unless defined($end);
 if ($family eq 'switch') {
  my $current = $self->_expression($first->{source_expr}, $states, 0, 0);
  my $body = [@$values[$start + 1 .. $end - 1]];
  return {states => $self->_switch($body, $current, $value_scope), end => $end};
 }
 push @parts, {head => $header, body => [@$values[$body_start .. $end - 1]]};
 my $remaining = $states;
 my $branches = 0;
 my $complete = 0;
 for my $part (@parts) {
  my $head = $part->{head};
  if (($head->{kind} // '') eq 'control_if') {
   $remaining = $self->_expression($head->{condition}, $remaining, 0, 0);
  } else { $complete = 1 }
  my $branch = $remaining;
  $branch = $self->_block($head->{body}, $branch, $value_scope) if ref($head->{body}) eq 'HASH';
  $branches |= $self->_statements($part->{body}, $branch, $value_scope, 0, 0);
 }
 return {states => $branches | ($complete ? 0 : $remaining), end => $end};
}

sub _switch_segments {
 my ($values) = @_;
 my @segments = ({body => []});
 my $current = $segments[-1];
 my @nested;
 for my $statement (@$values) {
  my $expr = $statement->{expr};
  my $kind = $expr->{kind} // '';
  my $opening = _opener($expr);
  if (@nested) {
   push @{$current->{body}}, $statement;
   if (defined($opening)) { push @nested, $opening }
   elsif (($kind eq 'control_endif' && $nested[-1] eq 'if')
       || ($kind eq 'control_endswitch' && $nested[-1] eq 'switch')) { pop @nested }
  } elsif (defined($opening)) {
   push @{$current->{body}}, $statement;
   push @nested, $opening;
  } elsif ($kind eq 'control_case' || $kind eq 'control_default') {
   $current = {head => $expr, body => []};
   push @segments, $current;
   if (ref($expr->{body}) eq 'HASH') {
    $current->{body} = $expr->{body}{statements};
    $current = {body => []};
    push @segments, $current;
   }
  } elsif ($kind eq 'control_endcase') {
   $current = {body => []};
   push @segments, $current;
  } else { push @{$current->{body}}, $statement }
 }
 return \@segments;
}

sub _switch {
 my ($self, $values, $states, $value_scope) = @_;
 my $segments = _switch_segments($values);
 my @choices = grep { exists($segments->[$_]{head}) } 0 .. $#$segments;
 push @choices, undef unless grep { ref($_->{head}) eq 'HASH' && ($_->{head}{kind} // '') eq 'control_default' } @$segments;
 my $branches = 0;
 for my $selected (@choices) {
  my $path = $states;
  my $taken = 0;
  for my $index (0 .. $#$segments) {
   my $segment = $segments->[$index];
   my $head = $segment->{head};
   if (!defined($head)) {
    $path = $self->_statements($segment->{body}, $path, $value_scope, 0, 0);
    next;
   }
   next if $taken;
   $path = $self->_expression($head->{match}, $path, 0, 0) if $head->{kind} eq 'control_case';
   if (defined($selected) && $selected == $index) {
    $path = $self->_statements($segment->{body}, $path, $value_scope, 0, 0);
    $taken = 1;
   }
  }
  $branches |= $path;
 }
 return $branches;
}

sub _operation {
 my ($self, $name, $states) = @_;
 if ($name eq 'recognition_checkpoint') {
  $self->_reject('recognition_nesting_forbidden') if $states & (CHECKPOINT | ATTEMPTED);
  return CHECKPOINT;
 }
 if ($name eq 'recognize_once') {
  $self->_reject('recognition_token_expected') if $states & UNALLOCATED;
  $self->_reject('recognition_token_reused', operation => 'attempt') if $states & TERMINAL;
  $self->_reject('recognition_attempt_count', count => 2) if $states & ATTEMPTED;
  return ATTEMPTED;
 }
 $self->_reject('recognition_token_expected') if $states & UNALLOCATED;
 $self->_reject('recognition_attempt_count', count => 0) if $states & CHECKPOINT;
 $self->_reject('recognition_token_reused', operation => 'terminal') if $states & TERMINAL;
 return TERMINAL;
}

sub _inline_if {
 my ($self, $args, $states) = @_;
 my $remaining = $self->_expression($args->[0], $states, 0, 0);
 my $branches = $self->_expression($args->[1], $remaining, 0, 0);
 my $complete = 0;
 for my $arg (@$args[2 .. $#$args]) {
  if (($arg->{kind} // '') eq 'call' && ($arg->{name} // '') =~ /\A(?:elif|elseif)\z/
      && @{$arg->{args} || []} >= 2) {
   $remaining = $self->_expression($arg->{args}[0], $remaining, 0, 0);
   $branches |= $self->_expression($arg->{args}[1], $remaining, 0, 0);
  } else {
   my $fallback = ($arg->{kind} // '') eq 'call' && ($arg->{name} // '') eq 'else'
    ? $arg->{args}[0] : $arg;
   $branches |= defined($fallback) ? $self->_expression($fallback, $remaining, 0, 0) : $remaining;
   $complete = 1;
   last;
  }
 }
 return $branches | ($complete ? 0 : $remaining);
}

sub _inline_switch {
 my ($self, $args, $states) = @_;
 my $remaining = $self->_expression($args->[0], $states, 0, 0);
 my $branches = 0;
 my $fallback;
 for my $arg (@$args[1 .. $#$args]) {
  next unless ($arg->{kind} // '') eq 'call';
  my $values = $arg->{args} || [];
  if (($arg->{name} // '') eq 'case' && @$values >= 2) {
   $remaining = $self->_expression($values->[0], $remaining, 0, 0);
   $branches |= $self->_expression($values->[1], $remaining, 0, 0);
  } elsif (($arg->{name} // '') eq 'default' && @$values) { $fallback //= $values->[0] }
 }
 return $branches | (defined($fallback) ? $self->_expression($fallback, $remaining, 0, 0) : $remaining);
}

sub _expression {
 my ($self, $expr, $states, $void, $value_scope) = @_;
 return 0 unless $states;
 $self->_guard($expr, $states, $void, 0);
 my $kind = $expr->{kind} // '';
 return $states if $kind eq 'codeblock_literal' || $kind eq 'codeblock_argument';
 if ($kind eq 'block_value') { return $self->_block($expr->{block}, $states, 1, 1, 1) }
 if ($kind eq 'fluent_chain') {
  $states = $self->_expression($expr->{receiver}, $states, 0, 0);
  for my $call (@{$expr->{calls} || []}) {
   $self->_guard($call, $states, 0, 1);
   $states = $self->_expression($_, $states, 0, 0)
    for @{LinkedSpec::RecognitionEffects::evaluated_arguments($call, $self->{registry}, 1)};
   $self->_guard($call, $states, 0, 1);
  }
  return $states;
 }
 if ($kind eq 'call') {
  my $name = $expr->{name} // '';
  my $args = $expr->{args} || [];
  return $self->_operation($name, $states)
   if $name =~ /\A(?:recognition_checkpoint|recognize_once|recognition_commit|recognition_rollback)\z/;
  if (($name eq 'coalesce' || $name eq 'coalesce_nonempty') && @$args) {
   my $stops = 0;
   for my $arg (@$args) { $states = $self->_expression($arg, $states, 0, 0); $stops |= $states }
   return $stops;
  }
  return $self->_inline_if($args, $states) if $name eq 'if' && @$args >= 2;
  return $self->_inline_switch($args, $states) if $name eq 'switch' && @$args;
  $states = $self->_expression($_, $states, 0, 0)
   for @{LinkedSpec::RecognitionEffects::evaluated_arguments($expr, $self->{registry}, 0)};
 } elsif ($kind eq 'control_switch' && ref($expr->{body}) eq 'HASH') {
  $states = $self->_expression($expr->{source_expr}, $states, 0, 0);
  return $self->_switch($expr->{body}{statements}, $states, $value_scope);
 } elsif ($kind eq 'control_if') {
  $states = $self->_expression($expr->{condition}, $states, 0, 0);
  return $states | (ref($expr->{body}) eq 'HASH' ? $self->_block($expr->{body}, $states, $value_scope) : 0);
 } elsif ($kind eq 'control_while') {
  $states = $self->_expression($expr->{condition}, $states, 0, 0);
  my $body = ref($expr->{body}) eq 'HASH' ? $self->_block($expr->{body}, $states, $value_scope) : $states;
  $self->_guard($expr, $body, $void, 0);
  return $states | $body;
 } else {
  $states = $self->_expression($_, $states, 0, 0)
   for @{LinkedSpec::RecognitionEffects::expression_children($expr)};
  $states = $self->_block($expr->{body}, $states, $value_scope)
   if $kind =~ /\Acontrol_/ && ref($expr->{body}) eq 'HASH';
 }
 # An evaluated operand can open a scope before its pending enclosing effect.
 $self->_guard($expr, $states, $void, 0);
 if (!$self->{rewrite_returns} && $kind eq 'call'
     && ($expr->{name} // '') =~ /\A(?:return|return_undef)\z/ && @{$self->{returns}}) {
  ${$self->{returns}[-1]} |= $states;
  return 0;
 }
 return $states;
}

1;
