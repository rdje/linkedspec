---
id: julia-function-projection-source-coordinates
title: Julia function projection validates exact scalar coordinates and body provenance
answers:
  - does Julia derive projected function line numbers from the original source
  - what do Julia function definition scalar offsets and exclusive end lines mean
  - how do LF CRLF lone CR Unicode and empty function bodies affect Julia source spans
  - can equal false Julia function spans bypass source validation
  - must Julia function body provenance identify the exact source slice
  - does Julia function projection accept identical body text from another source location
  - does Julia rebuild its scalar source index for each projected function
date: 2026-11-25
status: focused repair2.22.2 passing; supported-carrier admission2.22.3 remains deferred
tags: [julia, function-projection, source-spans, provenance, validation]
evidence: "Frozen692 assertions:267 RED/425 healthy on ad9a61c preimage, then692 GREEN. Direct3131, neutral callable contracts and exact narrative preservation pass. No performance or full-carrier claim."
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia -e 'include(\"julia/test/function_projection_source_coordinates_test.jl\")'"
---

## Source authority at the version-1 compatibility boundary

`julia/src/spec/UserFunctionDefinitionShell.jl` projects the neutral definitions
returned by `specs/user_function_definition.spec`. Offsets are zero-based Unicode
scalar counts, with an exclusive `end`; they are not UTF-8 bytes, Julia string
indices or grapheme counts. Both endpoint lines are one plus the number of LF
scalars before their respective offsets. CR remains an ordinary scalar. CRLF
advances one line, on LF; a lone CR does not advance a line. An empty interval
has equal endpoint offsets and lines, including at EOF.

Projection checks bounds and exact copied text before checking source-derived
lines, preserving the existing text/bounds diagnostics. It checks definition and
body spans independently. The body must remain within the definition; definition
intervals must remain disjoint. Existing payload/job equality checks now compare
against a body span independently established from the original source, so equal
false line records cannot establish authority.

For this dedicated function-body grammar, `body_payload.provenance` must contain
exactly one object with `kind: source_slice` and a `source_span` equal to the
validated body span, including all four offset/line fields. Missing, malformed,
multiple or wrong-kind entries fail. Identical text in an earlier comment is not
the same source slice. This validates the grammar's existing output; it does not
create version-2 source authority or change a serialized format. The generic
staged provenance model is not restricted to this function-body shape.

Invalid definitions raise `UserFunctionDefinitionException` before body staging.
Quiet/traced projection and staged-spec entrypoints agree on the exception class
and text; failed trace events retain `taken=0`. Caller-owned objects are unchanged.
Fixed-v1, variadic-v2 and final-codeblock-v1 definitions retain their signatures.

One private `_UserFunctionSourceIndex` is created lazily per projection containing
function nodes. It holds the source, scalar vector and sorted LF positions and is
also reused when stripping definitions. Endpoint lookup uses the LF index. The
zero-definition path returns the original source without constructing this index.
This is a code-structure fact, not a benchmark or a throughput/memory claim.

## Focused falsification and compatibility

The authored, normally discovered test is
`julia/test/function_projection_source_coordinates_test.jl`. Its independent
oracle builds offsets from authored fragments and counts LF scalars directly;
it does not call projection's index or line helpers. Nine positive fixtures cover
single-line, combining characters/emoji with LF, CRLF, lone CR, empty body,
variadic/final-codeblock signatures, EOF and identical body text in another
location. Native nodes and actual JSON3 round trips reach staged parsing,
SpecFile JSON reconstruction, compilation and runtime. Negative twins alter each
span individually, mutually agreeing lines, provenance shape/type/identity,
containment, copied text, bounds and overlapping definitions.

Before the production change, the frozen692 asserted267 failures and425 healthy
controls, with no test errors. The same test then passes692. The production
preimage is Git `ad9a61c0ace5b6b093afa4cb779ac7f6481bdfc7`, path
`julia/src/spec/UserFunctionDefinitionShell.jl`, SHA-256
`1f5a7cbb0b773846ea8951162cfa62a654c6dfb004e897fc2ebdcb40cfc342ff`.
The frozen test SHA-256 is
`f223e16834bb56d4af7abf87ac5e52d7c7439aee59cefee3daadf0e29ca320c6`.
RED was observed before editing production source. For a later preimage replay,
use the persisted-backup/atomic-recovery procedure retained as
`JULIA_METADATA_PREIMAGE_RED` in
`docs/knowledge/julia-function-projection-metadata-gaps.md`, changing the base,
test path and ignored journal/log/backup names to this leaf. Preserve its backup,
concurrent-edit guard and verified-restoration requirements.

