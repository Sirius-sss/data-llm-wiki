# Lineage Evidence: adgap PV MinGap + intent filters

- captured_at: `2026-07-10`
- captured_by: `Codex`
- evidence sources:
  - [raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md)
  - [raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md)
  - [raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md)
  - [raw/datasets/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/datasets/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md)

## Verified current path

1. `ad_dwd.dwd_adengine_ad_log_hi_utc0_view`
2. Dorado task `303015816` writes `ad_dwd.dwd_overseas_search_stats_hourly`
3. Dorado task `304619927` reads `ad_dwd.dwd_overseas_search_stats_hourly`
4. Task `304619927` joins `ad_dim.dim_search_session_info_di_utc0` on `search_id` to bring `ecom_intent_cate`
5. Task `304619927` writes `ad_dwa.dwa_search_traffic_adgap_di_utc0`
6. Aeolus dataset `1292403` reads `ad_dwa.dwa_search_traffic_adgap_di_utc0`
7. The adgap offline dashboard consumes dataset `1292403`

## PRD-only or not fully verified yet

- The PRD's PV-granularity SQL clue also mentions:
  - `origin_log.dwm_ablog_uid_vid_df_view`
  - `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`
- The PRD requires two filters:
  - `Is E-commerce Intent`
  - `Is Life Service Intent`
- Current verified production evidence only shows `ecom_intent_cate`; the canonical source field for life-service intent is still unresolved.

## Consequence for ingest

- The current wiki can safely state the existing e-commerce-intent path.
- The current wiki should treat life-service intent as an implementation gap, not an already-landed field.
