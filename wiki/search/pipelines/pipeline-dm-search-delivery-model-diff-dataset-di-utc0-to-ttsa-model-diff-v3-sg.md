---
business: "search"
type: pipeline
title: "ad_dm.dm_search_delivery_model_diff_dataset_di_utc0 -> TTSA Model Diff V3_SG"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad core / ad stats / billing / shop M10N ETL 上推到 Model Diff 和 ROI2 health 分支的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad_dm.dm_search_delivery_model_diff_dataset_di_utc0 -> TTSA Model Diff V3_SG`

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
    delivery_dwa["ad_dwa.dwa_search_delivery_adengine_stats_di_utc0"]
    delivery_dm["ad_dm.dm_search_delivery_adengine_stats_di_utc0"]
    model_diff["ad_dm.dm_search_delivery_model_diff_dataset_di_utc0"]:::target
    shop_roots["shop M10N / ROI2 / billing ETL roots"]:::log
    overture["Overture bid/brand/affiliate chain"]
    roi2_stats["ad_dm.dm_search_shop_roi2_stats_di_utc0"]
    roi2_health["ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0"]:::target
    dataset["TTSA Model Diff V3_SG"]:::dataset
    ad_logs --> search_stats --> delivery_dwa --> delivery_dm --> model_diff --> dataset
    shop_roots --> roi2_stats
    ad_logs --> overture --> roi2_stats --> roi2_health --> dataset
    click model_diff "/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md" "打开页面"
    click roi2_health "/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md" "打开页面"
    click dataset "/wiki/search/datasets/ttsa-model-diff-v3-sg.md" "打开页面"
```

## SQL 血缘

- ad logs -> search stats -> `ad_dwa.dwa_search_delivery_adengine_stats_di_utc0` -> `ad_dm.dm_search_delivery_adengine_stats_di_utc0` -> `ad_dm.dm_search_delivery_model_diff_dataset_di_utc0`。
- Overture bid / brand / affiliate chain 与 shop M10N / ROI2 / billing ETL roots 共同生成 ROI2 stats。
- ROI2 stats + M10N / price discount / inventory inputs -> `ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0`。
- model diff 主事实与 ROI2 health 分支共同被 TTSA Model Diff V3_SG 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad logs / Overture / shop M10N / billing ETL roots | hourly / daily | producer 定义 | producer 定义 | 已核日志 / ETL source | verified |
| 1 | delivery model diff / ROI2 health | daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | TTSA Model Diff V3_SG | daily | dataset refresh | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)、[ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md)
- Datasets：[TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
