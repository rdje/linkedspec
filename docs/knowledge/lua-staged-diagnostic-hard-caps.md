---
id: lua-staged-diagnostic-hard-caps
title: Lua staged diagnostic hard-cap native repair and controlled target runtime
answers:
  - "which task owns the Lua hard diagnostic cap implementation"
  - "how can the Lua native diagnostic repair run on the declared 5.4 runtime"
  - "does a local Lua 5.4 pair close the default toolchain selection defect"
date: 2026-11-24
status: native repair epoch preserved; shared carrier proof in staged-diagnostic-carrier-adoption
tags: [lua, staged-parsing, diagnostics, resource-budgets]
evidence: "LUA-STARTUP-READING.2.26.2: frozen57 cases pass410 assertions per host after31 RED/26 healthy; existing native339 pass after336 pass/2 fail on338. Original11 per host and syntax pass. Full adoption remains pending."
reverify: "Use the pinned local runtime recipe below and the focused native commands added by this leaf. Full default-toolchain and carrier/canonical proof remain separately owned."
---

# Controlled primary runtime for the native repair

The declared primary target remains PUC Lua5.4.8. The startup census still finds
only unversioned5.5.1, matching5.5 headers, and LuaJIT2.1.1788460057. That is a
concrete barrier to supported-primary focused proof, not a reason to change its
expectations. A pinned repository-local5.4.8 runtime/header pair unblocks this
native repair through the existing command and pkg-config environment overrides.
Default runtime/header identity guards and full conformance remain Lua2.2-owned;
this focused setup does not close that infrastructure task or certify all Lua.

