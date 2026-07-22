# Skills Index

This directory stores private skills for the current user.

Use a skill only when the user explicitly asks to use it. If the user does not mention a skill, do not route here by default.

## Registered Skills

| Skill | Trigger | File | Summary |
| --- | --- | --- | --- |
| `grilling` | The user explicitly asks to grill/stress-test a data-llm-wiki task, or a higher-level project skill needs a reusable clarification subroutine. | [grilling/SKILL.md](grilling/SKILL.md) | Ask one blocking question at a time, then return control to the user or calling skill; keep durable conclusions local unless a proper knowledge-base operation is explicitly requested. |
| `diff-show` | The user explicitly asks for `diff-show`, or asks to see the diff between two text/code/document files or pasted text/code blocks. | [diff-show/SKILL.md](diff-show/SKILL.md) | Show file1 and file2's native Codex diff through `diff_<file1-name>_<file2-name>`; pasted content is first saved as typed files under `raw/code/`. |
| `workflow-tech-design` | The user asks to clarify a data problem/requirement, get development advice, preserve tech design in raw, and optionally prepare a code/text diff review. | [workflow-tech-design/SKILL.md](workflow-tech-design/SKILL.md) | Call `grilling`, save tech design to `raw/references/`, and when target table/code changes are clear, call `diff-show` on the current and proposed text files without running ingest. |
| `workflow-sql-branch-patch-assistant` | The user has a reviewed tech design, requirement, or equivalent expectation and wants an implementation-ready SQL Patch Plan. | [workflow-sql-branch-patch-assistant/SKILL.md](workflow-sql-branch-patch-assistant/SKILL.md) | Map reviewed requirements to SQL patch steps; call `grilling` for blockers and `diff-show` for controlled before/after SQL review. |
| `workflow-sql-draft-updater` | The user has a reviewed PatchSpec and wants to apply it to a local SQL file or authorized platform draft. | [workflow-sql-draft-updater/SKILL.md](workflow-sql-draft-updater/SKILL.md) | Apply reviewed patch steps with source/version/schema checks and explicit save authorization. |
| `workflow-sql-test-table-validator` | The user wants to validate patched SQL, a saved draft, or test output against reviewed expectations. | [workflow-sql-test-table-validator/SKILL.md](workflow-sql-test-table-validator/SKILL.md) | Build scoped validation checks and report pass/fail/inconclusive/blocked without changing SQL or wiki. |
