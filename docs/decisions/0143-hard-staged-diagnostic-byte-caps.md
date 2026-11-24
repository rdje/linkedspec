# ADR0143: Hard diagnostic byte limits use a bounded terminal resource error

- Date: 2026-11-24
- Status: accepted repair target; native implementation and executable/canonical adoption pending.
- Owner: `DART-STARTUP-READING.2.17.1.2`.
- Tags: staged-parsing, diagnostics, resource-budgets, portability

## Context

ADR0088 requires exact failure policies, narrowed authority and bounded recursive
work. The completed six-host audit shows that a required full-context fallback can
exceed the diagnostic grant; clamping a counter to zero does not enforce that cap.
The director explicitly selected “Hard cap; terminate when no diagnostic fits
(recommended)”, including keep_text/diagnostic_node and a separately bounded
resource-error response. The canonical audit, source recipes and separately owned
backend repairs are in `docs/knowledge/staged-diagnostic-byte-accounting.md`.

## Decision

The director's selected repair target is defined below. Native implementation and
executable-contract/carrier adoption remain open. Historical admissions in ADR0088
retain their captured scope.

This budget covers scheduler-owned diagnostics from prepared jobs. Input/snapshot
validation before a valid invocation or plan exists retains its existing error
contract. A prepared-job failure cannot be reclassified as validation to evade the
byte checks; the 128-byte transport below is specifically the terminal diagnostic-
budget error record.

1. `max_diagnostic_bytes` bounds the sum of canonical compact UTF-8 JSON bytes of
   logical diagnostics retained or thrown by a single enrichment invocation, whether
   one-depth or recursive. Charge each selected record once before applying its failure policy. Detached sidecar/list/
   diagnostic-node copies do not incur another byte charge. Separate failed occurrences
   are separately charged even when their content is equal. This is a logical-record
   budget, not a heap or whole-response-size guarantee; it changes no result-node rule.
2. Before retaining a diagnostic, use the smaller of the prepared entry's effective
   ceiling and the invocation's remaining allowance. Effective ceilings already
   narrow the caller and entry grants. Never reset allowance across siblings/depths.
   This applies to static preflight and callback/result/stitch failures that produce
   governed diagnostics; a fatal preflight path has no exemption.
3. Measure the complete normalized/rebased record. If it does not fit, construct the
   complete existing five-key `staged_diagnostic_truncated` record (`code`, `phase`,
   `stage_chain`, `job_id`, `maximum_bytes`) and measure it again at that exact current
   allowance. Required context is neither silently removed nor free. If either full
   record fits, debit its exact size once without a saturating/clamping overrun.
4. If neither fits, abort the invocation before failure-policy stitching or publication
   of a partial parent AST/result/sidecar. `keep_text` and `diagnostic_node` do not
   authorize continuation without a fitting diagnostic. Do not retain the oversized
   record, charge it, or turn the terminal error into an ordinary child diagnostic.
5. The terminal error has exactly this detached, authority-free record:

   ```json
   {"code":"staged_diagnostic_limit_exceeded","phase":"execute"}
   ```

   Its separately bounded transport is at most **128 canonical compact UTF-8 JSON
   bytes**. The exact record above is 61 bytes. It contains no child diagnostic,
   lineage, job id, source, arbitrary message, or caller-derived field. Existing native
   error types carry it; their standard message renderings require at most 90 bytes
   for these fixed fields. Caller formatting and native debug stacks are not this
   record. No unlimited metadata allowance or new configurable budget is introduced.
6. A terminal error debits no diagnostic bytes for the diagnostic it could not retain;
   earlier accepted records remain spent internally, but no partial result is
   published. The separately bounded terminal record is not recursively charged to
   `max_diagnostic_bytes`, including when the remaining allowance is zero.
7. Existing rejection of a zero initial grant remains unchanged. A tiny positive grant
   is not raised to a fixed minimum. Exhausted remaining allowance does not itself
   forbid a successful child; an actual diagnostic that cannot fit triggers the
   terminal error. Existing fitting diagnostics, policy behavior, ordering, source
   authority, registry/cache identity and v1/v2 marker formats remain unchanged. One-depth
   execution still leaves returned markers inert; budget enforcement must not make it recursive.

Dart `.2.17.2`, Perl `.2.17.4`, Rust `.2.17.5`, Julia `.2.14`, and shared Lua `.2.26`
own native implementation. Perl additionally owns its confirmed fatal static-cycle
preflight and one-depth bypasses, including cumulative allowance after prior depths.
The original seven controls and the eleven-case audit inputs remain authored sources; each port
adds exact-fit/below-fit, cumulative, lineage, all-policy, one-depth and preflight
controls with independent canonical-byte assertions. After those feature repairs, `.2.17.3` and
the backend closeouts own executable diagnostic-vocabulary/neutral-consumer adoption,
normal supported carriers, public evidence and canonical verification. Do not infer
that the new terminal code is already implemented, registered or admitted.

## Consequences

Fitting diagnostics preserve current data and policies. Insufficient diagnostic
authority becomes a terminal resource failure instead of an incomplete record or
silent continuation. The fixed transport carries no caller-controlled context.
A caller can choose a larger grant on a later invocation; the scheduler cannot
raise authority to continue the failed invocation. This target claims no physical
heap bound and changes no marker, source authority or registry/cache contract.

Native implementation comes first. Executable vocabulary, shared consumer/carrier
adoption and canonical verification remain explicit later owners; this record is
not proof that any runtime already enforces the target.
