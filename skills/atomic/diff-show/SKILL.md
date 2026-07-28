---
name: diff-show
description: Show the native Codex diff between two user-provided text artifacts. Inputs may be existing file paths or two pasted text/code blocks; pasted content is first saved as appropriately typed files under raw/code, then reviewed through diff_<file1-name>_<file2-name>.
disable-model-invocation: true
---

# Diff Show

Use this skill only when the user explicitly asks for `diff-show`, or clearly asks to see the diff between two text artifacts. It is generic: SQL, Python, Java, Markdown, config files, plain-text docs, and other text files are valid.

The skill's job is simple: when the user asks for **file1** and **file2**'s diff, show that diff in Codex's native review UI through a file named `diff_<file1-name>_<file2-name>`. File1 and file2 can be existing paths, or they can be pasted text/code blocks that this skill first materializes as files.

Do not generate HTML diff viewers, `.diff` files, screenshots, or extra visual artifacts unless the user explicitly abandons native Codex review.

## Before Starting

1. Read `AGENTS.md`.
2. Read `skills/atomic/diff-show/memory/skill-memory.md`.
3. Read `skills/atomic/diff-show/memory/generic-case.md`.
4. Confirm exactly two input artifacts: either two existing files, two pasted text/code blocks, or one of each. If an existing file is missing or binary, stop and explain the blocker.
5. Inspect Git status before editing.

## Pasted Content Intake

If the user directly pastes two file contents and asks for `diff-show`, first turn the pasted content into real files, then continue with the normal file-pair workflow.

Rules:

- Treat the first pasted block as file1 / before, and the second pasted block as file2 / after, unless the user labels them otherwise.
- If the user supplies filenames with the pasted blocks, preserve those basenames after sanitizing unsafe path characters.
- If no filenames are supplied, create stable names under `raw/code/` using this pattern:
  - `pasted_file1_<short-topic>.<ext>`
  - `pasted_file2_<short-topic>.<ext>`
- Infer `<ext>` from the content when reasonably clear:
  - SQL -> `.sql`
  - Python -> `.py`
  - Java -> `.java`
  - Markdown or prose review text -> `.md`
  - JSON -> `.json`
  - YAML -> `.yaml`
  - TOML -> `.toml`
  - XML -> `.xml`
  - HTML -> `.html`
  - CSS -> `.css`
  - JavaScript -> `.js`
  - TypeScript -> `.ts`
  - Shell -> `.sh`
  - Unknown plain text -> `.txt`
- Put these materialized input files in `raw/code/` by default so the review has concrete file artifacts. Use another directory only if the user explicitly provides one.
- Preserve pasted content exactly when writing the materialized files, including indentation and trailing newline behavior when possible.
- After creating the materialized file1 and file2, use those two files as the normal inputs for the rest of this skill.
- Do not create `.diff`, HTML, screenshot, wiki, or WIKI-LOG artifacts for pasted-content intake.

## Naming

Create exactly one review anchor named:

```text
diff_<file1-name>_<file2-name>
```

Where:

- `<file1-name>` is the basename of file1, including its extension.
- `<file2-name>` is the basename of file2, including its extension.
- Replace path separators, spaces, and unsafe shell/path characters with `_`.
- Put the review anchor in the same directory as file2 unless the user provides another destination.

Examples:

- file1: `raw/code/version1_parser.py`
- file2: `raw/code/version2_parser.py`
- review anchor: `raw/code/diff_version1_parser_version2_parser.py`

Another example:

- file1: `raw/code/version1_dwd.sql`
- file2: `raw/code/version2_dwd.sql`
- review anchor: `raw/code/diff_version1_dwd_version2_dwd.sql`

## Workflow

1. Treat file1 as before content and file2 as after content.

2. Create the review anchor with file1 content.
   - Write exact file1 content to `diff_<file1-name>_<file2-name>`.
   - The review anchor must not contain file2 content yet.

