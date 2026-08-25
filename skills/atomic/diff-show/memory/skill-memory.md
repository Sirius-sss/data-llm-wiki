# Diff Show Skill Memory

## Purpose

Keep durable behavior rules for the `diff-show` skill without accumulating per-run cases.

## Load Rule

Before substantive `diff-show` work, read this file and `memory/generic-case.md`.

## Current Durable Rules

- `diff-show` is for the user request “show me file1 and file2's diff”: compare exactly two user-provided text artifacts.
- Confirm the comparison mode first: either `two_artifacts` (`file1` before vs `file2` after) or `single_file_revision` (old version of one file vs the proposed new version of that same file).
- Inputs may be two existing file paths, two pasted text/code blocks, or one existing file plus one pasted text/code block.
- It is generic and is not limited to SQL. Use it for text artifacts such as SQL, Python, Java, Markdown, config, and document-review text.
- Binary documents must be converted or extracted into text before online text diff review.
- Do not create local `diff_<file1-name>_<file2-name>` review anchors in the caller repo.
- Do not create local baseline commits in the caller repo. The online Codebase MR is the review surface.
- Do not write pasted-content intake files to the caller repo's `raw/code/` by default. Store comparison artifacts in the online diff repo.
- The default online diff workspace is `search_diff_show`; its current physical Codebase repo is `ad/search_nexde` at `git@code.byted.org:ad/search_nexde.git` until repository rename is completed.
- For each diff run, create two dedicated branches from latest `origin/main`: `diff-show/<topic>-<yyyymmddhhmmss>-base` for before content and `diff-show/<topic>-<yyyymmddhhmmss>-review` for after content.
- Store artifacts under `code/` in the online diff repo: Python under `code/python/<topic>/`, SQL under `code/sql/<table-or-topic>/`, and other languages under `code/<language>/<topic>/`.
- The primary diff surface must modify the same artifact path between base and review branches. Side-by-side `before` / `after` snapshots may be added only as supporting files.
- For SQL that represents table creation or schema change, make the folder/name correspond to the target table DDL when possible.
- Preserve pasted content exactly when writing artifacts, including indentation and trailing newline behavior when practical.
- Commit only the intended `code/` artifacts in the online diff repo, then push both branches.
- Create a Draft MR from review branch to base branch, using `--no-auto-invite-reviewers` to avoid noisy automatic reviewer notifications. This MR is not intended to merge to `main`.
- Verify the local comparison with `git diff --no-index -- <before> <after>` or an equivalent text comparison before returning the online MR.
- Verify the MR contains no unrelated files before returning it.
- The success response should include the online MR diff link and the online artifact paths.
- If the user approves the diff, return the online MR or Codebase merge/ready page link as the next-step code link. Do not merge, release, or publish without explicit user confirmation in that turn.
- Do not claim that `search_diff_show` / `ad/search_nexde` performs real NexDE publishing. It is a diff review workspace, not a production release project.
- Do not create `.diff`, HTML viewers, screenshots, `new_` files, version archive files, per-run case files, `wiki/`, or `WIKI-LOG.md` from this skill.

## Update Log

- 2026-08-25: Replaced the local baseline-commit/native-Codex-review workflow with an online Codebase Draft MR workflow in logical workspace `search_diff_show` (currently `ad/search_nexde`), storing artifacts under `code/`, forbidding caller-repo baseline commits, and using base/review branch pairs so MR diff shows a true before -> after change.
- 2026-07-21 to 2026-07-22: Retired the earlier local native-review anchor workflow after it created noisy caller-repo commits and fragile review state.
