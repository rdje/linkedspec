---
id: julia-function-projection-metadata-gaps
title: Julia projection enforces numeric and source metadata; admission and regex-balance repairs remain
answers:
  - can Julia native typed AST integer overflow escape as InexactError
  - does Julia from_json bound integers before Int conversion
  - can Julia function projection accept boolean version or arity fields
  - does Julia validate projected function payload versions
  - does Julia validate function line spans against source text
  - can caller supplied function nodes retain false line numbers through execution
  - why does a compact Julia lifecycle regex brace fail validation
  - which tasks own Julia function projection metadata and lifecycle balance repairs
date: 2026-11-25
status: numeric/version and source-coordinate repairs focused passing; broader2.22.3 and balance2.21.3 remain pending
tags: [julia, startup, function-projection, validation, source-spans, regex]
evidence: "Historical .1.32 intake: UnicodeRuleLabel823-872, UserFunctionDefinitionShell1-810, Validator1-640; existing2536/selection1/diagnostic118 pass. Current numeric/source repairs .2.22.1/.2 pass focused checks; broader .2.22.3 and distinct balance .2.21.3 remain pending."
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia -e 'include(\"julia/test/function_projection_numeric_metadata_test.jl\")'"
---

## November25 focused numeric/version repair

JULIA-STARTUP-READING.2.22.1 checks decoded integer types and representability
before conversion in `julia/src/spec/UserFunctionDefinitionShell.jl`.
`_ufd_int_field` excludes booleans, retains existing non-negative-integer errors
for invalid types/negative values, and gives a typed range error above `typemax(Int)`.
Its eleven call sites cover outer definition version/arity, both sidecar versions,
staged arity, four span components and signature version/minimum arity. Both
function-body sidecars require version1. Fixed/final definitions retain version1;
variadic definitions retain version2 with a version1 signature and null maximum.
Error-node line conversion is separately guarded; unusable metadata retains the
existing node-position `SpecParseException` fallback instead of a host conversion
error. Valid finite error lines and existing final-codeblock union diagnostics remain.

`julia/test/function_projection_numeric_metadata_test.jl` passes1918 assertions
unchanged after its corrected oracle fails599 / passes1319 against the exact
committed preimage `c026b28b50750bec6dc71812ab64ba319de941c3`. The replay wrapper
restores and hash-checks the candidate source in `finally`; no restoration remains
pending. Earlier draft counts are superseded: initial setup mistook JSON3's decoded
Float64 for native UInt64; the draft oracle omitted the parse-error formatter prefix,
then expected rejection of JSON-decoded integer1 and the wrong final-union message.
These harness assumptions were corrected and the actual preimage rerun before
accepting GREEN. No product behavior was weakened to satisfy those expectations.

The final test distinguishes native dictionaries from actual JSON reconstruction,
compares quiet/traced projection and staged-entry errors, verifies trace decisions
and unchanged inputs, exercises every interpreted span integer, native UInt64/BigInt
range failures, the representable upper boundary, and exclusive-null maximum arity.
Six coherent zero/one-fixed-parameter source families retain ordinary parsing,
body staging, native/reconstructed compilation and runtime output. Native1.0 is
rejected; JSON3 currently decodes1.0 to integer1, which is validated as an integer.
Fractional1.5 remains a decoded floating rejection control. This API consumes
objects, not raw JSON token spelling.

The function projection now rejects malformed job integers earlier with
`UserFunctionDefinitionException`; the separate generic AST decoder retains its
existing `SpecAstException` domain and separately owned overflow limitation below.
Provenance records and source-derived line/coordinate agreement remain2.22.2-owned;
this leaf audits and guards fields interpreted by the current projection. Broader
serialized/generated/emitted/MCP/counterpart admission remains2.22.3, coordinated
with runner/source-view successor2.23.2. The historical intake/recipes below remain
unchanged and describe their recorded predecessor, not the repaired current state.

Direct projection27/source-parser7/staged-registry39/descriptor28/frontend-trace28
pass129 assertions plus selection1. Variadic55/callable482/prior identifier546
add1083, for1213 directly affected assertions and3131 with the new1918. Both neutral
contracts and whole-node/card/contract/intake preservation with4 corruption controls pass.
The generic AST source is byte-identical to activation; no new canonical or broad
carrier proof is claimed.

## Historical September11 intake

## Exact reading and comprehension

