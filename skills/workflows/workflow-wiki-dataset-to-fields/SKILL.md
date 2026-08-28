---
name: workflow-wiki-dataset-to-fields
description: Export one Aeolus dataset's field inventory, roles, expressions, descriptions, and heat into a Feishu spreadsheet or local raw artifact, with gated wiki ingest only after explicit confirmation.
---

# workflow-wiki-dataset-to-fields

Use this skill only when the user explicitly asks for `workflow-wiki-dataset-to-fields`, asks to check an Aeolus dataset's fields, or asks for dataset field heat / hot dimensions / metric-field inventory. `dataset-field-check` is the old name; treat it only as a legacy alias and prefer the new skill name in responses and docs.

## Goal

For one user-specified Aeolus dataset, collect the current field inventory, dimension / metric labels, expressions, descriptions, and field heat; then produce:

1. One field table artifact.
2. One local Markdown explanation document under `raw/references/` that links to the table artifact.

This skill is read-only against Aeolus/DataHub during field export. It may also orchestrate a gated field ingest only when the user explicitly asks to `ingest` dataset fields. Even then, import/raw generation must happen first, and wiki ingest must wait for the user to check the generated field table and explicitly confirm that ingest may continue.

## Grill Before Running

Do not execute the field export until the minimum dataset identity and output destination are known. Before running, explicitly invoke the `grilling` atomic skill and use it to ask one blocking question at a time. The grilling boundary is: the dataset identity is confirmed, the output destination is confirmed, the Feishu target behavior is clear, and any Feishu target required by that destination is known. Do not import / generate raw artifacts before that boundary is reached.

Required:

- Aeolus `region`, for example `sg`, `va`, or `cn`.
- Aeolus `app_id`.
- Aeolus `dataset_id`.

Also required before execution:

- Output destination choice: Feishu spreadsheet or local Excel fallback.
- Feishu target behavior when a Feishu link is provided: append to an existing sheet or create a new sheet under a document/wiki/drive target.

Helpful after the destination is chosen:

- Dataset display name.
- If Feishu output is requested: the exact Feishu wiki/doc/folder link or token where the new spreadsheet should be created.

If the user has not explicitly chosen Feishu or local output, call `grilling` before running. Ask whether the table should be created in Feishu; if yes, require the target document/wiki/drive link before running. Only use the local fallback under `raw/references/` after the user explicitly says they do not need Feishu, do not have a Feishu target, or want local output. If the user says `row`, treat it as `raw/` in this repository.

Feishu target rules:

- If the user provides an existing Feishu spreadsheet link, append the field rows after the existing used range. Do not create a duplicate spreadsheet.
- If the user provides a document-library / wiki / drive / folder link rather than a spreadsheet, create a new Feishu spreadsheet there. The spreadsheet title must equal the dataset display name exactly.
- If the user gives a generic or ambiguous Feishu page, use `grilling` to confirm whether it is an append target or a container target before running.
- For append mode, inspect workbook metadata first, read the used range / last row, verify whether the first row already matches the Field Table Format header, then append only field rows after the last used row. If the target sheet is empty, write the header plus rows from `A1`.

## Import + Gated Ingest Boundary

Use this workflow for dataset field ingest requests instead of having the main agent invent an ad hoc field-export process. The workflow boundary is intentionally two-stage:

1. Import stage: export the complete field table and write the raw Markdown explanation. Do not write `wiki/` yet.
2. Grill/check stage: show the user the dataset identity, table link/path, field count, role counts, top hot fields, and the proposed core/other classification rule. Ask the user to check whether this is the right dataset and whether ingest should continue.
3. Ingest stage: continue only after the user clearly says the field table is correct and can be ingested. If the user says it is wrong, incomplete, or needs discussion, stop at raw/import and do not update `wiki/` or `WIKI-LOG.md`.

The grilling boundary for ingest is: dataset identity confirmed, raw field table produced, user has had a chance to inspect it, and the user explicitly confirms that ingest may proceed. This is separate from the pre-export grilling boundary above.

When continuing into ingest, obey repository `AGENTS.md`: choose one business, use the core-field判定规则 there, run `scripts/ingest_check.py --begin` before wiki writes, update `WIKI-LOG.md` with the wiki changes, and finish with `scripts/ingest_check.py --finish-version` on the same path set.

## Evidence And Commands

Use the repository script for the heat-bearing field export. It uses local `bytedcli` Aeolus helpers for authentication and calls the Aeolus `previewDimMetList` dataFactory endpoint. The script is read-only and does not print auth headers. The normal `bytedcli aeolus dataset-fields` command can cross-check fields, roles, and expressions, but does not currently expose `heat` or a heat-window option.

Local fallback command:

```bash
python3 skills/workflows/workflow-wiki-dataset-to-fields/scripts/dataset_field_check.py \
  --region {{region}} \
  --app-id {{app_id}} \
  --dataset-id {{dataset_id}} \
  --dataset-name "{{dataset_name}}"
```

The local fallback creates one `.xlsx` table and one `.md` explanation document in `raw/references/`.

When Feishu output is requested and the target location is known:

1. Export a temporary CSV with field heat:

```bash
node skills/workflows/workflow-wiki-dataset-to-fields/scripts/export_aeolus_field_heat.mjs \
  --region {{region}} \
  --app-id {{app_id}} \
  --dataset-id {{dataset_id}} \
  --dataset-name "{{dataset_name}}" \
  --out /tmp/aeolus-dataset-{{dataset_id}}-field-check.csv
```

