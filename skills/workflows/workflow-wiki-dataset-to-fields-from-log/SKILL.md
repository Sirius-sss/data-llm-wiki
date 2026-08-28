---
name: workflow-wiki-dataset-to-fields-from-log
description: Use only when explicitly asked for `workflow-wiki-dataset-to-fields-from-log` or asked to ingest/classify fields for the four Search traffic datasets from the Aeolus field usage PV/UV log sheet. This workflow imports a field-usage snapshot from the configured Lark spreadsheet or downloaded export, compares it with existing dataset field evidence, and gates any wiki metric/dimension ingest until the user confirms.
---

# workflow-wiki-dataset-to-fields-from-log

Use this workflow only for the log-based field usage route. Do not replace or edit `workflow-wiki-dataset-to-fields`; that older workflow remains the field-inventory route based on Aeolus dataset fields and the preview endpoint heat.

## Goal

Use the Aeolus field usage PV/UV log snapshot to classify and, after confirmation, ingest fields for exactly these four Search traffic datasets:

- `Search Ads Traffic Metrics`
- `Search Intent Dataset New SG`
- `Search Ecom Intent Traffic Dataset(Global,UTC0)`
- `TTSA Vertical Traffic Dataset( Global ,UTC0)`

The usage log source is the Lark sheet snapshot at `https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951`, or a downloaded CSV/XLSX exported from that sheet. The source represents field usage from Aeolus query logs, not the old `previewDimMetList` heat.

## Hard Boundary

- Do not write `wiki/` or `WIKI-LOG.md` during the import / comparison stage.
- Do not run this workflow for arbitrary datasets. If the user asks for a fifth dataset, stop and invoke `grilling` to confirm whether this workflow should be extended.
- Do not delete field pages automatically. Low usage can suggest downgrade or tagging, not deletion.
- Do not use `previewDimMetList` heat as the primary usage signal when the log snapshot covers the field.
- Continue into ingest only after the user explicitly confirms the snapshot and the proposed changes.

## Input Requirements

Before import, invoke `grilling` if any P0 item is unclear:

- Source: Lark sheet URL, or local downloaded CSV/XLSX path.
- Snapshot date / `p_date` used by the source.
- Whether the user wants import-only, diff report, or confirmed ingest.
- Business direction; default is `search` only if the four dataset names above match.

The imported table must preserve at least:

| Column | Required | Meaning |
| --- | --- | --- |
| `p_date` | recommended | Snapshot partition date. |
| `unique_dataset_id` | recommended | `<app_id>-<dataset_id>` if available. |
| `dataset_id` | yes | Aeolus dataset id. |
| `dataset_name` | yes | Dataset display name. |
| `dataset_field` | yes | Field display name / field name. |
| `dataset_field_pv` | yes | Field usage PV from logs. |
| `dataset_field_uv` | yes | Distinct Aeolus query users using the field. |
| `dataset_field_category_name` | optional | Category / role hint if available. |
| `map_type` | optional | Aeolus field type hint if available. |

If role, data type, expression, or description are missing from the log snapshot, join against existing raw field inventories from `workflow-wiki-dataset-to-fields` or read-only Aeolus `dataset-fields`; keep the usage PV/UV from the log snapshot.

## Workflow

1. Import the log snapshot into `raw/references/` as versioned evidence, for example `aeolus-field-usage-log-<p_date>.csv` and `aeolus-field-usage-log-<p_date>.md`.
2. Validate that the snapshot contains only, or can be filtered to, the four allowed dataset names.
3. Join field usage rows with existing raw field metadata for role, expression, data type, and description.
4. Generate a comparison report under `raw/references/`, for example `aeolus-field-usage-log-diff-<p_date>.md`.
5. Show the user: snapshot date, source link/path, row counts, missing metadata count, top fields by UV/PV, and proposed core/other moves.
6. Stop. Continue to ingest only after the user explicitly says the report is correct and can be ingested.

## Classification Rules

Use `dataset_field_uv` as the primary heat signal and `dataset_field_pv` as the secondary signal.

For each dataset and role separately:

1. If `dataset_field_uv > 0`, rank by `dataset_field_uv desc`, then `dataset_field_pv desc`.
2. Else if UV is missing but PV exists, rank by `dataset_field_pv desc` and mark the evidence as PV-only.
3. Else fallback to old Aeolus `heat` only when no log row covers the field, and mark the fallback clearly.

Metric core / other:

1. If the metric is a pure technical intermediate, one-off display column, low-usage long-tail variant, or lacks reusable business meaning, classify as `other`.
2. Else if it is Top 20% by log UV/PV within the same dataset's metrics, classify as `core`.
3. Else if it is a foundation metric such as PV/UV, show, click, convert, cost, revenue, GMV, CTR/CVR/CPA/PVR/CPM/adload, classify as `core`.
4. Else if it is a numerator/denominator for a core derived metric, or reused by multiple core datasets, classify as `core`.
5. Else classify as `other`.

Metric maintenance tag:

- `foundation`: shared, basic, or口径复用 metric.
- `local`: dataset-local, scenario-local, or low-frequency metric.

Dimension core / other:

1. If the dimension is Top 20% by log UV/PV within the same dataset's dimensions and has business slicing meaning, classify as `core`.
2. Else if it is a main drill-down dimension such as country/region, entry/search tab, app, industry/vertical, intent/tag, experiment, traffic type, ad position, user/request type, classify as `core`.
3. Else if it is a join key, required filter, main group key, or controls metric boundary, classify as `core`.
4. Else if enum/mapping differences are complex and likely to affect QA or development, classify as `core` with reason.
5. Else classify as `other`.

Dimension maintenance tag:

- `public_large`: partition, time, technical filter, or ultra-common dimension; link only 1-2 representative core assets.
- `shared_core`: common business slicing dimension reused by multiple core datasets/tables/dashboards; link authoritative source and core consumers, and document口径 differences.
- `local`: local dataset/table/scenario dimension; link all known related dataset/table wiki pages.

## Periodic Maintenance

Treat every new log export as a snapshot, never as an overwrite.

- Keep raw snapshots by date.
- Compare the newest snapshot with the prior adopted snapshot.
- Promote to core when a field newly crosses the core rule and has clear meaning.
- Do not downgrade from core to other on one low-usage snapshot; require at least two consecutive adopted snapshots with low UV/PV unless the page is clearly wrong.
- Prefer moving core -> other or adding `usage_declining` / `low_usage` notes over deleting pages.
- Never delete field pages without explicit user confirmation naming deletion.

## Ingest Stage

Only after user confirmation:

1. Use the repository `AGENTS.md` ingest rules.
2. Touch one business only: `search`.
3. Write metrics under `wiki/search/metrics/{core,other}/` and dimensions under `wiki/search/dimensions/{core,other}/`.
4. Write the adopted snapshot source and PV/UV values into the field page evidence / usage section.
5. Run `scripts/ingest_check.py --begin` before wiki writes and `--finish-version` after, with the same path set.
6. Update `WIKI-LOG.md` only in the confirmed ingest stage.

## Companion Reference

- `references/field-usage-log-workflow.md`: source SQL semantics, PV/UV meaning, and report checklist.
