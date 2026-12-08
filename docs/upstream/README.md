# Vendor issue reports

Keep each report at `docs/upstream/<vendor>/<issue>/README.md`. Use a stable
vendor name and a short issue slug. Keep the executable reproducer, hand-authored
inputs, and dependency declarations beside the report so the directory travels
as a unit. Record the affected version and environment, impact, public steps to
reproduce, expected and observed results, and what would verify a vendor fix.
Keep build output and raw captures in ignored project storage.

Open a task-tree leaf and commit the report in LinkedSpec. File the same evidence
through the vendor's issue or support channel and notify the director with the
report and ticket links. Record delivery, acknowledgement from both recipients,
the vendor's commitment, and the next follow-up in the report. At each due date,
check for replies before sending another reminder to recipients whose response
is outstanding. Record each contact and leave the follow-up task open until the
responses are recorded. Continue unrelated product work while the vendor repair
is pending.

Document local workarounds as temporary and give each removal its own task.
Verify the vendor's public fix against the original reproducer, follow the
project's dependency-adoption rules, remove the workaround, and verify the
affected LinkedSpec entry points before closing the report.

## Resolved reports

- [RGX recursive match loss after a character class](rgx/class-before-recursive-body/README.md)

## Open reports

- [RGX warm builds repeat after a missing PGEN generated input](rgx/repeated-cargo-build-missing-pgen-json-parser/README.md)
