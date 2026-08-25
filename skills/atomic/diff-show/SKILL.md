---
name: diff-show
description: Create an online Codebase diff review between two user-provided text artifacts through the search_diff_show workspace, without committing to the caller's local repository.
---

# Diff Show

Use this skill only when the user explicitly asks for `diff-show`, or clearly asks to see the diff between two text artifacts. It is generic: SQL, Python, Java, Markdown, config files, plain-text docs, and other text files are valid.

The skill's job is to create an online Codebase review link for a two-artifact text comparison. It must not create local baseline commits or review-anchor commits in the caller's current repository. For a true online file-level diff, use a synthetic base branch containing the before version and a review branch containing the after version; create a Draft MR from review branch to base branch.

Default online diff workspace:

```text
logical_name: search_diff_show
current_codebase_repo: ad/search_nexde
current_url: https://code.byted.org/ad/search_nexde
current_ssh: git@code.byted.org:ad/search_nexde.git
```

Use `current_codebase_repo` until Codebase repository rename to
`ad/search_diff_show` has been completed and verified.

## Before Starting

1. Read `AGENTS.md` when working inside a project that has one.
2. Read `skills/atomic/diff-show/memory/skill-memory.md`.
3. Read `skills/atomic/diff-show/memory/generic-case.md`.
4. Confirm the comparison mode before creating artifacts:
   - `two_artifacts`: file1 / pasted block 1 is before, file2 / pasted block 2 is after.
   - `single_file_revision`: old version of file1 is before, proposed modified/new version of the same file is after.
5. Confirm exactly two text inputs are available. Inputs may be existing paths, pasted text/code blocks, or one existing path plus one pasted block. If an existing file is missing or binary, stop and explain the blocker.
6. Inspect the caller repo status only to avoid accidentally editing it. Do not stage, commit, or modify caller repo files for the diff workflow.
7. Verify online diff repo access before spending time on artifact creation:

```bash
git ls-remote git@code.byted.org:ad/search_nexde.git refs/heads/main
bytedcli --json codebase repo member get -R ad/search_nexde
```

If push or MR creation is unavailable, stop and tell the user the blocker. Do not fall back to local baseline commits unless the user explicitly authorizes that fallback.

## Artifact Layout

All persisted comparison code for this skill belongs in the online
`search_diff_show` workspace under `code/`. Its current physical Codebase path
is `ad/search_nexde`.

Recommended logical layout:

```text
code/
  python/<topic>/<artifact>.py
  sql/<table-or-topic>/<artifact>.sql
  sql/<table-or-topic>/ddl.sql
  <language>/<topic>/<artifact>.<ext>
```

Rules:

- Use `code/python/` for Python.
- Use `code/sql/<table-or-topic>/` for SQL; when the SQL represents table creation or schema change, include or name it according to the target table DDL when possible.
- Use `code/<language>/<topic>/` for other languages; choose a stable lower-case topic slug from the filename, table name, or user request.
- Write the before version to the same artifact path on the base branch, then modify that same path to the after version on the review branch. This is what makes Codebase show a true before -> after diff.
- If the user explicitly wants stored side-by-side snapshots, add `snapshots/before.<ext>` and `snapshots/after.<ext>` as supporting artifacts, but do not rely on those files as the primary diff surface.
- Preserve pasted content exactly when writing artifacts, including indentation and trailing newline behavior when practical.
- Do not write pasted diff inputs into the caller repo's `raw/code/` by default. The online diff repo is the storage location for this skill.
- Do not create `.diff`, HTML, screenshot, wiki, or `WIKI-LOG.md` artifacts for ordinary diff review.

## Branch And MR Workflow

Use a temporary clone or existing clean checkout of the `search_diff_show`
workspace; never use the caller repo as the review surface.

1. Clone or refresh the online diff repo outside the caller repo, for example under `/tmp/codex-diff-show/search_diff_show`.
2. Start from the latest `origin/main`.
3. Create two dedicated branches for each diff request:

```text
diff-show/<topic>-<yyyymmddhhmmss>-base
diff-show/<topic>-<yyyymmddhhmmss>-review
```

If slashes are inconvenient for the tool or UI, use:

```text
diff-show-<topic>-<yyyymmddhhmmss>-base
diff-show-<topic>-<yyyymmddhhmmss>-review
```

4. On the base branch, write the before artifacts under `code/` using the layout above; commit and push.
5. On the review branch created from the base branch, replace the same artifact paths with the after content; commit and push.
6. Create a Draft MR from review branch to base branch with auto reviewer invitation disabled:

```bash
bytedcli codebase mr create \
  -R ad/search_nexde \
  --head <review_branch> \
  --base <base_branch> \
  --title "diff-show: <topic>" \
  --body "<comparison summary and artifact paths>" \
  --draft \
  --no-auto-invite-reviewers
```

This MR is the online diff surface. It is not intended to merge to `main`; it compares two temporary review branches. Do not merge it, mark it ready, trigger pipeline release, or publish anything unless the user explicitly confirms after reviewing the diff link and a real target repository/release path is separately verified.

## Verification

Before returning the MR link:

- Verify the local comparison with `git diff --no-index -- <before> <after>` or an equivalent text comparison.
- Verify the base branch commit contains the before artifacts and the review branch commit contains only the intended after changes.
- Verify both branches are pushed.
- Verify the Draft MR points from review branch to base branch.
- If the MR contains unrelated files, stop and fix it before returning.

## Response Format

On success, return the online review link and the artifact paths:

```text
线上 diff 审查链接：<MR diff URL>
代码产物：
- base branch: <before branch URL>
- review branch: <after branch URL>
- changed files: <online artifact paths>

如果你确认 diff 没问题，我再给你可复制的线上发布/合入入口链接；不会自动合并或发布。
```

If the user later confirms the diff is acceptable:

- Return the online MR link, review branch file link, or separately verified Codebase merge/release page link as the copyable next-step link.
- If the repository has a real release pipeline configured and the user explicitly asks to publish, provide the corresponding online pipeline/release link or command for that repository.
- Do not claim that `search_diff_show` / `ad/search_nexde` performs real NexDE publishing. It is a diff review workspace, not a production release project.
- Do not auto-merge, auto-release, or auto-publish without an explicit user confirmation in that turn.

## User Interaction

Default user experience should be simple:

- If the user provides two paths or two pasted blocks, treat them as `two_artifacts` unless they clearly describe a single-file old/new revision.
- If the user provides one existing file plus proposed new content, treat it as `single_file_revision`.
- Ask one short clarification question only when the comparison mode or the two inputs are ambiguous.
- Do not explain Git internals unless a blocker occurs or the user asks.

## Scope Guards

- Use this skill for two-artifact text comparison, not broad investigation.
- Do not fetch additional upstream/downstream code, SQL, or documents just because they are referenced.
- Do not turn a diff workflow into wiki ingest. Durable knowledge requires the separate `ingest` flow.
- Do not create per-run case files. If a run teaches a reusable process lesson, update `memory/generic-case.md` or `memory/skill-memory.md`; never add another case file.
- Never create local baseline commits in the caller repo for this skill. This is the failure mode this workflow replaces.

## Companion Files

- `agents/openai.yaml`: display metadata and default prompt.
- `memory/skill-memory.md`: durable behavior rules for future diff runs.
- `memory/generic-case.md`: the single generic case. Modify this file when the generic workflow changes; do not add more cases.
- `references/automation-notes.md`: automation ideas that are not yet scripts.
