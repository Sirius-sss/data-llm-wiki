# Diff Show Skill Memory

## Purpose

Keep durable behavior rules for the `diff-show` skill without accumulating per-run cases.

## Load Rule

Before substantive `diff-show` work, read this file and `memory/generic-case.md`.

## Current Durable Rules

- `diff-show` is for the user request “show me file1 and file2's diff”: compare exactly two user-provided text artifacts, with file1 as before and file2 as after.
- Inputs may be two existing file paths, two pasted text/code blocks, or one existing file plus one pasted text/code block.
- When the user pastes content instead of paths, first materialize the pasted content as typed files under `raw/code/`, then run the normal two-file diff workflow.
- For pasted content, infer the file extension from content when clear: SQL `.sql`, Python `.py`, Java `.java`, Markdown/prose `.md`, JSON `.json`, YAML `.yaml`, TOML `.toml`, XML `.xml`, HTML `.html`, CSS `.css`, JavaScript `.js`, TypeScript `.ts`, shell `.sh`, otherwise `.txt`.
- If pasted blocks include filenames, preserve sanitized basenames; otherwise use `raw/code/pasted_file1_<short-topic>.<ext>` and `raw/code/pasted_file2_<short-topic>.<ext>`.
- It is generic and is not limited to SQL. Use it for text artifacts such as SQL, Python, Java, Markdown, config, and document-review text.
- Binary documents must be converted or extracted into text before native text diff review.
- The review anchor name must be `diff_<file1-name>_<file2-name>`.
- The review anchor should live in the same directory as file2 unless the user provides another destination.
- The review anchor is the only review surface. It must first contain file1 content, then be committed as the baseline, then be edited to file2 content.
- The baseline commit must contain only the review anchor with file1 content. Do not include file1, file2, materialized pasted-input files, skill files, wiki files, or unrelated changes.
- Do not rely on `git add` alone. Codex may compare against `HEAD`, so the review anchor needs a committed/tracked before baseline.
- If the user asks for `diff-show` or asks for the diff between two files, treat that as authorization to create the baseline commit.
- Do not expose HEAD/index mechanics unless the user asks why or a blocker requires explanation.
- If unrelated files are already staged, do not unstage or commit them automatically. Use a path-limited commit when safe; otherwise stop and ask the user to clear staged changes or authorize a safe alternative.
- The final review-anchor edit should be performed with a Codex-visible edit method, preferably `apply_patch` when feasible. Avoid shell-only copy/write operations for the final review edit because the Codex UI may not surface an audit card even when Git diff is correct.
- Do not shell-postprocess the review anchor after the Codex-visible edit, especially with `truncate` to fix trailing-newline behavior. That can leave Codex's review card with stale patch metadata and make the right review pane load forever even though Git diff is correct.
- If file2 has no trailing newline and the visible edit method would add one, decide before returning whether to keep a stable visible review with a noted trailing-newline mismatch or stop with a blocker; do not silently shell-fix the anchor after the visible edit.
- If the review anchor already contains file2 content and the user asks to retry/show review again, perform a reversible `apply_patch` cycle: restore the relevant file1 hunk, then apply the file2 hunk again. Final content must match file2.
- After editing the review anchor to file2 content, verify `git diff HEAD -- <review-anchor>` shows the intended file1 -> file2 diff before returning `请进行审查`.
- Compare the visible review diff with `git diff --no-index -- file1 file2`; unexpected extra changes, including trailing-newline-only changes caused by patch tooling, must be fixed or called out before returning.
- The success response must be exactly `请进行审查`, with no punctuation, no summary, no file list, no commit id, and no Markdown wrapper.
- Do not create `.diff`, HTML viewers, screenshots, `new_` files, version archive files, per-run case files, `wiki/`, or `WIKI-LOG.md` from this skill.

## Update Log

- 2026-07-22: Reframed the user-facing `diff-show` purpose as “show file1 and file2's diff” through `diff_<file1-name>_<file2-name>`, replacing the earlier versionX/versionY naming model.
- 2026-07-22: Added pasted-content intake: when users paste two text/code blocks with `diff-show`, materialize them as typed files under `raw/code/` before running the normal `diff_<file1-name>_<file2-name>` workflow.
- 2026-07-22: Learned that fixing a no-trailing-newline mismatch with shell `truncate` after `apply_patch` can make the right Codex review pane hang on stale `+1 -2` patch metadata; avoid shell post-processing after the visible edit.
- 2026-07-21: Learned that staging the review anchor is not enough for Codex's review UI when it compares against `HEAD`; require a tracked anchor or explicit baseline commit for reliable native review.
- 2026-07-21: Learned that final shell-only writes such as `cp` can produce correct Git diff without surfacing a Codex UI review card; prefer `apply_patch` or another Codex-visible edit for the final anchor change.
