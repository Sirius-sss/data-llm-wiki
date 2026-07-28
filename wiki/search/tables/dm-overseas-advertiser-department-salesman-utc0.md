---
business: search
type: table
title: "ad_dm.dm_overseas_advertiser_department_salesman_utc0"
created: "2026-07-26"
updated: "2026-07-26"
description: "ad_dm.dm_overseas_advertiser_department_salesman_utc0 是 DM 层表，作为 search_adengine_stats_sg 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。"
owner: "mafangyuan.rd"
region: "sg"
data_layer: "DM"
dorado_task_id: "m9zKpdyE"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/m9zKpdyE?project=global_1156"
status: "partial"
tags:
  - table
  - dm
---

## Table: `ad_dm.dm_overseas_advertiser_department_salesman_utc0`

## 表描述

ad_dm.dm_overseas_advertiser_department_salesman_utc0 是 DM 层表，作为 search_adengine_stats_sg 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`advertiser_id`(bigint)、`adv_create_time`(string)、`direct_salesman_id`(bigint)、`channel_salesman_id`(bigint)、`direct_salesman_name`(string)、`channel_salesman_name`(string)、`direct_department_id`(bigint)、`channel_department_id`(bigint)。Coral 30 天查询量 `31`，30 天浏览量 `43`。

## 表粒度

- 粒度：消费层事实 / 指标来源粒度，按 dataset model 暴露字段与 producer SQL 聚合粒度理解；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata、分区信息、字段样例，以及 DataHub Common dataset model 对本表的引用。

## 主键

- 主键 / 去重键：待验证；本次未从 Coral metadata 中稳定核到 primary key。
- 常用 join key：未核到；请以具体 dataset model 的 joinConf 为准。
- 唯一性 caveat：本页只沉淀表级 metadata 和 dataset model 关系；唯一性需要后续用生产 SQL 或数据校验补证。

## 分区

- 分区字段：`p_date`。
- 必带过滤：建议查询时至少带 `p_date`；dataset model 中的 required filters 以对应 dataset 页面为准。
- 分区 caveat：latest partition `p_date=20260725`，oldest partition `p_date=20220828`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dm_overseas_advertiser_department_salesman_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/m9zKpdyE?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dm_overseas_advertiser_department_salesman_utc0`=`304585058`；shell `distcp_va_to_sg_ad_dm_dm_overseas_advertiser_department_salesman_utc0`=`303100319`；hive_partition-sensor `HPSensor_ad_dm.dm_overseas_advertiser_department_salesman_utc0_#4`=`306892352`；hive_partition-sensor `HPSensor_ad_dm.dm_overseas_advertiser_department_salesman_utc0_#3`=`306107786`；hive_partition-sensor `HPSensor_ad_dm.dm_overseas_advertiser_department_salesman_utc0_#1`=`304127708`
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

- SQL 直接读表：`ad_audit_data.traffic_arbitrage_adv_daily_raw`、`ad_dim.dim_crm_advertiser_extend_utc0`、[ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)、`ad_dim.dim_crm_gcrm_advertiser_account_sales_ext_utc0`、`ad_dim.dim_overseas_advertiser`、`ad_dim.dim_overseas_advertiser_salesman_relation_utc0`、`ad_dim.dim_overseas_advertiser_salesteam_relation_utc0`、`ad_dim.dim_overseas_brand_advertiser_extend_utc0`、`ad_dim.dim_overseas_crm_customer`、`ad_dim.dim_overseas_pub_exchange_rate`、`ad_dim.dim_overseas_self_serve_advertiser_utc0`、`ad_dim.dim_overseas_shopify_advertiser_utc0`、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、`ad_dim.dim_se_focused_account_df_utc0`、`ad_dwa.dwa_overseas_overture_advertiser_full_utc0`、`dm_crm_va.dim_crm_gcrm_account_utc0`、`ttms.dim_account_advertiser_relation_utc0`、`ttms.dim_cockpit_account_brand_utc0`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：sql node 来源表；DataHub 展示名 `Search Adengine Stats`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)：同属 search_adengine_stats_sg model 来源表；本表角色为 DM / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。
- 相比 [ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)：同属 search_adengine_stats_sg model 来源表；本表角色为 DM / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：消费本表作为 dataset model 来源。
- [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
