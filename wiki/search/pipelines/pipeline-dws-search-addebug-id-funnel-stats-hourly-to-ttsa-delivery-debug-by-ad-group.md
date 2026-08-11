---
business: "search"
type: pipeline
title: "ad_aio.dws_search_addebug_id_funnel_stats_hourly -> TTSA Delivery Debug by Ad Group"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 addebug HDFS / shell add-partition 外部落地与 DIM ETL 上推到 Delivery Debug dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad_aio.dws_search_addebug_id_funnel_stats_hourly -> TTSA Delivery Debug by Ad Group`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    hdfs_stats["HDFS landed addebug stats detail
shell add-partition 304006626 / 304282966"]:::log
    hdfs_campaign["HDFS landed campaign addebug detail
shell add-partition 304578509"]:::log
    minute_src["ad_aio.dws_search_addebug_funnel_stats_minute
304486467"]
    global_minute["GLOBAL.ad_aio.dws_search_addebug_funnel_stats_minute_oci"]:::sync
    mapping["ad_aio.dim_addebug_ad_id_mapping_hourly
304501648"]:::dim
    minute["ad_aio.dws_search_addebug_id_funnel_stats_minute
304489743"]
    hourly["ad_aio.dws_search_addebug_id_funnel_stats_hourly
304494823"]:::target
    dims["catalog / app / ad / creative / inventory DIMs
ODS roots"]:::dim
    dataset["TTSA Delivery Debug by Ad Group"]:::dataset
    hdfs_stats --> minute_src --> minute --> hourly --> dataset
    hdfs_campaign --> minute_src
    mapping --> minute
    global_minute --> minute
    dims --> dataset
    click hourly "/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md" "打开页面"
    click dataset "/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md" "打开页面"
```

## SQL 血缘

- `ad_aio.dwd_search_addebug_funnel_stats_detail_hourly` 由 shell add-partition 落地；campaign detail 分支 lineage 返回 HDFS landed path。
- 两张 detail hourly -> `ad_aio.dws_search_addebug_funnel_stats_minute`。
- GLOBAL / OCI minute source + local minute source + ad id mapping + advertiser / ad hourly DIM -> `ad_aio.dws_search_addebug_id_funnel_stats_minute` -> `ad_aio.dws_search_addebug_id_funnel_stats_hourly`。
- hourly funnel 与 catalog / app / ad / creative / inventory DIMs 被 TTSA Delivery Debug by Ad Group 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | HDFS addebug detail / shell add-partition / DIM ODS roots | hourly | producer 定义 | producer 定义 | 已核 HDFS / shell ETL boundary | verified |
| 1 | minute / hourly funnel | minute / hourly | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | TTSA Delivery Debug by Ad Group | daily | dataset refresh | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)
- Datasets：[TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