The three ranges contain1,500 physical fragments /54,143 baseline-identical bytes,
ordered SHA-2568141dca93ba8508087a5aeb72fa2fca3bafbc3147f5fe7448cc7be322259e3b1.
Raw range digests are Unicode suffix4bf7bb19bd10dd485ce2f3baed0d4ddfcdb09a69ad79a9df695c641548c9ce92
(1500 bytes), shellb70c9512ec9997db7f1af3cf37fc7ce166d3d0eb493e3d880676665ac09d38dd
(30553), and validator3340938ba1cf8709c4e0c22c1c35514bd0a314d06a833dfadad01f04b33e1831
(22090). Seven untruncated windows finish the classifier and function projection;
validator edge-structure work after640 remains unread. Cumulative32/52 groups,
46,425 lines /1,612,089 bytes and41 complete files are reading evidence only.

The classifier rejects out-of-range integers before host conversion, binary-searches
the pinned range table, validates every scalar without normalization, and splits
prefixes on Julia character boundaries. Projection consumes executable-grammar nodes,
normalizes nested output shapes and trace scopes, distinguishes fixed-v1,
variadic-v2 and final-codeblock-v1 metadata, copies sidecars, validates matching
scalar text, rejects overlapping spans and strips one non-newline scalar to one
space. It preserves CR/LF and scalar coordinates rather than UTF-8 byte lengths.
Paths and job IDs are normalized to the actual function index before rule parsing.

The validator's traced and untraced paths have the same check order. This prefix
covers portable diagnostics, complete rule-label roles, duplicate labels and slots,
function namespaces/signatures/reserved parameters, retained raw syntax, lifecycle
balance and gap-directive eligibility. Registry validation still rejects duplicate
or reserved parameters that the shell projection alone does not reject.

## Confirmed metadata gaps — .2.22.1/.2/.3

Use the spec-defined parser's real node for the one-line `fn one(value)` source,
round-trip it through JSON and change only the indicated metadata:

- Definition `version: true` and, separately, `arity: true` are accepted. The helper
  at UserFunctionDefinitionShell752-759 admits Julia Bool through Integer and
  converts it to1; version dispatch at182 sees a normal fixed-v1 definition.
- Payload `version: 99`, or a missing payload version, is retained and accepted.
  `_validate_body_payload` at349 checks kind/name/signature/text/span but no version.
- Setting definition/body/payload/job line spans to99 succeeds for a line1 function.
  `_validate_span_text`573-584 verifies scalar text, while `_ufd_span_field`600-616
  checks positive ordered lines without deriving them from the source. Payload
  provenance still says line1, exposing additional unchecked disagreement.

All five malformed cases reach body staging, compilation and runtime output `ok`.
The clean node does too. Seven rejecting comparisons retain exact errors and input
immutability: boolean arity in every sidecar (downstream SpecAstException), changed
body text, body outside definition, unmatched job line coordinates, wrong parser,
negative version and v2 metadata carrying fixed-v1 fields. The boolean sidecar
rejection does not make the accepted outer boolean fields valid.

Metadata .2.22.1 owns exact numeric types/versions and conversion boundaries;
.2.22.2 owns source-derived coordinates and provenance audit; .2.22.3 owns supported
carriers, counterpart audit and public/canonical closure. These probes do not claim
semantic-index, CLI/MCP, emitted or independent counterpart outcomes. Ordinary
source parsing emits the clean metadata; the measured defect is the public
caller-supplied neutral-node projection boundary.

## Distinct downstream regex balance — .2.21.3

`Top:: I.return(matches("{", /{/))` retains its entire action code before
validation. The `}` and `[{]` regex twins do likewise. All three reject at the
`balanced_lifecycle_blocks` trace check, with identical quiet/traced errors.
Validator424 calls the quote-only `_brace_depth_delta`437-460, which counts the
regex brace as structure. This mechanism is independent of outer collection
truncation in [[julia-spec-lexical-boundary-defects]].

Plain regex, balanced brace class, quoted brace and closed braced lifecycle
comparisons execute correctly; the genuinely unclosed brace comparison rejects.
Julia .2.21.3 repairs this validator, while .2.21.1 retains outer collection and
.2.21.2 requires both before recurrence closure. Shared startup .54.3 retains
cross-backend coordination. Do not infer general regex acceptance from a balanced
brace class passing a delimiter-only counter.

