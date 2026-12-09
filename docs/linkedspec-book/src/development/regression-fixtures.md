# Regression Fixtures

## Phase 0 regression spine

The main regression spine is:

```text
t/phase0_regression.t
```

That file is large because it is doing real work: protecting runtime behavior, compiler contracts, shipped specs, and migration slices.

The test file includes several kinds of checks:

- direct unit-style checks for helper/lowering seams,
- descriptor introspection checks for metadata and migration summaries,
- source-level checks that shipped specs use preferred helper DSL forms,
- smoke checks for selected shipped parsers,
- corpus regression checks over `conf/`, `tablescript/`, and `ebnf/`; the former root `plugin/` corpus was relocated
  to `noncore/` and no longer participates in the core gate,
- trace and runtime-context checks.

Runtime fault fixtures compile their authored specification before injecting a handler or descriptor failure. This preserves compiler admission and tests the intended invocation diagnostic. Invalid generated code is rejected during construction. Line comments consume a same-line closing brace, so a valid action places that brace on the following line.

The source-preservation check below retains all named Phase0 groups and original DSL inputs, checks the reviewed fixture changes, and applies every earlier historical inverse without changing recorded results:

```sh
bash tools/run_python_project_data.sh tools/test_phase0_handler_fixture.py
```

Native diagnostic fixtures retain their complete historical observations. When an unchanged dispatch statement moves, the current factory consumer derives its location from both the admitted Git source and the actual loaded module, then projects the expected coordinate. Actual error text, callback behavior, and lifetime observations remain intact. Changed or ambiguous dispatch statements fail the source check; altered messages still fail comparison. These fixtures require their declared Git history.

### Validation fuzzing harness

A dedicated validation fuzzing harness exists at:

```text
t/phase0_validation_fuzz.t
```

This test uses systematic edge-case generation (combinatorial, boundary, and
malformed-input patterns) across the main Validation.pm surfaces:

- `_parse_rule_label_line` — rule label parsing (~60+ edge cases)
- `_scan_rule_edges_in_fragment` — edge scanning with depth tracking (~20+ cases)
- `validate_spec_content` — envelope validation (15 cases)
- `validate_dsl_syntax` — full DSL syntax validation (~10+ cases)
- combinatorial rule label fuzzing (168 generated combinations)

Run it with:

```bash
prove -v -Iperl t/phase0_validation_fuzz.t
```

## Comparisons and patterns with gdcheck

Phase 0 runs the `gdcheck` and `ptchange` suites in fresh Perl processes.
The commands in these sections replay each utility's suite on its own.

`perl/gdcheck.pl` compares configured numeric columns on rows with matching unique keys.
A numeric column description of `1 10` applies a 10 percent tolerance to column index `1`.
The percentage uses the magnitude of the reference value. With a reference of
`-100` and tolerance `10`, values from `-110` through `-90` are within tolerance.
`-111` gets the configured below mask, and `-89` gets the above mask. A reference of
`0` has a zero-width percentage tolerance. The `-` column option uses the configured
unequal-value mask for any numeric difference.

For a key that occurs more than once, gdcheck pairs the first occurrence with the first,
the second with the second, and so on. If the reference has two occurrences and the
incoming data has one, the second reference row gets a removal mask in every column.
It remains available for reporting. Unmatched incoming rows are appended in their input
order with an addition mask in every column. Numeric comparisons run on unique key pairs.

In a `uniquify` configuration, `DEFAULT ".*"` supplies one fallback pattern.
`DEFAULT` with zero or several quoted patterns exits with status `1` and
the cardinality diagnostic. A named section such as `Section "one" "two"`
uses the first pattern for that section.

```bash
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/gdcheck.t
```

## Timing constraint file paths

`perl/ptchange.pl` rewrites a timing constraint file and emits a Tcl script
when the input references clocks. Give it a nonempty regular input file.
Spaces, Unicode and punctuation are part of the filename. An input error
stops the command before either output is written.

