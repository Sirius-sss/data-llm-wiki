---
business: "search"
type: pipeline
title: "pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg"
created: "2026-07-27"
updated: "2026-07-27"
description: "TTSA Model Diff V3_SG pipeline，上推到 delivery adengine stats、ROI2 shop stats、ODS mapping 和广告维表，再由 model diff 与 ROI2 health 表沉淀到 Aeolus dataset。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111
    delivery_dwa["ad_dwa.dwa_search_delivery_adengine_stats_di_utc0"]
    dim_ad_info["ad_dim.dim_search_ad_info_df_utc0"]
    audit_adv["ad_audit_data.traffic_arbitrage_adv_daily_raw"]
    dim_inv["ad_dim.dim_overseas_inventory_type"]
    dim_pub["ad_dim.dim_overseas_pub_app"]
    creative_analytics["ad_dim.dim_adengine_creative_analytics_df_utc0"]
    dm_delivery["ad_dm.dm_search_delivery_adengine_stats_di_utc0"]
    main["ad_dm.dm_search_delivery_model_diff_dataset_di_utc0"]
    shop_delivery["ad_dm.dm_overseas_shop_m10n_ad_delivery_1d"]
    rit_mapping["ad_ods.ods_overseas_shop_m10n_rit_scenario_mapping_df_utc0"]
    roi2_gmv["ad_dwa.dwa_search_roi2_gmv_di_utc0"]
    dim_shop["ttmp_ecom.dim_overseas_shop_m10n_shop_utc0"]
    dim_ad["ad_dim.dim_overseas_ad"]
    roi2_stats["ad_dm.dm_search_shop_roi2_stats_di_utc0"]
    roi2_health["ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0"]
    health_gap["ROI2 health tag producer not fully traced"]
    dataset["TTSA Model Diff V3_SG
Aeolus dataset 1280608"]

    delivery_dwa --> dm_delivery
    dim_ad_info --> dm_delivery
    audit_adv --> dm_delivery
    dim_inv --> dm_delivery
    dim_pub --> dm_delivery
    creative_analytics --> dm_delivery
    dm_delivery --> main
    shop_delivery --> roi2_stats
    rit_mapping --> roi2_stats
    roi2_gmv --> roi2_stats
    dim_shop --> roi2_stats
    dim_ad --> roi2_stats
    roi2_stats --> roi2_health
    health_gap --> roi2_health
    main --> dataset
    roi2_health --> dataset

    class delivery_dwa,dim_ad_info,audit_adv,dim_inv,dim_pub,creative_analytics,shop_delivery,rit_mapping,roi2_gmv,dim_shop,dim_ad upstream
    class dm_delivery,main,roi2_stats,roi2_health mid
    class health_gap gap
    class dataset dataset

    click main "/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md" "打开表页面"
    click roi2_health "/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md" "打开表页面"
    click dim_ad "/wiki/search/tables/dim-overseas-ad.md" "打开表页面"
    click dataset "/wiki/search/datasets/ttsa-model-diff-v3-sg.md" "打开 dataset 页面"
```

## SQL 血缘

- `ad_dwa.dwa_search_delivery_adengine_stats_di_utc0` + `ad_dim.dim_search_ad_info_df_utc0` + `ad_audit_data.traffic_arbitrage_adv_daily_raw` + `ad_dim.dim_overseas_inventory_type` + `ad_dim.dim_overseas_pub_app` + `ad_dim.dim_adengine_creative_analytics_df_utc0` -> `ad_dm.dm_search_delivery_adengine_stats_di_utc0` -> [ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)：model diff 主事实分支。
- `ad_dm.dm_overseas_shop_m10n_ad_delivery_1d` + `ad_ods.ods_overseas_shop_m10n_rit_scenario_mapping_df_utc0` + `ad_dwa.dwa_search_roi2_gmv_di_utc0` + `ttmp_ecom.dim_overseas_shop_m10n_shop_utc0` + [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md) -> `ad_dm.dm_search_shop_roi2_stats_di_utc0` -> [ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md)：ROI2 health 分支。
- 两个 source node -> [TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md)：Aeolus dataset 按 `campaign_id` 和 `p_date` join。
- SQL caveat：ROI2 health tag 表自身 producer 未完全核到，故本页保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)，producer 摘要为 `dm_search_delivery_model_diff_dataset_di_utc0` / `304619509`；Aeolus dataset 入口为 [TTSA Model Diff V3_SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1280608?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304619509` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / ODS / DIM / DWI 输入 | daily / hourly | 未获取到 | 未获取到 | 未获取到 | source 已核到，缺口见 SQL caveat |
| 1 | `dm_search_delivery_model_diff_dataset_di_utc0` / `304619509` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 2 | Aeolus dataset `1280608` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)、[ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)
- Datasets：[TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。

