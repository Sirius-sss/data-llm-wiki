---
business: "search"
type: pipeline
title: "ad core ETL / overture creative stats -> Ads One Dataset"
created: "2026-08-18"
updated: "2026-08-18"
description: "从 ad core / ad_stats ETL、overture creative stats、adengine、CRM delivery 维表和 exchange rate 上推到 Ads One Dataset 的 Open Loop 生产链路；部分 CRM / shop side inputs 只在 overview 中保留边界。"
status: "partial"
tags:
  - pipeline
  - lineage
  - open-loop
---

# Pipeline: `ad core ETL / overture creative stats -> Ads One Dataset`

## 血缘图

```mermaid
flowchart TD
    classDef etl fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef dm fill:#FFF3E0,stroke:#EF6C00,stroke-width:1.5px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef caveat fill:#FFF4E5,stroke:#EF6C00,stroke-width:1.2px,color:#111

    core_ods["ad core / ad_stats ETL ODS"]
    overture_event["ad_dwd.dwd_overseas_overture_event_log_hourly"]
    creative_stats["ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly"]
    adengine_stats["ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0"]
    measurement_stats["ad_dwa.dwa_overseas_measurement_ad_stats_hourly"]
    shop_delivery["shop M10n delivery side inputs"]
    exchange_rate["ad_ods.ods_exchange_rate_exchange_rate_df_uct0"]
    crm_dims["CRM creative / adgroup / campaign / advertiser / ref_app dims"]
    xdataset["ad_dm.dm_overseas_overture_creative_analytics_xdataset_di_utc0\n304618290"]
    dataset["Ads One Dataset\nAeolus dataset 1277239"]

    core_ods --> overture_event --> creative_stats --> xdataset
    core_ods --> adengine_stats --> xdataset
    core_ods --> measurement_stats --> xdataset
    shop_delivery --> xdataset
    exchange_rate --> xdataset
    crm_dims --> xdataset
    xdataset --> dataset

    class core_ods,exchange_rate etl
    class xdataset,creative_stats,adengine_stats,measurement_stats dm
    class shop_delivery,crm_dims caveat
    class dataset dataset

    click overture_event "/wiki/search/tables/dwd-overseas-overture-event-log-hourly.md" "打开页面"
    click dataset "/wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md" "打开页面"
```

## SQL 血缘

- `Ads One Dataset` model reads `ad_dm.dm_overseas_overture_creative_analytics_xdataset_di_utc0`, advertiser / account / ref app dimensions, salesman dimension, and exchange rate SQL node.
- `ad_dm.dm_overseas_overture_creative_analytics_xdataset_di_utc0` producer `304618290` writes the xdataset and directly reads `ad_dwa.dwa_crm_ads_delivery_creative_global_di_utc0`, `ad_dwa.dwa_overseas_measurement_ad_stats_hourly`, `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`, `ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly`, `ad_ods.ods_exchange_rate_exchange_rate_df_uct0`, CRM delivery dimensions, and shop M10n delivery side inputs.
- Overture creative stats and adengine stats ultimately connect to the ad core / ad_stats ETL family already represented in existing search pipelines and table pages.
- SQL caveat：CRM delivery dimensions, salesman/account dimensions, and shop M10n side inputs are summarized as side inputs in this overview; field-level producer SQL can be expanded later in table pages.

## 调度与基线

- 调度入口：Dorado task `304618290` for the xdataset; upstream ad core / ad_stats ETL and CRM dimension producers are not fully expanded here.
- 基线链接：未获取到统一 baseline relate URL。
- 监控规则：未批量拉取本 overview 涉及的所有 upstream alarm rules。
- 简版基线口径：来自 2026-08-18 Hive / Dorado / Aeolus 只读取证。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad core / ad_stats ETL, exchange rate, CRM dims | hourly / daily | producer 定义 | producer 定义 | 未拉实例样本 | overview boundary |
| 1 | `ad_dm.dm_overseas_overture_creative_analytics_xdataset_di_utc0` / `304618290` | daily | Dorado producer 定义 | producer 定义 | 未拉实例样本 | direct reads verified |
| 2 | Ads One Dataset / `1277239` | increment refresh | Aeolus dataset refresh | dataset refresh | 未拉实例样本 | model source verified |

## 相关页面

- Tables：[ad_dwd.dwd_overseas_overture_event_log_hourly](/wiki/search/tables/dwd-overseas-overture-event-log-hourly.md)、[ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md)
- Datasets：[Ads One Dataset (prev PSO Dataset Pro)](/wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md)
- Metrics / Dimensions：本次未新增字段页。

## 证据

- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本页 Ads One producer、SQL direct reads 和 caveat。
- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 dataset id、Aeolus source nodes 和字段统计。
