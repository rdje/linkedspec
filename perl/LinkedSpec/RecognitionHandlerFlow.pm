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
 return undef unless $kind =~ /\A(?:none|default|or_acode|or_bcode|and_single_acode|and_acode_seq|and_bcode)\z/;
 my $self = bless {ir => $ir, units => {}, nodes => [{exit => 1}], invalid => 0}, __PACKAGE__;
 for my $unit (@$blocks) { push @{$self->{units}{$unit->{kind}}}, $unit }
 my $body = 0;
 if ($kind eq 'default' || $kind eq 'or_acode') {
  my $match = $self->_node(next => []);
  my $tail = $kind eq 'default' ? $self->_phase('lecode', $match) : 0;
  my $choices = $self->_actions($tail);
  my $matched = $kind eq 'default' ? $self->_phase('lscode', $choices) : $choices;
  # A custom LX can fall through. With no match its numeric index is undef,
  # so the dense dispatch selects action0 (undef == 0), if one exists.
  my $miss_action = @{$ir->{acodes_ref} || []} ? $self->_unit('acode', 0, $tail) : $tail;
  my $miss_next = $kind eq 'default' ? $self->_phase('lscode', $miss_action) : $miss_action;
  my $miss = $self->_phase('lxcode', $miss_next, default_exit => 1);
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
  for my $slot (reverse 0 .. $count - 1) {
   my $tail = $self->_phase('lecode', $body);
   $tail = $self->_unit('acode', $actions{$slot}, $tail) if exists $actions{$slot};
   $tail = $self->_phase('lscode', $tail);
   $tail = $self->_unit('and_icode', 0, $tail, rewrite_returns => 1)
    if $kind eq 'and_single_acode' && length($ir->{and_icode} // '');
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
 return $self->_node(statements => \@statements, next => [$next], %options);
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
 my ($self, $next) = @_;
 my @choices = map { $self->_unit('acode', $_, $next) } 0 .. $#{$self->{ir}{acodes_ref} || []};
 return @choices ? $self->_node(next => \@choices) : $next;
}

1;
