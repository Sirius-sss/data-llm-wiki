---
name: workflow-sql-draft-updater
description: Apply a reviewed SQL PatchSpec to a local SQL file or platform draft with explicit authorization, source checks, schema checks, and a Draft Update Report.
disable-model-invocation: true
---

# Workflow: SQL Draft Updater

Use this workflow skill after `workflow-sql-branch-patch-assistant` has produced a reviewed SQL Patch Plan or Machine Readable PatchSpec.

This skill applies an approved patch to a draft. It does not create business logic, publish tasks, run full validation, or write wiki pages.

## Atomic Skill Calls

- Use `grilling` if save authorization, source version, test target, or release mode is unclear.
- Use `diff-show` if the user asks for a before/after review artifact during local draft preparation.

## Before Starting

1. Read `AGENTS.md`.
2. Read `skills/workflow-sql-draft-updater/memory/skill-memory.md`.
3. Read `skills/workflow-sql-draft-updater/references/draft_update_report_template.md`.
4. Confirm there is a reviewed PatchSpec or SQL Patch Plan.

## Inputs

Required:

- SQL Patch Plan or `patch_spec` YAML.
- SQL source: local file, SQL text, task id, node id, or draft link.
- Clear user instruction if a platform save/update is expected.

Strongly recommended:

- Target table and schema evidence.
- Source SQL fingerprint or version.
- Test target policy, such as local-only, test database, or platform draft.

## Workflow

1. Load and parse PatchSpec.
2. Reload or read current draft/source SQL immediately before editing.
3. Compare current source version/fingerprint against PatchSpec expectations.
4. Stop for rebase approval if the source changed unexpectedly.
5. Apply only reviewed patch steps locally.
6. Validate schema/column-count/order when target table is known.
7. Run available parser/explain/static checks when safe and read-only.
8. Save platform draft only when the user explicitly authorized saving.
9. After saving, reload or re-read the draft when possible and compare fingerprint/content.
10. Produce a Draft Update Report.

## Output Contract

Return a Draft Update Report with:

1. PatchSpec version;
2. source reload status;
3. changed files or draft target;
4. source fingerprint comparison;
5. patch steps applied;
6. schema validation status;
7. parser/static check status;
8. save status: not requested / saved / blocked / failed;
9. draft or local artifact link/path;
10. P0 blockers;
11. recommended next workflow: `workflow-sql-test-table-validator`.

## Boundaries

- Does not create tech design, requirement spec, or SQL Patch Plan.
- Does not invent new business logic beyond the PatchSpec.
- Does not publish, release, backfill production, or alter production schema by default.
- Does not write `wiki/` or `WIKI-LOG.md`.
- Does not declare data/business validation pass; hand off to `workflow-sql-test-table-validator`.
