---
source_platform: "cloud-docs+aeolus-cli"
source_type: "reference"
imported_at: "2026-07-16 16:11:36 +0800"
import_reason: "User asked what 'shuttle to dataset' means, what Shuttle is for, how it is used, and how it applies to the current search adgap / pv_min_gap case."
source_urls:
  - title: "Shuttle 产品使用说明"
    url: "https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/63fc816094e0ac022532bd01"
  - title: "Shuttle例行数据集看板 (Aeolus Routine Dataset Dashboard)"
    url: "https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/693033b43a29410577e02cb8"
  - title: "数据集同步设置"
    url: "https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/68048b5313ab27054aef874f"
  - title: "数据集的数据同步"
    url: "https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/680f65358b106c05699f305a"
  - title: "Shuttle上进行TTP合规取数"
    url: "https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/6819ecaefd8f6b05526d91df"
---

# Shuttle to Dataset platform reference

## Scope

- What Shuttle is
- What "shuttle to dataset" means in Aeolus terms
- How the Shuttle -> Aeolus dataset path works
- What matters for the current search adgap / pv_min_gap case

## Commands used

```bash
bytedcli aeolus shuttle --help

bytedcli cloud-docs search shuttle
bytedcli cloud-docs get 63fc816094e0ac022532bd01
bytedcli cloud-docs get 693033b43a29410577e02cb8
bytedcli cloud-docs get 68048b5313ab27054aef874f
bytedcli cloud-docs get 680f65358b106c05699f305a
bytedcli cloud-docs get 6819ecaefd8f6b05526d91df

bytedcli -j aeolus dataset-fields -r sg 1292403
```

## Source 1: Shuttle 产品使用说明

Source URL:

- `https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/63fc816094e0ac022532bd01`

Imported notes / excerpts:

- Shuttle is described as an Aeolus VA submodule for compliant overseas-data querying.
- It is positioned as a one-stop compliant query platform for RoW and TTP data, supporting multiple data centers and multiple data sources.
- The document explicitly says Shuttle query results can be exported to Aeolus visual query for charting and analysis, and can also be synchronized regularly into an Aeolus dataset.
- Core Shuttle concepts in the doc are:
  - tenant: an isolated workspace inside Shuttle, separate from ordinary Aeolus projects;
  - template: a SQL template that must be approved before compliant querying;
  - DECC Data: the registered field/schema set that constrains which fields can be queried and transmitted.
- The main usage paths are documented as:
  - join a tenant -> find an existing approved template -> run it;
  - join a tenant -> create template -> submit for approval -> approval passes -> run it.
- For TTP querying, the doc stresses that queried fields must be registered in DECC Data, and approved templates are required before execution.

## Source 2: Shuttle query result -> routine dataset

Source URLs:

- `https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/63fc816094e0ac022532bd01`
- `https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/693033b43a29410577e02cb8`

Imported notes / excerpts:

- The docs describe the path as: Shuttle query result -> create chart / visual query -> save chart -> create dataset -> optionally enable routine sync.
- The wording in the product doc is very explicit: after routine is enabled, it can be understood as using Shuttle SQL to create an Aeolus dataset, and the dataset will synchronize on schedule.
- The routine-dataset doc states:
  - if the dataset has not enabled routine sync yet, it will not update on schedule and some edit actions are unavailable;
  - after routine sync is enabled, dataset status becomes `定时同步`;
  - editing the routine dataset SQL jumps back to the underlying Shuttle template edit page;
  - modified Shuttle SQL needs to go through the approval / run flow again, and then the routine dataset will sync using the new template.
- The same doc also states: one Shuttle query task corresponds to one dataset.

## Source 3: What the dataset looks like after Shuttle

Source URLs:

- `https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/68048b5313ab27054aef874f`
- `https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/680f65358b106c05699f305a`

Imported notes / excerpts:

- Only extract datasets have sync settings; direct datasets do not have the concept of synchronization.
- The sync-settings doc says the extracted dataset will create and maintain its own storage table inside Aeolus, and sync the model result into that table.
- The docs list the dataset controls that become relevant after Shuttle has been saved as a routine dataset:
  - sync type: manual or scheduled;
  - sync frequency: minute / hour / day / week / month;
  - write partition granularity: day or hour;
  - lifecycle / retention;
  - dependency checks on upstream readiness;
  - monitoring and alerting;
  - queue / priority;
  - optional auto-refresh field behavior.
