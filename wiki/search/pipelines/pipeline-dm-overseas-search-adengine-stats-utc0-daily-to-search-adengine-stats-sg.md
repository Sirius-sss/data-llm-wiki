---
business: "search"
type: pipeline
title: "pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg"
created: "2026-07-27"
updated: "2026-07-27"
description: "search_adengine_stats_sg pipeline，上推到 adengine DWA / DWI / DIM 输入，再由 DM Search Adengine 事实表和广告维表沉淀到 Aeolus dataset。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111
    vertical_behavior["ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0"]
    creative_info["ad_dwi.dwi_adengine_stats_utc0_creative_info"]
    inv_type["ad_dim.dim_overseas_inventory_type"]
    pub_app["ad_dim.dim_overseas_pub_app"]
    placement_rel["ad_dim.dim_overseas_inventory_type_placement_relation_utc0"]
    overture_stats["ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily"]
    main["ad_dm.dm_overseas_search_adengine_stats_utc0_daily"]
    dim_ad["ad_dim.dim_overseas_ad"]
    dim_campaign["ad_dim.dim_overseas_campaign"]
    dim_creative["ad_dim.dim_overseas_creative"]
    creative_product["ad_dim.dim_overseas_creative_product_relation_utc0"]
    salesman["ad_dm.dm_overseas_advertiser_department_salesman_utc0"]
    dataset["search_adengine_stats_sg
Aeolus dataset 1281437"]

    vertical_behavior --> overture_stats
    creative_info --> overture_stats
    inv_type --> overture_stats
    pub_app --> overture_stats
    placement_rel --> overture_stats
    overture_stats --> main
    main --> dataset
    dim_ad --> dataset
    dim_campaign --> dataset
    dim_creative --> dataset
    creative_product --> dataset
    salesman --> dataset

    class vertical_behavior,creative_info,inv_type,pub_app,placement_rel upstream
    class overture_stats,main,dim_ad,dim_campaign,dim_creative,creative_product,salesman mid
    class dataset dataset

    click main "/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md" "打开表页面"
    click dim_ad "/wiki/search/tables/dim-overseas-ad.md" "打开表页面"
    click dim_campaign "/wiki/search/tables/dim-overseas-campaign.md" "打开表页面"
    click dim_creative "/wiki/search/tables/dim-overseas-creative.md" "打开表页面"
    click creative_product "/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md" "打开表页面"
    click salesman "/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md" "打开表页面"
    click dataset "/wiki/search/datasets/search-adengine-stats-sg.md" "打开 dataset 页面"
```

## SQL 血缘

- `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` + `ad_dwi.dwi_adengine_stats_utc0_creative_info` + `ad_dim.dim_overseas_inventory_type` + `ad_dim.dim_overseas_pub_app` + `ad_dim.dim_overseas_inventory_type_placement_relation_utc0` -> `ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily`：按 adengine 行为、creative 信息和 inventory / app 维度聚合搜索 adengine 统计。
- `ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily` -> [ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)：Common model 主事实表。
- 主事实表 + 广告 / campaign / creative / salesman 维表 -> [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：Aeolus dataset 消费主事实和补充维表。
- SQL caveat：主事实已上推到 DWA / DWI / DIM 输入；广告维表各自 producer upstream 没有在本页逐表展开，故本页保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)，producer 摘要为 `dm_overseas_search_adengine_stats_utc0_daily` / `304585453`；Aeolus dataset 入口为 [search_adengine_stats_sg](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1281437?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304585453` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / ODS / DIM / DWI 输入 | daily / hourly | 未获取到 | 未获取到 | 未获取到 | source 已核到，部分维表未逐表展开 |
| 1 | `dm_overseas_search_adengine_stats_utc0_daily` / `304585453` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 2 | Aeolus dataset `1281437` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)
- Datasets：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。

