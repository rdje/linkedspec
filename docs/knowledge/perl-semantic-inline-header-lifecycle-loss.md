---
id: perl-semantic-inline-header-lifecycle-loss
title: "Perl semantic source scanning drops explicit lifecycle blocks placed after a rule header"
answers:
  - "why is an inline I lifecycle block absent from Perl semantic introspection"
  - "does moving an I block to the next line change semantic lifecycle records"
  - "which task fixes semantic rule-header tail loss"
  - "why does a Perl action edge point to a preceding lifecycle line"
date: 2026-09-06
status: braced, fluent, and marker-only lifecycle sources use Perl bootstrap token ranges
tags: [perl, semantic-introspection, lifecycle, source-scanning, startup-reading]
evidence: "SESSION-STARTUP-READING.3.2.42 preserves forward .3.2.44 diagnostic evidence: four public Get/query controls and two outward descriptor controls at unchanged baseline baeb984e. SemanticStaticProjection.pm 483–493/568–611/676–700 directly explains the omitted member."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/semantic_index_perl_static_projection.t t/semantic_index_perl_query.t t/standalone_lifecycle_block_perl_contract.t"
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/semantic_index_perl_static_projection.t t/semantic_index_perl_calls_projection.t"
  - "Run the managed public matrix below. Compare explicit I forms separately from the bare-block controls."
---

## December 10 repairs and census

Startup .43.1 passes an explicit lifecycle header tail through the existing
member scanner. Seven inline markers compile and acquire matching lifecycle
records. A CRLF fixture with a UTF-8 prefix confirms exact multiline source
ranges and the order of consecutive `I` members. All 40 new assertions
pass after eight RED.

Dart, Julia, PUC Lua, LuaJIT and the cached Rust runtime produced
`lifecycle:rule:Top:I:0` for all four spellings below. The Rust probe reused
the runtime library from the rule-call checkpoint; the lifecycle projection
source matches the current tree. At .43.1, both bare forms still omit
their records. ADR 0094 gives them an implicit `I` role and preserves the
exact authored braces.

The line-based projection also omits braced members after a mode or
regex, merges two inline `I` blocks, and includes a trailing comment in
the member span. A direct bootstrap parse of those compiled sources
returns every block separately and stops each source at its closing brace.
Startup .43.2 carries those parser ranges to the semantic index through
an optional compilation output alongside the existing regex token ranges.
The projector assigns `I` occurrences in authored order and exposes the
original brace bytes. Edge, function and callable blocks retain their
prior owners.

## Fluent and marker-only follow-up

`Top:: I.return(7)` and `Top::` followed by ` I` and ` /x/` both compile
and yield successful `rule` plus `lifecycle` list queries. Perl lists
only `rule:Top` before .43.3. Dart, Julia, both Lua ABIs and cached Rust
also list `lifecycle:rule:Top:I:0`. Startup .43.3 gives the optional
source capture all four lifecycle handlers' parsed boundaries, including
attached clauses and marker-only positions. The public tests verify all
seven fluent markers and distinguish `I`'s unknown shape from
`I.return(7)`'s number shape.

## Adjacent action edge provenance

List `edge` and `lifecycle` records with source detail `text` for this
compiled Perl specification.

```spec
Top::
 I.return(7)
 /x/ -> Child { return(1) }
Child: /x/
```

Before .43.4 the edge record `edge:rule:Top:0` used excerpt `I.return(7)`.
Replacing the fluent with standalone `I` moved the edge excerpt to `I`.
An explicit `I { return(7) }` or an empty line gives the actual edge
excerpt `/x/ -> Child { return(1) }`. `SemanticStaticProjection::_edge_fields`
classifies the fluent and marker-only text as a bare target, and
`_compiled_components` pairs those false candidates with the compiled
edge by position. Broken excerpts misidentify the edge in review and
source-linked tools.

