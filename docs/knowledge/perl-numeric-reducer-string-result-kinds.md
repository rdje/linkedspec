---
id: perl-numeric-reducer-string-result-kinds
title: Perl array reducers produce numeric indexes from selected decimal text
answers:
  - "why does numeric array minimum return a string on Perl"
  - "why does odd median of capture groups return a quoted number"
  - "does is_deeply distinguish Perl numeric strings from JSON numbers"
  - "which task fixes numeric reducer result kinds"
  - "can JSON show a number while Perl still treats a reducer result as a string"
  - "how must a historical Perl source shadow verify the loaded owner"
  - "why can a Perl reduction make the input array serialize strings as numbers"
date: 2026-12-04
status: result kind fixed in startup .95; source kind preservation fixed in .99
tags: [perl, numeric, arrays, captures, serialization, mdbook]
evidence: "Real Array index writes reject selected decimal strings at preimage 7b2a06920 and pass after .95, with native and fresh emitted execution."
reverify:
  - "bash tools/project_data_run.sh prove -Iperl t/aggregate_numeric_receiver_contract.t t/scalar_numeric_contract.t"
---

Array min/max and odd median previously returned the selected term with its
original string flag. `BindingRuntime::_runtime_kind` gave that flag priority
over numeric flags, so `index=min(["2","1"]); items[index]="changed"` rejected
an Array with `nested_write_kind_conflict`. Scalar min and add were controls.
The compiled reducers and deferred runtime now share
`LinkedSpec::Numeric::array_selected_value`. It converts recognizable numbers
from decimal text and preserves selected Booleans and empty results. The
aggregate operand match and the scalar numeric contract remain unchanged.

On the retained Perl 5.34.1 and JSON::PP 4.06, all five index operands can
serialize as `1` before the repair. The earlier September quoted observations
remain historical because the original environment was unretained. The
historical `docs/checkpoints/type-aggregate-codeblocks/verify_kinds.py` checks
the old failure and uses its checkpoint recipes and loaded-owner proof.

At preimage `7ca5d90c4`, `values=["3","1","2"]; used=min(values);
return(copy(values))` serialized the original array as `["3",1,2]` with all
three string flags still set. The compiler's direct-call loop aliased array
elements while comparing them, which let Perl cache numeric flags. The receiver
form preserved the caller array in this example. Inside a deferred callback,
both call forms could alter the parameter's serialization. Deferred median's
sort also read the aliased source elements.

Startup .99 copies each operand before matching or performing arithmetic and
sorts deferred median's working array. `t/aggregate_numeric_receiver_contract.t`
checks all six reductions in direct calls, receivers and both deferred forms,
plus an invalid operand. They preserve the original element kinds and order
while producing the same reduction results. Re-emit previously generated Perl
parsers to update their compiled loops.

A shadow path alone does not prove which owner loaded. Validate the absolute
loaded paths in `%INC` against the supplied snapshot before comparing results.
