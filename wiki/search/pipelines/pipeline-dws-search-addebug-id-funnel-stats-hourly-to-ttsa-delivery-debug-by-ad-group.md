---
business: "search"
type: pipeline
title: "pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group"
created: "2026-07-27"
updated: "2026-07-27"
description: "TTSA Delivery Debug by Ad Group pipeline，上推到 addebug minute funnel、ad id mapping、advertiser / ad / creative / inventory 维表，再由 DWS hourly 表沉淀到 Aeolus dataset。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111
    funnel_oci["GLOBAL.ad_aio.dws_search_addebug_funnel_stats_minute_oci"]
    funnel_minute_src["ad_aio.dws_search_addebug_funnel_stats_minute"]
    ad_id_mapping["ad_aio.dim_addebug_ad_id_mapping_hourly"]
    dim_ad_hourly["ad_dim.dim_overseas_ad_hourly"]
    dim_adv_hourly["ad_aio.dim_addebug_advertiser_hourly"]
    funnel_minute["ad_aio.dws_search_addebug_id_funnel_stats_minute"]
    main["ad_aio.dws_search_addebug_id_funnel_stats_hourly"]
    catalog["ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0"]
    pub_app["ad_dim.dim_overseas_pub_app"]
    dim_ad_info["ad_dim.dim_search_ad_info_df_utc0"]
    creative["ad_dim.dim_overseas_creative"]
    inventory["ad_dim.dim_overseas_inventory_type"]
    dataset["TTSA Delivery Debug by Ad Group
Aeolus dataset 1283761"]

    funnel_oci --> funnel_minute
    funnel_minute_src --> funnel_minute
    ad_id_mapping --> funnel_minute
    dim_ad_hourly --> funnel_minute
    dim_adv_hourly --> funnel_minute
    funnel_minute --> main
    main --> dataset
    catalog --> dataset
    pub_app --> dataset
    dim_ad_info --> dataset
    creative --> dataset
    inventory --> dataset

    class funnel_oci,funnel_minute_src,ad_id_mapping,dim_ad_hourly,dim_adv_hourly,catalog,pub_app,dim_ad_info,creative,inventory upstream
    class funnel_minute,main mid
    class dataset dataset

    click main "/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md" "打开表页面"
    click catalog "/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md" "打开表页面"
    click pub_app "/wiki/search/tables/dim-overseas-pub-app.md" "打开表页面"
    click dim_ad_info "/wiki/search/tables/dim-search-ad-info-df-utc0.md" "打开表页面"
    click creative "/wiki/search/tables/dim-overseas-creative.md" "打开表页面"
    click inventory "/wiki/search/tables/dim-overseas-inventory-type.md" "打开表页面"
    click dataset "/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md" "打开 dataset 页面"
```

## SQL 血缘

- `GLOBAL.ad_aio.dws_search_addebug_funnel_stats_minute_oci` + `ad_aio.dws_search_addebug_funnel_stats_minute` + `ad_aio.dim_addebug_ad_id_mapping_hourly` + `ad_dim.dim_overseas_ad_hourly` + `ad_aio.dim_addebug_advertiser_hourly` -> `ad_aio.dws_search_addebug_id_funnel_stats_minute` -> [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)：addebug funnel 主事实从 minute 汇总到 hourly。
- hourly funnel + 商品 / app / ad / creative / inventory 维表 -> [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)。
- SQL caveat：minute funnel 已上推到 GLOBAL / local minute source 和核心 mapping DIM；这些 source 的 producer upstream 未继续展开，故保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)，producer 摘要为 `dws_search_addebug_id_funnel_stats_hourly` / `304494823`；Aeolus dataset 入口为 [TTSA Delivery Debug by Ad Group](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1283761?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304494823` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / ODS / DIM / DWI 输入 | daily / hourly | 未获取到 | 未获取到 | 未获取到 | source 已核到，缺口见 SQL caveat |
| 1 | `dws_search_addebug_id_funnel_stats_hourly` / `304494823` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 2 | Aeolus dataset `1283761` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)
- Datasets：[TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。

