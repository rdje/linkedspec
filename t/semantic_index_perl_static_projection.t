#!/usr/bin/env perl
use strict;
use warnings;
use utf8;

use Encode qw(encode_utf8);
use FindBin qw($Bin);
use JSON::PP ();
use Test::More;

use lib "$Bin/../perl";
use lib "$Bin/lib";
use LinkedSpec;
use LinkedSpecTest::SemanticEntry qw(with_entry_explanation);

my $JSON = JSON::PP->new->canonical(1)->utf8(1);

sub read_bytes {
 my ($path) = @_;
 open my $fh, '<:raw', $path or die "cannot read $path: $!";
 local $/;
 my $bytes = <$fh>;
 close $fh or die "cannot close $path: $!";
 return $bytes
}

sub read_json {
 my ($path) = @_;
 return $JSON->decode(read_bytes($path))
}

sub clone_plain {
 my ($value) = @_;
 return $JSON->decode($JSON->encode($value))
}

sub materialize_sources {
 my ($projection) = @_;
 my $copy = clone_plain($projection);
 my $source_refs = delete $copy->{source_refs};
 foreach my $record (@{$copy->{records}}) {
  $record->{source} = clone_plain($source_refs->{$record->{source}})
   if defined $record->{source};
 }
 foreach my $relation (@{$copy->{relations}}) {
  $relation->{source} = clone_plain($source_refs->{$relation->{source}})
   if defined $relation->{source};
 }
 return $copy
}

sub capture_index {
 my (%args) = @_;
 my ($stdout, $stderr) = ('', '');
 local *STDOUT;
 local *STDERR;
 open STDOUT, '>', \$stdout or die "cannot capture stdout: $!";
 open STDERR, '>', \$stderr or die "cannot capture stderr: $!";
 my $index = LinkedSpec::semantic_index(
  \$args{source},
  logical_name => $args{logical_name},
  source_detail_ceiling => $args{ceiling},
 );
 return ($index, $stdout, $stderr)
}

my $model_path = "$Bin/../capability_conformance/semantic_introspection_model.json";
my $model = read_json($model_path);
my $schema = read_json("$Bin/../capability_conformance/semantic_introspection_contract.json")->{schema};
my %expected = map { $_->{id} => $_ } @{$model->{snapshots}};

subtest 'graph static records and relations deep-equal the corrected neutral oracle' => sub {
 my $source = read_bytes("$Bin/../capability_conformance/semantic_introspection/graph.spec");
 my ($index) = capture_index(
  source => $source,
  logical_name => 'graph.spec',
  ceiling => 'text',
 );
 my $actual = materialize_sources($index->_static_projection);
 my $wanted = materialize_sources($expected{graph});
 delete $wanted->{id};
 delete $wanted->{fixture};
 is_deeply($actual, $wanted, 'graph rules, duplicate slots, edges, lifecycle, entry evidence, sources, ids, and order are exact');
};

subtest 'Unicode privacy projections are exact at full and limited construction ceilings' => sub {
 my $source = read_bytes("$Bin/../capability_conformance/semantic_introspection/privacy.spec");
 foreach my $case (
  ['privacy', 'text'],
  ['privacy_limited', 'identity'],
 ) {
  my ($snapshot_id, $ceiling) = @$case;
  my ($index) = capture_index(
   source => $source,
   logical_name => 'privacy.spec',
   ceiling => $ceiling,
  );
  my $actual = materialize_sources($index->_static_projection);
  my $wanted = materialize_sources(with_entry_explanation($model, $expected{$snapshot_id}, $schema));
  delete $wanted->{id};
  delete $wanted->{fixture};
  is_deeply($actual, $wanted, "$snapshot_id retains exact UTF-8 id, span, pattern, ceiling, and source identity");
 }
};

