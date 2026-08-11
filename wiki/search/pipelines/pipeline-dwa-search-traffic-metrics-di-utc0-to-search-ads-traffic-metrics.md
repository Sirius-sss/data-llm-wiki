---
business: "search"
type: pipeline
title: "ad_dwa.dwa_search_traffic_metrics_di_utc0 -> Search Ads Traffic Metrics"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad core / ad stats / search impression / ecom / delivery 日志上推到 Search Ads Traffic Metrics dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad_dwa.dwa_search_traffic_metrics_di_utc0 -> Search Ads Traffic Metrics`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    ad_logs["ad core / ad stats ETL ODS"]:::log
    search_stats["ad_dwd.dwd_overseas_search_stats_hourly"]
    session_profile["ad_dwa.dwa_search_session_ad_profile_di_utc0"]
    user_detail["ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0"]
    request_log["ad_dwi.dwi_overseas_search_adengine_request_log_hourly"]:::log
    session["ad_dim.dim_search_session_info_di_utc0"]
    traffic["ad_dwa.dwa_search_traffic_metrics_di_utc0"]:::target
    delivery["ad_dm.dm_search_delivery_ads_metrics_utc0_di_view"]:::target
    ecom_roots["ecom doc / toko / closed loop ETL"]:::log
    ecom_dwa["ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0"]:::target
    dataset["Search Ads Traffic Metrics"]:::dataset
    ad_logs --> search_stats --> session_profile --> traffic --> dataset
    ad_logs --> user_detail --> traffic
    request_log --> traffic
    session --> traffic
    ad_logs --> delivery --> dataset
    ecom_roots --> ecom_dwa --> dataset
    click traffic "/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md" "打开页面"
    click ecom_dwa "/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md" "打开页面"
    click delivery "/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md" "打开页面"
    click dataset "/wiki/search/datasets/search-ads-traffic-metrics.md" "打开页面"
```

## SQL 血缘

- ad core / ad stats ETL 进入 search stats、overture detail、search ad stats DWD 和 request log。
- search stats -> session ad profile；search stats + doc summary + DIM -> user metrics detail；这些输入和 session DIM / request log 共同生成 `ad_dwa.dwa_search_traffic_metrics_di_utc0`。
- ecom doc / toko / closed loop ETL -> ecom metrics DWD -> `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`。
- search stats + DIMs -> delivery adengine stats -> delivery DM / Fabric view。
- traffic metrics + ecom metrics + delivery view 被 Search Ads Traffic Metrics dataset 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad logs / request log / ecom ETL / search impression ODS | hourly / daily | producer 定义 | producer 定义 | 已核日志 / ETL source | verified |
| 1 | traffic metrics / ecom metrics / delivery view | daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | Search Ads Traffic Metrics dataset | daily | dataset refresh | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、[ad_dm.dm_search_delivery_ads_metrics_utc0_di_view](/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md)
- Datasets：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