Startup .43.4 blanks parser-owned lifecycle spans in the edge scanner's
view while retaining their character offsets. Adjacent edges and their
action calls keep their original source ranges. The public query verifies
indexed, bare and blind edges, same-line fluent adjacency, and arrows in
lifecycle text or a trailing comment. The book example returns the full
action edge excerpt and its nested `cat` call source.

## Historical baseline

An explicit `I` block on the same physical line as its rule header executes successfully but is absent
from the public semantic query. Moving that same block onto the following line preserves execution and
adds the expected lifecycle record.

| Authored form | Public parser result | Explicit lifecycle records |
| --- | --- | --- |
| `Top:: I { return(7) }` | 7 | none |
| `Top::`, then `I { return(7) }` on the next line | 7 | `lifecycle:rule:Top:I:0` |
| Header-inline bare `{ return(7) }` | 7 | none |
| Following-line bare `{ return(7) }` | 7 | none |

All four Get contexts remain error-free and all four public list queries succeed. The multiline I record
has marker I, number value shape, and source bytes 7–22 for the exact fixture. The bare controls do not
establish that a synthetic explicit I marker should be invented.

Two additional descriptor-return controls have identical outward metadata: default or/seek family,
no action or blind edges, and no regex slots. Their entries contain dependency_refs, handler, and meta;
they do not expose lifecycle body fields. The evidence therefore does not claim that outward descriptors
themselves contain an omitted lifecycle record. See [[outward-descriptor-is-not-semantic-wire-model]].

`_parse_header` returns a tail, but `_scan_source` records the entire trimmed header line and immediately
continues to the next line. It never feeds that tail into member capture. Lifecycle construction then
uses only captured members, so the inline I block cannot appear. The public rule source span also covers
the whole inline line (0–21) instead of the multiline header's 0–5; exact intended header/member span
boundaries belong to the repair audit.

The existing static projection suite deep-compares five fixture groups/controls, including the
missing-dependency failure and clone/privacy boundaries. Its five top-level tests pass in the preceding
canonical run. Those fixtures do not prove this inline/multiline equivalence.

[[SESSION-STARTUP-READING]] `.43` owns the lifecycle projection and its
source authority. The empty-function call gate remains under `.22`, and
the fabricated failure explanation under `.23`.

## Reverify

```sh
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl -MLinkedSpec -MJSON::PP - <<'PERL'
use strict;use warnings;
LinkedSpec::configure_trace(level=>'none');
my $json=JSON::PP->new->canonical;
for my $case (
 ['inline_I',"Top:: I { return(7) }\n"],
 ['multiline_I',"Top::\n I { return(7) }\n"],
 ['inline_bare',"Top:: { return(7) }\n"],
 ['multiline_bare',"Top::\n { return(7) }\n"],
) {
 my($name,$source)=@$case;my %context;
 my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%context);
 die "$name construction" unless ref($parser) eq 'CODE' && !$context{last_error};
 my $input='x';my $value=$parser->(\$input);
 die "$name invocation" if $context{last_error};
 my $index=LinkedSpec::semantic_index(\$source,logical_name=>'inline-control.spec',source_detail_ceiling=>'text');
 my $response=$index->query({
  contract=>'linkedspec-semantic-query-v1',operation=>'list',subjects=>[],record_kinds=>[],relation_kinds=>[],direction=>'outgoing',
  page=>{after_id=>undef,limit=>100},budget=>{max_records=>1000,max_relations=>2000,max_depth=>4},
  source=>{detail=>'span',include_content_digest=>JSON::PP::false},
 });
 die "$name query" unless $response->{ok};
 my @records=map {{id=>$_->{id},kind=>$_->{kind},facts=>$_->{facts},source=>$_->{source}}}
  grep {$_->{kind} eq 'rule'||$_->{kind}=~/lifecycle/} @{$response->{records}};
 print $json->encode({case=>$name,result=>$value,context_error=>$context{last_error},records=>\@records}),"\n";
}
PERL
```