subtest 'parsed lifecycle members retain their exact authored spans' => sub {
 my @cases = map {
  my $member = "$_ { return(7) }";
  ["inline $_", $_, "Top:: $member\n /x/\n", "Top:: $member", [["Top:: ", $member, 1, 1]]]
 } qw(I E EX IT LX LS LE);

 my $prefix = "# café 🙂\r\nTop::   ";
 my $multiline = "I {\r\n return(\"é\")\r\n }";
 my $following_prefix = "$prefix$multiline\r\n ";
 my $following = 'I { return(9) }';
 push @cases, ['multiline inline I followed by I', 'I', "$following_prefix$following\r\n", 'Top::   I {', [
  [$prefix, $multiline, 2, 4], [$following_prefix, $following, 5, 5],
 ]];

 my $bare = '{ return(7) }';
 for my $placement (
  ['inline bare', 'Top:: ', 1, "$bare"],
  ['following-line bare', "Top::\n ", 2, "$bare"],
  ['bare after a mode', 'Top:: | ', 1, "$bare"],
  ['bare after a quantified mode', 'Top:: OR{2} ', 1, "$bare"],
  ['bare after a regex', 'Top:: /x/ ', 1, "$bare"],
  ['explicit after a mode', 'Top::AND ', 1, "I $bare"],
 ) {
  my ($label, $start, $line, $block) = @$placement;
  my ($header) = split /\n/, $start . $block;
  push @cases, [$label, 'I', "$start$block\n /x/\n", $header, [[$start, $block, $line, $line]]];
 }

 my $first = 'I { set(out, 7) }';
 my $second = '{ return(out) }';
 my $shared_header = "Top:: $first $second # comment includes I { return(0) }";
 push @cases, ['explicit and bare before a same-line comment', 'I', "$shared_header\n", $shared_header, [
  ['Top:: ', $first, 1, 1], ["Top:: $first ", $second, 1, 1],
 ]];

 my $nested = "{\r\n if(true) { return(\"é}\") }\r\n }";
 push @cases, ['multiline bare with a nested block and quoted brace', 'I', "$prefix$nested\r\n", 'Top::   {', [
  [$prefix, $nested, 2, 4],
 ]];

 for my $marker (qw(I E EX IT LX LS LE)) {
  my $fluent = "$marker .return (7)";
  my $header = "Top:: $fluent # neighbor";
  push @cases, ["inline fluent $marker", $marker, "$header\n /x/\n", $header,
   [['Top:: ', $fluent, 1, 1]], ['number']];
 }
 for my $marker (qw(I EX)) {
  my $start = "# café 🙂\r\nTop::\r\n \t";
  push @cases, ["marker-only $marker", $marker, "$start$marker \t\r\n /x/\r\n", 'Top::',
   [[$start, $marker, 3, 3]], ['unknown']];
 }

 my $fluent_first = '{ set(out, 7) }';
 my $fluent_second = 'I.return(7)';
 my $fluent_header = "Top:: $fluent_first $fluent_second # note";
 push @cases, ['bare block followed by a fluent', 'I', "$fluent_header\n", $fluent_header, [
  ['Top:: ', $fluent_first, 1, 1], ["Top:: $fluent_first ", $fluent_second, 1, 1],
 ], ['unknown', 'number']];

 my $if_start = "Top::&\n ";
 my $with_else = "I.if(true) {\n return(7)\n} else {\n return(8)\n}";
 push @cases, ['fluent lifecycle with an attached else clause', 'I',
  "$if_start$with_else\n /a/ -> Top { return(1) }\n", 'Top::&', [[$if_start, $with_else, 2, 6]]];

 my $ownership = read_json("$Bin/../capability_conformance/standalone_lifecycle_block_contract.json");
 for my $control (@{$ownership->{ownership_cases}}) {
  next if $control->{expected_kind} eq 'code_block';
  my ($header) = $control->{source} =~ /^(Top::.*)$/m;
  push @cases, [$control->{id}, 'I', $control->{source}, $header, []];
 }

 for my $case (@cases) {
  my ($label, $marker, $source, $header, $members, $shapes) = @$case;
  my ($index, undef, $stderr) = capture_index(
   source => $source, logical_name => 'inline-lifecycle.spec', ceiling => 'text',
  );
  my $answer = $index->query({
   contract => 'linkedspec-semantic-query-v1', operation => 'list',
   subjects => [], record_kinds => ['rule', 'lifecycle'], relation_kinds => [], direction => 'outgoing',
   page => { after_id => undef, limit => 100 },
   budget => { max_records => 1000, max_relations => 2000, max_depth => 4 },
   source => { detail => 'text', include_content_digest => JSON::PP::false },
  });
  is($answer->{snapshot}{state}, 'compiled', "$label compiles");
  ok($answer->{ok}, "$label is queryable");
  is($stderr, '', "$label emits no projection warning");
  my ($rule) = grep { $_->{kind} eq 'rule' } @{$answer->{records}};
  is($rule->{source}{excerpt}, $header, "$label retains the rule source");

  my @lifecycles = grep { $_->{kind} eq 'lifecycle' } @{$answer->{records}};
  my @actual = map {
   my $span = $_->{source}{span};
   [$_->{id}, $_->{facts}{marker}, $_->{source}{excerpt}, @$span{qw(start_byte end_byte start_line end_line)}]
  } @lifecycles;
  my $order = 0;
  my @expected = map {
   my ($before, $member, $start_line, $end_line) = @$_;
   ["lifecycle:rule:Top:$marker:" . $order++, $marker, $member,
    length(encode_utf8($before)), length(encode_utf8($before . $member)), $start_line, $end_line]
  } @$members;
  is_deeply(\@actual, \@expected, "$label retains the exact lifecycle members, order and UTF-8 ranges");
  is_deeply([map { $_->{facts}{value_shape}{kind} } @lifecycles], $shapes, "$label retains its value shapes")
   if defined $shapes;
 }
};

