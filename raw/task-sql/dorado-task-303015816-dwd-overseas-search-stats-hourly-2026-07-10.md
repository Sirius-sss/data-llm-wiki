# Dorado Task Evidence: `303015816` `dwd_overseas_search_stats_hourly`

- task_id: `303015816`
- task_name: `dwd_overseas_search_stats_hourly`
- region: `sg`
- project_id: `150000021`
- task_url: [dwd_overseas_search_stats_hourly](https://dataleap-sg.tiktok-row.net/dorado/development/node/303015816?groupName=sg&project=sg_150000021)
- captured_at: `2026-07-10`
- captured_by: `Codex`
- command:
  - `bytedcli --json dorado task code -r sg --task-id 303015816`

## Task-level facts

- Development entry: [Dorado task 303015816](https://dataleap-sg.tiktok-row.net/dorado/development/node/303015816?groupName=sg&project=sg_150000021)

## PRD-relevant SQL excerpt

```sql
INSERT OVERWRITE TABLE ad_dwd.dwd_overseas_search_stats_hourly
PARTITION(p_date='${date}',hour='${hour}',zone='{{zone}}')
SELECT
  req_id,
  dimension_data['search_id'] AS search_id,
  query,
  search_tab,
  search_new_source,
  label,
  ad_id,
  rit,
  country_code,
  g_pos,
  show_count,
  served_usd_cost AS dollar_cost,
  dimension_data,
  external_type,
  ecom_card_type,
  roi2_ad_type,
  is_soft_ad,
  dimension_data['inner_search_id'] AS inner_search_id,
  CAST(search_format_type AS BIGINT) AS search_format_type
FROM ad_dwd.dwd_adengine_ad_log_hi_utc0_view
WHERE p_date = '${date}'
  AND hour = '${hour}'
  AND (
    orit = 10000531
    OR rit IN (
      SELECT rit
      FROM ad_dim.dim_overseas_search_placement_rit_df_utc0
      WHERE p_date = '${date-1}'
    )
  )
  AND rit NOT IN (0,1)
```

## What this proves

- `ad_dwd.dwd_overseas_search_stats_hourly` is a current upstream fact source for the adgap base table.
- The table keeps search-ad event level fields needed for PV-level recomputation, including `search_id`, `inner_search_id`, `rit`, `g_pos`, `search_tab`, `search_new_source`, `show_count`, `dollar_cost`, `is_soft_ad`, `roi2_ad_type`, and `search_format_type`.
- The source of this DWD table is `ad_dwd.dwd_adengine_ad_log_hi_utc0_view`, constrained to search placement `rit` values.

## Caveat

- This evidence explains the current event source and key fields, not the full business semantics of every column.