Direct compatibility passes3131 assertions: five existing shell/staged/descriptor/
trace groups129, selection1, variadic55, callable482, identifiers546 and numeric
metadata1918. Add this leaf's692 for3823 focused assertions. Both neutral callable
contract checkers pass. These are focused tests; supported-carrier recurrence and
canonical/publication proof remain `JULIA-STARTUP-READING.2.22.3`-owned. Native
generic-AST integer bounds remain separately owned by `.2.28`.

For direct compatibility, use the root-derived `JULIA_METADATA_DIRECT` producer
in the primary metadata card, excluding its trailing bare boundary label, and
append:

```julia
include(joinpath(REPO_ROOT,"julia","test","function_projection_numeric_metadata_test.jl"))
```

Run it serially through `bash tools/run_julia_project_data.sh --project=julia
<ignored-script.jl>`. Also run
`bash tools/run_python_project_data.sh tools/check_callable_signature_contract.py`
and `bash tools/run_python_project_data.sh tools/check_callable_codeblock_contract.py`.
Outputs stay in ignored repository-derived storage. Check host RAM before Julia
and book jobs; this leaf used one Julia worker.

## Minimal closed-narrative routing guard

Only closed `.1.36` Comprehension/Knowledge move verbatim to
`docs/knowledge/julia-logical-helper-execution.md` for existing task capacity.
This producer verifies their exact lines, whole reconstructed old node, original
card body and every pre-existing Goal/Acceptance, then rejects three corruptions.
Extract the fence to an ignored script and run through
`bash tools/run_python_project_data.sh <ignored-script.py>`.

```python JULIA_FUNCTION_COORDINATES_PRESERVATION
from pathlib import Path
import re, subprocess
base='ad9a61c0ace5b6b093afa4cb779ac7f6481bdfc7'
task='docs/tasks/JULIA-STARTUP-READING.md'
home='docs/knowledge/julia-logical-helper-execution.md'
def original(path):
    return subprocess.check_output(['git','show',base+':'+path]).decode()
def nodes(text):
    return {m[1]:m[0] for m in re.finditer(r'^- ID: `([^`\n]+)`\n.*?(?=^- ID:|\Z)',text,re.M|re.S)}
before=nodes(original(task)); closed=before['JULIA-STARTUP-READING.1.36']
fields=[line for line in closed.splitlines() if line.startswith(('  Comprehension:','  Knowledge:'))]
assert len(fields)==2
pointers={field:field.split(':',1)[0]+': Verbatim .1.36 field: '+home+'.' for field in fields}
old_body=original(home).split('\n---\n',1)[1]
def verify(tree, card):
    current=nodes(tree); restored=current['JULIA-STARTUP-READING.1.36']
    for field,pointer in pointers.items():
        assert restored.splitlines().count(pointer)==1
        assert card.splitlines().count(field)==1
        restored=restored.replace(pointer,field,1)
    assert restored==closed and old_body in card
    for key,node in before.items():
        contract=lambda text:re.findall(r'^  (?:Goal|Acceptance):.*$',text,re.M)
        assert key in current and contract(current[key])==contract(node)
tree=Path(task).read_bytes().decode(); card=Path(home).read_bytes().decode()
verify(tree,card)
activation=next(line for line in closed.splitlines() if line.startswith('  Activation commit:'))
controls=[
    (tree,card.replace(fields[0],fields[0]+'BROKEN',1)),
    (tree.replace(pointers[fields[1]],pointers[fields[1]]+'BROKEN',1),card),
    (tree.replace(activation,activation+'BROKEN',1),card),
]
for bad_tree,bad_card in controls:
    try:verify(bad_tree,bad_card)
    except AssertionError:pass
    else:raise AssertionError('corruption accepted')
print('PASS exact .1.36 routing/whole-node/original-card-body/contracts;3 corruption controls')
# JULIA_FUNCTION_COORDINATES_PRESERVATION
```

The initial normal commit was superseded143 before landing after executing this
complete fence exposed an undefined bare closing label. The label is now a Python
comment; executing the entire fence passes. HEAD remained at the activation, and
the stopped commit's owned process groups had no residue. This correction changes
only the retained recipe: production source and the frozen692 test are unchanged.
The referenced primary-card fences also have bare boundary labels. Exclude those
labels when extracting their code; `.2.22.3` owns the deferred recipe-copy audit
after the product set. This does not reopen a historical runtime proof or imply
that a new historical preimage replay ran in this leaf.