subtest 'parsed lifecycles do not take adjacent edge or action call sources' => sub {
 my $call = 'cat("edge", "!")';
 my $indexed = qq{/x/ -> Child[1] { return($call) }};
 my $other = '/y/ -> Other { return("other") }';
 my $rules = "\nChild: /x/ /z/\nOther: /y/\n";

 my @cases = (
  ['fluent before indexed edge', "Top::\n I.return(7)\n ", $indexed, [$indexed, $other]],
  ['marker before indexed edge', "Top::\n I\n ", $indexed, [$indexed, $other]],
  ['marker before bare edge', "Top::\n I\n ", qq{Child { return($call) }}, [qq{Child { return($call) }}]],
  ['fluent before blind edge', "Top::AND\n I.return(7)\n ", qq{=> Child { return($call) }}, [qq{=> Child { return($call) }}]],
  ['explicit block before indexed edge', "Top::\n I { return(7) }\n ", $indexed, [$indexed, $other]],
  ['quoted arrow before indexed edge', "# café 🙂\r\nTop::\r\n { return(\"-> Ghost\") }\r\n ", $indexed, [$indexed, $other]],
  ['comment after fluent', "Top::\n I.return(7) # -> Ghost\n ", $indexed, [$indexed, $other]],
  ['same-line fluent before edge', "Top::\n I.return(7) ", $indexed, [$indexed, $other]],
  ['indexed edge without lifecycle', "Top::\n ", $indexed, [$indexed, $other]],
 );

 for my $case (@cases) {
  my ($label, $prefix, $first, $edges) = @$case;
  my $source = $prefix . $first . (@$edges > 1 ? "\n $other" : '') . $rules;
  my ($index, undef, $stderr) = capture_index(
   source => $source, logical_name => 'adjacent-edge.spec', ceiling => 'text',
  );
  my $answer = $index->query({
   contract => 'linkedspec-semantic-query-v1', operation => 'list',
   subjects => [], record_kinds => ['edge', 'call'], relation_kinds => [], direction => 'outgoing',
   page => { after_id => undef, limit => 100 },
   budget => { max_records => 1000, max_relations => 2000, max_depth => 4 },
   source => { detail => 'text', include_content_digest => JSON::PP::false },
  });
  is($answer->{snapshot}{state}, 'compiled', "$label compiles");
  ok($answer->{ok}, "$label is queryable");
  is($stderr, '', "$label emits no projection warning");

  my @edges = grep { $_->{kind} eq 'edge' } @{$answer->{records}};
  is_deeply([map { $_->{source}{excerpt} } @edges], $edges, "$label preserves the authored edge sources and order");
  is($edges[0]{source}{span}{start_byte}, length(encode_utf8($prefix)), "$label preserves the first edge byte offset");
  my ($call_record) = grep { $_->{kind} eq 'call' && $_->{name} eq 'cat' } @{$answer->{records}};
  is($call_record && $call_record->{owner_id}, 'edge:rule:Top:0', "$label retains the helper's actual edge owner");
  is($call_record && $call_record->{source}{excerpt}, $call, "$label retains the helper's actual source");
 }
};

subtest 'runtime fixture static half preserves self-indexed slot identity before observation' => sub {
 my $source = read_bytes("$Bin/../capability_conformance/semantic_introspection/runtime.spec");
 my ($index) = capture_index(
  source => $source,
  logical_name => 'runtime.spec',
  ceiling => 'text',
 );
 my $actual = materialize_sources($index->_static_projection);
 my $wanted = with_entry_explanation($model, $expected{runtime}, $schema);
 $wanted->{snapshot} = { %{$wanted->{snapshot}} };
 my @records = grep { $_->{kind} ne 'execution' && $_->{kind} ne 'event' } @{$wanted->{records}};
 my %retained = map { $_->{id} => 1 } @records;
 my @relations = grep { $retained{$_->{from_id}} && $retained{$_->{to_id}} } @{$wanted->{relations}};
 $wanted->{records} = \@records;
 $wanted->{relations} = \@relations;
 $wanted->{snapshot}{has_execution} = JSON::PP::false;
 $wanted = materialize_sources($wanted);
 delete $wanted->{id};
 delete $wanted->{fixture};
 is_deeply($actual, $wanted, 'repetition bounds, self-indexed regex slots, edges, spans, and canonical order are exact');
};

