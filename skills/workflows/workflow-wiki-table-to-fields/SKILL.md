---
name: workflow-wiki-table-to-fields
description: Export a Coral/Hive table's full field inventory, comments, AI descriptions, partition fields, and Coral field usage heat signals into a Feishu spreadsheet or local raw artifact, with a raw explanation note. Use only when explicitly requested or when the user asks for table field heat/schema inventory from Coral.
---

# workflow-wiki-table-to-fields

Use this skill only when the user explicitly asks for `workflow-wiki-table-to-fields`, asks to check a Coral/Hive table's fields, or asks for table field heat / schema inventory / field usage from Coral.

## Goal

For one user-specified Coral/Hive table, collect the current field inventory, partition fields, comments, AI descriptions, security labels, and field-level usage heat signals; then produce:

1. One field table artifact.
2. One local Markdown explanation document under `raw/references/` that links to the table artifact.

This skill is read-only against Coral/Hive/DataLeap during field export. It may also orchestrate a gated field ingest only when the user explicitly asks to `ingest` table fields. Even then, import/raw generation must happen first, and wiki ingest must wait for the user to check the generated field table and explicitly confirm that ingest may continue.

## Grill Before Running

Do not execute the field export until the minimum table identity and output destination are known. Before running, explicitly invoke the `grilling` atomic skill and use it to ask one blocking question at a time. The grilling boundary is: the table identity is confirmed, the output destination is confirmed, the Feishu target behavior is clear, and any Feishu target required by that destination is known. Do not import / generate raw artifacts before that boundary is reached.

Required table identity:

- Coral/Hive `region`, for example `sg`, `cn`, or `va`.
- Hive database name.
- Hive table name.

A Coral DataMap URL can satisfy database/table identity if it contains a parseable `qualifiedName`, for example `HiveTable:///db/table@cid`. Still confirm region when it is not obvious from the URL host or user context.

Also required before execution:

- Output destination choice: Feishu spreadsheet or local raw fallback.
- Feishu target behavior when a Feishu link is provided: append to an existing sheet or create a new sheet under a document/wiki/drive/folder target.

Helpful after the destination is chosen:

- Table display name if the user wants a custom artifact title; otherwise use the exact table name.
- If Feishu output is requested: the exact Feishu wiki/doc/folder/spreadsheet link or token.

If the user has not explicitly chosen Feishu or local output, call `grilling` before running. Ask whether the field table should be created or appended in Feishu; if yes, require the target link before running. Only use local fallback under `raw/references/` after the user explicitly says they do not need Feishu, do not have a Feishu target, or want local output. If the user says `row`, treat it as `raw/` in this repository.

Feishu target rules:

- If the user provides an existing Feishu spreadsheet link, append the field rows after the existing used range. Do not create a duplicate spreadsheet.
- If the user provides a Feishu wiki link, first run `lark-cli drive +inspect --url "{{url}}" --as user` to unwrap it. If the unwrapped object is a `sheet`, treat it as an existing spreadsheet append target.
- If the user provides a document-library / wiki / drive / folder container rather than a spreadsheet, create a new Feishu spreadsheet there. The spreadsheet title must equal the table name exactly unless the user explicitly requests another title.
- If the user gives a generic or ambiguous Feishu page, use `grilling` to confirm whether it is an append target or a container target before running.
- For append mode, inspect workbook metadata first, read the used range / last row, verify whether the first row already matches the Field Table Format header, then append only field rows after the last used row. If the target sheet is empty, write the header plus rows from `A1`.

## Import + Gated Ingest Boundary

Use this workflow for table field ingest requests instead of having the main agent invent an ad hoc table-field export process. The workflow boundary is intentionally two-stage:

1. Import stage: export the complete field table and write the raw Markdown explanation. Do not write `wiki/` yet.
2. Grill/check stage: show the user the table identity, table link/path, field count, partition fields, top usage fields, and the proposed core/other classification rule. Ask the user to check whether this is the right table and whether ingest should continue.
3. Ingest stage: continue only after the user clearly says the field table is correct and can be ingested. If the user says it is wrong, incomplete, or needs discussion, stop at raw/import and do not update `wiki/` or `WIKI-LOG.md`.

The grilling boundary for ingest is: table identity confirmed, raw field table produced, user has had a chance to inspect it, and the user explicitly confirms that ingest may proceed. This is separate from the pre-export grilling boundary above.

When continuing into ingest, obey repository `AGENTS.md`: choose one business, use the core-field判定规则 there, run `scripts/ingest_check.py --begin` before wiki writes, update `WIKI-LOG.md` with the wiki changes, and finish with `scripts/ingest_check.py --finish-version` on the same path set.

## Evidence And Commands

Primary Coral command:

```bash
bytedcli --site i18n-tt --json coral hive table get \
  --region {{region}} \
  --db-name {{database}} \
  --table-name {{table}}
```

Optional DDL cross-check:

```bash
bytedcli --site i18n-tt --json coral hive table ddl \
  --region {{region}} \
  --db-name {{database}} \
  --table-name {{table}}
```

The field list lives in `data.attributes.fields`; partition fields live in `data.attributes.partitionKeys`. Export both. Do not omit partition fields.

When Feishu output is requested and the target location is known:

1. Fetch Coral metadata into a temporary JSON file outside the repo.
2. Transform `fields` + `partitionKeys` into a CSV matching the Field Table Format.
3. If the target is an existing Feishu spreadsheet, append the CSV rows after the last used row. If the target is a container, create one Feishu spreadsheet from the CSV in the target location.
4. Write a local Markdown explanation document under `raw/references/` and point it at the Feishu spreadsheet link.