2. If the target is an existing Feishu spreadsheet, append the CSV rows after the last used row. If the target is a document-library / wiki / drive / folder container, create one Feishu spreadsheet from that CSV in the target location using the appropriate Lark sheet/drive tools. The spreadsheet title must equal the dataset display name exactly.
3. Write only the local Markdown explanation document and point it at the Feishu spreadsheet link:

```bash
python3 skills/workflows/workflow-wiki-dataset-to-fields/scripts/dataset_field_check.py \
  --region {{region}} \
  --app-id {{app_id}} \
  --dataset-id {{dataset_id}} \
  --dataset-name "{{dataset_name}}" \
  --input-csv /tmp/aeolus-dataset-{{dataset_id}}-field-check.csv \
  --table-link "{{feishu_sheet_url}}"
```

Do not also create a local Excel table when a Feishu spreadsheet was successfully created or appended. The Markdown explanation document is always local under `raw/references/`.

Append command shape for an existing Feishu spreadsheet:

```bash
# 1. Inspect workbook and current range.
lark-cli sheets +workbook-info --as user --url "{{feishu_sheet_url}}" --json
lark-cli sheets +csv-get --as user --url "{{feishu_sheet_url}}" --sheet-id {{sheet_id}} --range A1:U1 --format csv

# 2. Append rows after the last used row. Use a CSV without the header when A1:U1 already matches the Field Table Format.
lark-cli sheets +csv-put --as user --url "{{feishu_sheet_url}}" --sheet-id {{sheet_id}} --start-cell A{{last_row_plus_1}} --csv @{{field_rows_without_header_csv}}
```

## Field Table Format

Use this field table format, matching the Feishu template at `https://bytedance.larkoffice.com/wiki/HQgDwPNAIim8iPkziCNclhsWnxc`:

| Column | Required | Meaning |
| --- | --- | --- |
| `source` | yes | Retrieval source, such as `single`, `datahub`, or `aeolus_app`. |
| `region` | yes | Aeolus region. |
| `appId` | yes | Aeolus app id. |
| `datasetId` | yes | Aeolus dataset id. |
| `datasetName` | yes | Dataset display name. |
| `groupName` | no | Dataset group name if returned. |
| `accessCount` | no | Dataset-level access count if returned. |
| `datahubNodeId` | no | DataHub node id when discovered from DataHub. |
| `datahubPath` | no | DataHub path when discovered from DataHub. |
| `fieldId` | yes | Aeolus field id. |
| `fieldName` | yes | Field display name. |
| `role` | yes | Field role: `dimension` or `metric`. |
| `mapType` | no | Aeolus map type. |
| `dataType` | yes | Field data type. |
| `expr` | yes | Field expression shown by Aeolus. |
| `fullExpr` | no | Expanded expression if returned. |
| `descr` | no | Field description/comment. |
| `heat` | yes | Field heat from Aeolus field preview endpoint. |
| `fieldSource` | no | Source-field mapping JSON returned by Aeolus. |
| `owner` | no | Dataset owner if returned. |
| `error` | no | Error text for failed dataset/field retrieval rows. |

## Field Semantics

- The field table should include all returned fields, not only dimensions.
- Preserve Aeolus dimension / metric role labels. If `bytedcli --json aeolus dataset-fields` is available for the same dataset, use it to cross-check role labels and field expressions; do not overwrite conflicts silently.
- Treat `heat` as Aeolus field query heat from the field table endpoint. Aeolus dataManage frontend text labels it as recent-30-day field query count; however, the API response only returns a numeric `heat` and no window metadata. Do not claim backend implementation details beyond that frontend-visible semantics.
- Do not try to request custom 50/60/90-day dataset field heat from `previewDimMetList`; the real dataManage request has no day/window parameter, and common candidate parameters have been observed to return identical values.
- Record caveats in the Markdown doc when heat is missing, when the field endpoint returns errors, or when the user asks for a custom heat window that the current endpoint cannot provide.
- Keep expressions and descriptions exactly as returned; do not rewrite field names or invent business meanings.

## Output Rules

- Table artifact columns must preserve the Field Table Format columns in the same order.
- The table artifact name must equal the dataset display name. For local fallback, use the dataset display name as the Excel workbook filename, and keep the Markdown explanation document separate.
- The Markdown explanation document must include dataset identity, table link, total field count, dimension / metric count, top hot fields, commands or data source used, and caveats.
- Do not update `wiki/` or `WIKI-LOG.md` during import-only use.
- Do not update `wiki/` or `WIKI-LOG.md` merely because the user asked for field export / field check / heat check.
- If the user explicitly requested field `ingest`, still stop after raw/import until the user confirms that the generated field table is correct and ingest may continue.
- Do not run `scripts/ingest_check.py` for import-only use. For the gated ingest stage, run the repository ingest check exactly as required by `AGENTS.md`.

## Failure Handling

- If Aeolus auth fails, ask the user to refresh `bytedcli` login and stop.
- If app_id / dataset_id / region are inconsistent, stop and ask the user to confirm the canonical dataset identity.
- If Feishu creation fails after the user requested Feishu output, report the failure and ask whether to fall back to local Excel. Do not silently switch output destinations.
