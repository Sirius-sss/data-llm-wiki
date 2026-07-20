---
source_platform: "aeolus+hive+dorado+query-editor"
source_type: "reference"
imported_at: "2026-07-15 16:40:00 +0800"
import_reason: "Platform investigation for Search Ads Traffic Metrics dataset, its backing tables, Inner Top4 Adload(User side), and the semantic difference between pseudo ads and soft ads."
---

# Platform Check: Search Ads Traffic Metrics

## Scope

- Business: `search`
- Dataset: `Search Ads Traffic Metrics` (`1276137`)
- Questions:
  - What are the dataset metadata and backing tables?
  - Which table actually produces `Inner Top4 Adload(User side)`?
  - Do `roi2_ad_type` and `is_soft_ad` come from the same source table, and are they semantically equivalent?

## Commands used

```bash
bytedcli aeolus dataset-fields -r sg 1276137
bytedcli aeolus dataset-model-info -r sg --app-id 801258 --dataset-id 1276137

bytedcli hive detail ad_dwa dwa_search_traffic_metrics_di_utc0 --region va
bytedcli hive ddl ad_dwa dwa_search_traffic_metrics_di_utc0 --region va
bytedcli hive detail ad_dwd dwd_search_traffic_user_metrics_detail_di_utc0 --region va
bytedcli hive ddl ad_dwd dwd_search_traffic_user_metrics_detail_di_utc0 --region va
bytedcli hive detail ad_dwd dwd_overseas_search_stats_hourly --region va
bytedcli hive ddl ad_dwd dwd_overseas_search_stats_hourly --region va

bytedcli dorado task get -r sg 304620016

BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id ch9djKZ1
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid ch9djKZ1
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id o5wUX95M
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid o5wUX95M
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id fFzxGbNJ
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid fFzxGbNJ

bytedcli aeolus query-editor query one -r va --queue root.macaw_adhoc --sql "..."
```

## Region caveat

- The consumer dataset itself is in `sg` Aeolus.
- In this investigation, `sg` Hive catalog calls for `dwa_search_traffic_metrics_di_utc0` and `dwd_search_traffic_user_metrics_detail_di_utc0` returned `HTTP 404` from the catalog gateway.
- To avoid blocking the ingest, table schema / DDL evidence was taken from the accessible `va` catalog mirror, while dataset metadata and producer SQL were still taken from `sg`.
- Raw row-level Query Editor access to `ad_dwd.dwd_overseas_search_stats_hourly` was denied by column permission, so numeric overlap proof was done on the accessible downstream detail table instead.

## Verified findings

1. Dataset `1276137` is named `Search Ads Traffic Metrics`, owner `liuhaotian.leeyx`, group `Search Ads DE`, region `sg`, app id `801258`.

2. The dataset is a hybrid model with two backing table nodes:
   - `ad_dwa.dwa_search_traffic_metrics_di_utc0`
   - `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`

3. The hybrid join keys include:
   - `p_date`
   - `search_new_source`
   - `zone`
   - `country_code`
   - `search_tab` (with a `toko_mall` adjustment when `app_id = 573733` on the traffic-metrics side)
   - `app_id`
   - `is_standalone_toko`

4. The dataset has required row filters on both backing nodes:
   - `p_date = ${date}` for `dwa_search_traffic_metrics_di_utc0`
   - `p_date = ${date}` for `dwa_search_traffic_ecom_metrics_di_utc0`

5. Dataset field metadata confirms:
   - `Inner Top4 Adload(User side)` = `sum([user_side_g_pos_0_to_3_ads_show_count]) / sum([position_0_to_3_search_result_show_cnt])`
   - `Inner 4+ Adload(User side)` = `sum([user_side_g_pos_4_plus_ads_show_count]) / sum([position_4_plus_search_result_show_cnt])`

6. Dataset model metadata confirms the four fields behind those two user-side metrics belong to `ad_dwa.dwa_search_traffic_metrics_di_utc0`, not the ecom node:
   - `user_side_g_pos_0_to_3_ads_show_count`
   - `user_side_g_pos_4_plus_ads_show_count`
   - `position_0_to_3_search_result_show_cnt`
   - `position_4_plus_search_result_show_cnt`

