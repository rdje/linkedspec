package LinkedSpec::RecognitionHandlerFlow;

use 5.010;
use strict;
use warnings;

# Private control-flow view of the selected HandlerIR. Payloads stay typed
# authored ASTs; generated Perl is never parsed to recover execution order.
sub build {
 my ($ir, $blocks) = @_;
 return undef unless ref($ir) eq 'HASH' && ref($blocks) eq 'ARRAY';
 my $kind = $ir->{kind} // '';
 return undef unless $kind =~ /\A(?:none|default|or_acode|or_bcode|and_single_acode|and_acode_seq|and_bcode|rep_acode|rep_and_acode|rep_bcode|rep_and_bcode)\z/;
 my $self = bless {ir => $ir, units => {}, nodes => [{exit => 1}], invalid => 0}, __PACKAGE__;
 for my $unit (@$blocks) { push @{$self->{units}{$unit->{kind}}}, $unit }
 my $body = 0;
 if ($kind =~ /\Arep_/) {
  $body = $self->_repeat;
 } elsif ($kind eq 'default' && $ir->{local_regexes}) {
  my $match = $self->_node(next => []);
  my $attempt = $self->_phase('lscode', $match);
  my $end = $self->_phase('ecode', 0);
  my $miss = $self->_phase('lxcode', $end);
  my $exhausted = $self->_phase('excode', $miss);
  my $after_iteration = $self->_node(next => [$attempt, $exhausted]);
  my $iteration = $self->_phase('itcode', $after_iteration);
  my $matched = $self->_phase('lecode', $iteration);
  $self->{nodes}[$match]{next} = [$matched, $exhausted];
  $body = $attempt;
 } elsif ($kind eq 'default' && ref($ir->{empty_body_phases}) eq 'ARRAY') {
  for my $phase (reverse @{$ir->{empty_body_phases}}) {
   $body = $self->_phase($phase, $body);
  }
 } elsif ($kind eq 'or_acode' && $ir->{has_rule_end}) {
  my $end = $self->_phase('ecode', 0);
  my $matched = $self->_actions($self->_phase('lecode', $end));
  my $miss = $self->_phase('lxcode', $end);
  $body = $self->_node(next => [$matched, $miss]);
 } elsif ($kind eq 'default' || $kind eq 'or_acode') {
  my $match = $self->_node(next => []);
  my $tail = $kind eq 'default' ? $self->_phase('lecode', $match) : 0;
  my $choices = $self->_actions($tail);
  my $matched = $kind eq 'default' ? $self->_phase('lscode', $choices) : $choices;
  my $miss;
  if ($kind eq 'default' && length($ir->{ecode} // '')) {
   # Default emission breaks out of the scan after LX falls through.
   my $final = $self->_phase('ecode', 0);
   $miss = $self->_phase('lxcode', $final);
  } else {
   # A custom LX can fall through with an undefined index, selecting action 0.
   my $miss_action = @{$ir->{acodes_ref} || []} ? $self->_unit('acode', 0, $tail) : $tail;
   my $miss_next = $kind eq 'default' ? $self->_phase('lscode', $miss_action) : $miss_action;
   $miss = $self->_phase('lxcode', $miss_next, default_exit => 1);
  }
  $self->{nodes}[$match]{next} = [$matched, $miss];
  $body = $match;
 } elsif ($kind eq 'and_single_acode' || $kind eq 'and_acode_seq') {
  my $count = $kind eq 'and_single_acode' ? 1
   : ($ir->{required_slot_mode} // '') eq 'local_structural' ? $ir->{required_slot_count} : $ir->{acode_count};
  return undef unless defined($count) && !ref($count) && $count =~ /\A\d+\z/;
  my %actions;
  for my $index (0 .. $#{$ir->{acodes_ref} || []}) {
   my $slot = ref($ir->{acode_dispatch_indices}) eq 'ARRAY' && defined($ir->{acode_dispatch_indices}[$index])
    ? $ir->{acode_dispatch_indices}[$index] : $index;
   return undef if ref($slot) || $slot !~ /\A\d+\z/;
   $actions{$slot} = $index unless exists $actions{$slot};
  }
  my %lifecycle_slots;
  my %lifecycle_sources;
  my $lifecycle_count = @{$self->{units}{and_icode} || []};
  return undef if $kind eq 'and_acode_seq' && $lifecycle_count && !exists($ir->{and_icode_slots});
  if (exists $ir->{and_icode_slots}) {
   return undef unless ref($ir->{and_icode_slots}) eq 'ARRAY';
   return undef unless @{$ir->{and_icode_slots}} == $lifecycle_count;
   for my $entry (@{$ir->{and_icode_slots}}) {
    return undef unless ref($entry) eq 'HASH';
    my ($slot, $index) = @{$entry}{qw(regex_index source_index)};
    return undef unless defined($slot) && !ref($slot) && $slot =~ /\A\d+\z/ && $slot < $count
     && defined($index) && !ref($index) && $index =~ /\A\d+\z/
     && defined($entry->{code}) && !ref($entry->{code}) && !exists($lifecycle_slots{$slot})
     && !exists($lifecycle_sources{$index});
    $lifecycle_slots{$slot} = $index;
    $lifecycle_sources{$index} = 1;
   }
  }
  $body = $self->_phase('ecode', 0);
  for my $slot (reverse 0 .. $count - 1) {
   my $tail = $self->_phase('lecode', $body);
   $tail = $self->_unit('acode', $actions{$slot}, $tail) if exists $actions{$slot};
   $tail = $self->_phase('lscode', $tail);
   $tail = $self->_unit('and_icode', 0, $tail, rewrite_returns => 1)
    if $kind eq 'and_single_acode' && length($ir->{and_icode} // '');
   $tail = $self->_unit('and_icode', $lifecycle_slots{$slot}, $tail, rewrite_returns => 1)
    if $kind eq 'and_acode_seq' && exists($lifecycle_slots{$slot});
   # A miss with a custom falling-through LX reaches the required-slot
   # identity assertion, which fails before LS/actions. Check that exit too.
   my $miss = $self->_phase('lxcode', 0, default_exit => 1);
   $body = $self->_node(next => [$tail, $miss]);
  }
 } elsif ($kind eq 'and_bcode' || $kind eq 'or_bcode') {
  $body = $self->_phase('ecode', 0, default_exit => 1);
  my $calls = $ir->{bcalls_ref};
  return undef unless ref($calls) eq 'ARRAY' && ref($ir->{bcodes_ref}) eq 'HASH';
  for my $target (reverse @$calls) {
   $self->{invalid} = 1 unless exists $ir->{bcodes_ref}{$target};
   my $branch;
   if ($kind eq 'and_bcode') {
    my $tail = $self->_phase('lecode', $body);
    my $miss = $self->_phase('lxcode', $tail, default_exit => 1);
    $branch = $self->_node(next => [$tail, $miss]);
   } else {
    my $success = $self->_phase('lxcode', $body, default_exit => 1);
    $branch = $self->_node(next => [$success, $body]);
   }
   my @units = grep { ($_->{target} // '') eq $target } @{$self->{units}{bcode} || []};
   my $unit = $units[-1]; # BCODE dispatch uses the final body for a duplicate target.
   $self->{invalid} = 1 unless $unit && defined($unit->{implicit_call})
    && !ref($unit->{implicit_call}) && $unit->{implicit_call} =~ /\A[01]\z/;
   $body = $self->_payload($unit ? [$unit] : undef, $branch,
    implicit_call => $unit && $unit->{implicit_call} ? $target : undef);
  }
  if ($kind eq 'and_bcode' && ref($ir->{REs}) eq 'ARRAY' && @{$ir->{REs}}) {
   my $matched = length($ir->{and_icode} // '')
    ? $self->_unit('and_icode', 0, $body, rewrite_returns => 1) : $body;
   my $miss = $self->_phase('lxcode', $matched, default_exit => 1);
   $body = $self->_node(next => [$matched, $miss]);
  }
 }
 my $start = $self->_payload($self->{units}{icode} || [], $body);
 return undef if $self->{invalid};
 return {start => $start, nodes => $self->{nodes}};
}

sub _node {
 my ($self, %node) = @_;
 push @{$self->{nodes}}, \%node;
 return $#{$self->{nodes}};
}

sub _payload {
 my ($self, $units, $next, %options) = @_;
 $self->{invalid} = 1 unless ref($units) eq 'ARRAY';
 my @statements = map { @{$_->{block}{statements}} } @{$units || []};
 return $self->_node(statements => \@statements, next => [$next],
  (defined($self->{return_to}) ? (return_to => $self->{return_to}) : ()), %options);
}

sub _phase {
 my ($self, $kind, $next, %options) = @_;
 return $options{default_exit} ? 0 : $next unless length($self->{ir}{$kind} // '');
 return $self->_payload($self->{units}{$kind}, $next);
}

sub _unit {
 my ($self, $kind, $index, $next, %options) = @_;
 my ($unit) = grep { defined($_->{index}) && $_->{index} == $index } @{$self->{units}{$kind} || []};
 return $self->_payload($unit ? [$unit] : undef, $next, %options);
}

sub _actions {
 my ($self, $next, %options) = @_;
 my @choices = map { $self->_unit('acode', $_, $next, %options) } 0 .. $#{$self->{ir}{acodes_ref} || []};
 return @choices ? $self->_node(next => \@choices) : $next;
}

sub _repeat {
 my ($self) = @_;
 my $ir = $self->{ir};
 for my $bound (qw(rep_min rep_max)) {
  unless (defined($ir->{$bound}) && !ref($ir->{$bound}) && $ir->{$bound} =~ /\A\d+\z/) {
   $self->{invalid} = 1;
   return 0;
  }
 }
 my $iteration = $self->_node(iteration => 1);
 my $it = $self->_phase('itcode', $iteration);
 my $final = $self->_phase('ecode', 0, default_exit => 1);
 my $body;
 if ($ir->{kind} eq 'rep_acode') {
  my $has_finalizer = length($ir->{ecode} // '');
  return $final if $has_finalizer && $ir->{rep_max} == 0;
  my $tail = $self->_phase('lecode', $it);
  my $matched = $self->_phase('lscode', $self->_actions($tail, rewrite_returns => 1));
  my $exhausted;
  if ($has_finalizer) {
   $exhausted = $self->_phase('excode', $final);
  } else {
   my $miss_action = @{$ir->{acodes_ref} || []}
    ? $self->_unit('acode', 0, $tail, rewrite_returns => 1) : $tail;
   $exhausted = $self->_phase('excode', $self->_phase('lscode', $miss_action), default_exit => 1);
  }
  my $miss = $self->_minimum($exhausted);
  $body = $self->_node(next => [$matched, $miss]);
 } else {
  # Blind REP templates have a second EX/minimum branch for zero progress.
  # REP-AND actions only assert progress; they do not execute that branch.
  my $progress = $it;
  if ($ir->{kind} ne 'rep_and_acode') {
   my $zero = $self->_minimum($self->_phase('excode', $it, default_exit => 1));
   $progress = $self->_node(next => [$it, $zero]);
  }
  my $miss = $self->_minimum($self->_phase('excode', $progress, default_exit => 1));
  # These returns leave the iteration coderef with its match flag still set.
  # Outer EX/E/IT returns, in contrast, leave the whole handler.
  local $self->{return_to} = $progress;
  $body = $ir->{kind} eq 'rep_and_acode'
   ? $self->_repeat_ordered($progress, $miss)
   : $self->_repeat_blind($progress, $miss);
 }
 return $self->_node(repeat => {start => $body, final => $final,
  min => 0 + $ir->{rep_min}, max => 0 + $ir->{rep_max}});
}

sub _minimum {
 my ($self, $satisfied) = @_;
 return $self->_node(minimum => 0 + $self->{ir}{rep_min}, next => [0, $satisfied]);
}

sub _repeat_ordered {
 my ($self, $success, $miss) = @_;
 my $ir = $self->{ir};
 my $count = ($ir->{required_slot_mode} // '') eq 'local_structural'
  ? $ir->{required_slot_count} : $ir->{acode_count};
 unless (defined($count) && !ref($count) && $count =~ /\A\d+\z/) {
  $self->{invalid} = 1;
  return 0;
 }
 my %actions;
 for my $index (0 .. $#{$ir->{acodes_ref} || []}) {
  my $slot = ref($ir->{acode_dispatch_indices}) eq 'ARRAY' && defined($ir->{acode_dispatch_indices}[$index])
   ? $ir->{acode_dispatch_indices}[$index] : $index;
  if (ref($slot) || $slot !~ /\A\d+\z/) { $self->{invalid} = 1; return 0 }
  $actions{$slot} = $index unless exists $actions{$slot};
 }
 my $body = $success;
 for my $slot (reverse 0 .. $count - 1) {
  my $tail = $self->_phase('lecode', $body);
  $tail = $self->_unit('acode', $actions{$slot}, $tail) if exists $actions{$slot};
  $tail = $self->_phase('lscode', $tail);
  $body = $self->_node(next => [$tail, $miss]);
 }
 return $body;
}

sub _repeat_blind {
 my ($self, $success, $miss) = @_;
 my $ir = $self->{ir};
 unless (ref($ir->{bcalls_ref}) eq 'ARRAY' && ref($ir->{bcodes_ref}) eq 'HASH') {
  $self->{invalid} = 1;
  return 0;
 }
 my $is_and = $ir->{kind} eq 'rep_and_bcode';
 my $body = $is_and ? $success : $miss;
 for my $target (reverse @{$ir->{bcalls_ref}}) {
  $self->{invalid} = 1 unless exists $ir->{bcodes_ref}{$target};
  my $branch = $self->_node(next => $is_and ? [$body, $miss] : [$success, $body]);
  my @units = grep { ($_->{target} // '') eq $target } @{$self->{units}{bcode} || []};
  my $unit = $units[-1];
  $self->{invalid} = 1 unless $unit && defined($unit->{implicit_call})
   && !ref($unit->{implicit_call}) && $unit->{implicit_call} =~ /\A[01]\z/;
  $body = $self->_payload($unit ? [$unit] : undef, $branch,
   implicit_call => $unit && $unit->{implicit_call} ? $target : undef);
 }
 return $body;
}

1;
