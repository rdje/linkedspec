---
id: lua-native-readme-and-action-ast-reading
title: Lua native and ActionIR reading identifies formatter crash and documentation drift
answers:
  - what did Lua startup reading group two cover
  - which PUC Lua version was measured during September twelve reading
  - do unversioned Lua wrapper passes establish PUC 5.4 conformance
  - where did the September twelve Lua native module load wait occur
  - which task owns the Lua runtime and header version mismatch with policy
  - why can malformed native regex patterns crash PUC Lua 5.5.1
  - how do Lua regex compile errors preserve the PCRE2 byte offset and message
  - why did the old Lua README diagnostic example produce zero events
  - how can an embedded Lua caller verify and capture a diagnostic event
  - where is the September twelve Lua crash report retained
date: 2026-09-12
status: group two read; native diagnostics repaired and independently verified on both supported hosts
tags: [lua, native, actionir, reading, toolchain, diagnostics, macos]
evidence: "LUA-STARTUP-READING.1.2 reads 1500 fragments /54,321 bytes from clean af2ca27ed4a9bea0d4141121153240ced9e2eb3b. The README is now fully read; all sources remain baseline-identical. Actual PUC process and pkg-config identity are 5.5.1, while policy requires 5.4.8; .2.2 owns restoration and matching identity enforcement. Samples locate native import waits inside dyld dlopen/mapSegments/fcntl. After import, the exact README diagnostic assertion fails on both measured runtimes; native invalid-pattern formatting loses detail on LuaJIT and crashes PUC 5.5.1. All four probe outcomes are consumed; .2.3/.2.4 own concrete repair and verification."
reverify:
  - "Run the exact group-two scope and safe README diagnostic recipes below through repository-managed wrappers."
  - "bash tools/project_data_run.sh lua -v"
  - "bash tools/project_data_run.sh luajit -v"
  - "bash tools/project_data_run.sh pkg-config --modversion lua luajit"
  - "bash tools/run_python_project_data.sh tools/check_executable_aggregate_selector_sources.py"
  - "perl tools/check_native_spec_resolution_contract.pl"
  - "bash tools/run_python_project_data.sh tools/check_mcp_implementation_admission.py"
  - "With the declared Lua pair configured, run bash tools/run_lua_project_data.sh puc lua/test/native_regex_diagnostics_test.lua and repeat for luajit."
---

# Exact physical reading

Activation is `af2ca27ed4a9bea0d4141121153240ced9e2eb3b`; source baseline remains
`baeb984e36a94a15951cd23d4c52def5064cdaca`. Every byte in the following eight ranges
was read. The thirteen untruncated viewing windows were README 946–1125,
1126–1260, 1261–1377; each command and the filesystem/system C file in full;
regex C 1–150, 151–233; ActionIR AST 1–185, 186–371; call names 1–120, 121–239.
The remaining call-name suffix belongs to .1.3 and has no reading credit here.

| Path | Inclusive LF lines | Bytes | SHA-256 |
| --- | --- | ---: | --- |
| `lua/README.md` | 946–1377 | 21462 | `75f017ded20443b53f055384629ff2553b8ac908dfc8706dfb273d93578bd5a0` |
| `lua/bin/corpus_runner.lua` | 1–17 | 680 | `a229736e8d6d653e870eaa1d1cca374df98a37d2b49f8e60722ddec4cd0981ba` |
| `lua/bin/linkedspec-lua` | 1–31 | 1308 | `2b04a57dd599122334db130523f88fd013ab13d6ca144e5fc54c67a658c9e796` |
| `lua/native/filesystem_native.c` | 1–92 | 2741 | `947965d5847f1f8441eade4d4e6e35836639edbff51bcd96c4f8024cd4c32a67` |
| `lua/native/mcp_system.c` | 1–85 | 2569 | `ed9fa3e71bd71cfcbe994312ae4fa1c43da03765d0efdf3a1998db57e1130c7e` |
| `lua/native/regex_pcre2.c` | 1–233 | 7513 | `120a7a96c4b1618b7862f2a3de009c12cdb68ebece26689e4350e263a4386e0a` |
| `lua/src/linkedspec/action_ast.lua` | 1–371 | 12084 | `5900fa7f3bb883a7bb3d5c987e840945edea97155e257257e8103f3a832668d5` |
| `lua/src/linkedspec/action_call_names.lua` | 1–239 | 5964 | `1dd980f1bf3d78652e35d333ca52c8f651eec504afffdda56e453757ead657bc` |