The [official source/checksum list](https://www.lua.org/ftp/) publishes the5.4.8
archive SHA-256 below. Use that pinned release rather than upgrading the target.
All downloads, extracted dependency sources and build products stay ignored on
the repository volume. The installed compiler, macOS SDK, system readline and
PCRE2/pkg-config inputs are necessary read-only toolchain dependencies. No global
installation or other Git repository is changed.

From the repository root, for a fresh local toolchain destination:

```sh
set -e
task_lua_root=.linkedspec-data/toolchains/puc-lua-5.4.8
mkdir -p "$task_lua_root/pkgconfig"
curl --fail --location --proto '=https' --tlsv1.2 --max-time 60 \
  --output "$task_lua_root/lua-5.4.8.tar.gz" \
  https://www.lua.org/ftp/lua-5.4.8.tar.gz
python3 - <<'LUA54_ARCHIVE'
from pathlib import Path
import hashlib,tarfile
p=Path('.linkedspec-data/toolchains/puc-lua-5.4.8/lua-5.4.8.tar.gz')
assert hashlib.sha256(p.read_bytes()).hexdigest()==\
    '4f18ddae154e793e46eeab727c59ef1c0c0c2b744e7b94219710d76f530629ae'
assert not (p.parent/'lua-5.4.8').exists()
with tarfile.open(p) as archive:
    assert all(n=='lua-5.4.8' or n.startswith('lua-5.4.8/') for n in archive.getnames())
    assert all(not m.issym() and not m.islnk() for m in archive.getmembers())
    archive.extractall(p.parent,filter='data')
LUA54_ARCHIVE
task_developer=$(xcode-select -p)
make -C "$task_lua_root/lua-5.4.8" -j1 macosx \
  "CC=$task_developer/usr/bin/clang -isysroot $task_developer/SDKs/MacOSX.sdk" \
  MYCFLAGS=-fPIC
cat > "$task_lua_root/pkgconfig/lua.pc" <<'LUA54_PKG'
includedir=${pcfiledir}/../lua-5.4.8/src

Name: Lua
Description: Explicit repository-local PUC Lua 5.4.8 headers for focused checks
Version: 5.4.8
Cflags: -I${includedir}
Libs:
LUA54_PKG
```

For each primary focused command, derive both paths from the current root:

```sh
task_lua_root="$PWD/.linkedspec-data/toolchains/puc-lua-5.4.8"
LINKEDSPEC_LUA_CMD="$task_lua_root/lua-5.4.8/src/lua" \
PKG_CONFIG_PATH="$task_lua_root/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}" \
  bash tools/run_lua_project_data.sh puc tools/probe_staged_diagnostic_bytes.lua \
  tests/fixtures/staged_diagnostic_byte_cases.json \
  capability_conformance/staged_ast_enrichment_contract.json
```

The local pair is verified as interpreter5.4.8, pkg-config5.4.8 and preprocessed
header `LUA_VERSION_NUM=504`/release8. The existing wrapper successfully loads all
three matching native modules (`linkedspec_regex_pcre2`, `linkedspec_filesystem_native`,
`linkedspec_mcp_system`). This is a controlled-pair check, not a default-selection guard.

The local pkg-config file uses `pcfiledir` rather than a persisted checkout path.
The wrapper's disposable native builder receives the selected5.4 headers and runs
the selected5.4 interpreter. LuaJIT continues through its existing explicit route.
The initial sandboxed download failed DNS resolution before receiving data; the
network-enabled retry downloaded the official archive and passed its exact hash.

# Native diagnostic authority

ADR0143 governs both entrypoints. One synchronous diagnostic budget table is
created per invocation, shared across prepared plans, siblings and recursive
depths. It is separate from recursive callback step/call/node authority; one-depth
callbacks retain their existing nonrecursive contexts and returned markers stay
inert. Recursive outcomes expose the same remaining-diagnostic resource field.

Central settlement charges the complete normalized/rebased record once before
policy retention. Prepared duplicate/target/collision/cache errors, result-path/
stitch errors, fatal static preflight and prepared entry/post resource checks
share that allowance. The exception boundary accepts only operations that have
not charged diagnostics. Explicit packed return counts preserve nil-leading and
multiple resource-check return values on both Lua5.4 and LuaJIT/Lua5.1 semantics.
No operation is retried. Already-charged failure-policy throws stay outside it.

The complete five-key fallback is remeasured before exact subtraction. If neither
record fits the effective entry/cumulative minimum, the existing native error
carries exactly `{"code":"staged_diagnostic_limit_exceeded","phase":"execute"}`.
Its61-byte JSON and fixed standard message fit the separate128-byte transport.
The terminal record is not charged again. No partial parent outcome escapes under
fail, keep_text or diagnostic_node. Zero initial grants still reject, while a
later successful child may complete after prior diagnostics spend the allowance.

Prepared cancellation/clock probes reproduced the same additional bypass as
Julia: invalid results at entry/post throw103/99-byte prepare-labelled records
under64 after a valid plan exists. The phase label grants no exemption. Eight
controls now terminate under64 while retaining the original fitting4096 errors,
callback counts and unchanged caller AST. This defect is repaired by this leaf.

# Focused proof and remaining work

The57 named cases include the original11 through both APIs, exact189/short188,
zero-remainder success/failure, entry narrowing, siblings/depths, all policies,
prepared collisions, static preflight, accented/four-byte text, growing lineage,
eight prepared-probe controls and four original ordinary/maximum call controls.
Each runtime moves31 RED/26 healthy cases to unchanged57 GREEN/410 assertions.
An initial test-only setup run used untagged expected JSON arrays and the harness
keep_text default for two call-denial oracles. Before semantic freeze, expected
arrays gained the codec's required explicit tags and the four call controls kept
their original fail policy. Production source and selected semantic expectations
were unchanged during setup correction; no input/oracle changed after valid RED.

The focused runner preserves the original consumer's definitions and native
scheduler span, closes its existing recursive scope before the carrier section,
and blanks the frontend/admission/carrier spans while preserving line positions.
All selection boundaries and the two summary strings must be unique. The
original338 assertions produce only the two intended RED failures; after repair,
the terminal record assertion also executes, yielding339 passing assertions per
host. The entire original consumer is preserved except its pre-RED selected
expectation migration. In particular, its64-byte grant, callback, payload span,
options and authority remain unchanged. Syntax-only checks include the complete
consumer and all three other changed Lua files on both runtimes.

The original11-row producer passes independently measured byte checks per host;
fitting189-byte fallbacks and1671-byte full records remain unchanged. These are
native focused checks, not fresh reconstructed/generated/emitted or public/full
canonical admission. New-test canonical registration and complete supported
carriers remain Lua2.26.3/shared2.17.3-owned. The broader default runtime/header
selection guard and full Lua conformance stay2.2-owned.

Use the primary environment above, substituting these two paths for the probe,
and the unchanged LuaJIT wrapper:

```sh
# Primary: same explicit LINKEDSPEC_LUA_CMD/PKG_CONFIG_PATH environment as above.
# Replace the probe and its two fixture arguments with one of these test paths:
#   lua/test/staged_diagnostic_byte_limits_test.lua
#   tools/run_lua_staged_native_checks.lua
bash tools/run_lua_project_data.sh luajit lua/test/staged_diagnostic_byte_limits_test.lua
bash tools/run_lua_project_data.sh luajit tools/run_lua_staged_native_checks.lua
```

Capture the original probe output per host to
`.linkedspec-data/lua-diagnostic-byte-original11-puc54.jsonl` and
`.linkedspec-data/lua-diagnostic-byte-original11-luajit.jsonl`. This independent
oracle checks full records without trusting runtime-reported sizes:

```python
# LUA_DIAGNOSTIC_HARD_CAP_FOCUSED
from pathlib import Path
import json
size=lambda value:len(json.dumps(value,ensure_ascii=False,sort_keys=True,
    separators=(',',':')).encode('utf-8'))
fixture=json.loads(Path('tests/fixtures/staged_diagnostic_byte_cases.json').read_text())
terminal={'code':'staged_diagnostic_limit_exceeded','phase':'execute'}
assert size(terminal)==61 and size(terminal)<=128
for host in ['puc54','luajit']:
    records=[json.loads(line) for line in Path(
        '.linkedspec-data/lua-diagnostic-byte-original11-'+host+'.jsonl').read_text().splitlines()]
    assert [r['id'] for r in records]==[r['id'] for r in fixture['cases']]
    for row,record in zip(fixture['cases'],records):
        maximum=row['caller_bytes']
        if maximum==0:
            assert record['callbacks']==0 and 'result' not in record
            assert record['error']['code']=='staged_registry_snapshot_invalid'
        elif maximum<256 or row.get('entry_bytes',maximum)<256:
            assert record['error']==terminal and 'result' not in record
            assert record['callbacks']==(2 if row['mode']=='lineage' else 1)
        else:
            assert record['callbacks']==row['markers'] and 'error' not in record
            sizes=list(map(size,record['result']['diagnostics']))
            assert sizes==([189] if maximum==256 else [1671]*row['markers'])
            remaining=maximum
            for length in sizes:
                assert length<=min(row.get('entry_bytes',maximum),remaining)
                remaining-=length
            assert record['result']['resources']['remaining_diagnostic_bytes']==remaining
print('PASS original11 on both Lua runtimes; independent UTF-8 bytes and exact remaining authority')
```

This source oracle preserves the whole existing consumer except the selected
expectation, with three distinguishing corruption controls:

```python
# LUA_DIAGNOSTIC_LEGACY_INPUTS
from pathlib import Path
import subprocess
name='lua/test/staged_ast_enrichment_contract_test.lua'
base=subprocess.check_output(['git','show',
    '76284d789b1eaa28d1322e041363b0825036ac21:'+name]).decode()
a=base.index('local truncated = staged_ast_enrichment.enrich_recursively(')
b=base.index('check_equal(truncated.diagnostics[1].code',a)
lines=base[a:b].splitlines(keepends=True)
call=lines[0].replace('local truncated = ','  return ',1)+''.join('  '+line for line in lines[1:])
old='''check_equal(truncated.diagnostics[1].code, "staged_diagnostic_truncated", "diagnostic truncation")
check_equal(truncated.resources.remaining_diagnostic_bytes, 0, "diagnostic bytes are cumulative")'''
new='''check_equal(exhausted_ok, false, "no complete diagnostic fits original64-byte grant")
check(staged_ast_enrichment.is_error(exhausted), "native terminal diagnostic error")
if staged_ast_enrichment.is_error(exhausted) then
  check_same_json(staged_ast_enrichment.to_json(exhausted), json.harray({
    code = "staged_diagnostic_limit_exceeded", phase = "execute",
  }), "exact terminal diagnostic record")
end'''
assert base.count(old)==1
expected=base[:a]+'local exhausted_ok, exhausted = capture(function()\n'+call+'end)\n'+base[b:]
expected=expected.replace(old,new,1)
current=Path(name).read_text()
assert current==expected
for old,new in [
    ('diagnostic_options.caller_ceilings.max_diagnostic_bytes = 64',
     'diagnostic_options.caller_ceilings.max_diagnostic_bytes = 4096'),
    ('detail = string.rep("x", 1024)','detail = string.rep("x", 1000)'),
    ('enrichment_marker("bad", 0, "replace_marker", nil, "keep_text")',
     'enrichment_marker("bad", 1, "replace_marker", nil, "keep_text")'),
]:
    assert old in current and current.replace(old,new,1)!=expected
print('PASS whole Lua legacy consumer except selected oracle;3 corruptions rejected')
```

Shared adoption update (2026-11-24): `docs/knowledge/staged-diagnostic-carrier-adoption.md` owns current neutral38/134/public130, normal624 and oracle/runtime falsification. Native source/oracle recipes above retain their captured commit epochs; current full-consumer source replay also applies the exact inventory-only migration enforced by `tools/check_staged_diagnostic_adoption_sources.py`. Canonical acceptance requires the shared candidate receipt.

# Exact closed .2.26.1 acceptance field

```text
  Acceptance: Map the adopted unit and too-small/exhausted behavior to Lua sentinel fields, stage-chain growth, sidecar copies and diagnostic-node settlement. Preserve the measured failure as historical evidence; do not silently exempt fallback bytes or change other backends here.
```

# Exact closed .2.26.2 acceptance field

```text
  Acceptance: Check the final retained representation and cumulative remainder before publication; handle tiny positive allowances and later exhausted siblings according to the shared contract. Preserve failure policies, source context and valid diagnostics without resetting authority.
```

# Exact closed .2.26.3 acceptance field

```text
  Acceptance: Measure compact UTF-8 bytes under all failure policies, nesting/stage chains and cumulative exhaustion; include cases where even the fallback cannot fit. Verify native/reconstructed/generated/emitted and recurring consumers, retain guarded maximum-call controls and update book/Knowledge after proof.
```
