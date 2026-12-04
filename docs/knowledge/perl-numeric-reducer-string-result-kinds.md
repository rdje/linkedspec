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
status: result kind fixed in startup .95; input serialization tracked in .99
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

`values=["3","1","2"]; used=min(values); return(copy(values))` separately
serializes the original array as `["3",1,2]` before and after the result repair.
All three element string flags remain set. `values.min()` keeps all three JSON
strings in the same example. Startup .99 owns the direct-call discrepancy.

A shadow path alone does not prove which owner loaded. Validate the absolute
loaded paths in `%INC` against the supplied snapshot before comparing results.
