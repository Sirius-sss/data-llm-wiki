# Diff Show Generic Case

This is the only maintained case for the `diff-show` skill. Do not add new case files. When future runs teach a reusable lesson, fold it back into this generic case or into `memory/skill-memory.md`.

## What This Case Represents

A generic two-artifact text comparison where the user wants Codex's native review UI immediately. Inputs may already be files, or they may be pasted text/code blocks that need to be materialized into files first.

The reusable pattern is:

1. receive two input artifacts;
2. if any input is pasted content, save it as a typed file under `raw/code/`;
3. treat file1 as before and file2 as after;
4. create `diff_<file1-name>_<file2-name>` with file1 content;
5. create a baseline commit containing only that diff anchor;
6. edit the diff anchor to file2 content using a Codex-visible edit method;
7. verify the diff anchor shows the same file1 -> file2 diff;
8. return only `请进行审查`.

## Required Artifact

- Review anchor: `diff_<file1-name>_<file2-name>`

Examples:

- file1: `raw/code/version1_parser.py`
- file2: `raw/code/version2_parser.py`
- anchor: `raw/code/diff_version1_parser.py_version2_parser.py`

- file1: `raw/code/foo_old.sql`
- file2: `raw/code/foo_new.sql`
- anchor: `raw/code/diff_foo_old.sql_foo_new.sql`

## Generic Steps

1. Lock and materialize the inputs.
   - Confirm exactly two artifacts if unclear.
   - File1 is before; file2 is after.
   - If an artifact is an existing path, use that file and stop if it is missing or binary.
   - If an artifact is pasted text/code, save it under `raw/code/` before continuing.
   - Preserve pasted filenames when supplied; otherwise name them `pasted_file1_<short-topic>.<ext>` and `pasted_file2_<short-topic>.<ext>`.
   - Infer extensions when clear: `.sql`, `.py`, `.java`, `.md`, `.json`, `.yaml`, `.toml`, `.xml`, `.html`, `.css`, `.js`, `.ts`, `.sh`; use `.txt` when unclear.

2. Build the review anchor name.
   - Use basenames, including extensions.
   - Replace path separators, spaces, and unsafe characters with `_`.
   - Put the anchor in file2's directory unless the user specifies another destination.

3. Create the baseline.
   - Write exact file1 content to the anchor.
   - Stage only the anchor.
   - Commit only the anchor with message `diff-show baseline <anchor>`.
   - If unrelated files are already staged, use a path-limited commit when safe; otherwise stop and ask for a safe path.

4. Apply after content.
   - Apply the file1 -> file2 change to the anchor with a Codex-visible edit method, preferably `apply_patch` when feasible.
   - Avoid shell-only copy/bulk writes for the final anchor edit when a patch edit is practical.
   - If retriggering an already-after anchor, use a reversible patch cycle: restore the file1 hunk, then reapply the file2 hunk.
   - Final anchor content must match file2 unless a blocker is reported.

5. Verify.
   - `git diff HEAD -- <anchor>` must show the intended file1 -> file2 diff.
   - Compare against `git diff --no-index -- file1 file2` and handle unexpected extras.
   - If verification fails, stop and report the blocker.

6. Finish.
   - Return only: `请进行审查`.
   - The success response must contain exactly that text and nothing else.

## Reusable Judgment Points

- Do not turn generic diff review into SQL-only behavior.
- Do not require existing paths when the user clearly pasted two reviewable text/code blocks; materialize pasted blocks as files first.
- Do not create version archive files from this skill unless the user separately asks for them.
- Do not use file1 or file2 themselves as the review surface; use the `diff_...` anchor.
- Do not include materialized pasted-input files in the baseline commit; the baseline commit is only for the review anchor.
- Do not rely on `git add` alone as the native review baseline.
- Do not commit file1, file2, skill files, or unrelated files in the baseline commit.
- Do not build a separate visual diff when native Codex review is the requested target.
- Do not turn a diff workflow into wiki ingest. Durable knowledge requires the separate `ingest` flow.

## When To Update This Case

Update this file only when a future run changes the generic two-file workflow, anchor naming, baseline strategy, or review handoff.

Do not update it for one-off filenames, specific metric names, screenshots, transient bugs, or ordinary execution history.