3. Create the review baseline commit.
   - Stage only the review anchor.
   - Verify the pending baseline commit contains only the review anchor.
   - Commit with a concise message: `diff-show baseline diff_<file1-name>_<file2-name>`.

4. Apply file2 changes to the review anchor.
   - Prefer a Codex-visible edit method, especially `apply_patch`, so Codex's UI can surface an audit/review card.
   - Generate the patch from file1 -> file2 when practical, then apply that patch to the review anchor.
   - Do not use only shell copy commands such as `cp file2 diff_<file1>_<file2>` for the final review edit when a patch edit is feasible; Git diff may be correct while Codex UI does not surface a review card.
   - Preserve exact file2 content when possible, including trailing newline behavior.
   - Avoid shell-only post-processing after the Codex-visible edit. In particular, do not use a shell-only `truncate` or copy step after `apply_patch` just to repair trailing-newline behavior, because Codex's review panel may keep the earlier edit snapshot and then fail to render the right-side diff.
   - If file2 has no trailing newline and `apply_patch` would add one, choose a single finalization path before returning: either perform a Codex-visible reversible patch that leaves the review panel stable, or report the trailing-newline blocker instead of silently shell-fixing the file after the visible edit.

5. Verify the native review shape.
   - `git diff HEAD -- diff_<file1-name>_<file2-name>` must show the intended file1 -> file2 diff.
   - Compare the review-anchor diff with `git diff --no-index -- file1 file2`. Unexpected extra changes, including trailing-newline-only changes, must be fixed or called out before returning.
   - If verification catches a trailing-newline-only mismatch caused by the edit method, do not repair it with a shell-only write after the visible review edit; that can make Codex's right review pane hang on stale patch metadata.
   - `git status --short diff_<file1-name>_<file2-name>` should show the review anchor modified relative to the baseline commit.

1. On success, return exactly:

```text
请进行审查:<diff file name>
```

## Baseline Commit Rules

Staging safety:

- Before staging, inspect `git diff --cached --name-only`.
- If unrelated files are already staged, do not unstage them automatically.
- Prefer `git commit --only -- <review-anchor> -m "diff-show baseline <review-anchor>"` when possible so unrelated staged changes are not committed.
- After committing, verify the baseline commit contains only the review anchor. If not, stop and report the blocker.

## User Interaction

Default user experience should be simple:

- If the user says `diff-show`, `给我文件1和文件2的diff`, `直接审查`, or equivalent, run the full workflow and return `请进行审查` when successful.
- If the user says `diff-show` and pastes two code/text blocks instead of paths, first save them as typed files under `raw/code/`, then run the full workflow and return `请进行审查：<diff file name>` when successful.
- Do not ask “要不要 review” in the default path.
- Do not explain baseline commits, HEAD, index, or staging unless a blocker occurs or the user asks.

Ask a short question only when needed:

- If the user's wording explicitly forbids commits or review, ask before creating the baseline commit.
- If unrelated staged files prevent a safe baseline commit, ask the user to clear staged changes or explicitly authorize a safe alternative.
- If the pasted content language or extension is ambiguous but the diff can still be reviewed as text, default to `.txt` instead of blocking.

## Scope Guards

- Use this skill for two-file text comparison, not broad investigation.
- Do not fetch additional upstream/downstream code, SQL, or documents just because they are referenced.
- Do not turn a diff workflow into wiki ingest. Durable knowledge requires the separate `ingest` flow.
- Do not create per-run case files. If a run teaches a reusable process lesson, update `memory/generic-case.md` or `memory/skill-memory.md`; never add another case file.

## Companion Files

- `agents/openai.yaml`: display metadata and default prompt.
- `memory/skill-memory.md`: durable behavior rules for future diff runs.
- `memory/generic-case.md`: the single generic case. Modify this file when the generic workflow changes; do not add more cases.
- `references/automation-notes.md`: automation ideas that are not yet scripts.
