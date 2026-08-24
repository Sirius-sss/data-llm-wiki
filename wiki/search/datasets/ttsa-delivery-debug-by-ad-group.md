---
business: search
type: dataset
title: "TTSA Delivery Debug by Ad Group"
created: "2026-07-26"
updated: "2026-08-21"
description: "DataHub Common 节点「Search Delivery Funnel」对应的 Aeolus dataset，字段覆盖 45 个维度和 22 个指标。"
owner: "liuhaotian.leeyx"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1283761"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1283761?appId=801258&belong=1"
time_grain: "hourly"
sla: "T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 07:40）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `TTSA Delivery Debug by Ad Group`

## 数据集信息

- Dataset ID：`1283761`
- App ID：`801258`
- Region：`sg`
- Owner：`liuhaotian.leeyx` / `Search Ads DE`
- 风神数据集链接：[TTSA Delivery Debug by Ad Group](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1283761?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：hourly
- SLA：T-1（最新成功业务时间 2026-08-20 00:00:00，完成于 2026-08-21 07:40:50；查询时间 2026-08-21 17:42:42 CST；较当前日期差 1 天，完成距当前约 10.0h；存在 1 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date + dataset 暴露维度
- 粒度说明：当前页面只明确核到分区过滤；更细业务粒度未展开。
- 粒度 caveat：未重新查询平台，未获取到的业务主键保持待验证。

## 模型关系

- 模型类型：single SQL / table node。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_aio.dws_search_addebug_id_funnel_stats_hourly"]
    source_2["Hive | DIM<br/>ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0"] -.->|"model relation 未展开"| source_1
    source_3["Hive | DIM<br/>ad_dim.dim_overseas_pub_app"] -.->|"model relation 未展开"| source_1
    source_4["Hive | DIM<br/>ad_dim.dim_search_ad_info_df_utc0"] -.->|"model relation 未展开"| source_1
    source_5["Hive | DIM<br/>ad_dim.dim_overseas_creative"] -.->|"model relation 未展开"| source_1
    source_6["Hive | DIM<br/>ad_dim.dim_overseas_inventory_type"] -.->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>TTSA Delivery Debug by Ad Group"]
```

- Source nodes：node1(sql): `ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0`、`ad_aio.dws_search_addebug_id_funnel_stats_hourly`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_inventory_type`。
- 关联方式与关联键：未核到。
- Computed fields：字段清单中维度 45 个、指标 22 个；示例维度 `p_date`、`advertiser_id`、`ad_id`、`country_code`、`rit`、`campaign_objective_type`、`external_type`、`system_origin`、`optimize_goal`、`first_industry_name_zh`；示例指标 `target_ad_request_count`、`after_target_ad_request_count`、`after_sati_count`、`after_risk_control_count`、`after_freq_control_count`、`after_creative_count`、`after_flow_control_count`、`after_targeting_count`、`before_cypher_count`、`after_cypher_count`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0`、`ad_aio.dws_search_addebug_id_funnel_stats_hourly`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_inventory_type`。
- Required row filters：`ad_aio.dws_search_addebug_id_funnel_stats_hourly:date=${date}; ad_aio.dws_search_addebug_id_funnel_stats_hourly:hour=${hour}; ad_dim.dim_overseas_creative:p_date=${date}; ad_dim.dim_overseas_creative:ad_version=0,1; ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0:p_date=${date}; ad_dim.dim_overseas_inventory_type:p_date=${date}; ad_dim.dim_overseas_pub_app:p_date=${date}; ad_dim.dim_search_ad_info_df_utc0:p_date=${date}`。
- 分区 / region / zone：分区字段 `p_date`；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `Search Delivery Funnel`，canonical dataset 名称以 Aeolus 返回的 `TTSA Delivery Debug by Ad Group` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `Search Delivery Funnel` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`advertiser_id`、`ad_id`、`country_code`、`rit`、`campaign_objective_type`、`external_type`、`system_origin`、`optimize_goal`、`first_industry_name_zh` 拆分 `target_ad_request_count`、`after_target_ad_request_count`、`after_sati_count`、`after_risk_control_count`、`after_freq_control_count`、`after_creative_count`、`after_flow_control_count`、`after_targeting_count`、`before_cypher_count`、`after_cypher_count`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：未核到
- 白皮书说明：Aeolus dataset model info 中未发现 `demoUrl`。

## 相关看板链接

- [DataHub Common / Search Delivery Funnel](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2447)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group](/wiki/search/pipelines/pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md)

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
