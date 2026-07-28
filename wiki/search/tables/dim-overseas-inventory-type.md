---
business: search
type: table
title: "ad_dim.dim_overseas_inventory_type"
created: "2026-07-26"
updated: "2026-07-26"
description: "ad_dim.dim_overseas_inventory_type 是 DIM 层表，作为 TTSA Delivery Debug by Ad Group 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。"
owner: "tiancheng.liu"
region: "sg"
data_layer: "DIM"
dorado_task_id: "7CU9fnGZ"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/7CU9fnGZ?project=global_1156"
status: "partial"
tags:
  - table
  - dim
---

## Table: `ad_dim.dim_overseas_inventory_type`

## 表描述

ad_dim.dim_overseas_inventory_type 是 DIM 层表，作为 TTSA Delivery Debug by Ad Group 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`bi_inventory_type`(bigint)、`bi_inventory_type_name`(string)、`app_code`(bigint)、`app_name`(string)、`online_date`(string)、`remarks`(string)、`inventory_group`(string)、`is_overseas`(bigint)。Coral 30 天查询量 `145`，30 天浏览量 `17`。

## 表粒度

- 粒度：维度 / 属性表粒度，通常以实体 id 或编码为主；具体唯一性待按生产 SQL 或主键进一步验证。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata、分区信息、字段样例，以及 DataHub Common dataset model 对本表的引用。

## 主键

- 主键 / 去重键：待验证；本次未从 Coral metadata 中稳定核到 primary key。
- 常用 join key：未核到；请以具体 dataset model 的 joinConf 为准。
- 唯一性 caveat：本页只沉淀表级 metadata 和 dataset model 关系；唯一性需要后续用生产 SQL 或数据校验补证。

## 分区

- 分区字段：`p_date`。
- 必带过滤：建议查询时至少带 `p_date`；dataset model 中的 required filters 以对应 dataset 页面为准。
- 分区 caveat：latest partition `p_date=20260725`，oldest partition `p_date=20180708`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dim_overseas_inventory_type](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/7CU9fnGZ?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dim_overseas_inventory_type`=`250014123`；hsql `[VA]dim_overseas_inventory_type`=`150871293`
- 同步 / 传输任务链接：已用 local task + `--region Singapore`、表名 / producer task name 检索 Oceanus Global，未核到同步 / 传输 Global node。
- 任务 caveat：本链接由 local Dorado task id 使用 Oceanus `global-node-uid get --region Singapore` 反查得到；同一 local task id 传短 region key `sg` 可能返回空，不能据此判定无 Global。Coral local Dorado task 只作为 regional mapping 摘要。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：未核到明确 zone 字段。
- 副本 / 同步：已核到主 Oceanus Global 开发节点；本次未新增同步 / 传输 Global node。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到。
- 同步 caveat：本次补充重点是主 Global 开发入口；未读取任务代码、outputs 或 DECC 工单，因此不要把该入口直接理解为完整同步链路。

## 上下游（1级）

- SQL 直接读表：`ad_ods.ods_file_overseas_inventory_type_ad_product_position_mapping`、`ad_ods.ods_overseas_db_adstyle_api_app_info_utc0`、`ad_ods.ods_overseas_db_adstyle_api_inventory_type_group_utc0`、`ad_ods.ods_overseas_db_adstyle_api_rit_utc0`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)：sql node 来源表；DataHub 展示名 `Search Delivery Funnel`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)：同属 TTSA Delivery Debug by Ad Group model 来源表；本表角色为 DIM / 维表属性补充，对方用于同一消费模型的其他事实、维度或补充信息。
- 相比 [ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)：同属 TTSA Delivery Debug by Ad Group model 来源表；本表角色为 DIM / 维表属性补充，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)：消费本表作为 dataset model 来源。
- [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
