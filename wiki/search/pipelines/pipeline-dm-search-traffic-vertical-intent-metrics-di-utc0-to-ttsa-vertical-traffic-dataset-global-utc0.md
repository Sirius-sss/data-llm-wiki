---
business: "search"
type: pipeline
title: "ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0 -> TTSA Vertical Traffic Dataset"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad core / ad stats / search impression / query BMQ 日志上推到 vertical intent DM 表和 TTSA Vertical Traffic Dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0 -> TTSA Vertical Traffic Dataset`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    query_bmq["query intent BMQ topic"]:::log
    query_info["ad_dwa.dwa_search_traffic_query_info_di_utc0"]
    ad_logs["ad core / ad stats ETL ODS"]:::log
    overture_detail["ad_dwd.dwd_overseas_search_overture_detail_daily_utc0\n304569580 direct input"]
    request_log["ad_dwi.dwi_overseas_search_adengine_request_log_hourly\n304569580 direct input"]:::log
    dwd_ad["ad_dwd.dwd_search_traffic_ad_stats_di_utc0"]
    ad_vertical["ad_dwa.dwa_search_traffic_intent_vertical_ad_metrics_di_utc0
304618273"]:::target
    search_ods["search impression ODS / BMQ"]:::log
    session["ad_dim.dim_search_session_info_di_utc0"]
    doc["dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d"]
    user_vertical["ad_dwa.dwa_search_traffic_intent_vertical_user_metrics_di_utc0
304610048"]:::target
    dm["ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0
304618657"]:::target
    view["ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view"]:::target
    dataset["TTSA Vertical Traffic Dataset(Global,UTC0)"]:::dataset
    query_bmq --> query_info --> ad_vertical
    ad_logs --> overture_detail --> dwd_ad --> ad_vertical --> dm --> dataset
    ad_logs --> request_log --> dwd_ad
    search_ods --> session --> user_vertical --> dm
    search_ods --> doc --> user_vertical
    session --> view
    dwd_ad --> view --> dataset
    click dataset "/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md" "打开页面"
```

## SQL 血缘

- 验证结论：`ad_dwd.dwd_overseas_search_overture_detail_daily_utc0` 和 `ad_dwi.dwi_overseas_search_adengine_request_log_hourly` 不是 `ad_dwa.dwa_search_traffic_intent_vertical_ad_metrics_di_utc0` 的 SQL 直接读表；它们是 `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` 的 SQL 直接读表，因此是 vertical ad metrics 的传递上游。
- `304569580`：`ad_dwd.dwd_overseas_search_overture_detail_daily_utc0` + `ad_dwi.dwi_overseas_search_adengine_request_log_hourly` + session / ad / app / search ad info DIM -> `ad_dwd.dwd_search_traffic_ad_stats_di_utc0`。
- `304618273`：`ad_dwd.dwd_search_traffic_ad_stats_di_utc0` + `ad_dwa.dwa_search_traffic_query_info_di_utc0` -> `ad_dwa.dwa_search_traffic_intent_vertical_ad_metrics_di_utc0`。
- search impression ODS -> session DIM / doc summary；session DIM + query info + doc summary -> `ad_dwa.dwa_search_traffic_intent_vertical_user_metrics_di_utc0`。
- vertical ad metrics + vertical user metrics -> `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0`；view 分支和 DM 表共同被 TTSA Vertical Traffic Dataset 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad logs / query BMQ / search impression ODS | hourly / daily | producer 定义 | producer 定义 | 已核日志 / BMQ / ODS source | verified |
| 1 | vertical ad/user metrics | daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | vertical DM + dataset | daily | producer 定义 | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md)、[ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md)
- Datasets：[TTSA Vertical Traffic Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