## Exact diagnostic replay

Thirteen metadata controls pass73 assertions: five limitations and eight comparisons.
Eight lifecycle controls pass39: three limitations and five comparisons. Six
classifier boundary assertions bring the independent diagnostic total to118.
No source repair or whole-component signoff is claimed.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JULIA_GROUP32_DIAGNOSTIC'
using LinkedSpecJulia, JSON3, Test

function group32_capture(f)
    try
        return (value=f(), error=nothing)
    catch error
        return (value=nothing, error=error)
    end
end

const group32_source = "fn one(value) { return(value) }\nTop::\n /x/ -> Top { return(one(\"ok\")) }\n"
const group32_base = only(parse_user_function_definition_asts(group32_source))
function group32_node(name)
    node = JSON3.read(JSON3.write(group32_base), Dict{String,Any})
    if name == "bool_version"
        node["version"] = true
    elseif name == "bool_outer_arity"
        node["arity"] = true
    elseif name == "payload_version"
        node["body_payload"]["version"] = 99
    elseif name == "missing_payload_version"
        delete!(node["body_payload"], "version")
    elseif name == "false_lines"
        for span in [node["source_span"], node["body_span"],
                     node["body_payload"]["source_span"], node["body_parse_job"]["source_span"]]
            span["line_start"] = 99
            span["line_end"] = 99
        end
    elseif name == "all_bool_arity"
        node["arity"] = true
        node["body_payload"]["arity"] = true
        node["body_parse_job"]["arity"] = true
    elseif name == "text_mismatch"
        node["body_source"] = "return(\"drift\")"
    elseif name == "outside_body"
        node["source_span"]["end"] = 0
        node["source_text"] = ""
    elseif name == "job_line_mismatch"
        node["body_parse_job"]["source_span"]["line_start"] = 99
        node["body_parse_job"]["source_span"]["line_end"] = 99
    elseif name == "bad_parser"
        node["body_parse_job"]["parser_spec_id"] = "other.spec"
    elseif name == "negative_version"
        node["version"] = -1
    elseif name == "version_two_without_signature"
        node["version"] = 2
    end
    return node
end

@testset "group32 projected metadata: five limitations and eight comparisons" begin
    accepted = ["clean", "bool_version", "bool_outer_arity", "payload_version",
                "missing_payload_version", "false_lines"]
    for name in accepted
        node = group32_node(name)
        saved = deepcopy(node)
        parsed = parse_spec_with_staged_user_function_definition_asts(group32_source, [node])
        definition = only(parsed.functions)
        @test node == saved
        @test definition.body_ast !== nothing
        @test definition.arity == 1
        @test definition.body_source == " return(value) "
        @test definition.source_span.line_start == (name == "false_lines" ? 99 : 1)
        @test definition.body_span.line_end == (name == "false_lines" ? 99 : 1)
        @test definition.body_payload["parent_ast_path"] == ["functions", "0", "body_source"]
        compiled = compile_spec(parsed)
        @test runtime_execute(LinkedSpecRuntimeEngine(compiled), "x").value == "ok"
        if name == "payload_version"
            @test definition.body_payload["version"] == 99
        elseif name == "missing_payload_version"
            @test !haskey(definition.body_payload, "version")
        elseif name == "false_lines"
            @test definition.body_payload["provenance"][1]["source_span"]["line_start"] == 1
            @test definition.body_parse_job.source_span.line_start == 99
        end
    end
    rejected = [
        ("all_bool_arity", SpecAstException, "arity must be an integer"),
        ("text_mismatch", UserFunctionDefinitionException, "body_source does not match its source span"),
        ("outside_body", UserFunctionDefinitionException, "body span is outside source span"),
        ("job_line_mismatch", UserFunctionDefinitionException, "body_parse_job source_span does not match body_span"),
        ("bad_parser", UserFunctionDefinitionException, "parser_spec_id must be actionir-body.spec"),
        ("negative_version", UserFunctionDefinitionException, "must be a non-negative integer"),
        ("version_two_without_signature", UserFunctionDefinitionException, "version 2 must store arity only in signature"),
    ]
    for (name, kind, message) in rejected
        node = group32_node(name)
        saved = deepcopy(node)
        result = group32_capture(() -> parse_spec_with_staged_user_function_definition_asts(group32_source, [node]))
        @test result.error isa kind
        @test occursin(message, sprint(showerror, result.error))
        @test node == saved
    end
