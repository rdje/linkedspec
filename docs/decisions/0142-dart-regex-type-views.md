# 0142 — Dart regex type views for SDK compatibility

- Date: 2026-11-21
- Status: accepted; migration implemented; current public admission owned by25.3
- Owner: DART-STARTUP-READING.2.25.1.0
- Tags: dart, sdk, regex, native-api, compatibility

## Context

At the25.1 intake, installed Dart3.13.3 warns when LinkedSpec's bounded structural regex classes
implement RegExp and RegExpMatch. The public RuntimeRegexAlternative constructor
and regex field expose those SDK types. Current callers read effective pattern,
flags, named groups and prefix/all/first matches. The structural raw object can
match recursive brackets whose same pattern the SDK rejects. Replacing it with
a placeholder or removing the bounded families is not a valid repair.

Direct Pattern/Match substitution loses required members and SDK-typed result
assignments. The isolated language3.9 type-view producer instead preserves
ordinary SDK input/copy construction, metadata, named reads and identity through
Pattern/Match interfaces. Its boxed-record countercontrol has different identity.
Production runtime and existing tests remain unchanged in this decision slice.

The director delegates engineering decisions by default. Original25.1 requires
an explicit contract decision, not new user approval. The draft separate decision
leaf25.1.1 is superseded by this same-slice decision; it was never activated and
receives no separate work or verification credit.

## Decision

Use public Dart extension types `RuntimeRegexPattern` over Pattern and
`RuntimeRegexPatternMatch` over Match. They replace SDK-specific result types at
the native raw matching boundary. The existing RuntimeRegexMatch remains the
LinkedSpec projection with authored pattern, captures and code-unit/scalar data;
it is not replaced by the raw match view.

Preserve these properties during implementation:

1. The unnamed RuntimeRegexAlternative constructor retains its named index,
   pattern and RegExp input parameters and const declaration. Store the known
   Pattern representation privately; expose an owned regex view through the
   read-only regex getter. Provide an explicit fromPattern construction route
   for an already compiled owned view. Ordinary SDK inputs keep identity.
2. Pattern views retain effective pattern and all four option getters plus
   hasMatch, firstMatch, allMatches, matchAsPrefix and stringMatch. Match views
   retain positional groups, namedGroup/groupNames and pattern self-identity.
   Private constructors admit only the known SDK or structural representations;
   do not guess metadata for an arbitrary Pattern.
3. Structural classes implement Pattern/Match without implementing the deprecated
   SDK interfaces. Keep their admitted bounded recognizers and actual match
   members. Ordinary patterns keep SDK RegExp/RegExpMatch representations.
4. Explicit RegExp/RegExpMatch result annotations migrate to the owned views,
   inference or Pattern/Match where sufficient. There is no promise that a
   structural representation remains an SDK RegExp. Preserve ordinary input
   acceptance and valid member operations; document the intentional static API
   change. Calls outside SDK preconditions do not acquire a new portable error
   contract from the intake characterization.
5. Preserve authored versus effective pattern identity, normalized flags, ordered
   alternatives and required-slot identity, seek/consume policy, zero-progress
   behavior, nullable participating captures, named captures, Unicode/code-unit
   coordinates and staged capture provenance. Update the typed capture probe
   and option extraction, rather than returning unavailable spans after a cast
   stops recognizing the new match type.
6. Helper substitution/filter/split and boundary/matches callers keep their
   behavior through existing String Pattern/Match seams and matching plans.
   Reconstruction, generated plans and emitted source keep source-derived
   matching. No descriptor, result JSON, semantic/MCP or generated-format change,
   authored value kind, CLI option or regex capability expansion is authorized.

Fix the independently confirmed case-mode defect in25.4 before migration
closeout: requested caseSensitive=false must reach the structural function
prefix matcher, preserving default mode/captures/spans and bounded support.
Other option obligations remain with25.2; the fixed-function probe does not
establish every structural flag combination.

## Consequences and validation

The following observations describe the25.1 decision slice. The dated current
implementation and admission evidence follows them.

The target preserves convenience members while avoiding SDK implementation
warnings. Two native API view types are added; explicit SDK result declarations
must change. The ordinary constructor and identity mechanism is demonstrated by
the isolated producer, not yet by a migrated structural runtime. This record
accepts the plan and closes25.1, not the production SDK repair.

Focused intake proof covers current public behavior, a static Pattern-only
counterexample, both cleanly analyzed/formatted producers, matching/Unicode11
and the current book example. Full analysis remains red with the two original
warnings. Required implementation proof includes actual ordinary and every
supported structural family, options, captures/provenance, ordering and negative
controls. Complete component, reconstructed/generated/emitted and canonical
proof remain25.3/24.2 and full3.2/51.1 after implementation, per director22.
Do not suppress diagnostics or downgrade the SDK.

The type-view prototype runs with language3.9 on installed3.13.3. It is not a
historical/minimum-SDK execution replay or a performance measurement. Generated
output stays ignored; retain authored producers, recipes and source inputs.

## November22 implementation and public caller admission

The25.2 implementation is committed at
`e00770976328a86ec59590bdacd3c1a7aae80c5f`. It exports the owned Pattern/Match
views, preserves SDK input identity and bounded structural recognition, and
passes fatal package analysis. The separate case-mode repair25.4 is retained.
Complete Dart verification and source-byte preservation landed under24.2 at
`a81be13032715fb67530939940058426e89982f5`, with an exact canonical receipt.

The25.3 closeout adds a separate offline application using only the public
package import. It analyzes and executes ordinary SDK input/copy construction,
all seventeen authored structural profiles, named/nullable captures, metadata,
Pattern/Match identity, Unicode coordinates, zero-width matches and unsupported
recursion rejection. A freshly emitted helper parser executes twice. A separate
legacy RegExp result assignment is rejected by the real analyzer with
invalid_assignment, preserving the documented native source migration.
All23 current view tests pass, including the isolated application and cleanup.
No production regex, SDK constraint, DSL or generated format changes in25.3.

The exact staged canonical run with complete Dart gates this public admission;
focused caller proof alone does not supply that receipt. The broader3.2/51.1
admission and entry/body decision retain their original owners and scope. No
minimum-SDK replay, performance result or optional full-backend gate is inferred.

## Links

- `docs/knowledge/dart-regex-adapter-compatibility.md` — exact caller inventory,
  root cause, sources, producer recipes and limits.
- `docs/tasks/DART-STARTUP-READING.md` —25.1.0,25.4,25.2/25.3 and24.2.
- `docs/linkedspec-book/src/public-api/integration-dart.md` — current migrated
  caller examples.
- [Dart extension types](https://dart.dev/language/extension-types) — static views.
