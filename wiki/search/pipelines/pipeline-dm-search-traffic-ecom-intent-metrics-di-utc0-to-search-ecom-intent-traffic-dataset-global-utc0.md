---
business: "search"
type: pipeline
title: "ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0 -> Search Ecom Intent Traffic Dataset"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad core / ad stats / search impression / ecom ETL 日志上推到 Search Ecom Intent Traffic Dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0 -> Search Ecom Intent Traffic Dataset`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    query_bmq["BMQ topic search_ads_query_intent_tag_output_lang"]:::log
    query_info["ad_dwa.dwa_search_traffic_query_info_di_utc0
304609852"]
    ad_core["ad core ETL ODS / ad stats ETL ODS"]:::log
    adlog["adlog view -> search stats / overture detail"]
    dwd_ad["ad_dwd.dwd_search_traffic_ad_stats_di_utc0
304569580"]
    ad_metric["ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0"]:::target
    search_ods["search impression ODS / BMQ"]:::log
    session["ad_dim.dim_search_session_info_di_utc0
304571239"]
    doc["dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
304481002"]
    ecom_src["ecom doc / toko / closed loop ETL"]:::log
    ecom_dwd["ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0
304585672"]
    user_metric["ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0"]:::target
    dm["ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0"]:::target
    view["ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view"]:::target
    dataset["Search Ecom Intent Traffic Dataset(Global,UTC0)"]:::dataset
    query_bmq --> query_info --> ad_metric
    ad_core --> adlog --> dwd_ad --> ad_metric --> dm --> dataset
    search_ods --> session --> user_metric --> dm
    search_ods --> doc --> user_metric
    ecom_src --> ecom_dwd --> user_metric
    session --> view
    dwd_ad --> view --> dataset
    click dwd_ad "/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md" "打开页面"
    click session "/wiki/search/tables/dim-search-session-info-di-utc0.md" "打开页面"
    click doc "/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md" "打开页面"
    click dataset "/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md" "打开页面"
```

## SQL 血缘

- ad core ETL / ad stats ETL 通过 adlog view、search stats 和 overture detail 进入 `ad_dwd.dwd_search_traffic_ad_stats_di_utc0`。
- BMQ query intent topic 经 `ad_search.dwa_query_intent_tag_lang` 与 session DIM 生成 `ad_dwa.dwa_search_traffic_query_info_di_utc0`。
- search impression ODS / BMQ 经 session hi、session day、merge session、query intent 与 ecom category 生成 `ad_dim.dim_search_session_info_di_utc0`；doc ODS 经 flow/mario detail 和 doc/session summary 生成 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`。
- `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` -> `ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0`；session DIM + doc summary + ecom metrics DWD -> `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0`。
- `ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0` + `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0` -> `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0`；view `ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view` 与 DM 表共同被 `Search Ecom Intent Traffic Dataset(Global,UTC0)` 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad core / ad stats / query BMQ / search impression ODS | hourly / daily | producer 定义 | producer 定义 | 已核日志 / BMQ / ODS source | verified |
| 1 | search ad stats DWD / session DIM / doc summary | daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | ad/user metrics DM + Aeolus dataset | daily | producer 定义 | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md)、[ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)、[dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md)
- Datasets：[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
