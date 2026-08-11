---
business: "search"
type: pipeline
title: "dm_metric_overseas_search_pv_daily_utc0 -> Search Core Metrics(by country)"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad core ETL / search impression 日志与 LarkSheet 国家维表同步上推到 PV DM 表和 Search Core Metrics(by country) dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `dm_metric_overseas_search_pv_daily_utc0 -> Search Core Metrics(by country)`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    larksheet["LarkSheet country / timezone sync
ads_larksheet ODS"]:::log
    dim_country["ad_dim.dim_overseas_pub_country_code_relation_utc0"]:::dim
    impression_ods["dw_ies_search.ods_flow_mt_impression_detail_hi / ods_impr_mt_mario_detail_hi
search impression ODS"]:::log
    merge_session["dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d"]
    core_ods["ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0
ad core ETL ODS"]:::log
    adlog_view["ad_dwd.dwd_adengine_ad_log_hi_utc0_view"]
    search_stats["ad_dwd.dwd_overseas_search_stats_hourly
task 303015816"]
    overture_detail["ad_dwd.dwd_overseas_search_overture_detail_daily_utc0"]
    pv_detail["ad_dwd.dwd_overseas_search_pv_detail_daily_utc0
task 303018446"]
    pv_all["ad_dwa.dwa_overseas_search_all_pv_daily_utc0"]
    pv_ttp["ad_dwa.dwa_overseas_search_pv_ttp_daily_utc0"]
    pv_ad_ttp["ad_dwa.dwa_overseas_search_ad_pv_ttp_daily_utc0"]
    pv_daily["ad_dwa.dwa_overseas_search_pv_daily_utc0"]:::target
    dm_pv["ad_dm.dm_metric_overseas_search_pv_daily_utc0"]:::target
    dataset["Search Core Metrics(by country)
Aeolus dataset 1291871"]:::dataset
    larksheet --> dim_country --> dataset
    impression_ods --> merge_session --> pv_detail
    core_ods --> adlog_view --> search_stats --> pv_detail
    adlog_view --> overture_detail --> pv_detail
    pv_detail --> pv_all --> pv_daily
    pv_detail --> pv_ttp --> pv_daily
    pv_detail --> pv_ad_ttp --> pv_daily
    pv_daily --> dm_pv --> dataset
    click dm_pv "/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md" "打开页面"
    click dim_country "/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md" "打开页面"
    click dataset "/wiki/search/datasets/search-core-metrics-by-country.md" "打开页面"
```

## SQL 血缘

- `ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0` 经 ad log view 产出 `ad_dwd.dwd_overseas_search_stats_hourly`；Search impression ODS 经 merge session 进入 PV detail。
- `ad_dwd.dwd_overseas_search_stats_hourly` + `ad_dwd.dwd_overseas_search_overture_detail_daily_utc0` + request log + merge session -> `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0`。
- PV detail -> `ad_dwa.dwa_overseas_search_all_pv_daily_utc0` / `ad_dwa.dwa_overseas_search_pv_ttp_daily_utc0` / `ad_dwa.dwa_overseas_search_ad_pv_ttp_daily_utc0` -> `ad_dwa.dwa_overseas_search_pv_daily_utc0` -> `ad_dm.dm_metric_overseas_search_pv_daily_utc0`。
- LarkSheet country / timezone ODS -> `ad_dim.dim_overseas_pub_country_code_relation_utc0`，与 PV DM 表共同被 Search Core Metrics(by country) dataset 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad core ETL ODS / search impression ODS / LarkSheet ODS | hourly / daily | producer 定义 | producer 定义 | 已核 producer / sensor / LarkSheet 边界 | verified |
| 1 | `303018446` PV detail + `303008735` PV daily | daily | producer 定义 | producer 定义 | 已核 SQL 直接读表 | verified |
| 2 | `303014941` DM PV + Aeolus dataset 1291871 | daily | producer 定义 | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md)、[ad_dim.dim_overseas_pub_country_code_relation_utc0](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md)
- Datasets：[Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
