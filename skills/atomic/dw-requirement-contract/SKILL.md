---
name: dw-requirement-contract
description: "Convert a data warehouse requirement into an auditable requirement contract and G1 decision before evidence collection, solution design, or implementation."
---

# DW Requirement Contract

## Local paths in data-llm-wiki

This migrated atomic skill lives at `skills/atomic/dw-requirement-contract/` in the `data-llm-wiki` repository. Its referenced templates are bundled under `skills/atomic/dw-requirement-contract/references/templates/`.

## Required checks

Confirm every item and classify it as `CONFIRMED`, `INFERRED`, `OPEN`, or `NOT_APPLICABLE` with a reason:

1. Business process and consumer scenario.
2. Current logic, expected logic, and exact delta.
3. Target table, upstream scope, downstream impact, and explicit exclusions. If implementation objects are unknown at intake, record business-scope constraints and `DISCOVERY_REQUIRED`; do not require the requester to preselect tasks.
4. Current and expected grain, complete unique key, and whether grain changes.
5. Added or changed dimensions, types, source, enums, unknown values, and null policy.
6. Metrics: meaning, numerator, denominator, filters, dedup key, aggregation, and unit. Use `N/A` explicitly for a non-ratio denominator.
7. Event or accounting time, window, timezone, and cross-day behavior.
8. Whether backfill is required, business-date range, overwrite behavior, and validation.
9. SLA and data-quality requirements.
10. Executable acceptance criteria, queries, thresholds, comparison target, and owner.
11. Whether Datapi registration, DECC ticket, or other governance action is required.
12. Any additional unresolved question beyond this checklist.

## Output

Write `requirement-spec.md`, or `quick-spec.md` only when the Core selected Quick. Separate facts from assumptions and keep a decision log. Unknown implementation objects do not block discovery when the business goal and search constraints are clear. G1 is `PASS` only when no correctness-critical business question remains; otherwise return `NEEDS_CLARIFICATION`.

## Boundaries

Do not collect the full evidence pack, design SQL, modify code, or invent defaults for unanswered business questions.
