---
business: "search"
type: pipeline
title: "dm_overseas_search_adengine_stats_utc0_daily -> search_adengine_stats_sg"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad core ETL ODS 上推到 adengine vertical behavior、overture adengine stats、Search Adengine DM 和 dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `dm_overseas_search_adengine_stats_utc0_daily -> search_adengine_stats_sg`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    core_ods["ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0
ad core ETL ODS"]:::log
    amazon_ods["ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly
304672122"]:::log
    src_split["dwi core etl src / dup split
304840661 / 304776348"]
    split["ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0
304837201"]
    dwd_core["ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly
304252754"]
    adlog_view["ad_dwd.dwd_adengine_ad_log_hi_utc0_view
303988756"]
    creative_info["ad_dwi.dwi_adengine_stats_utc0_creative_info
304443957"]:::dim
    dwi_vertical["ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0
304609858"]
    dwa_vertical["ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0"]
    adengine_dwa["ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily"]:::target
    main["ad_dm.dm_overseas_search_adengine_stats_utc0_daily
304585453"]:::target
    dataset["search_adengine_stats_sg
Aeolus dataset 1281437"]:::dataset
    core_ods --> src_split --> split --> dwd_core --> adlog_view
    core_ods --> amazon_ods --> adlog_view
    adlog_view --> creative_info --> adengine_dwa
    adlog_view --> dwi_vertical --> dwa_vertical --> adengine_dwa
    adengine_dwa --> main --> dataset
    click dwd_core "/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md" "打开页面"
    click adlog_view "/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md" "打开页面"
    click dwi_vertical "/wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md" "打开页面"
    click dwa_vertical "/wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md" "打开页面"
    click main "/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md" "打开页面"
    click dataset "/wiki/search/datasets/search-adengine-stats-sg.md" "打开页面"
```

## SQL 血缘

- ad core ETL ODS 经 src split / dup split / split / DWD core ETL hourly 后进入 `ad_dwd.dwd_adengine_ad_log_hi_utc0_view`。
- ad log view -> `ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` -> Global / SG `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`。
- ad log view + ad/campaign/creative/organization 等维表 -> `ad_dwi.dwi_adengine_stats_utc0_creative_info`。
- vertical behavior + creative_info + inventory / app / placement DIM -> `ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily` -> `ad_dm.dm_overseas_search_adengine_stats_utc0_daily` -> `search_adengine_stats_sg`。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad core ETL ODS / Amazon ODS | hourly | producer 定义 | producer 定义 | 已核 HPSensor / ODS log source | verified |
| 1 | ad log view / vertical behavior / creative_info | hourly | producer 定义 | producer 定义 | 已核 SQL producer | verified |
| 2 | overture adengine stats / Search Adengine DM / dataset | daily | producer 定义 | dataset refresh | 已核 producer + backing table | verified |

## 相关页面

- Tables：[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)、[ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)
- Datasets：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
