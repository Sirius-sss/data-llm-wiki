# Diff Show Generic Case

This is the only maintained case for the `diff-show` skill. Do not add new case files. When future runs teach a reusable lesson, fold it back into this generic case or into `memory/skill-memory.md`.

## What This Case Represents

A generic two-artifact text comparison where the user wants an online Codebase diff review. Inputs may already be files, or they may be pasted text/code blocks that need to be materialized directly into the online diff repository.

The reusable pattern is:

1. confirm whether the request is `two_artifacts` or `single_file_revision`;
2. receive two text inputs;
3. infer language, extension, and a short topic slug;
4. clone or refresh the `search_diff_show` online diff workspace outside the caller repo;
5. create a base branch and a review branch from latest `origin/main`;
6. write before artifacts under `code/<language>/<topic>/` on the base branch;
7. modify the same artifact paths to after content on the review branch;
8. verify the file-pair diff and commit only those artifacts;
9. push both branches and create a Draft MR from review branch to base branch;
10. return the online MR diff link and artifact paths;
11. wait for explicit user confirmation before any merge, release, or publish action.

## Required Artifact Shape

Recommended examples:

```text
code/python/parser-normalization/parser.py

code/sql/addrd_test.dim_search_example_df/query.sql
code/sql/addrd_test.dim_search_example_df/ddl.sql
```

These are logical paths that exist on both the base branch and the review branch. Use the same logical file path on both branches so Codebase shows a modification diff. Side-by-side `before.<ext>` and `after.<ext>` snapshots are optional supporting artifacts, not the primary diff surface. For SQL table DDL, prefer a topic folder based on the table name.

## Generic Steps

1. Lock the comparison mode and inputs.
   - Ask one short clarification question if the user did not provide two inputs or if the old/new direction is ambiguous.
   - File1 or old content is before; file2 or proposed content is after.
   - If an artifact is an existing path, read that file and stop if it is missing or binary.
   - If an artifact is pasted text/code, keep it in memory until writing it into the online diff repo; do not persist it into the caller repo by default.
   - Infer extensions when clear: `.sql`, `.py`, `.java`, `.md`, `.json`, `.yaml`, `.toml`, `.xml`, `.html`, `.css`, `.js`, `.ts`, `.sh`; use `.txt` when unclear.

2. Prepare the online diff repo.
   - Use `git@code.byted.org:ad/search_nexde.git` until Codebase rename to `ad/search_diff_show` is completed.
   - Work outside the caller repo, for example under `/tmp/codex-diff-show/search_diff_show`.
   - Fetch latest `origin/main` and create base/review branches named `diff-show/<topic>-<yyyymmddhhmmss>-base` and `diff-show/<topic>-<yyyymmddhhmmss>-review`.

3. Write before artifacts under `code/` on the base branch.
   - Choose `code/python/<topic>/` for Python.
   - Choose `code/sql/<table-or-topic>/` for SQL.
   - Choose `code/<language>/<topic>/` for other languages.
   - Preserve content exactly when practical.

4. Create the review branch and write after content to the same paths.
   - Modify the same artifact paths that exist on the base branch.
   - Add or update `ddl.sql` when schema changes are part of the diff.

5. Verify and commit.
   - Run a local file-pair comparison such as `git diff --no-index -- <before> <after>`.
   - Commit only the intended `code/` artifacts.
   - Confirm no unrelated file is included in the commit or MR.

6. Push and create review.
   - Push both branches.
   - Create a Draft MR from review branch to base branch with `--no-auto-invite-reviewers`.
   - Use a title like `diff-show: <topic>`.
   - Put comparison mode and artifact paths in the MR body.

7. Finish.
   - Return the online MR diff link and artifact paths.
   - Tell the user that merge/release/publish will only happen after explicit confirmation.

## Reusable Judgment Points

- Do not turn generic diff review into SQL-only behavior.
- Do not require existing paths when the user clearly pasted two reviewable text/code blocks.
- Do not create version archive files from this skill unless the user separately asks for them.
- Do not use the caller repo as the review surface.
- Do not create local baseline commits or `diff_...` anchor files in the caller repo.
- Do not merge the MR or publish anything from a diff-only request.
- Do not build a separate visual diff when Codebase MR diff is the requested target.
- Do not turn a diff workflow into wiki ingest. Durable knowledge requires the separate `ingest` flow.

## When To Update This Case

Update this file only when a future run changes the generic two-file workflow, online diff repository, branch strategy, artifact layout, or review handoff.

Do not update it for one-off filenames, specific metric names, screenshots, transient bugs, or ordinary execution history.