end

@testset "group32 lifecycle balance: three limitations and five comparisons" begin
    cases = [
        ("compact_open", "return(matches(\"{\", /{/))", true),
        ("compact_close", "return(matches(\"}\", /}/))", true),
        ("compact_class", "return(matches(\"{\", /[{]/))", true),
        ("plain_regex", "return(matches(\"x\", /x/))", false),
        ("balanced_class", "return(matches(\"{\", /[{}]/))", false),
        ("quoted_brace", "return(\"{\")", false),
    ]
    for (name, code, rejected) in cases
        parsed = parse_spec("Top:: I." * code)
        @test length(top_rule(parsed).body) == 1
        @test only(top_rule(parsed).body).kind.code == code
        trace = LinkedSpecTraceEmitter(trace_config_enabled(LinkedSpecTraceDebug); stdout_io=IOBuffer())
        quiet = group32_capture(() -> validate_spec(parsed))
        traced = group32_capture(() -> validate_spec(parsed; trace=trace))
        @test typeof(quiet.error) == typeof(traced.error)
        if rejected
            @test quiet.error isa SpecValidationException
            @test sprint(showerror, quiet.error) == sprint(showerror, traced.error)
            @test occursin("unbalanced braces", sprint(showerror, quiet.error))
            @test any(event.topic == "julia_frontend:validate_spec:balanced_lifecycle_blocks" &&
                      occursin("taken=0", event.details) for event in trace_events(trace))
        else
            @test quiet.error === nothing
            @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(parsed)), "").value ==
                  (name == "quoted_brace" ? "{" : true)
        end
    end
    complete = parse_spec("Top:: I { return(\"ok\") }")
    @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(complete)), "").value == "ok"
    incomplete = parse_spec("Top:: I { return(\"ok\")")
    result = group32_capture(() -> compile_spec(incomplete))
    @test result.error isa SpecValidationException
    @test occursin("unbalanced braces", sprint(showerror, result.error))
end

@testset "group32 Unicode classifier integer and exact prefix boundaries" begin
    @test !LinkedSpecJulia.is_rule_label_codepoint(big(-1))
    @test !LinkedSpecJulia.is_rule_label_codepoint(big(2)^100)
    @test LinkedSpecJulia.is_rule_label_codepoint(big(0x30))
    @test !LinkedSpecJulia.is_rule_label_codepoint(0xd800)
    prefix = LinkedSpecJulia.take_rule_label_prefix("T·öp!suffix")
    @test prefix.label == "T·öp"
    @test prefix.remainder == "!suffix"
end
JULIA_GROUP32_DIAGNOSTIC
```

## Existing focused proof

Existing original testsets pass325 assertions (registry39, frontend trace28,
parser185, validator23, projection27, spec-driven parser7, AST16); exact testset
selection adds1 separately. Classifier1674, variadic55 and callable-codeblock482
(125 invocation/118 final normalization/239 construction) bring existing proof
to2536. Neutral signatures pass3 definitions/9 calls/7 invalid definitions.
Loading helper definitions and running full consumers grants no later source credit.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JULIA_GROUP32_EXISTING'
using LinkedSpecJulia, JSON3, Test
const REPO_ROOT=pwd()
const CORPUS_ROOT=joinpath(REPO_ROOT,"rust/linkedspec-runtime/tests/corpus")
const selected=Set(["Spec parser","Spec validation","Spec AST JSON contract","User function definition shell projection","Spec-driven user function definition parser","Staged function-body parser registry","Frontend compiler and staged trace coverage"])
const seen=Set{String}()
for expression in Meta.parseall(read("julia/test/runtests.jl",String)).args
 expression isa Expr || continue
 if expression.head==:function
  Core.eval(Main,expression)
 elseif expression.head==:macrocall && expression.args[1]==Symbol("@testset") && expression.args[3] in selected
  Core.eval(Main,expression);push!(seen,expression.args[3])
 end
end
@test seen==selected
include("julia/test/unicode_rule_label_classifier_test.jl")
include("julia/test/variadic_user_function_contract_test.jl")
include("julia/test/callable_codeblock_literal_contract_test.jl")
JULIA_GROUP32_EXISTING
bash tools/run_python_project_data.sh tools/check_callable_signature_contract.py
```

