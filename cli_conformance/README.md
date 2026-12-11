# LinkedSpec Primary CLI Conformance Fixtures

This directory is the backend-neutral, byte-exact contract for every LinkedSpec
primary command. Backend executable names and unavoidable host launch wrappers may
differ; the argument vectors, behavior, stdout, stderr, and exit status may not.

Run the current Perl reference case from the repository root:

```bash
PERL5LIB= perl tools/run_cli_conformance.pl \
  --display-command 'perl bin/linkedspec' \
  -- perl -I{{REPO_ROOT}}/perl {{REPO_ROOT}}/bin/linkedspec
```

Use `--case ID` before the separator to select one or more manifest cases. Everything
after `--` is an arbitrary command array, so later Rust, Dart, Julia, Lua, and other
backends consume this same manifest without backend-specific fixture copies.

`bash tools/run_primary_cli_matrix.sh` runs all 66 cases through all five current commands in default and POSIX
environments. Pass one or more `--case ID` arguments to that matrix driver for a contract-owned focused gate; for
example, the recurring diagnostic-output gate uses
`bash tools/run_primary_cli_matrix.sh --case success_diagnostic_helpers_quiet`. Omitting `--case` remains the full
5x2x66 matrix. The recurring logical gate selects
`bash tools/run_primary_cli_matrix.sh --case success_logical_helpers_eager`; that case records eager effects and
the same canonical boolean result across all five commands and both environments.

Pass `--manifest PATH` to route a separate schema-v1 manifest through the same matrix without changing the
canonical 66-case suite. `unicode_case/self_hosted_cli/manifest.json` is the current-grammar Unicode-label
contract: one aggregate case covers all neutral label fixtures and physical-line boundary behavior while compiling
canonical `specs/spec.spec` only once per runtime/environment.

The [plain-decimal case](../tests/scalar-text/plain-decimal.json) checks exact
`cat` results for finite binary64 extremes, receiver and deferred calls, and
quoted strings. The five-command matrix and the separate LuaJIT command use
the same fixture.

```bash
bash tools/run_primary_cli_matrix.sh --manifest tests/scalar-text/plain-decimal.json
bash tools/project_data_run.sh env PERL5LIB= perl tools/run_cli_conformance.pl \
  --manifest tests/scalar-text/plain-decimal.json --display-command 'LuaJIT' \
  -- bash '{{REPO_ROOT}}/tools/run_lua_project_data.sh' luajit '{{REPO_ROOT}}/lua/bin/linkedspec-lua'
```

The [empty action fixture](../tests/lifecycle/empty-single-choice.json) uses
one [spec](../examples/single-choice-empty-actions.spec) with six entry rules.
It covers empty indexed, named and unindexed actions and checks explicit
return, parent `E` and repeated action collection. To select the parent
finalizer on the Perl primary command, run this from the repository root.

```bash
bash tools/project_data_run.sh env PERL5LIB= perl tools/run_cli_conformance.pl \
  --manifest tests/lifecycle/empty-single-choice.json --case parent_e_reads_child_value \
  --display-command 'perl bin/linkedspec' -- perl '-I{{REPO_ROOT}}/perl' '{{REPO_ROOT}}/bin/linkedspec'
```

The recurring root-selection gate runs a 5x2x6 selected root-rule matrix through
`bash tools/check_root_rule_selection_five_backend.sh`: first authored marker, markerless first rule, explicit
override, unknown explicit selection, default request trace, and escaped explicit request-trace failure.

The recurring rule-local cursor gate runs a 5x2x5 selected projection through
`bash tools/check_rule_local_cursor_five_backend.sh`: help, retired `--parse-mode`, default-OR seeking,
default-AND consumption, and medium request trace. The same driver first executes the six admitted runtime legs
and then verifies generated-source, capability, and language-coverage ledgers. Canonical local CI exposes this
all-toolchain proof behind `LINKEDSPEC_RUN_CURSOR_MATRIX=1`.

The duplicate regex-slot recurring gate runs every admitted Perl, Rust, Dart,
Julia, PUC Lua, and LuaJIT consumer, then selects the existing
`success_and_rule_consumes` case across the 5x2 primary matrix and checks the
three support ledgers. Run
`bash tools/check_duplicate_regex_slot_identity_five_backend.sh` directly, or
set `LINKEDSPEC_RUN_DUPLICATE_SLOT_MATRIX=1` on canonical local CI. Backend
admission consumers own all five duplicate-slot fixtures; the shared primary
manifest now contains 66 cases and continues to supply the exact AND-consumption projection.

