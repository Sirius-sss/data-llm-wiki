---
business: "search"
type: pipeline
title: "ClickHouse realtime serving -> TTSA Delivery / Shop TR datasets"
created: "2026-08-18"
updated: "2026-08-18"
description: "从 ClickHouse realtime serving 表和 Shop M10n realtime source dataset 权限边界上推到 TTSA Delivery Realtime 与 Shop TR mirror dataset；Flink / CH producer 任务待补。"
status: "partial"
tags:
  - pipeline
  - lineage
  - realtime
---

# Pipeline: `ClickHouse realtime serving -> TTSA Delivery / Shop TR datasets`

## 血缘图

```mermaid
flowchart TD
    classDef etl fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef caveat fill:#FFF4E5,stroke:#EF6C00,stroke-width:1.2px,color:#111

    realtime_delivery["ad_vertical_rtdw.dws_search_delivery_overture_creative_stats_hour_utc0\nClickHouse realtime serving"]
    ttsa_delivery["TTSA Delivery Realtime Dataset New\nAeolus dataset 1265222"]
    shop_candidates["Shop M10n realtime ClickHouse candidates\ndws_shop_m10n / dws_ads_post_delivery"]
    source_shop_tr["Source dataset 1270728 / app 555138\nread_role pending"]
    shop_tr["Realtime Shop M10n TR / ROI2 mirror\nAeolus dataset 1271615"]

    realtime_delivery --> ttsa_delivery
    shop_candidates --> source_shop_tr --> shop_tr

    class realtime_delivery,shop_candidates etl
    class source_shop_tr caveat
    class ttsa_delivery,shop_tr dataset

    click ttsa_delivery "/wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md" "打开页面"
    click shop_tr "/wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md" "打开页面"
```

## SQL 血缘

- `TTSA Delivery Realtime Dataset New` model source is ClickHouse `ad_vertical_rtdw.dws_search_delivery_overture_creative_stats_hour_utc0`; dataset query condition uses `LAST_DATA_ONE_DAY` and partition field `toDate(utc0_hour_time)`.
- Hive search confirms the ClickHouse table exists, but Hive detail returns no producerDoradoTasks and Dorado task search in project `150000021` has no direct match. This page therefore treats the ClickHouse table as the realtime serving boundary until Flink / CH producer metadata is available.
- `Realtime Shop M10n TR / ROI2` is a Search Ads mirror dataset over source dataset `1270728` / app `555138`; source model-info returns HTTP 403 read_role. Hive search by realtime shop keywords shows candidate ClickHouse tables such as `dws_shop_m10n_shop_gmv_cost_hour_america_los_angeles`, `dws_ads_post_delivery_shop_m10n_creative_hour_utc0`, and `dws_shop_m10n_delivery_session_hour_utc0`, but no confirmed source dataset edge is drawn without read_role.
- SQL caveat：this is a realtime serving overview, not a verified Flink production graph. Producer internals must be filled after source dataset / realtime platform permission is available.

## 调度与基线

- 调度入口：ClickHouse realtime serving / Aeolus dataset refresh; Flink / realtime producer task unknown.
- 基线链接：不适用 / 未获取到。
- 监控规则：未获取到 realtime producer alarms。
- 简版基线口径：来自 2026-08-18 Hive ClickHouse search/detail and Aeolus dataset model evidence。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ClickHouse realtime serving tables | realtime / hourly | realtime producer 定义 | realtime producer 定义 | 未拉实例样本 | producer task not exposed |
| 1 | TTSA Delivery Realtime / Shop TR mirror datasets | full / realtime query | Aeolus dataset refresh | dataset refresh | 未拉实例样本 | source model for Shop TR is 403 |

## 相关页面

- Tables：当前未创建 ClickHouse table 页面。
- Datasets：[TTSA Delivery Realtime Dataset New](/wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md)、[Realtime Shop M10n TR / ROI2](/wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md)
- Metrics / Dimensions：本次未新增字段页。

## 证据

- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑 ClickHouse source、candidate tables、source dataset 403 和 caveat。
- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 dataset id、source table and field stats。