The group totals 1,500 fragments /54,321 bytes, with frozen ordered range digest
`edbc6d329884611882069b9d24de3a8f4eae4764b9f8f66306fab982cef67934`.
Together with .1.1 this physically covers 2,445 fragments /119,853 bytes and
finishes seven files; action_call_names.lua remains partial.

# Comprehension and canonical owners

The README suffix explains registry-first staged user functions, copied invocation
frames, exact outward descriptor variants and generated v2 modules over the ordinary
runtime. It distinguishes byte cursor positions from Unicode projections, immutable
match registers, opt-in diagnostic sinks and copied four-kind values. A second
obsolete current 176/177 statement appears at lines 1136–1137, and lines
1333–1334 still describe admitted callable syntax as future backlog; .2.1
already owns this documentation mechanism and its correction/independent review.

The two command files are thin adapters. The corpus entrypoint derives its module
path from its own script location; the primary additionally obtains native cwd,
forms an absolute script origin, passes explicit cwd/repository/display identity,
and emits the returned stdout/stderr/exit tuple. These are separate CLI contracts.

The filesystem binding rejects empty/NUL paths, reports stat-based file/non-regular/
missing/error classes, and grows its cwd buffer from 256 bytes through 1 MiB while freeing
failed allocations. The MCP system binding supplies exactly 32 strong OS-random
bytes and monotonic milliseconds bounded to the shared exact integer range, with
no weak entropy or wall-clock fallback. Both select platform/ABI seams explicitly.

The PCRE2 binding owns userdata lifetime, UTF/UCP/duplicate-name compilation,
anchored versus seeking byte offsets, full group slots, compact participating
captures/spans, named captures and an intended Lua error boundary with the confirmed formatter defect below. Unset full groups become empty
strings while compact groups omit them. Unicode positions and higher-level policy
remain in [[lua-runtime-matching-state]], not the C binding.

ActionIR constructors retain structural metatable identities for arguments, access,
write paths, receiver mutations, staged text plans, signatures and deferred bodies.
The removed-selector walker distinguishes expression/control families and skips
explicit inert callable bodies; [[lua-aggregate-selector-compile-rejection]] owns
whole-compiled/runtime admission. JSON projection unwraps positional arguments,
retains keyword name/value and emits the exact eight-field codeblock literal.
The read call-name prefix contains canonical helper/control families and numeric
symbol/word aliases; its remaining table and accessors are .1.3-owned.

Canonical retrieval preceded diagnosis: [[lua-actionir-ast-parser]],
[[lua-runtime-matching-state]], [[lua-native-spec-resolution]],
[[lua-diagnostic-output-events]], [[lua-aggregate-selector-compile-rejection]],
[[lua-toolchain-package-policy]] and [[macos-rust-first-launch-validation-latency]].

# Declared primary versus measured toolchain

The canonical policy declares PUC 5.4.8 primary plus LuaJIT 2.1. During .1.2, both
`lua -v` and `pkg-config --modversion lua` report 5.5.1; the sampled process loads
liblua.5.5.1. LuaJIT reports 2.1.1788460057. The inspected command paths, versioned
pkg-config names and installed system Lua locations contain no 5.4 alternative.
These are read-only OS/toolchain dependency observations; no global state is changed.

The mechanism is concrete: tools/run_lua_project_data.sh defaults its PUC command
to unversioned lua, while tools/build_lua_native.sh independently selects the
unversioned pkg-config lua package. Neither guards the declared target version
or matches an overridden executable to the selected headers. Current runtime and
headers agree with each other at 5.5.1, so this is policy/proof drift, not a reproduced
binary ABI crash. Earlier unversioned passing results did not record 5.4 identity
and cannot establish 5.4 conformance.

Lua .2.2/.2.2.1/.2.2.2 own declared-primary selection, mismatch checks and exact
conformance restoration after startup prerequisites. No implicit 5.5 target upgrade
is made. Reading coverage remains separate from supported-runtime admission.

# Native-loader observation

At 17:49:52+0200 on macOS 26.6.2 build 25G83, both one-second samples contained 890
samples ending in dyld __fcntl through dlopen, Loader::mapSegments and
SyscallDelegate::fcntl. PUC had 2,960 KiB footprint; LuaJIT 2,496 KiB. Both processes
had launched at 17:47:57 and remained inside require, before the probe body.
Read-only open-file inspection identifies the respective project-local
linkedspec_regex_pcre2.so as the library being mapped.