subtest 'failed compilation normalizes the portable diagnostic and explanation exactly' => sub {
 my $source = read_bytes("$Bin/../capability_conformance/semantic_introspection/failed.spec");
 my ($index) = capture_index(
  source => $source,
  logical_name => 'failed.spec',
  ceiling => 'span',
 );
 my $actual = materialize_sources($index->_static_projection);
 my $wanted = materialize_sources($expected{failed});
 delete $wanted->{id};
 delete $wanted->{fixture};
 is_deeply($actual, $wanted, 'failed rule intent, unknown-rule diagnostic, decision, explanation, and source evidence are exact');
};

subtest 'unrelated failures retain only supported diagnostic evidence' => sub {
 my $nested_escape = <<'SPEC';
Top::
 /x/ -> Child { return(call(Child)) }
Child::
 I {
 tx = recognition_checkpoint()
 matched = recognize_once(tx, call(Leaf))
 recognition_rollback(tx)
 return(tx)
 }
 /never/
Leaf::
 /c/
SPEC
 my @failures = (
  {
   source => $nested_escape,
   code => 'recognition_token_escape',
   message => 'Recognition transaction policy rejected the compiled rule table',
   rule_id => 'rule:Child',
  },
  {
   source => "Top::AND\n Child[second]\nChild:\n /a/\n second=/b/\n",
   code => 'bare_edge_index_requires_action',
   message => "Indexed bare edge in AND rule 'Top' requires explicit action ownership",
   rule_id => 'rule:Top',
   excerpt => 'Child[second]',
  },
  {
   source => "Top::\n /x/ -> Missing { return(1) }\n",
   code => 'compilation_failed',
   message => 'Final descriptor assembly failed',
   rule_id => 'rule:Top',
  },
  {
   source => '',
   code => 'no_rules_defined',
   message => 'Spec file must define at least one rule',
  },
 );
 for my $failure (@failures) {
  subtest $failure->{code} => sub {
   my ($index, undef, $stderr) = capture_index(
    source => $failure->{source}, logical_name => 'failure.spec', ceiling => 'text',
   );
   my $projection = materialize_sources($index->_static_projection);
   my ($diagnostic) = grep { $_->{kind} eq 'diagnostic' } @{$projection->{records}};
   my @rule_ids = defined($failure->{rule_id}) ? ($failure->{rule_id}) : ();

   is($projection->{snapshot}{state}, 'failed_compilation', 'compilation failed');
   is($diagnostic->{facts}{code}, $failure->{code}, 'retains the diagnostic code');
   is($diagnostic->{facts}{message}, $failure->{message}, 'retains the diagnostic message');
   is_deeply($diagnostic->{facts}{fields}, @rule_ids ? { rule_id => $rule_ids[0] } : {},
    'diagnostic names only a known failing rule');
   is($diagnostic->{source} && $diagnostic->{source}{excerpt}, $failure->{excerpt},
    'retains the exact diagnostic excerpt when available');
   is_deeply([map { $_->{id} } grep { $_->{kind} eq 'rule' } @{$projection->{records}}],
    \@rule_ids, 'retains the authored rule for the failure');
   is_deeply([map { $_->{to_id} } grep { $_->{kind} eq 'diagnoses' } @{$projection->{relations}}],
    \@rule_ids, 'diagnoses an authored rule only when its identity is known');
   is_deeply([grep { $_->{kind} =~ /\A(?:decision|explanation_step|generated_artifact)\z/ } @{$projection->{records}}],
    [], 'has no dependency explanation or generated artifact for this failure');
   is($stderr, '', 'emits no projection warning');
  };
 }
};

subtest 'projection copies are immutable and contain no host compiler objects' => sub {
 my $source = read_bytes("$Bin/../capability_conformance/semantic_introspection/graph.spec");
 my ($index) = capture_index(
  source => $source,
  logical_name => 'graph.spec',
  ceiling => 'text',
 );
 my $first = $index->_static_projection;
 $first->{records}[0]{facts}{definition_order}[0] = 'rule:Injected';
 $first->{source_refs}{'source_ref:rule:Top'}{logical_name} = '/tmp/private.spec';
 my $second = $index->_static_projection;
 is($second->{records}[0]{facts}{definition_order}[0], 'rule:Top', 'record mutation cannot alter retained static state');
 is($second->{source_refs}{'source_ref:rule:Top'}{logical_name}, 'graph.spec', 'source mutation cannot inject a path');
 ok(eval { $JSON->encode($second); 1 }, 'the complete private projection is canonical-JSON encodable');
 unlike($JSON->encode($second), qr/(?:CODE|Regexp|SCALAR)\(0x[0-9a-f]+\)/i, 'no coderef, compiled regex, or object identity crosses the boundary');
 ok($index->can('capabilities') && $index->can('query'), 'public capabilities/query are supplied by the later query leaf');
};

done_testing;
