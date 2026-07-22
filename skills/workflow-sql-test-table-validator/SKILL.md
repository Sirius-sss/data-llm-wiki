---
name: workflow-sql-test-table-validator
description: Validate a saved SQL draft, local patched SQL, or test table output against reviewed expectations and produce a generic validation report without changing SQL, wiki, or production state.
disable-model-invocation: true
---

# Workflow: SQL Test Table Validator

Use this workflow skill after `workflow-sql-draft-updater`, or when the user provides a patched SQL/test output plus reviewed expected behavior.

This skill validates behavior. It does not patch SQL, save drafts, publish tasks, alter schemas, or write wiki pages.

## Atomic Skill Calls

- Use `grilling` when expected behavior, pass/fail criteria, validation scope, or authorization to run checks is unclear.

## Before Starting

1. Read `AGENTS.md`.
2. Read `skills/workflow-sql-test-table-validator/memory/skill-memory.md`.
3. Read `skills/workflow-sql-test-table-validator/references/validation_report_template.md`.
4. Confirm there is reviewed expected behavior: tech design, PatchSpec, Draft Update Report, or explicit user criteria.

## Inputs

Required:

- Draft Update Report, PatchSpec, tech design, or explicit expected behavior.
- Test output source: test table, query result, local file, saved draft run, or validation SQL.
- Target partition/date/sample scope, or permission to derive a safe limited scope.

Strongly recommended:

- Baseline production table/query.
- Changed branch predicates and protected branch predicates.
- Known acceptance cases.
- Authorization policy for executing queries or comparison jobs.

## Workflow

1. Load validation context and expected behavior.
2. Confirm validation scope and execution authorization.
3. Load schema/table/query context read-only when available.
4. Build a validation matrix covering changed behavior and protected branches.
5. Choose safe query strategy: limited partitions, samples, or known cases before broad scans.
6. Run or prepare read-only validation checks when authorized.
7. Collect row-level or field-level evidence for failures where possible.
8. Classify results: `pass`, `fail`, `inconclusive`, or `blocked`.
9. Produce a Validation Report using the reference template.

## Output Contract

Return a Validation Report with:

1. validation context;
2. expected behavior;
3. tested scope;
4. check matrix;
5. query / comparison evidence;
6. failure samples where applicable;
7. protected branch status;
8. result classification;
9. unresolved blockers;
10. release/readiness recommendation;
11. machine-readable YAML block named `validation_report`.

## Result Classes

- `pass`: all must-pass checks pass and no unresolved blocker remains.
- `fail`: at least one must-pass check contradicts expected behavior with evidence.
- `inconclusive`: required data, expected behavior, or sample coverage is insufficient.
- `blocked`: execution, permission, schema, partition, or platform issues prevent validation.

## Boundaries

- Does not create tech design or PatchSpec.
- Does not update SQL drafts.
- Does not publish production or alter schemas.
- Does not write `wiki/` or `WIKI-LOG.md`.
- If validation reveals durable knowledge, require explicit `import` or `ingest` before touching the knowledge base.
