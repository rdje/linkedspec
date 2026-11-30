package LinkedSpecTest::SemanticEntry;

use strict;
use warnings;
use Exporter qw(import);
use Storable qw(dclone);

our @EXPORT_OK = qw(with_entry_explanation);

# Extend the complete fixture using the authored graph example for first-marker selection.
sub with_entry_explanation {
 my ($model, $snapshot, $schema) = @_;
 my ($graph) = grep { $_->{id} eq 'graph' } @{$model->{snapshots}};
 my %by_id = map { $_->{id} => $_ } @{$snapshot->{records}};
 my $spec = $by_id{'spec:0'};
 die 'expected a first-marker fixture' unless $spec->{facts}{entry_selection_basis} eq 'first_marker';
 my $entry = $by_id{$spec->{facts}{entry_rule_id}};
 my $decision_id = 'decision:entry:spec:0';
 my @records = @{$snapshot->{records}};
 my @relations = @{$snapshot->{relations}};
 foreach my $item (@{$graph->{records}}) {
  if ($item->{id} eq $decision_id) {
   my $decision = dclone($item);
   $decision->{source} = $entry->{source};
   $decision->{facts}{outcome} = $entry->{id};
   push @records, $decision;
  } elsif ($item->{kind} eq 'explanation_step' && $item->{owner_id} eq $decision_id) {
   my $step = dclone($item);
   $step->{source} = $entry->{source};
   if ($step->{facts}{rule_code} eq 'entry_first_marker') {
    $step->{facts}{summary} = "The first authored entry marker selects $entry->{name}.";
    $step->{facts}{input_ids} = [$entry->{id}];
    $step->{facts}{output_fact}{value} = $entry->{id};
   }
   push @records, $step;
  }
 }
 foreach my $item (grep { $_->{from_id} eq $decision_id } @{$graph->{relations}}) {
  my $relation = dclone($item);
  $relation->{source} = $entry->{source};
  $relation->{evidence_ids} = [$entry->{id}];
  push @relations, $relation;
 }

 my @record_kinds = @{$schema->{record_kinds}};
 my %kind_rank = map { $record_kinds[$_] => $_ } 0 .. $#record_kinds;
 @records = sort {
  $kind_rank{$a->{kind}} <=> $kind_rank{$b->{kind}}
   || $a->{order} <=> $b->{order}
   || $a->{id} cmp $b->{id}
 } @records;
 my @relation_kinds = @{$schema->{relation_kinds}};
 my %relation_rank = map { $relation_kinds[$_] => $_ } 0 .. $#relation_kinds;
 my %record_rank = map { $records[$_]{id} => $_ } 0 .. $#records;
 @relations = sort {
  $record_rank{$a->{from_id}} <=> $record_rank{$b->{from_id}}
   || $relation_rank{$a->{kind}} <=> $relation_rank{$b->{kind}}
   || $record_rank{$a->{to_id}} <=> $record_rank{$b->{to_id}}
   || $a->{id} cmp $b->{id}
 } @relations;
 return { %$snapshot, records => \@records, relations => \@relations }
}

1;
