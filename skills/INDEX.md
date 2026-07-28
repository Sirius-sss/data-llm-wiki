# Skills Index

This directory stores private skills for the current user.

Use each skill according to its registered trigger. Most skills require an explicit invocation; `datapi-metadata-query` may also be routed when the user clearly asks to query or verify DataPi metadata.

## Registered Skills

| Skill | Trigger | File | Summary |
| --- | --- | --- | --- |
| `grilling` | The user explicitly asks to grill/stress-test a data-llm-wiki task, or a higher-level project skill needs a reusable clarification subroutine. | [grilling/SKILL.md](grilling/SKILL.md) | Ask one blocking question at a time, then return control to the user or calling skill; keep durable conclusions local unless a proper knowledge-base operation is explicitly requested. |
| `diff-show` | The user explicitly asks for `diff-show`, or asks to see the diff between two text/code/document files or pasted text/code blocks. | [diff-show/SKILL.md](diff-show/SKILL.md) | Show file1 and file2's native Codex diff through `diff_<file1-name>_<file2-name>`; pasted content is first saved as typed files under `raw/code/`. |
| `datapi-metadata-query` | The user explicitly invokes it, a higher-level project skill calls it, or the user clearly asks to query or verify DataPi fields, metrics, dimensions, aliases, adlog metadata, lineage, or real expressions; ordinary DataPi mentions without query intent do not trigger it. | [datapi-metadata-query/SKILL.md](datapi-metadata-query/SKILL.md) | Read-only lookup of DataPi metrics, dimensions, aliases, adlog metadata, and real expressions through an allowlisted CLI; never call write, approval, or ticket endpoints. |
| `workflow-dataset-to-fields` | The user explicitly asks for `workflow-dataset-to-fields`, dataset field heat, hot dimensions, an Aeolus dataset field inventory, or the legacy name `dataset-field-check`. | [workflow-dataset-to-fields/SKILL.md](workflow-dataset-to-fields/SKILL.md) | Invoke `grilling`, confirm dataset identity and output boundary, export all fields with heat, then append/create one field table plus a local explanation doc under `raw/references/`. |
| `workflow-table-to-fields` | The user explicitly asks for `workflow-table-to-fields`, Coral/Hive table field heat, schema inventory, or table field usage signals. | [workflow-table-to-fields/SKILL.md](workflow-table-to-fields/SKILL.md) | Invoke `grilling`, confirm table identity and output boundary, export Coral ordinary/partition fields with usage heat signals, then append/create one field table plus a local explanation doc under `raw/references/`. |