Related: [[julia-user-function-definition-projection]], [[julia-frontend-validation]],
[[julia-unicode-rule-label-preflight]], [[julia-staged-function-body-registry]].

## Original .2.22 parent intake retained at activation

Verbatim from clean c026b28b50750bec6dc71812ab64ba319de941c3:

```text
  Evidence: UserFunctionDefinitionShell752-759 accepts Bool as Integer; payload validation omits version; span validation checks scalar text and positive line ordering without deriving lines. Native projection/staging/compile/runtime accept true definition version, payload version99 and source/body line99 for a line1 function.
```

## Owned generic typed-AST integer overflow — .2.28

The .2.22.1 downstream audit confirms a separate native dictionary boundary:
`from_json(SourceSpan, Dict("line_start" => typemax(UInt64), "line_end" => 1))`
throws `InexactError` at `_ast_int`; a real grammar-produced `body_parse_job`
whose `version` is changed to the same UInt64 value does likewise at
`_ast_optional_int` through `from_json(StagedParseJob, job)`. Both helpers in
`julia/src/spec/Ast.jl` exclude booleans but convert before checking host range.
A caller receives a host conversion error instead of `SpecAstException`.

Actual JSON3 reconstruction decodes that oversized integer token as Float64;
both decoded controls already reject with their existing typed integer diagnostic.
These observations distinguish native dictionary overflow from decoded JSON type
rejection; no general claim of lexical integer-token preservation is made.

JULIA-STARTUP-READING.2.28 owns the generic helper audit, range rejection, stable
typed diagnostics and normal-carrier regression, priority P2 after source-coordinate
repair2.22.2. The current projection repair checks its own domain before reaching
these helpers; generic AST behavior remains unchanged here. Reproduce the required
case with the one-line public call above. For the optional case, obtain the real
job using `only(parse_user_function_definition_asts(source))["body_parse_job"]`,
change only `version`, then call `from_json(StagedParseJob, job)`; `source` is
`fn one(value) { return(value) }\nTop::\n /x/\n`. Use the managed Julia wrapper.

## Focused replay producers

Run the current regression through the front-matter command. The following retained
producer reruns its corrected oracle against the actual committed preimage and
restores the current source byte-for-byte, including on a failed test. Run only
with ownership of this source and one available Julia memory slot; it must not
race another writer. Outputs stay ignored. The observed predecessor is599 RED /
1319 passing controls; the identical corrected test then passes1918 on the repair.

```python JULIA_METADATA_PREIMAGE_RED
from pathlib import Path
import os, subprocess, hashlib, json
base="c026b28b50750bec6dc71812ab64ba319de941c3"
source=Path("julia/src/spec/UserFunctionDefinitionShell.jl")
candidate=source.read_bytes()
data=Path(".linkedspec-data")
backup=data/("julia-metadata-source-"+hashlib.sha256(candidate).hexdigest()+".jl")
if not backup.exists():
    with backup.open("xb") as stream:
        stream.write(candidate); stream.flush(); os.fsync(stream.fileno())
assert backup.read_bytes()==candidate
recovery=data/"julia-metadata-replay-recovery.json"
assert not recovery.exists() or not json.loads(recovery.read_text())["restoration_pending"]
preimage=subprocess.check_output(["git","show",base+":"+str(source)])
state={"source":str(source),"backup":str(backup),
       "candidate_sha256":hashlib.sha256(candidate).hexdigest(),
       "preimage_sha256":hashlib.sha256(preimage).hexdigest(),"restoration_pending":True}
def save_recovery():
    temporary=recovery.with_suffix(".tmp")
    with temporary.open("w") as stream:
        json.dump(state,stream,indent=2); stream.flush(); os.fsync(stream.fileno())
    os.replace(temporary,recovery)
save_recovery()
env=os.environ.copy()
env.update(JULIA_NUM_THREADS="1",OPENBLAS_NUM_THREADS="1",JULIA_NUM_PRECOMPILE_TASKS="1")
try:
    assert source.read_bytes()==candidate,"source changed before replay"
    source.write_bytes(preimage)
    with open(".linkedspec-data/julia-metadata-replayed-red.log","wb") as output:
        result=subprocess.run(["bash","tools/run_julia_project_data.sh","--project=julia","-e",
            'include("julia/test/function_projection_numeric_metadata_test.jl")'],
            env=env,stdout=output,stderr=subprocess.STDOUT)
finally:
    assert source.read_bytes()==preimage,"concurrent source change; preserve it"
    assert hashlib.sha256(backup.read_bytes()).hexdigest()==state["candidate_sha256"]
    source.write_bytes(backup.read_bytes())
    assert source.read_bytes()==candidate
    state["restoration_pending"]=False
    save_recovery()
assert result.returncode==1
JULIA_METADATA_PREIMAGE_RED
```

