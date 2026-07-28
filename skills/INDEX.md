# Skills Index

This directory stores private skills for the current user.

Use each skill according to its registered trigger. Most skills require an explicit invocation; `datapi-metadata-query` may also be routed when the user clearly asks to query or verify DataPi metadata.

## Atomic Skills

| Skill | Trigger | File | Summary |
| --- | --- | --- | --- |
| `grilling` | The user explicitly asks to grill/stress-test a data-llm-wiki task, or a higher-level project skill needs a reusable clarification subroutine. | [atomic/grilling/SKILL.md](atomic/grilling/SKILL.md) | Ask one blocking question at a time, then return control to the user or calling skill; keep durable conclusions local unless a proper knowledge-base operation is explicitly requested. |
| `diff-show` | The user explicitly asks for `diff-show`, or asks to see the diff between two text/code/document files or pasted text/code blocks. | [atomic/diff-show/SKILL.md](atomic/diff-show/SKILL.md) | Show file1 and file2's native Codex diff through `diff_<file1-name>_<file2-name>`; pasted content is first saved as typed files under `raw/code/`. |
| `datapi-metadata-query` | The user explicitly invokes it, a higher-level project skill calls it, or the user clearly asks to query or verify DataPi fields, metrics, dimensions, aliases, adlog metadata, lineage, or real expressions; ordinary DataPi mentions without query intent do not trigger it. | [atomic/datapi-metadata-query/SKILL.md](atomic/datapi-metadata-query/SKILL.md) | Read-only lookup of DataPi metrics, dimensions, aliases, adlog metadata, and real expressions through an allowlisted CLI; never call write, approval, or ticket endpoints. |

## Workflow Skills

| Skill | Trigger | File | Summary |
| --- | --- | --- | --- |
| `workflow-dataset-to-fields` | The user explicitly asks for `workflow-dataset-to-fields`, dataset field heat, hot dimensions, an Aeolus dataset field inventory, or the legacy name `dataset-field-check`. | [workflows/workflow-dataset-to-fields/SKILL.md](workflows/workflow-dataset-to-fields/SKILL.md) | Invoke `grilling`, confirm dataset identity and output boundary, export all fields with heat, then append/create one field table plus a local explanation doc under `raw/references/`. |
| `workflow-dataset-to-fields-from-log` | The user explicitly asks for `workflow-dataset-to-fields-from-log`, log-based dataset field PV/UV, or field ingest/classification for the four Search traffic datasets from the Aeolus usage log sheet. | [workflows/workflow-dataset-to-fields-from-log/SKILL.md](workflows/workflow-dataset-to-fields-from-log/SKILL.md) | Import the Aeolus field usage PV/UV snapshot, filter to the four Search traffic datasets, join existing field metadata, produce a raw diff/classification report, then wait for explicit ingest confirmation. |
| `workflow-table-to-fields` | The user explicitly asks for `workflow-table-to-fields`, Coral/Hive table field heat, schema inventory, or table field usage signals. | [workflows/workflow-table-to-fields/SKILL.md](workflows/workflow-table-to-fields/SKILL.md) | Invoke `grilling`, confirm table identity and output boundary, export Coral ordinary/partition fields with usage heat signals, then append/create one field table plus a local explanation doc under `raw/references/`. |
| `workflow-tech-design` | The user explicitly asks for `workflow-tech-design`, or asks to write, grill, review, or improve a KDB Tech Design for Search Ads data-platform work. | [workflows/workflow-tech-design/SKILL.md](workflows/workflow-tech-design/SKILL.md) | Resolve only P0 draft-gating boundaries through `grilling` (template, online landing doc link, local dev doc, author, topic, sources, blocking implementation direction), then draft with the selected simple/complex format and maintain `开发文档-<topic>-codex.md` as the local working record. |
