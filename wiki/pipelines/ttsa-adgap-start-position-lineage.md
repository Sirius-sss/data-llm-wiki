---
type: pipeline
title: TTSA Adgap&Start Position lineage
created: 2026-07-10
description: 从搜索广告日志明细到 `TTSA Adgap&Start Position` 数据集的主干血缘，以及当前已验证的意图字段接入状态。
tags:
  - pipeline
  - lineage
  - TTSA Adgap&Start Position
  - aeolus.dataset.1292403
  - ad_dwa.dwa_search_traffic_adgap_di_utc0
  - ad_dwd.dwd_overseas_search_stats_hourly
  - ad_dwd.dwd_adengine_ad_log_hi_utc0_view
  - ad_dim.dim_search_session_info_di_utc0
  - ad_dim.dim_overseas_ad
  - ad_dim.dim_overseas_search_placement_rit_df_utc0
---

# Pipeline: `TTSA Adgap&Start Position` lineage

## 主干路径

```mermaid
flowchart LR
    A["ad_dwd.dwd_adengine_ad_log_hi_utc0_view"] --> B["Dorado 303015816\ndwd_overseas_search_stats_hourly"]
    B --> C["ad_dwd.dwd_overseas_search_stats_hourly"]
    C --> D["Dorado 304619927\ndwa_search_traffic_adgap_di_utc0"]
    E["ad_dim.dim_search_session_info_di_utc0\n(已验证: 提供 ecom_intent_cate)"] --> D
    F["ad_dim.dim_overseas_ad\n(已验证: 提供 detection_uv)"] --> D
    X["ad_dim.dim_overseas_search_placement_rit_df_utc0\n(已验证: 过滤 search placement rit)"] --> B
    D --> G["ad_dwa.dwa_search_traffic_adgap_di_utc0"]
    G --> H["Aeolus Dataset 1292403\nTTSA Adgap&Start Position"]
    J["PRD 提及但未完全验证\norigin_log.dwm_ablog_uid_vid_df_view"] -.-> K["PV MinGap 新实现"]
    L["PRD 提及但未完全验证\ndw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d"] -.-> K
    C --> K
```

## 关键转换步骤

1. `303015816` 从搜索广告日志明细中产出 `ad_dwd.dwd_overseas_search_stats_hourly`。
2. `304619927` 从这张 DWD 表读取广告展示明细，按 adgap / start_position 两条分支聚合后写入 `ad_dwa.dwa_search_traffic_adgap_di_utc0`。
3. 同一个任务会通过 `search_id` 关联 `ad_dim.dim_search_session_info_di_utc0`，当前已验证带入的是 `ecom_intent_cate`。
4. 同一条上游明细链路还通过 `ad_dim.dim_overseas_search_placement_rit_df_utc0` 约束 search placement `rit`。
5. Aeolus 数据集 `1292403` 直接消费这张 DWA 表。

## 这条链路当前产出了什么

- 已产出：按 adgap 桶或 start_position 桶聚合后的 `search_pv`、`show_count`、`dollar_cost` 等
- 已产出：`ecom_intent_cate`
- 未确认已产出：`是否生服意图` 的底层字段与最终暴露列
- 未产出：严格按“单个 PV 先取最小 gap，再做分布”的 canonical 指标结果

## 当前使用结论

- 如果你的目标是理解当前 Aeolus 数据集 `1292403` 的口径，这条链路已经足够。
- 如果你的目标是做 PV 级 `MinGap` 分布，需要从更细的 DWD 层或 PRD 提及的其他细表重新计算。
- 当前现网链路已经具备“电商意图类目”输入，但还不等于已经具备 `是否电商意图` 布尔口径。
- 当前现网链路还不能证明 `是否生服意图` 已经存在。

## Evidence

- [raw/lineage/adgap-pv-intent-lineage-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/lineage/adgap-pv-intent-lineage-2026-07-10.md)
- [raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md)
- [raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md)
- [raw/datasets/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/datasets/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md)
