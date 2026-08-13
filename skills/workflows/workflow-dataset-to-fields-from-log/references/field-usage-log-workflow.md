# Field Usage Log Workflow

## Source Semantics

The current source is a Lark sheet snapshot exported from an Aeolus temp query:

`https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951`

The temp query's known semantics from prior inspection:

- `dataset_field_uv`: distinct Aeolus query users using the field in the log window.
- `dataset_field_pv`: field usage query count / occurrence count from merged Aeolus log sources.
- Snapshot `p_date`: result partition date.
- Log window: `${date-179}` through `${date}`, so an adopted snapshot is a rolling 180-day view ending at `p_date`.
- It merges multiple Aeolus usage sources because each source has gaps; PV/UV is selected from the merged result.

Do not describe this as product/user traffic UV. It is query-user UV from Aeolus usage logs.

## Allowed Dataset Scope

The workflow is scoped to the four traffic datasets:

| Dataset | Notes |
| --- | --- |
| `Search Ads Traffic Metrics` | Traffic main dataset. |
| `Search Intent Dataset New SG` | Intent traffic dataset. |
| `Search Ecom Intent Traffic Dataset(Global,UTC0)` | Ecom intent traffic dataset. |
| `TTSA Vertical Traffic Dataset( Global ,UTC0)` | Vertical traffic dataset. |

If the source contains other datasets, filter them out and report the excluded count.

## Diff Report Checklist

The import/diff report should include:

- Source link or local path.
- Snapshot date and interpreted 180-day window.
- Total rows and row count by dataset.
- Missing required columns.
- Fields missing role/expression metadata after joining local raw evidence.
- Top 20 fields by UV and by PV for each dataset.
- Candidate promotions to core.
- Candidate downgrades to other, with consecutive-low-snapshot requirement noted.
- Conflicts where old Aeolus `heat` and log UV/PV disagree materially.

## Comparison Guidance

When comparing to existing wiki pages, use the per-dataset row in the `同名 / 近似字段差异` table when available. A metric page may aggregate several datasets, so do not compare a field's global maximum old heat to a single dataset's log PV/UV without saying so.

Good comparison row shape:

| Dataset | Field | Old heat source | Old heat | Log PV | Log UV | Suggested action |
| --- | --- | --- | ---: | ---: | ---: | --- |

## Maintenance Guidance

- Adopted snapshots should be versioned in `raw/references/`.
- The newest snapshot should not overwrite prior snapshots.
- A core downgrade requires repeated low usage or explicit user judgment.
- A promotion can happen on one snapshot if UV/PV is high and the field has reusable business meaning.
- Prefer preserving pages and changing classification/tags over deletion.
