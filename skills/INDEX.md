# Skills Index

This directory stores private skills for the current user.

Use a skill only when the user explicitly asks to use it. If the user does not mention a skill, do not route here by default.

## Registered Skills

| Skill | Trigger | File | Summary |
| --- | --- | --- | --- |
| `grilling` | The user explicitly asks to grill/stress-test a data-llm-wiki task, or a higher-level project skill needs a reusable clarification subroutine. | [grilling/SKILL.md](grilling/SKILL.md) | Ask one blocking question at a time, then return control to the user or calling skill; keep durable conclusions local unless a proper knowledge-base operation is explicitly requested. |
| `diff-show` | The user explicitly asks for `diff-show`, or asks to see the diff between two text/code/document files or pasted text/code blocks. | [diff-show/SKILL.md](diff-show/SKILL.md) | Show file1 and file2's native Codex diff through `diff_<file1-name>_<file2-name>`; pasted content is first saved as typed files under `raw/code/`. |
| `workflow-dataset-to-fields` | The user explicitly asks for `workflow-dataset-to-fields`, dataset field heat, hot dimensions, an Aeolus dataset field inventory, or the legacy name `dataset-field-check`. | [workflow-dataset-to-fields/SKILL.md](workflow-dataset-to-fields/SKILL.md) | Invoke `grilling`, confirm dataset identity and output boundary, export all fields with heat, then append/create one field table plus a local explanation doc under `raw/references/`. |
| `workflow-table-to-fields` | The user explicitly asks for `workflow-table-to-fields`, Coral/Hive table field heat, schema inventory, or table field usage signals. | [workflow-table-to-fields/SKILL.md](workflow-table-to-fields/SKILL.md) | Invoke `grilling`, confirm table identity and output boundary, export Coral ordinary/partition fields with usage heat signals, then append/create one field table plus a local explanation doc under `raw/references/`. |