The repeated-action-result recurring gate runs every admitted Perl, Rust, Dart,
Julia, PUC Lua, and LuaJIT consumer, then selects
`success_explicit_repeated_action_results` across the 5x2 primary matrix. That
case is projected byte-for-byte from ADR `0048`'s `explicit_or_two_hits`
fixture and returns `["A","B"]`. Run
`bash tools/check_repeated_action_result_five_backend.sh` directly, or set
`LINKEDSPEC_RUN_REPEATED_ACTION_RESULT_MATRIX=1` on canonical local CI. This
addition raises the current shared manifest from 65 to 66 cases.
Repeated-action public no-drift is closed at 8 complete / 0 pending; the same
66 cases remain the canonical byte-exact primary manifest.

ADR `0044`'s primary-command migration is executable and admitted in
`capability_conformance/rule_local_cursor_contract.json`. It removes `--parse-mode` from help and returns
usage exit `2` with the exact targeted removal message if the legacy flag is supplied. The current 66-case manifest
and Perl reference now project that target: structural default-rule seeking and AND-rule consumption replace the
two global-mode success cases, and request trace omits the retired field. Perl, Rust, Dart, Julia, PUC Lua, and
LuaJIT consume the same family-derived contract. All five commands pass the complete byte-exact 66x2 suite;
public no-drift is closed at 8 complete / 0 pending through
`bash tools/check_rule_local_cursor_five_backend.sh`.

The current manifest contains 66 cases: exact long/short help, 20 strict usage families, twelve successful
source/input/parser-control/quiet-diagnostic/logical-helper families, four baseline operational failures, 20
canonical trace families, and eight strict UTF-8 behavior cases. Success cases lock named/file/inline source,
literal/file input, explicit top rule, default-family seek, AND-family consume, canonical JSON, exact input bytes,
quiet diagnostic helpers, eager logical-helper effects, empty stderr, exit `0`, and one record newline. Failure
cases lock compile-before-
input order, stable one-line stderr,
empty stdout, exit `1`, and no output files. Trace cases lock deterministic UTF-8
phase records, stdout/route/mirror, reset/persistence/append, every named level and alias,
a numeric threshold, default file routing, emoji, UTF-8 byte counts, percent-escaped
user fields, and compile/input/invocation failures.

The UTF-8 family proves decoded inline/file source, recursively encoded nested
Unicode JSON, composed/decomposed literal input without normalization, input-file
U+FEFF plus CRLF/LF preservation, non-stripping of a leading spec BOM, stable
invalid-spec/input byte phases, and exact Unicode input/result trace byte counts.
Unicode is the logical text model; UTF-8 is the selected process/file encoding.
UTF-16 and UTF-32 are not implicit alternatives in this primary command.

## Schema version 1

`manifest.json` contains an ordered `cases` array. Each case has:

- a unique lowercase `id` and a descriptive `family`;
- an `args` array appended verbatim to the selected backend command after placeholder
  expansion;
- a `files` array of records with `path` plus exactly one of checked-in `source`
  or explicit `bytes_hex`, materialized byte-for-byte into a fresh per-case workspace;
- an `expect` object with an integer `exit`, `stdout` and `stderr` objects, plus
  an expected workspace `files` array;
- exactly one `file` or inline `text` source for each expected channel.

An expected channel may also define a `variables` object. Its uppercase keys
fill placeholders in that channel's shared template without changing behavior
per backend. Custom variables may use the reserved runner placeholders in their
values, but may not override `COMMAND`, `REPO_ROOT`, `WORKSPACE`, or `CASE_ID`.

Each expected workspace-file record has a relative `path` and a `content` object
using the same exact `file`/`text` form. This is how later routed/mirrored trace
cases lock generated trace-file bytes without adding a backend-specific harness.

Paths are relative to this directory, may not traverse upward, and are validated
before any command runs. Duplicate ids, duplicate destination paths, unknown keys,
invalid types, absent fixture files, and unsupported schema versions are hard runner
errors.

`bytes_hex` is a non-empty lowercase even-length hexadecimal string. It exists for
exact non-text inputs such as malformed UTF-8 fixtures; it avoids opaque checked-in
binary blobs and never performs placeholder expansion. Defining both `source` and
`bytes_hex`, neither one, uppercase hex, odd-length hex, or non-hex characters is a
schema error before the backend command launches.

## Placeholders and exactness

The runner expands these explicit placeholders in command arguments, fixture argument
vectors, and expected channel bytes:

- `{{COMMAND}}` — the `--display-command` text; this is the only user-interface
  variation allowed between backend help/diagnostic fixtures;
- `{{REPO_ROOT}}` — the absolute checkout root, primarily for the launch command;
- `{{WORKSPACE}}` — the isolated directory for the current case;
- `{{CASE_ID}}` — the current manifest id.

After expansion, stdout and stderr are captured separately as raw bytes and compared
exactly. Newlines, Unicode/emoji bytes, trace-file contents represented by later cases,
and exit status are therefore contract data rather than loose pattern matches.