Reports are retained in .linkedspec-data/scratch/lua12:

- puc.sample.log: 17,665 bytes, SHA-256
  `63c2ce24f2a1255180553a03b5081e44f790e8ba81db33a488ebb874cc6d7b10`.
- luajit.sample.log: 12,242 bytes, SHA-256
  `661d67095ef4a959a0c62e6fdf5d5d6ec63a37fc72e261a7e788ef639d6e0c05`.

This locates a loader wait; it does not prove a kernel/policy cause or a parser
loop. Startup .81.1 retains controlled newer-OS loader diagnosis and conditional
repair. No trust setting, signature, provenance, source or reusable cache changes.
All four outcomes are consumed: original PUC exits 139 with the crash below;
original and host LuaJIT exit 0 with the same diagnostic observations; host PUC
is explicitly terminated (exit 143) after the first crash to avoid duplicating it.
The original PUC crash timestamp is 18:06:52 +0200, after a roughly 19-minute import
wait. Long import latency is separate from the later deterministic error-path crash.

The host PUC comparison at 18:06:49 +0200 likewise samples 890 stacks at the same
require/dlopen/mapSegments/fcntl boundary. Its report, puc-host.sample.log, is 17666 bytes
with SHA-256 `7a6b5ee625f2808503e1f7bbcec496bbbfa111dc0905dcb9b9ef05581ef11cf7`. The separate system-log
query for the project PCRE2 basename returned only its own invocation record; it
provides no causal event. A contemporaneous syspolicyd census showed 56.7% CPU,
which is correlation rather than proof that it owns this particular wait.

# Focused verification

The selector scanner passes zero positives /20 classified occurrences, native
resolution 14/9/4 cases pass and MCP admission remains 5/5 implementations,
6/6 runtimes with 141 rejected mutations. The executable observations below identify defects, not passing native-error
conformance. No fresh complete component or canonical gate is claimed.

# Historical invalid-pattern diagnostic failure

The exact probe first compiles `a` and verifies an anchored match ending at byte 1.
It then calls the raw C binding through `pcall` for `[`, `(` and `(?<`. Both LuaJIT
runs return `PCRE2 compile error at byte ?` for all three, losing the byte offset
and provider detail. PUC 5.5.1 crashes on the first invalid pattern, before printing
an error. A Lua-level `pcall` cannot catch this native memory fault.

