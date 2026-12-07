---
id: julia-mcp-pattern-terminal-newline-gap
title: Julia MCP schema patterns validate complete handles and source digests
answers:
  - does Julia MCP reject a handle with a trailing newline
  - why does Julia return handle unavailable instead of invalid params for a malformed MCP handle
  - do Julia MCP handle and digest patterns use complete matching
  - which repair owns Julia MCP pattern terminal newline handling
date: 2026-12-07
status: verified-focused
tags: [julia, mcp, schema, patterns, validation, startup]
evidence: "JULIA-STARTUP-READING.2.4.1; four RED/224 passing assertions before repair at e963c389d, then 75 binding, 153 decoded and 170 stdio assertions pass. Neutral wire contract, binding byte freshness and admission pass."
reverify: "bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT = pwd(); include(\"julia/test/mcp_contract_julia_binding_test.jl\"); include(\"julia/test/mcp_server_julia_dispatch_test.jl\")'"
---

# Complete handle and source digest validation

Julia `.2.4.1` uses absolute start/end regex boundaries for its two frozen
schema patterns. An otherwise valid handle ending in LF now receives
JSON-RPC `-32602` before lookup in both decoded tools. A reference with a
malformed digest fails the schema check. Valid handle alphabet and length,
64 lowercase hexadecimal digest digits and a null source digest are covered.
The URI scheme prefix check and the original binding bytes pass their checks.

The four baseline failures distinguish both direct validators plus the decoded
capabilities and query tools. Additional controls cover CRLF, embedded LF,
extra ASCII and Unicode. Existing strict-stdio cases still pass, and `.2.4.2`
owns broader malformed-input wire recurrence. Shared metadata-error ordering
stays under startup `.36`.

## Tracked binding follow-up

`git ls-files -- julia/src/mcp/McpContract.jl` still lists the generated Julia
binding. The check-only `tools/generate_julia_mcp_contract.py` confirms the file
is fully derived from the canonical MCP inputs. The package currently includes
it at load time, so moving it out of Git requires a clean-checkout build to
materialize it into ignored project-local storage before the runtime loads.
`TYPE-REFERENCE-BOOK.1.2.23.4.45.3.6` owns this candidate, its producer and consumer
inventory, and bounded migration under the parent artifact task's deferred schedule.

## Historical baseline from `.1.10`

Activation: `9431f6c8aeac4b95933c3683b5fa77bf5054acb0`.
`julia/src/mcp/McpContractRuntime.jl:6-7` defines dollar-anchored handle/digest expressions;
its string validator at 227 dispatches them through `occursin` at 238/240. Those matches
accept the otherwise valid string before one final LF. The independent neutral schema
runtime at `tools/check_mcp_semantic_transport_contract.py:380` uses `re.fullmatch`
and rejects that suffix. Perl's schema runtime also adds absolute start/end boundaries.

The host validator at `julia/src/mcp/McpServer.jl:564` separately checks exact handle length, so it
rejects the malformed string. Public tool dispatch at 355 relies on the schema validator
before lookup and therefore returns `linkedspec_mcp_handle_unavailable` for this malformed
input; exact invalid syntax should produce JSON-RPC `-32602`. The decoded and stdio
routes produce equal complete responses. Both use an empty server and caller-owned IO.
The digest observation is a direct `sourceReference` schema result, not a demonstrated
native semantic producer emitting a malformed digest.

| Suffix after an otherwise valid value | Julia schema handle/digest | Host handle syntax | Neutral handle/digest |
| --- | --- | --- | --- |
| Empty | Accept | Accept | Accept |
| LF | Accept | Reject | Reject |
| CRLF | Reject | Reject | Reject |
| Extra ASCII character | Reject | Reject | Reject |

Repair `.2.4.1` owns complete matching and RED/GREEN controls; `.2.4.2` owns public
route recurrence and exact claims. Startup `.3/.4/.5` remain prerequisites. The six
competing metadata errors are separately owned by startup `.36`; no new duplicate
precedence owner is created. Existing Julia MCP suites pass 53/145/170 (368 assertions),
which preserves their finite evidence without closing this uncovered boundary.

# Historical native and public reproduction

These assertions lock the observed defect for diagnosis, not desired repaired behavior.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JULIA_MCP_PATTERN_PROBE'
using LinkedSpecJulia, JSON3, Test
const auth=UInt8[0x61]
@testset "MCP trailing newline pattern diagnostic" begin
 server=McpServer()
 for (suffix,pattern_ok,expected) in [("",true,"unavailable"),("\n",true,"unavailable"),("\r\n",false,"invalid"),("X",false,"invalid")]
  handle=repeat("A",43)*suffix
  @test LinkedSpecJulia._mcp_validate_named("handle",handle)==pattern_ok
  @test LinkedSpecJulia._mcp_valid_handle(handle)==isempty(suffix)
  req=LinkedSpecJulia._mcp_frame("capabilities_call_request");req["params"]["arguments"]["handle"]=handle
  result=dispatch_mcp(server,req,auth)
  category=haskey(result,"error") ? "invalid" : "unavailable"
  @test category==expected
  wire=McpServer();out=IOBuffer()
  serve_mcp_stdio!(wire,IOBuffer(JSON3.write(req)*"\n"),out,auth)
  @test JSON3.read(String(take!(out)),Dict{String,Any})==result
  println(JSON3.write(Dict("suffix"=>suffix,"schema"=>pattern_ok,"host"=>LinkedSpecJulia._mcp_valid_handle(handle),"result"=>result)))
 end
 shutdown_mcp!(server)
 for (suffix,expected) in [("",true),("\n",true),("\r\n",false),("x",false)]
  source=Dict{String,Any}("content_digest"=>"sha256:"*repeat("a",64)*suffix,"excerpt"=>nothing,"logical_name"=>nothing,"provenance_ids"=>Any[],"source_id"=>nothing,"span"=>nothing)
  @test LinkedSpecJulia._mcp_validate_named("sourceReference",source)==expected
 end
end
JULIA_MCP_PATTERN_PROBE
```

# Independent frozen-validator comparison

```bash
bash tools/project_data_run.sh python3 - <<'PY_MCP_PATTERN_NEUTRAL'
import sys,json
from pathlib import Path
sys.path.insert(0,'tools')
from check_mcp_semantic_transport_contract import SchemaRuntime
schema=json.loads(Path('capability_conformance/mcp_semantic_transport/schema.json').read_text())
runtime=SchemaRuntime(schema)
for suffix in ['', '\n', '\r\n', 'X']:
 handle='A'*43+suffix
 source={'content_digest':'sha256:'+'a'*64+suffix,'excerpt':None,'logical_name':None,'provenance_ids':[],'source_id':None,'span':None}
 actual=[runtime.matches(handle,schema['$defs']['handle']),runtime.matches(source,schema['$defs']['sourceReference'])]
 assert actual==[not suffix,not suffix]
 print(json.dumps({'suffix':suffix,'neutral_handle':actual[0],'neutral_source_reference':actual[1]}))
print('PASS eight exact neutral pattern outcomes')
PY_MCP_PATTERN_NEUTRAL
```
