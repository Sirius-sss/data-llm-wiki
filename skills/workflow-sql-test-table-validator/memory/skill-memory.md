# workflow-sql-test-table-validator Skill Memory

## Purpose

Keep durable workflow behavior for validating patched SQL or test outputs against reviewed expectations.

## Current Rules

- Require reviewed expected behavior before declaring pass/fail.
- Use atomic `grilling` when validation criteria or authorization is unclear.
- Validate changed branches and protected branches.
- Prefer row-level evidence for failures.
- Keep query execution scoped and safe.
- Do not patch SQL, save drafts, publish, alter schemas, or write wiki.
- Do not add per-run validation histories; update templates/memory only for reusable workflow lessons.

## Update Log

- 2026-07-21: Adapted source test-table validator workflow into a generic data-llm-wiki validation workflow.
