# Draft Update Report Template

Use this template after applying a reviewed SQL PatchSpec to a local SQL file or platform draft.

## 1. Summary

- PatchSpec version:
- Source type:
- Save mode: local only | platform draft saved | blocked | failed
- Draft path / link:
- Recommended next workflow:

## 2. Source Reload

- Reload command / path:
- Expected fingerprint:
- Current fingerprint:
- Match status:
- Rebase required: yes/no

## 3. Applied Patch Steps

```text
step_id:
location:
status: applied | skipped | blocked | already_present
before:
after:
notes:
```

## 4. Schema / Column Alignment

- Target table:
- DDL source:
- Final SELECT field count:
- Target non-partition column count:
- Order status:
- Missing/type/comment issues:

## 5. Parser / Static Checks

- Parser status:
- Explain status:
- Static lint status:
- Known CLI/UI or platform caveats:

## 6. Save Status

- User authorized save: yes/no
- Save command or local write path:
- Save result:
- Reload after save:
- Saved fingerprint:

## 7. P0 Blockers

Items blocking validation or release review.

## 8. Handoff

- Next workflow: `workflow-sql-test-table-validator`
- Required validation inputs:
- Suggested partition / sample scope:

## 9. Machine Readable Report

```yaml
draft_update_report:
  version: "1.0"
  patch_spec_version: ""
  source_reload: {}
  applied_steps: []
  schema_alignment: {}
  parser_checks: {}
  save_status: ""
  p0_blockers: []
  handoff:
    next_workflow: "workflow-sql-test-table-validator"
    required_inputs: []
```
