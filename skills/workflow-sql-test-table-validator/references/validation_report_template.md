# Validation Report Template

Use this template when validating a patched SQL draft, local SQL result, or test table against reviewed expectations.

## 1. Validation Context

- Input source:
- Expected behavior source:
- Test output source:
- Baseline source:
- Partition / sample scope:
- Authorization status:

## 2. Expected Behavior

- Changed behavior:
- Protected behavior:
- Schema / field expectations:
- Known caveats:

## 3. Validation Matrix

```text
check_id:
category: changed_branch | protected_branch | schema | null_zero_boundary | sample_case | aggregate_compare
expected:
method:
scope:
must_pass: yes/no
```

## 4. Evidence

For each check:

```text
check_id:
query_or_method:
row_count:
result: pass | fail | inconclusive | blocked
evidence_summary:
failure_samples:
blocker:
```

## 5. Protected Branch Status

- Branch:
- Expected unchanged behavior:
- Evidence:
- Status:

## 6. Failure / Blocker Classification

Use these categories when applicable:

- `business_logic_mismatch`
- `protected_branch_regression`
- `schema_or_insert_issue`
- `data_availability_issue`
- `test_output_not_ready`
- `query_execution_issue`
- `permission_issue`
- `evidence_gap`
- `accepted_manual_exception`

## 7. Result

- Overall status: `pass` / `fail` / `inconclusive` / `blocked`
- Why:
- Release/readiness recommendation:
- Required next action:

## 8. Machine Readable Report

```yaml
validation_report:
  version: "1.0"
  context: {}
  expected_behavior: {}
  validation_matrix: []
  evidence: []
  protected_branch_status: []
  blockers: []
  overall_status: ""
  recommendation: ""
  next_action: ""
```
