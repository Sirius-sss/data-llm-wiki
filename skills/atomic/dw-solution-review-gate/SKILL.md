---
name: dw-solution-review-gate
description: "Independently review a data warehouse technical solution against its requirement contract and evidence pack, then issue the G3 decision before implementation."
---

# DW Solution Review Gate

## Local paths in data-llm-wiki

This migrated atomic skill lives at `skills/atomic/dw-solution-review-gate/` in the `data-llm-wiki` repository. Its referenced templates are bundled under `skills/atomic/dw-solution-review-gate/references/templates/`.

## Preconditions

Require the same-version `requirement-spec.md`, `evidence-manifest.md`, and `solution-spec.md`. If G1 is incomplete, return to G1. If critical evidence is missing or conflicted, return to G2.

## Mandatory review

For each item return `PASS`, `FAIL`, `OPEN`, or `NOT_APPLICABLE` with evidence:

1. The correct table and modeling layer were selected.
2. Target and upstream grains are compatible and keys are explicit.
3. No one-to-many Join amplification or unsafe deduplication exists.
4. Fields propagate from the true source rather than being inferred from an aggregate downstream table.
5. Dimension and metric semantics match the requirement, including enums, units, filters, and time.
6. Applicable DWA, DM, dataset, DDL, SQL, task, and consumer changes form a complete chain.
7. Scheduling, cross-region, and cross-DC dependencies are complete and ordered safely.
8. Backfill is executable with upstream readiness, resources, validation, and failure recovery.
9. Old and new definitions have a continuous cutover and consumer compatibility strategy.
10. Tests and rollback include correctness, duplicates, nulls, regression, performance, triggers, and recovery.

## Output

Write `solution-review.md` with findings first, ordered `P0`, `P1`, then `P2`. Each finding includes location, problem, evidence, risk, required action, and owner. Include human decisions and an open “additional feedback” field.

G3 is `PASS`, `CONDITIONAL_PASS`, `NEEDS_REVISION`, or `REJECTED`. Any unresolved target-table, grain, Join, source propagation, semantic, chain, backfill, test, or rollback risk prevents approval.

## Boundaries

Do not modify business code, approve your own Full-mode design without independent context, replace business confirmation, or treat document completeness as design correctness.