```bash
bash tools/project_data_run.sh perl perl/ptchange.pl \
  ".linkedspec-data/scratch/current constraints.sdc" \
  ".linkedspec-data/scratch/boundary clocks.tcl" \
  ".linkedspec-data/scratch/updated constraints.sdc"
```

Output filenames are literal too. Use existing, writable parent directories
on the checkout volume. Existing outputs must be writable regular files.
Both destinations must be different from the input and from each other.
For example, `clocks.tcl` and `CLOCKS.TCL` identify one destination on a
case-insensitive volume. When the input has no clock references, `ptchange`
only writes the constraints and ignores the clock argument.

`ptchange` stages each requested file in `.linkedspec-data/scratch` and checks
the write and close before installing it. It reserves new destinations with
exclusive file creation and installs the completed files using same-volume
renames. A missing clock filename, a directory as the clock destination, or a
filename collision leaves the input and earlier outputs intact. A successful
rerun replaces the requested output files.

You can run `./perl/ptchange.pl` directly with Perl on `PATH`. If you omit
the constraint output, the command writes `.linkedspec-data/scratch/ptchange-of.txt`
in the script's checkout, even when launched from a different directory.
An explicit relative input or output path resolves from your working directory.

```bash
./perl/ptchange.pl \
  ".linkedspec-data/scratch/current constraints.sdc" \
  ".linkedspec-data/scratch/boundary clocks.tcl"
```

The regression runs the explicit and default routes from an isolated copy
of the utility and checks direct execution outside that copy's directory.

```bash
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/ptchange.t
```

## Legacy discovery regression isolation

Phase 0 runs `t/legacy_pathsearch_fallback.t` in a fresh Perl process. It copies
the active `PathSearch.pm` into a small consumer tree and uses the checkout's real
`LinkedSpec::get_parser` resolver and compiler. The test checks a nested fallback
hit, a missing-name warning, explicit-path bypass, duplicate order and cache
reuse. Matching decoys inside generated directories test the production pruning
rules. The test also checks that a directory explicitly supplied to `PathSearch`
remains registered and removes its fixtures at exit.

```bash
env PERL5LIB= bash tools/project_data_run.sh prove -v -Iperl t/legacy_pathsearch_fallback.t
```

Pass `:: 100 relative` to make larger generated trees and load the module
through a relative include path before changing directories.