Do not also create a local Excel/CSV table when a Feishu spreadsheet was successfully created or appended. The Markdown explanation document is always local under `raw/references/`.

Append command shape for an existing Feishu spreadsheet:

```bash
# 1. If the user gave a wiki URL, unwrap it first.
lark-cli drive +inspect --as user --url "{{feishu_wiki_url}}"

# 2. Inspect workbook and current range.
lark-cli sheets +workbook-info --as user --spreadsheet-token "{{spreadsheet_token}}"
lark-cli sheets +csv-get --as user --spreadsheet-token "{{spreadsheet_token}}" --sheet-id "{{sheet_id}}" --range "A1:AF200"

# 3. Append or write rows. Use stdin for CSV payloads.
lark-cli sheets +csv-put --as user --spreadsheet-token "{{spreadsheet_token}}" --sheet-id "{{sheet_id}}" --start-cell "A{{start_row}}" --csv - < /tmp/{{table}}-coral-fields.csv
```

## Field Table Format

Use this field table format for table fields:

| Column | Required | Meaning |
| --- | --- | --- |
| `source` | yes | Retrieval source, normally `coral`. |
| `region` | yes | Coral/Hive region. |
| `database` | yes | Hive database. |
| `table` | yes | Hive table. |
| `qualifiedName` | yes | Coral qualifiedName. |
| `fieldKind` | yes | `field` or `partition_field`. |
| `fieldGuid` | no | Coral field GUID if returned. |
| `fieldIndex` | yes | Field index returned by Coral. |
| `fieldName` | yes | Field name exactly as returned. |
| `dataType` | yes | Field data type. |
| `comment` | no | Source table field comment. |
| `aiSimpleComment` | no | Coral AI short comment. |
| `aiComment` | no | Coral AI field explanation. |
| `aiCommentUpdateTime` | no | Coral AI comment update timestamp if returned. |
| `queryCount30Days` | yes | Field-level 30-day query count signal. |
| `queryCount7Days` | no | Field-level 7-day query count signal. |
| `queryCount60Days` | no | Field-level 60-day query count signal. |
| `queryCount90Days` | no | Field-level 90-day query count signal. |
| `queryUserNumber30Days` | no | Field-level 30-day query user count signal. |
| `inSelect` | yes | Whether Coral marks the field as used in SELECT. |
| `inSelectCount` | no | SELECT usage count. |
| `inSelectRatio` | no | SELECT usage ratio. |
| `inFilter` | yes | Whether Coral marks the field as used in WHERE/filter. |
| `inFilterCount` | no | Filter usage count. |
| `inFilterRatio` | no | Filter usage ratio. |
| `inGroupBy` | yes | Whether Coral marks the field as used in GROUP BY. |
| `inGroupByCount` | no | GROUP BY usage count. |
| `inGroupByRatio` | no | GROUP BY usage ratio. |
| `inJoin` | no | Whether Coral marks the field as used in JOIN. |
| `inJoinRatio` | no | JOIN usage ratio. |
| `frequencyLevel` | no | Coral field frequency level. |
| `viewCount` | no | Coral field view count if returned. |
| `assetRank` | no | Coral asset rank if returned. |
| `securityLabels` | no | Security labels, joined with `|`. |
| `enumValues` | no | Enum values if returned, joined with `|`. |
| `error` | no | Error text for failed table/field retrieval rows. |

## Field Heat Semantics

- Coral table metadata does not expose a single field literally named `heat` for Hive columns. Treat `queryCount30Days`, `queryCount7Days`, `queryCount60Days`, `queryCount90Days`, `inSelectCount`, `inFilterCount`, `inGroupByCount`, `inJoinRatio`, and `frequencyLevel` as the field heat / usage signals.
- Keep these signals separate in the table instead of collapsing them into one invented score, unless the user explicitly asks for a derived score.
- Preserve comments, AI comments, field names, and data types exactly as returned. Do not rewrite field names or invent business meanings.
- If the user asks for edit information, record what Coral returns: field comment, AI comment, AI comment update time, table source update time, and related timestamps. Do not claim full edit history or per-user edit diff unless a separate audit endpoint is found.

## Output Rules

- Table artifact columns must preserve the Field Table Format columns in the same order.
- The table artifact name must equal the Hive table name unless the user explicitly requests another title.
- The Markdown explanation document must include table identity, table link, total field count, partition field count, top fields by `queryCount30Days`, commands or data source used, and caveats about Coral heat semantics.
- Do not update `wiki/` or `WIKI-LOG.md` during import-only use.
- Do not update `wiki/` or `WIKI-LOG.md` merely because the user asked for field export / field check / heat check.
- If the user explicitly requested field `ingest`, still stop after raw/import until the user confirms that the generated field table is correct and ingest may continue.
- Do not run `scripts/ingest_check.py` for import-only use. For the gated ingest stage, run the repository ingest check exactly as required by `AGENTS.md`.

## Failure Handling

- If Coral auth fails, ask the user to refresh `bytedcli` login and stop.
- If database / table / region are inconsistent, stop and ask the user to confirm the canonical table identity.
- If Coral returns fields but no usage signals, still export the schema and record the heat caveat in the Markdown explanation doc.
- If Feishu creation or append fails after the user requested Feishu output, report the failure and ask whether to fall back to local raw output. Do not silently switch output destinations.

## Companion Files

- `references/table-field-workflow.md`: compact workflow notes and command examples.
- `agents/openai.yaml`: display metadata and default prompt.
