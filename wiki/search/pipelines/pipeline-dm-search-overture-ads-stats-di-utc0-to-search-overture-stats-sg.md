---
business: "search"
type: pipeline
title: "dm_search_overture_ads_stats_di_utc0 -> Search Overture Stats"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad stats ETL / billing / CPS charge / organic event 日志上推到 Overture bid、brand、affiliate commission 分支和 Search Overture Stats dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `dm_search_overture_ads_stats_di_utc0 -> Search Overture Stats`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    cost_logs["billing Kafka / DB ODS logs"]:::log
    bill_detail["ad_addrd_billing.dwd/dwa bill_charge_detail_hourly"]
    adjusted_cost["ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0"]
    stats_ods["ad_ods.ods_bmq_overseas_log_ad_stats_etl_paimon_hi_utc0"]:::log
    event["dwd_overture_event_log_hourly
250018388"]
    amazon_ods["ad_ods.ods_bmq_overseas_log_ad_stats_etl_amazon_paimon_hi_utc0"]:::log
    event_amz["dwd_overture_event_log_amazon_hourly
302941032"]
    event_full["overture event full views"]
    creative_hour["ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly
250018719"]
    bid_daily["ad_dwa.dwa_overseas_overture_bid_creative_hour_stats_daily_utc0"]
    brand_cost["brand cost adjust / dwi_brand_split"]
    brand_daily["ad_dwa.dwa_overseas_overture_brand_creative_stats_daily_utc0"]
    cps_logs["CPS charge / organic event logs"]:::log
    affiliate["ad_dwa.dwa_overseas_overture_stats_affiliate_commission_di_utc0"]
    split["ad_dwa.dwa_overseas_overture_stats_creative_daily_split"]:::target
    dm["ad_dm.dm_search_overture_ads_stats_di_utc0"]:::target
    dataset["Search Overture Stats
Aeolus dataset 1275749"]:::dataset
    cost_logs --> bill_detail --> adjusted_cost --> bid_daily
    stats_ods --> event --> event_full --> creative_hour --> bid_daily --> split
    amazon_ods --> event_amz --> event_full
    bill_detail --> brand_cost --> brand_daily --> split
    cps_logs --> affiliate --> split
    split --> dm --> dataset
    click dm "/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md" "打开页面"
    click dataset "/wiki/search/datasets/search-overture-stats-sg.md" "打开页面"
```

## SQL 血缘

- ad stats ETL normal / Amazon ODS 分别进入 Overture event log，event full view 再进入 creative hour stats。
- billing Kafka / DB ODS logs -> billing detail / creative cost adjust -> adjusted bid cost；adjusted bid cost 与 creative hour stats 共同进入 bid daily。
- billing detail -> brand cost adjust -> brand split -> brand daily。
- CPS charge / organic event log -> `ad_dwa.dwa_ad_shop_gmv_hi_utc0` -> affiliate commission -> creative daily split。
- bid daily + brand daily + affiliate commission -> `ad_dwa.dwa_overseas_overture_stats_creative_daily_split` -> `ad_dm.dm_search_overture_ads_stats_di_utc0` -> Search Overture Stats dataset。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad stats ETL ODS / billing ODS / CPS & organic logs | hourly | producer 定义 | producer 定义 | 已核日志 / ODS / ByteLake source | verified |
| 1 | event full / adjusted cost / brand split / affiliate | hourly / daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | creative daily split / Overture DM / dataset | daily | producer 定义 | dataset refresh | 已核 producer + backing table | verified |

## 相关页面

- Tables：[ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md)
- Datasets：[Search Overture Stats](/wiki/search/datasets/search-overture-stats-sg.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
