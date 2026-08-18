---
business: "search"
type: pipeline
title: "shop ads delivery / order ETL -> Search Shop Placement datasets"
created: "2026-08-18"
updated: "2026-08-18"
description: "从 shop ads delivery、ROI2 order、Toko order、M10n overture、shop tag、LarkSheet 和 ttmp_ecom 边界上推到 Search Shop Ads placement / Shop M10n placement / overture dataset 的 Closed Loop overview 链路。"
status: "partial"
tags:
  - pipeline
  - lineage
  - shop-ads
---

# Pipeline: `shop ads delivery / order ETL -> Search Shop Placement datasets`

## 血缘图

```mermaid
flowchart TD
    classDef etl fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef dm fill:#FFF3E0,stroke:#EF6C00,stroke-width:1.5px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef caveat fill:#FFF4E5,stroke:#EF6C00,stroke-width:1.2px,color:#111

    ad_etl["ad core / ad_stats ETL ODS"]
    shop_delivery["shop M10n delivery stats"]
    order_event["ecom order_event / Toko order ETL"]
    toko_order["ad_dwd.dwd_search_toko_order_info_di_utc0\n304666450"]
    roi2_gmv["ad_dwa.dwa_search_roi2_gmv_di_utc0\n304586510"]
    overture["ad_dm.dm_overseas_shop_m10n_overture_dataset_di_utc0\n304622889"]
    shop_tag["ad_dm.dm_search_shop_tag_df_utc0\n304622786"]
    larksheet["Shop M10n allowlist / hitlist LarkSheet ODS"]
    ttmp["ttmp_ecom shop / scenario views\npermission pending"]
    placement_simple["ad_dm.dm_search_shop_placement_perspective_simple_di_utc0\n304669516"]
    ecom_metrics["ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0"]
    dataset_x["Search Shop Ads Shop X Placement\nAeolus dataset 1283139"]
    dataset_p["Search Shop Ads Placement Perspective\nAeolus dataset 1274147"]
    mirror_p["Shop M10n Shop Placement mirror\nAeolus dataset 1279185"]
    mirror_o["Shop M10n Overture mirror\nAeolus dataset 1271638"]

    ad_etl --> shop_delivery --> placement_simple
    ad_etl --> shop_delivery --> overture
    order_event --> toko_order --> placement_simple
    order_event --> roi2_gmv --> placement_simple
    shop_delivery --> roi2_gmv
    larksheet --> overture
    ttmp --> overture
    ttmp --> placement_simple
    shop_tag --> dataset_x
    overture --> dataset_p
    placement_simple --> dataset_x
    placement_simple --> dataset_p
    ecom_metrics --> dataset_p
    placement_simple --> mirror_p
    overture --> mirror_o

    class ad_etl,order_event,larksheet etl
    class shop_delivery,toko_order,roi2_gmv,overture,shop_tag,placement_simple,ecom_metrics dm
    class ttmp caveat
    class dataset_x,dataset_p,mirror_p,mirror_o dataset

    click ecom_metrics "/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md" "打开页面"
    click dataset_x "/wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md" "打开页面"
    click dataset_p "/wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md" "打开页面"
    click mirror_p "/wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md" "打开页面"
    click mirror_o "/wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md" "打开页面"
```

## SQL 血缘

- `Search Shop Ads Shop X Placement` reads `dm_search_shop_placement_perspective_simple_di_utc0`, `dm_search_shop_tag_df_utc0`, Toko shop base, shop stats label, and strategic shop dimensions.
- `Search Shop Ads Placement Perspective` reads `dwd_search_toko_order_info_di_utc0`, `dm_overseas_shop_m10n_overture_dataset_di_utc0`, `dwa_search_traffic_ecom_metrics_di_utc0`, and `ttmp_ecom` shop / scenario views.
- `304669516` writes `dm_search_shop_placement_perspective_simple_di_utc0` from M10n ad delivery, shop promote delivery, RIT mapping, `ttmp_ecom.app_shop_scenario_order_mult_stats_di_global_view`, Toko order, ROI2 GMV, and `ttmp_ecom.dim_overseas_shop_m10n_shop_utc0`.
- `304622889` writes `dm_overseas_shop_m10n_overture_dataset_di_utc0` from shop ad delivery, M10n ad / creative / campaign / advertiser dimensions, LarkSheet allowlist, GMV max session, author / room / item sources, and ttmp_ecom author labels.
- `304622786` writes `dm_search_shop_tag_df_utc0` from vertical shop tag, search shop ad tag, shop extra dims, ttmp_ecom shop base view, and `dm_search_shop_spu_metrics_di_utc0`.
- `304666450` writes `dwd_search_toko_order_info_di_utc0` from `toko_de.view_dm_trd_ord_info_df` and Toko shop base. `dwa_search_traffic_ecom_metrics_di_utc0` is covered by an existing search traffic ecom pipeline.
- SQL caveat：`ttmp_ecom` views and mirror source datasets require additional project / read_role permissions; overview draws them as permission boundaries and does not assert hidden internals.

## 调度与基线

- 调度入口：Dorado tasks `304669516`, `304622889`, `304622786`, `304666450` plus existing ecom metrics pipeline producers.
- 基线链接：未获取到统一 baseline relate URL。
- 监控规则：未批量拉取全部 upstream alarm rules。
- 简版基线口径：来自 2026-08-18 Hive / Dorado / Aeolus 只读取证。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad ETL / order ETL / LarkSheet / ttmp_ecom views | hourly / daily | producer 定义 | producer 定义 | 未拉实例样本 | ttmp_ecom 权限待补 |
| 1 | placement simple / overture / shop tag / Toko order / ecom metrics | daily | Dorado producer 定义 | producer 定义 | 未拉实例样本 | direct reads verified where accessible |
| 2 | Search Shop placement and M10n mirror datasets | full / increment refresh | Aeolus dataset refresh | dataset refresh | 未拉实例样本 | mirror sources need read_role |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)
- Datasets：[Search Shop Ads Shop X Placement](/wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md)、[Search Shop Ads Placement Perspective](/wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md)、[Shop M10n Shop Placement mirror](/wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md)、[Shop M10n Overture mirror](/wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md)
- Existing reusable pipelines：[dwa_search_traffic_metrics -> Search Ads Traffic Metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)、[TTSA Shop Spu Metrics upstream](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-shop-spu-metrics-global-utc0.md)

## 证据

- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑 shop placement / M10n overture producer、SQL direct reads 和权限 caveat。
- [datahub-ecom-datasets-pipeline-readiness-2026-08-18.md](/raw/references/datahub-ecom-datasets-pipeline-readiness-2026-08-18.md)：支撑 earlier readiness and upstream trace。