`lua/native/regex_pcre2.c` lines 55 and 62 pass `%lu` to `luaL_error`. That API uses
Lua's limited formatter, which does not accept C length modifiers. In the normal
error branch, an unsigned-long offset argument precedes the provider string.
The exact Lua 5.5.1 formatter leaves the unknown `%l` unconsumed; its following
`%s` therefore consumes that numeric offset as a string pointer. Offset 1 reaches
`strlen(1)`. This is a source-supported causal explanation, not an ABI-mismatch
inference. Primary references: [Lua error API](https://www.lua.org/manual/5.5/manual.html#luaL_error),
[allowed formats](https://www.lua.org/manual/5.5/manual.html#lua_pushfstring), and
[exact 5.5.1 formatter source](https://www.lua.org/source/5.5/lobject.c.html#luaO_pushvfstring).

The copied crash report confirms PID 10570, SIGSEGV / EXC_BAD_ACCESS, with register
x0 equal to 1 and stack `_platform_strlen` → `luaO_pushvfstring` →
`lua_pushvfstring` → `luaL_error` → `compile_regex`. The unsupported conversion
also affects the fallback format. The published
[5.4.9 formatter source](https://www.lua.org/source/5.4/lobject.c.html#luaO_pushvfstring)
rejects an unknown format; this is a source comparison, not execution of the
unavailable declared 5.4.8 runtime. No 5.4 crash or conformance result is claimed.

Lua .2.3.1 owns safe offset/provider formatting and raw/public valid/invalid
controls; .2.3.2 owns independent supported-runtime verification. Preserve wide
byte offsets without passing unsupported modifiers to Lua. Source repair follows
startup prerequisites and .2.2 primary identity restoration. Do not rerun the
known crashing raw-PUC probe merely to reconfirm this evidence.

The OS generated the unique `lua-2026-09-12-180652.ips` report in its diagnostic
report directory. Under the same-volume policy, it was copied to
`.linkedspec-data/scratch/lua12/puc-crash.ips`, byte-compared, parsed and used there,
then the exact old file was deleted. Identity was checked against PID 10570,
process name and project PCRE2 module before deletion. The matching-PID old-report
census is zero and no corresponding core dump exists. The retained report is
8,845 bytes, SHA-256 `517ef658a5041b584eebc92cbe1c165793bab23210a41cf22b07bcf6032c6b9e`.
No shared diagnostic history was deleted; paths were derived at runtime.

# Native regex error reporting on the supported hosts

Lua `.2.3.1` formats the PCRE2 offset with C99 `snprintf` before calling
`luaL_error`. The decimal buffer holds a full `PCRE2_SIZE` value. The usual
branch passes the offset and provider text as strings. The fallback passes
the provider's integer code and the same formatted offset. Lua's error
formatter receives only supported conversions.

`lua/test/native_regex_diagnostics_test.lua` uses explicit byte offsets and
provider messages for distinct invalid patterns, including `é(` at byte 3.
The LuaJIT preimage loses both fields on the native and public routes, while
the valid match controls pass. The repaired C source passes on PUC Lua 5.4.8
and LuaJIT. The public error keeps its type, stage, zero-based alternative
index and original pattern. Native and public matching still preserve Unicode
byte spans and captures after errors in the same process. The test is also
called by the existing typed regex failure group in `lua/test/run.lua`.

The focused dependent groups are `lua/test/run.lua` lines 5091–5215 and
6818–6975, with the existing prelude (1–44) and final four TAP lines. They
cover matching dialect, captures, typed input boundaries, `matches`, `split`
and substitution. Use the matching runtime recipe in
[[lua-staged-diagnostic-hard-caps]] and run through `tools/run_lua_project_data.sh`.
The original 5.5.1 event remains historical. The complete dual-ABI gate under
`.2.2.2` passes the previously excluded matching groups on the declared pair.

Independent `.2.3.2` verification builds from committed `b6996a107e0d5a07ced10f3846100300e4472391`
and compares the binding's version with `pcre2test -version`. Both identify
PCRE2 10.48. The provider gives the offsets and text for the input set:

```sh
printf '%s\n' '/[/utf' '' '/(/utf' '' '/(?</utf' '' '/é(/utf' '' |
  bash tools/project_data_run.sh pcre2test -8 -q
```

For each pattern, catch `linkedspec_regex_pcre2.compile(pattern)` and
`linkedspec.compile_runtime_regex_alternation({ "z", pattern })` with `pcall`
on PUC 5.4.8 and LuaJIT through `tools/run_lua_project_data.sh`. Compare the
raw and public message suffixes to the provider's offset and text. The typed
error also retains `regex_compile`, alternative `1`, and the original pattern.
After these failures, both routes capture `é` at bytes `[0, 2)` in `éz`.
The declared ordinary CLI rejects each invalid pattern in `Top::` with status 1,
empty stdout and a parser failure on stderr. The corresponding `/x/` control
returns `"ok"` on input `x`. These are bounded matching and CLI checks on the
supported hosts. Full conformance and the parent milestone stay under `.2.2.2`.

# README diagnostic example: missing source operation

The exact consecutive README engine and sink blocks execute a child whose only
body operation returns `child`. Neither block calls a diagnostic helper. On both
measured runtimes the result remains `child`, events is empty and line 1208's
`RuntimeDiagnosticOutputEvent` assertion fails. A controlled source substitution
adding only `say("diagnostic")` before that return yields exactly one event:
helper_name `say`, rule_label `Child`, message `diagnostic` plus LF; the result is
unchanged. This identifies a missing documentation precondition, not a broken sink.
The historical recipe below repeats the mismatch on the restored PUC 5.4.8
pair and LuaJIT 2.1.1788460057 at `1c40f079536fe0c80b5b4fc611bd2401eb508c85`.
Lua .2.4.1 gives the example its own diagnostic-producing engine. Both parses
return `child` and the sink receives exactly one event with the fields above.
The mdBook includes that exact snippet from the README. Lua .2.4.2 independently
matches the current anchor to the bytes from implementation `3c2399293`.
The historical assertion fails on PUC 5.4.8 and LuaJIT 2.1.1788460057; the
corrected example exits successfully with empty stdout and stderr on both.
The original and corrected inputs are available through the recipes below.

The original combined probe is retained at
`.linkedspec-data/scratch/lua12/readme-native-probe.lua` (SHA-256
`1a10b8fd9b6ab715ba0667f6061c9c3c258b35eb9af6c26c84a823311fa4a617`).
Its trailing raw invalid-regex loop is the known crash reproducer. The following
self-contained recipe reconstructs only the safe README diagnostic comparison
from exact source blocks, excluding that loop. It fails closed if the old example
changes; after repair, use the new owning verification instead.

```bash
bash tools/project_data_run.sh python3 - <<'LUA_README_DIAGNOSTIC'
from pathlib import Path
import re
from subprocess import check_output
readme=check_output(['git','show','1c40f079536fe0c80b5b4fc611bd2401eb508c85:lua/README.md'],text=True)
def block_after(marker):
    tail=readme.split(marker,1)[1]
    return re.search(r'```lua\n(.*?)\n```',tail,re.S)[1]
engine=block_after('Execute compiled rules directly in the host process:')
sink=block_after('Diagnostic helpers are opt-in at the embedding boundary:')
assertion='assert(linkedspec.interpreter.node_type(events[1]) == "RuntimeDiagnosticOutputEvent")'
assert sink.count(assertion)==1
sink=sink.replace(assertion,'local ok = pcall(function() '+assertion+' end)\nassert(not ok and #events == 0 and result.value == "child")')
positive='''
local changed, edits = source:gsub('return%("child"%)', 'say("diagnostic"); return("child")')
assert(edits == 1)
local emitted = {}
local e = linkedspec.runtime_engine(linkedspec.compile_spec(linkedspec.parse_spec(changed)))
local r = linkedspec.runtime_parse(e, "ab", {diagnostic_sink=function(v) emitted[#emitted+1]=v end})
assert(r.value == "child" and #emitted == 1)
assert(linkedspec.interpreter.node_type(emitted[1]) == "RuntimeDiagnosticOutputEvent")
assert(emitted[1].helper_name == "say" and emitted[1].rule_label == "Child")
assert(emitted[1].message == "diagnostic\\n")
print("PASS exact old README failure and one-operation positive diagnostic control")
'''
out=Path('.linkedspec-data/scratch/lua12/readme-diagnostic-only.lua')
out.parent.mkdir(parents=True,exist_ok=True)
out.write_text('local linkedspec = require("linkedspec")\n'+engine+'\n'+sink+'\n'+positive)
LUA_README_DIAGNOSTIC
bash tools/run_lua_project_data.sh puc .linkedspec-data/scratch/lua12/readme-diagnostic-only.lua
bash tools/run_lua_project_data.sh luajit .linkedspec-data/scratch/lua12/readme-diagnostic-only.lua
```

These commands may still encounter the separately measured OS import wait.
Record executable and pkg-config identities with every replay; an unversioned
PUC invocation does not establish declared 5.4 conformance.

# Run the corrected Lua README diagnostic example

Select PUC 5.4.8 and LuaJIT with the matching development packages as described
in [[lua-staged-diagnostic-hard-caps]]. Execute the exact shared snippet and
check both streams. The first call supplies no sink. The second records the
event in memory while preserving the same returned value and structural output.

```bash
bash tools/project_data_run.sh python3 - <<'LUA_DIAGNOSTIC_EXAMPLE'
from pathlib import Path
import subprocess

readme = Path("lua/README.md").read_text()
start = "-- ANCHOR: lua-native-diagnostic-sink\n"
end = "-- ANCHOR_END: lua-native-diagnostic-sink\n"
assert readme.count(start) == readme.count(end) == 1
snippet = readme.split(start, 1)[1].split(end, 1)[0]
assert snippet.endswith("\n")
for host in ("puc", "luajit"):
    run = subprocess.run(
        ["bash", "tools/run_lua_project_data.sh", host, "-"],
        input=snippet, text=True, capture_output=True,
    )
    assert (run.returncode, run.stdout, run.stderr) == (0, "", ""), (host, run)
    print(f"{host}: README assertions pass with empty stdout and stderr")
LUA_DIAGNOSTIC_EXAMPLE
```

# Exact scope replay

Use the independent LUA_READING_COVERAGE recipe in
[[lua-startup-reading-coverage]] to reconstruct every owned range against current
source and the frozen baseline; .1.2 must remain 1,500 fragments /54,321 bytes with
the digest above. Hashes verify scope and never substitute for physical reading.

# Exact closed .1.2 verification field

```text
  Verification: Lua .1.2 reads eight exact ranges in thirteen windows: 1,500 fragments /54,321 bytes; cumulative 2/51, 2,445 fragments /119,853 bytes. All 99 Lua sources remain baseline-identical. Selector 0/20, native resolution 14/9/4 and MCP 141 pass. Exact README diagnostic failure and positive control reproduce on measured PUC 5.5.1 and LuaJIT; unsupported native error formatting loses LuaJIT detail and crashes PUC 5.5.1 with a source-attributed stack. .2.2-.2.4 own primary identity, native error safety and executable teaching; .2.1 retains stale guidance and startup .81.1 owns loader diagnosis. All probes are consumed; no declared 5.4 conformance or repair completion is claimed. Next .1.3; startup prerequisites and ADR0118 remain. Independent reconstruction passes all 99 sources/51 groups/149 ranges. Preservation retains 1,373 prior source/card/decision/history files, 2,429 unchanged task nodes, all 51 prior Known headings and exact history suffixes; exactly nine pending repair nodes are added. Knowledge is 1,088 facts/8,753 keys; memory 60 lines, histories 440/375 lines, public book and all 20 pressure surfaces pass. Normal hooks govern landing.
```

# Exact closed .1.2 physical reading field

```text
  Physical reading: All eight scoped ranges read in thirteen untruncated windows; 1,500 LF fragments /54,321 bytes; frozen range digest unchanged. README and seven cumulative files finish; the call-name suffix remains .1.3-owned. Exact scope and comprehension are in docs/knowledge/lua-native-readme-and-action-ast-reading.md.
```

# Exact closed .1.2 findings field

```text
  Findings: .2.1 extends existing stale guidance ownership; .2.2 owns primary identity, .2.3 native error formatting and .2.4 the missing diagnostic operation. Startup .81.1 retains the related OS loader observation. Exact cause, measured runtime scope, public limitations and replay live in the new Knowledge card.
```

# Exact closed .2.3 evidence field

```text
  Evidence: .1.2 raw valid-match control succeeds, then LuaJIT loses offset/provider detail for [, ( and (?<; PUC 5.5.1 crashes on [. regex_pcre2.c lines 55/62 pass unsupported %lu to luaL_error. Exact 5.5.1 formatter source leaves its numeric argument unconsumed, so the following %s reads offset 1 as a pointer. The captured stack confirms strlen(1) through luaO_pushvfstring/lua_pushvfstring/luaL_error/compile_regex. No declared 5.4 execution or crash is claimed; full cause and official references are in lua-native-readme-and-action-ast-reading.
```

# Exact closed .2.2 acceptance field

```text
  Acceptance: Establish a repository-local or explicitly documented read-only 5.4 runtime/development pair, bind and validate both identities before building, reject mismatch with precise diagnostics, and rerun required conformance on 5.4 plus LuaJIT. The measured .1.2 PUC process is 5.5.1; earlier unversioned passes did not record a 5.4 runtime identity and cannot establish it. Source reading itself grants no conformance admission.
```

# Exact closed .2.3 acceptance field

```text
  Acceptance: Locate the failure with an exact native stack and valid/malformed controls; preserve meaningful offset/provider detail through supported Lua error formatting and high-level typed wrappers; prove malformed caller patterns cannot crash supported runtimes. Keep observed 5.5 behavior distinct from declared 5.4 proof.
```

# Exact closed .2.3.1 acceptance field

```text
  Acceptance: Keep a failing control for the actual defective formatter/crash mechanism, preserve byte offsets and provider text for distinct invalid patterns, retain valid match/capture behavior and verify safe Lua errors through native plus public matching paths on declared PUC 5.4 and LuaJIT.
```

# Exact closed .2.3.2 acceptance field

```text
  Acceptance: Reproduce the original malformed-pattern cases through raw and public entrypoints without process failure, verify exact useful diagnostics and valid controls on both supported runtimes, preserve scope-qualified 5.5 observations and run the applicable component/admission proof before closeout.
```

# Exact closed .2.4.1 acceptance field

```text
  Acceptance: Use an explicit say/print operation in the demonstrated source or provide a complete dedicated engine. Assert exact typed event fields, stable parse value and quiet no-sink behavior; validate the exact documented bytes on both supported runtimes without mutating the runtime to satisfy an incorrect example.
```

# Exact closed .1.2 scope field

```text
  Scope: `lua/README.md` lines 946-1377; `lua/bin/corpus_runner.lua` lines 1-17; `lua/bin/linkedspec-lua` lines 1-31; `lua/native/filesystem_native.c` lines 1-92; `lua/native/mcp_system.c` lines 1-85; `lua/native/regex_pcre2.c` lines 1-233; `lua/src/linkedspec/action_ast.lua` lines 1-371; `lua/src/linkedspec/action_call_names.lua` lines 1-239
```
