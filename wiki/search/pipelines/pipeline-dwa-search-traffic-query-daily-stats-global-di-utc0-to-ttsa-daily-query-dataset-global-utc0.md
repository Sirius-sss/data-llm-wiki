---
business: "search"
type: pipeline
title: "ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 -> TTSA Daily Query Dataset"
created: "2026-08-10"
updated: "2026-08-26"
description: "从 query BMQ、search impression ODS、PV detail、LarkSheet 和外部分区结果表上推到 TTSA Daily Query Dataset 的生产链路；补充记录待补平台链接的 DWI query 承接层。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 -> TTSA Daily Query Dataset`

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
    search_ods["search impression ODS / BMQ"]:::log
    session["ad_dim.dim_search_session_info_di_utc0"]
    doc["dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d"]
    dwi_query["ad_dwi.dwi_search_traffic_query_stats_di_utc0"]:::sync
    pv_detail["ad_dwd.dwd_overseas_search_pv_detail_daily_utc0"]
    l200d["ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0"]:::sync
    main["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0"]:::target
    category["brand_ads.ttsa_query_category_industry_cls_result"]:::log
    brand_src["ad_search.dwd_search_query_brand_di"]:::log
    brand_mapping["ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0"]:::dim
    dataset["TTSA Daily Query Dataset(Global,UTC0)"]:::dataset
    query_bmq --> query_info --> main
    search_ods --> session --> query_info
    search_ods --> doc --> main
    doc --> dwi_query --> l200d
    pv_detail --> main
    l200d --> main
    category --> dataset
    brand_src --> brand_mapping --> dataset
    main --> dataset
    click main "/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md" "打开页面"
    click dwi_query "/wiki/search/tables/dwi-search-traffic-query-stats-di-utc0.md" "打开页面"
    click brand_mapping "/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md" "打开页面"
    click category "/wiki/search/tables/ttsa-query-category-industry-cls-result.md" "打开页面"
    click dataset "/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md" "打开页面"
```

## SQL 血缘

- query intent BMQ + session DIM -> `ad_dwa.dwa_search_traffic_query_info_di_utc0`。
- query info + doc summary + PV detail + US/EU L200D cross-region ETL -> `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`。
- `ad_dwi.dwi_search_traffic_query_stats_di_utc0` 已由用户确认存在，并在 180 留存 DWI doc 表需求中被列为 query 链路 doc 表消费任务；当前补入为 DWI query 承接层，但 SG Coral / Hive 精确 metadata 和 producer SQL 未核到，`doc summary -> DWI query stats -> L200D` 边关系仍需 owner 链接或生产 SQL 补证。
- `ad_search.dwd_search_query_brand_di` 经 brand mapping DIM 进入 dataset。
- `brand_ads.ttsa_query_category_industry_cls_result` 在平台仅核到外部结果表 + HPSensor `306667560`，本页把它作为外部 ETL 边界，不写成内部 SQL producer。
- query daily 主事实 + brand mapping + category result 被 TTSA Daily Query Dataset 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果；2026-08-26 补充的 DWI query stats 节点只完成用户确认和 raw 需求对齐，未取得平台基线。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | query BMQ / search impression ODS / PV detail / external category result | hourly / daily | producer 定义 | producer 定义 | 已核 BMQ / ODS / external boundary | verified |
| 1 | query info / query daily / brand mapping | daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 1 | DWI query stats | daily 预期 | 未获取到 | 未获取到 | 未获取到 | partial；用户确认存在，平台链接待补 |
| 2 | TTSA Daily Query Dataset | daily | dataset refresh | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_info_di_utc0](/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md)、[ad_dwi.dwi_search_traffic_query_stats_di_utc0](/wiki/search/tables/dwi-search-traffic-query-stats-di-utc0.md)、[brand_ads.ttsa_query_category_industry_cls_result](/wiki/search/tables/ttsa-query-category-industry-cls-result.md)
- Datasets：[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
- [dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md](/raw/references/dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md)：支撑 DWI query stats 节点来自用户确认、180 留存 raw 需求和平台 metadata 未命中的 caveat。
