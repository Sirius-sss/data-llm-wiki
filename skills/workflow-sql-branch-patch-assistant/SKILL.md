---
name: workflow-sql-branch-patch-assistant
description: Turn a reviewed tech design, requirement, or equivalent expectation into an implementation-ready SQL Patch Plan for a narrow target, using grilling for blockers and diff-show for controlled SQL before/after review.
disable-model-invocation: true
---

# Workflow: SQL Branch Patch Assistant

Use this workflow skill after `workflow-tech-design` or after the user provides an equivalent reviewed requirement / implementation expectation.

This skill plans SQL changes. It does not save platform drafts, publish tasks, run validation jobs, or write wiki pages.

## Atomic Skill Calls

- Use `grilling` when required decisions, scope, source-of-truth, or protected branches are unclear.
- Use `diff-show` when the task needs a controlled original/proposed SQL pair or review diff workflow.

Do not duplicate those atomic skills' rules inside this workflow.

## Before Starting

1. Read `AGENTS.md`.
2. Read `skills/workflow-sql-branch-patch-assistant/memory/skill-memory.md`.
3. Read `skills/workflow-sql-branch-patch-assistant/references/sql_patch_plan_template.md`.
4. Confirm there is a reviewed tech design, requirement, or equivalent implementation contract.

## Inputs

Required:

- Reviewed tech design, raw reference, requirement, Machine Readable Spec, or equivalent confirmed expectations.
- SQL source: task id, SQL file, SQL text, or draft SQL.
- Target table/task information when available.

Strongly recommended:

- Current target table schema.
- Existing upstream/downstream table names.
- Protected branches and validation cases.

## Workflow

1. Confirm source version and target scope.
2. Load current SQL and schema evidence read-only when available, using the appropriate project/platform tools.
3. Map each affected asset or logic change to SQL locations: CTEs, joins, CASE branches, filters, final SELECT fields, insert columns.
4. Validate table/schema dependencies when target table is known.
5. Build a branch impact map, including protected branches that must not change.
6. Design patch steps in execution order.
7. For concrete before/after SQL review, call `diff-show` rather than inventing a separate comparison protocol.
8. Produce a SQL Patch Plan using the reference template.
9. Ask for user confirmation before any draft update.

## Output Contract

Return a SQL Patch Plan with:

1. source snapshot;
2. target schema snapshot;
3. requirement-to-SQL mapping;
4. branch impact map;
5. patch steps;
6. code diff review items or handoff to `diff-show`;
7. schema dependencies;
8. execution checks;
9. P0 blockers;
10. human review points;
11. machine-readable YAML block named `patch_spec`;
12. recommended next workflow: `workflow-sql-draft-updater`.

## Boundaries

- Does not create the tech design or requirement spec.
- Does not save or update drafts.
- Does not run business validation.
- Does not write `wiki/` or `WIKI-LOG.md`.
- If durable knowledge should be compiled, require explicit `ingest` after this workflow.