- The data-sync doc says the dataset detail page exposes:
  - sync status;
  - sync start / end time;
  - sync duration;
  - synced row count;
  - logs that jump to the underlying Dorado task.
- This means the result of "shuttle to dataset" is not "a new Dorado SQL table task you own by default" and not "a normal ad hoc temporary result only". It becomes an Aeolus extract dataset with sync lifecycle, dependency, and monitoring semantics.

## Source 4: Compliance constraints that still matter in Shuttle

Source URL:

- `https://cloud.bytedance.net/docs/aeolus/docs/63fc814694e0ac022532b7e3/6819ecaefd8f6b05526d91df`

Imported notes / excerpts:

- Shuttle docs distinguish Aggregated Data and Default Data channels.
- For TTP user-related aggregated data, the template must satisfy DECC / compliance constraints.
- Detection UV rules are emphasized:
  - USTTP aggregated results require detection_uv >= 1000 in the finest grouping;
  - EUTTP aggregated results use differential privacy and require detection_uv > 20, otherwise results can be zeroed.
- The doc explicitly warns that detection_uv cannot be mocked and fields must match the chosen DECC schema.
- For this reference, the important point is: if a future search use case wants to put TTP user-aggregated metrics into a Shuttle-driven dataset, the dataset path does not remove the template / DECC / detection_uv compliance requirements.

## Source 5: CLI status note

Command:

```bash
bytedcli aeolus shuttle --help
```

Observed output:

- `shuttle` is marked as `[deprecated: backend offline, use 'aeolus query-editor ...']` in bytedcli help.

Working note:

- Product-side docs still describe Shuttle as a live UI / workflow concept.
- CLI-side, the old `aeolus shuttle` command surface is deprecated, and `aeolus query-editor` is the current generic CLI-oriented query surface.
- For this import, do not treat the deprecated CLI flag as proof that the Shuttle product path is gone. It only proves the old CLI entry is no longer the preferred backend path.

## Current-case snapshot: search adgap / pv_min_gap PRD

Requirement reference:

- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/Users/bytedance/Desktop/data-llm-wiki/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)

The PRD asks for these additions or visible dimensions / metrics on the adgap board:

- `app_code`
- `Search Channel / Search Tag` for inner-vs-outer flow
- `is_ecom_intent`
- `is_local_service_poi_strong_intent`
- `pv_min_gap`
- `search_pv`

Current dataset field check run on `1292403` (`TTSA Adgap&Start Position`) at import time showed:

- already present:
  - `search_tab`
  - `Search Tab`
  - `rit`
  - `tag(必选)`
  - `ecom_intent_cate`
  - `is_ecom_intent`
  - `is_local_service_poi_strong_intent`
  - `search_pv`
- not found in the dataset-fields payload from this check:
  - `app_code`
  - `pv_min_gap`

Working note for this case:

- If someone says "mingap 交给他了" and that work is implemented by the Shuttle -> routine dataset path, the remaining gap is less likely to be the two intent bool fields, because they are already present in the checked dataset at import time.
- The remaining gaps are more likely to be:
  - getting `pv_min_gap` into the final consumer dataset used by the board;
  - deciding whether `app_code` still needs to be added to the same consumer dataset;
  - adapting the board filters / charts so they actually use the dataset fields that already exist.

## Practical interpretation for this case

- "shuttle to 数据集" should be read as: run or maintain a compliant Shuttle template, then save that result path into Aeolus as a routine extract dataset, and let the board consume that dataset.
- After that step, the artifact you see is an Aeolus dataset page with sync status, schedule, queue, dependency, monitoring, row-count, and backfill operations.
- If the senior is taking the `pv_min_gap` logic itself, the likely remaining work on your side is not "rebuild mingap logic again", but rather:
  - confirm which dataset the board should consume after his delivery;
  - check whether `app_code` still needs to be added;
  - wire the board selectors / charts to the delivered dataset fields;
  - do acceptance verification on the board behavior.
