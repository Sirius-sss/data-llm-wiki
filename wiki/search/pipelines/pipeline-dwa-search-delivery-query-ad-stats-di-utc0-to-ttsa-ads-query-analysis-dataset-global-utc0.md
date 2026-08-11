---
business: "search"
type: pipeline
title: "ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0 -> TTSA Ads Query Analysis Dataset"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 Overture ad stats ETL、ad core/search stats 和 CRM / query ETL 上推到 TTSA Ads Query Analysis Dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0 -> TTSA Ads Query Analysis Dataset`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    stats_ods["ad stats ETL ODS"]:::log
    event_full["overture event / bid cost full views"]
    dwd_query["ad_dwd.dwd_search_delivery_query_ad_stats_hi_utc0
304485593"]
    main["ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0
304538442"]:::target
    crm["ad_dim.dim_crm_cdl_advertiser_df_utc0
SUDI/CRM ODS roots"]:::dim
    query_daily["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0"]
    query_acc["ad_dwa.dwa_search_traffic_query_accumulate_df_utc0"]:::target
    dataset["TTSA Ads Query Analysis Dataset(Global,UTC0)"]:::dataset
    stats_ods --> event_full --> dwd_query --> main --> dataset
    crm --> dataset
    query_daily --> query_acc --> dataset
    click main "/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md" "打开页面"
    click query_daily "/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md" "打开页面"
    click query_acc "/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md" "打开页面"
    click crm "/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md" "打开页面"
    click dataset "/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md" "打开页面"
```

## SQL 血缘

- ad stats ETL ODS -> Overture event / bid cost full views -> `ad_dwd.dwd_search_delivery_query_ad_stats_hi_utc0`。
- delivery query hourly + creative / pub app / search ad info DIM -> `ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0`。
- TTSA Daily Query 主链路产出的 query daily -> query accumulate；CRM advertiser DIM 来自 SUDI/CRM ODS roots。
- delivery query main + query accumulate + CRM DIM 被 TTSA Ads Query Analysis Dataset 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad stats ETL ODS / CRM ODS / query daily roots | hourly / daily | producer 定义 | producer 定义 | 已核 ODS / producer | verified |
| 1 | delivery query ad stats / query accumulate | daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | TTSA Ads Query Analysis Dataset | daily | dataset refresh | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_accumulate_df_utc0](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md)
- Datasets：[TTSA Ads Query Analysis Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