See [Local CI and Regression](local-ci-and-regression.md#verification-tiers) for verification tiers and gate composition.

## Perl compiler load with warnings enabled

The trace CLI suite runs the compiler module in a fresh warning-enabled Perl
process. This command succeeds with empty stdout and stderr.

```bash
bash tools/project_data_run.sh perl -w -Iperl -MLinkedSpec::SpecEntry -e 1
```

## Retained rejected-source diagnostics

A historical diagnostic can deliberately contain language that the current compiler
rejects. Keep the original producer and failure channels so the observation remains
reproducible. The executable-source retirement scan classifies the two retained
pipeline diagnosis artifacts by exact repository-relative path and full SHA-256
identity. This preserves the rejected experiment and its historical description.
An edited artifact, copied source or added selector remains a positive candidate;
the existing untracked-discovery and concurrent-scan checks still run. This
classification grants no authoring compatibility or executable admission.

## Diagnostic fixtures must reach the intended layer

A negative observation fixture needs valid rule boundaries before it can prove
an observation-specific diagnostic:

```text
Top:: I { value = observe_recognition(observation["nested"], call(Child)) }
Child::AND /x/
```

The invalid target produces `source_location_recursive_observation_target`.
Putting `Child::AND /x/` after the closing brace on the same physical line instead
leaves unsupported text in `Top`; it tests paragraph rejection before observation
validation. Compact authoring permits a header and its members on one line, while
each next rule header starts a new line.

The Rust observation consumer retains both malformed compact inputs as grammar
controls and uses separate lines for its target/operand fixtures. Its original
diagnostic expectations and six other behavior/carrier tests remain unchanged.

## Behavior checks across lowering changes

Compiler output can add materialized receiver values or endpoint guards without
changing the language contract. Keep source checks for public structure and
readiness, and execute the emitted expression when checking its result:

- `capture_from(name)` reads the rule-local mark; an absent or reversed local
  endpoint returns no value, while a valid empty span remains an empty string.
- `capture_slice_len()` distinguishes an unavailable boundary from a valid zero.
- `3.5.floor().add(0.75)` returns `3.75`. This fractional addition distinguishes
  floor-before-add from a reversed chain, which would return `4`.
- `(items += value).count()` appends once, returns the new count, and leaves an
  earlier aggregate snapshot unchanged. A block receiver's effects also run once.

The six Phase0 calibrations owned by `TYPE-REFERENCE-BOOK.1.2.20.1.21` retain every
other assertion, all top-level test identities and the descriptor readiness
checks. Their retained probes compare native execution with freshly emitted
programs and show the new assertions rejecting lost guards, wrong values,
reversed numeric order and a count result that skips the mutation.

Historical evidence keeps the committed activation fixture separately. A pinned
table restores exactly those six assertion edits before the original committed
image and predecessor checks. It reports the actual current fixture hash as a
separate source stage; it does not refresh old hashes or claim a new runtime
admission from historical results. Complete canonical CI and normal commit hooks
remain the landing requirements.

## Regenerating private-factory comparison inputs

Seven native callback regression suites reconstruct their comparison inputs
from authored historical Git sources and unchanged diagnostic instruments.
Their recipes are in `tools/factory_history.py`; generated observation files
are local outputs and are not version controlled. Use a full-history clone:
missing declared Git objects produce an explicit error, and current sources
never stand in for the historical implementation.

Run an individual consumer from the repository root:

```sh
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/actionir_flow_required_capture.t
```

The helper runs warm and cold instruments against the original Perl namespace
in disposable ignored storage on the repository volume. It reuses installed
Perl and its standard libraries; it does not promise an archived toolchain.
No stored observation file is needed. The complete original case population,
callback arguments, identities, effects and authority assertions remain checked.

Diagnostics retain their full text and source paths. Only source-bound
unchanged statements and two explicitly reviewed callback-wrapper sites map
to their original line coordinates; unknown edits fail. The predicate fixture
also expresses the current value-lowering contract explicitly: a rejected
function-call parse does not prevent once-only lowering of a literal or block
value. Historical data is never refreshed to manufacture a passing oracle.

## Historical input admission and current execution

Canonical CI also checks retained historical observations. It validates current
source identities before exposing exact predecessor views to the older
oracles. These views stay in memory; they preserve the current checkout and
every original historical result. A passing historical audit does not establish
that the current runtime passes those language objectives.

The progressive span-dispatch integration has a reviewed view for its contract,
checker, and five backend consumers. It verifies exact current hashes and its
supporting regression producer, then supplies their real Git predecessor bytes
in memory. This preserves earlier evidence after effect-owner extraction and
admission-fixture repairs. Current behavior is checked by current consumers;
the historical view grants no new runtime admission.

The failed-handler fixture transition restores exactly two committed subtests
before the existing twenty-value and six-assertion inverses. Product source
admissions bind whole files to exact Git images and retain all earlier admission
records. First admissions exclude paths with an existing evolution verifier;
for example, the numeric Cargo configuration keeps its original controls.
Owned manifest and Dart CI changes have separate guards before the older CI
stages. Their activation identifies a committed predecessor, while uncommitted
candidate bytes remain explicitly labeled.

From the repository root, check these input transitions with:

```sh
bash tools/run_python_project_data.sh tools/test_phase0_handler_fixture.py
bash tools/run_python_project_data.sh tools/test_current_objective_images.py
```

The exact historical recovery replay is:

```sh
bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py
```

These checks retain the older denial controls and test new source corruption
separately. Commit the authored recipes and declarations; generated observations
and fixtures stay in ignored repository-local storage. This admission creates
no generated source snapshot. Current execution still requires the selected
runtime checks and the receipt-bound canonical gate at its designated boundary.