The persisted backup and atomic recovery record precede source replacement. If a
session dies, inspect `.linkedspec-data/julia-metadata-replay-recovery.json` before
rerunning: verify the backup hash and the absence of a live replay job, then restore
when the source matches the recorded preimage. Preserve a different source as an
intervening edit and resolve that owned conflict. Retain the backup until restoration
is verified. The first commit attempt was superseded143 with unchanged HEAD and no
residual owned process groups to bring this retained producer up to the actual run's
persisted-backup behavior; production source and passing test identities are unchanged.

The direct producer below retains the existing test groups and derives includes
from the repository root, so it also works from an ignored script directory.
In the observed execution the first five groups and selection passed, then the
initial runner's relative includes failed before the last three files. Only those
unreached files were rerun with the corrected root-derived paths; the earlier
passing groups were retained. This is focused compatibility, not full CI.

```julia JULIA_METADATA_DIRECT
using LinkedSpecJulia, JSON3, Test
const REPO_ROOT=pwd()
const CORPUS_ROOT=joinpath(REPO_ROOT,"rust","linkedspec-runtime","tests","corpus")
const DESCRIPTOR_CONTRACT=JSON3.read(read("capability_conformance/outward_descriptor_contract.json",String),Dict{String,Any})
const selected=Set(["User function definition shell projection","Spec-driven user function definition parser","Staged function-body parser registry","Staged function descriptor shape through runtime","Frontend compiler and staged trace coverage"])
const seen=Set{String}()
for expression in Meta.parseall(read("julia/test/runtests.jl",String)).args
 expression isa Expr || continue
 if expression.head==:function
  Core.eval(Main,expression)
 elseif expression.head==:macrocall && expression.args[1]==Symbol("@testset") && expression.args[3] in selected
  Core.eval(Main,expression);push!(seen,expression.args[3])
 end
end
@test seen==selected
include(joinpath(REPO_ROOT,"julia","test","variadic_user_function_contract_test.jl"))
include(joinpath(REPO_ROOT,"julia","test","callable_codeblock_literal_contract_test.jl"))
include(joinpath(REPO_ROOT,"julia","test","complete_identifier_validation_test.jl"))
JULIA_METADATA_DIRECT
```

Run this producer using one worker through
`bash tools/run_julia_project_data.sh --project=julia <ignored-script.jl>`, then
`bash tools/run_python_project_data.sh tools/check_callable_signature_contract.py`
and `bash tools/run_python_project_data.sh tools/check_callable_codeblock_contract.py`.
The narrow field/node/card preservation producer is retained in
`docs/knowledge/inter-match-gap-julia-implementation-plan.md`,
`JULIA_METADATA_HEADROOM`.

## Original Lua counterpart intake retained for parent capacity

Verbatim from the clean activation; no fresh Lua audit or repair closure:

```text
  Lua counterpart intake .1.29: LUA-STARTUP-READING.2.31 confirms missing/99/false/null payload versions and mutually false line99 spans survive native staging/compile/runtime. Lua correctly rejects boolean outer version/arity. Coordinate metadata closure without recounting original Julia measurements or claiming fresh Julia execution; exact evidence: docs/knowledge/lua-function-projection-reading-and-boundary-gaps.md.
```

The disposable recovery-producer fixture is retained alongside this leaf's
preservation instrument in `docs/knowledge/inter-match-gap-julia-implementation-plan.md`,
`JULIA_METADATA_RECOVERY_CHECK`.

## November25 source-coordinate repair

JULIA-STARTUP-READING.2.22.2 derives exact scalar endpoint lines and validates the
singleton body source-slice provenance. Frozen692 moves267 RED/425 healthy to
GREEN; direct3131 and neutral contracts pass. Current mechanism, source identities,
normal discovery and preservation producer:
[[julia-function-projection-source-coordinates]]. Original intake above remains
historical; broader2.22.3 and generic-AST2.28 remain separate.