7. `ad_dwa.dwa_search_traffic_metrics_di_utc0` DDL contains all of the following fields:
   - `pseudo_ads_show_count`
   - `shop_soft_ads_show_count`
   - `roi2_ads_show_count`
   - `user_side_g_pos_0_to_3_ads_show_count`
   - `user_side_g_pos_4_plus_ads_show_count`
   - `position_0_to_3_search_result_show_cnt`
   - `position_4_plus_search_result_show_cnt`

8. `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0` DDL also contains those same pseudo / soft / roi2 / user-side fields. It is the direct upstream table referenced in the accessible SG producer SQL for `dwa_search_traffic_metrics_di_utc0`:

```sql
FROM ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0 main_tb
```

9. `ad_dwd.dwd_overseas_search_stats_hourly` is the source table where the raw field definitions live:

```sql
`roi2_ad_type` BIGINT COMMENT '2:pseudo ad, 1:roi2 ads.'
`is_soft_ad` BIGINT COMMENT 'Whether to search for soft ads (ROI2 Normal Ads without ad labels)'
```

10. The SG DWA producer SQL (`task_id = 304620016`) keeps pseudo and soft as separate concepts. Relevant evidence:
    - It separately aggregates `pseudo_ads_*`, `roi2_ads_show_count`, and `shop_soft_ads_*`
    - It annotates pseudo vs normal shop ads with comments:

```sql
--- 有单独伪广告计费部分 pseudo_ads_show_count-pseudo_ads_show_count_no_lift1
--2.是shop_ads广告,且该广告是pseudo ads (pseudo ads show>0)
--3.是shop_ads广告,且该广告是normal ads (pseudo ads show=0)
```

11. Numeric overlap proof on accessible downstream detail table (`ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`, `p_date='20260714'`, `zone='row'`):

| total_rows | pseudo_rows | soft_rows | both_rows | pseudo_only_rows | soft_only_rows |
|---:|---:|---:|---:|---:|---:|
| 7,589,595,611 | 158,720,809 | 89,324,678 | 49,712,542 | 109,008,267 | 39,612,136 |

12. Sample queries also returned both kinds of counterexamples on the same partition:
    - `pseudo_ads_show_count > 0 AND shop_soft_ads_show_count = 0`
    - `pseudo_ads_show_count = 0 AND shop_soft_ads_show_count > 0`

## Oceanus development task mapping for table ingest

- The relevant global development project id for these three search traffic tables is `1156`.
- `ad_dwa.dwa_search_traffic_metrics_di_utc0` resolves to Oceanus Global node `ch9djKZ1`, owner `liuhaotian.leeyx`, with mapped local task ids:
  - `Singapore=304620016`
  - `US-TTP=102320129`
  - `EU-TTP2=100006425`
  - direct development URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ch9djKZ1?project=global_1156`
- `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0` resolves to Oceanus Global node `o5wUX95M`, owner `liuhaotian.leeyx`, with mapped local task ids:
  - `Singapore=304585200`
  - `US-TTP=102320105`
  - `EU-TTP2=100003384`
  - direct development URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/o5wUX95M?project=global_1156`
- `ad_dwd.dwd_overseas_search_stats_hourly` resolves to Oceanus Global node `fFzxGbNJ`, owner `gezhipeng`, with mapped local task ids:
  - `Singapore=303015816`
  - `US-TTP=101545258`
  - `EU-TTP2=100011228`
  - direct development URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/fFzxGbNJ?project=global_1156`
- There is also another Oceanus node `isT6SECz` whose name resolves to `dwd_overseas_search_stats_hourly_view`. For the canonical raw table page, the correct development entry is `fFzxGbNJ`, because `node get fFzxGbNJ` resolves exactly to `dwd_overseas_search_stats_hourly` instead of the `_view` object.

## Working conclusion for ingest

- `Search Ads Traffic Metrics` is a hybrid consumer dataset. Its user-side Top4/4+ adload metrics come from `ad_dwa.dwa_search_traffic_metrics_di_utc0`, not from the ecom metrics node.
- `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0` is the accessible upstream rollup layer carrying pseudo / soft / roi2 / user-side fields into the DWA table.
- `roi2_ad_type` and `is_soft_ad` both originate from `ad_dwd.dwd_overseas_search_stats_hourly`, but their field comments are different by definition:
  - `roi2_ad_type = 2` means `pseudo ad`
  - `is_soft_ad = 1` means `ROI2 Normal Ads without ad labels`
- They are therefore not the same concept.
- The downstream overlap check further shows they are not the same set in data either, because both `pseudo_only_rows` and `soft_only_rows` are non-zero on the checked partition.
