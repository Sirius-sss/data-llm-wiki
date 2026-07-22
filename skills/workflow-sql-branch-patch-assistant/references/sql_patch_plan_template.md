# SQL Patch Plan Template

Use this template when turning a reviewed tech design, requirement, or equivalent expectation into an implementation-ready SQL plan.

## 1. Source Snapshot

- Source type: production SQL | draft SQL | local file | pasted SQL
- Source path / task / node:
- Region / platform:
- Version / fingerprint:
- Loading evidence:
- Source caveats:

## 2. Target Scope

- Release target tables:
- Non-release evidence tables:
- Protected branches / assets:
- Explicit non-scope:

## 3. Target Schema Snapshot

- Target table:
- DDL source:
- Existing fields:
- Missing fields:
- Type/comment/order risks:
- Partition fields:

## 4. Requirement To SQL Mapping

```text
requirement_item:
sql_location:
current_behavior:
proposed_behavior:
confidence:
evidence:
```

## 5. Branch Impact Map

- Changed CTEs:
- Changed joins:
- Changed CASE branches:
- Changed filters:
- Changed final SELECT / INSERT fields:
- Protected branches:

## 6. Patch Steps

```text
step_id:
type: cte | join | case | filter | field_passthrough | final_select | schema_change | validation_prep
location:
before:
after:
risk:
review_required: yes/no
```

## 7. Code Diff Review

For each concrete SQL change:

```text
location:
diff_status: exact | reconstructed_before | after_tbd | already_present
before_sql:
after_sql:
unified_diff:
```

If a controlled original/proposed SQL pair is needed, hand off to `diff-show`.

## 8. Schema Dependencies

- Schema change required: yes/no
- Draft DDL if needed:
- Insert column order impact:
- Dataset/dashboard exposure impact:

## 9. Execution Checks

- Parser/explain check:
- Schema/column count check:
- Partition smoke check:
- Before/after sample check:
- Protected branch check:

## 10. P0 Blockers

Items that must be resolved before draft update.

## 11. Human Review Points

Decisions AI must not make alone.

## 12. Machine Readable PatchSpec

```yaml
patch_spec:
  version: "1.0"
  source_snapshot: {}
  target_scope: {}
  schema_snapshot: {}
  requirement_mapping: []
  branch_impact_map: []
  patch_steps: []
  code_diff_review: []
  schema_dependencies: []
  execution_checks: []
  p0_blockers: []
  human_review_points: []
  recommended_next_workflow: "workflow-sql-draft-updater"
```
