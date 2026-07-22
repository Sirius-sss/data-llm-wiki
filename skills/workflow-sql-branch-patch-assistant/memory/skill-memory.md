# workflow-sql-branch-patch-assistant Skill Memory

## Purpose

Keep durable workflow behavior for converting reviewed tech designs, requirements, or equivalent expectations into SQL Patch Plans.

## Current Rules

- Require a reviewed tech design, requirement, or equivalent implementation contract before finalizing a plan.
- Use atomic `grilling` for unresolved decisions and `diff-show` for original/proposed SQL comparison.
- Keep patch plans narrow and branch-local.
- Separate task SQL diff from table/schema impact.
- Do not save drafts, run validation, or write wiki from this workflow.
- Do not add per-run histories; update this memory only for reusable workflow rules.

## Update Log

- 2026-07-21: Adapted source SQL patch workflow into a generic data-llm-wiki workflow and delegated clarification/comparison to `grilling` and `diff-show`.
