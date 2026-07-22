# workflow-sql-draft-updater Skill Memory

## Purpose

Keep durable workflow behavior for applying reviewed SQL patch plans to local files or platform drafts.

## Current Rules

- Require a reviewed PatchSpec or SQL Patch Plan.
- Save or update platform drafts only with explicit user authorization.
- Reload/read current source immediately before editing.
- Stop for rebase approval if source changed unexpectedly.
- Apply only reviewed patch steps; do not invent business logic.
- Do not publish, release, backfill, or write wiki.
- Use `grilling` for unclear authorization/version decisions and `diff-show` for optional before/after review.

## Update Log

- 2026-07-21: Adapted source draft updater workflow into a generic data-llm-wiki draft update workflow with explicit save gates.
