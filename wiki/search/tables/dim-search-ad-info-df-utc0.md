---
business: search
type: table
title: "ad_dim.dim_search_ad_info_df_utc0"
created: "2026-07-26"
updated: "2026-07-27"
description: "搜索广告Ad维度表"
owner: "xiangfeng.2025"
region: "sg"
data_layer: "DIM"
dorado_task_id: "NtiH9n43B"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NtiH9n43B?project=global_1156"
status: "partial"
tags:
  - table
  - dim
---

## Table: `ad_dim.dim_search_ad_info_df_utc0`

## 表描述

搜索广告Ad维度表

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`ad_id`(bigint)、`create_channel`(bigint)、`search_delivery_type`(bigint)、`is_toggle`(bigint)、`shop_id`(bigint)、`inventory_flow_type`(string)、`ad_create_time`(string)、`audience_country`(array<string>)。Coral 30 天查询量 `44`，30 天浏览量 `32`。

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
- 分区 caveat：latest partition `p_date=20260725`，oldest partition `p_date=20251120`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dim_search_ad_info_df_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NtiH9n43B?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dim_search_ad_info_df_utc0`=`304979930`；replica_sync `sg_to_va_dim_search_ad_info_df_utc0_sg_to_va`=`305056054`
- 同步 / 传输任务链接：[dim_search_ad_info_df_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N65w8G78Q?project=global_1156)；[sg_to_va_dim_search_ad_info_df_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N5RRyxRas?project=global_1156)
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；cross-region node 已补查 Oceanus Global metadata，regional task code 因 `AUTH_REQUIRED` 未直接读到。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：未核到明确 zone 字段。
- 副本 / 同步：已核到 Oceanus Global cross-region node metadata，其中 `sourceRegionInfos` 返回 DECC Endpoint / Data 信息；本次另核到 replica_sync `305056054` / Global `N5RRyxRas`，outputs 为 `ad_dim.dim_search_ad_info_df_utc0(p_date=${date})`。
- 同步表 / 传输表：任务名显示与本表跨机房同步 / 传输相关：`dim_search_ad_info_df_utc0_cross_region`；Oceanus metadata 中 DECC Data Name 为 `dim_search_ad_info_df_utc0`。
- 同步 / 传输任务链接：[dim_search_ad_info_df_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N65w8G78Q?project=global_1156)
- DECC 工单与链接：Oceanus Global metadata 核到 `DECC Endpoint ID=7023588481016398085`、`Endpoint Name=ad_dim`、[DECC data 7577607094116073784](https://decc.tiktok-row.net/des_hdfs/data/7577607094116073784)、`DECC Data Name=dim_search_ad_info_df_utc0`；`DECC Transfer Job ID` 未返回。
- 同步 caveat：本页 DECC 信息来自 Oceanus Global metadata 和 DECC data list；regional local task `100091290` / `103079386` 代码读取返回 `AUTH_REQUIRED`，因此不能补充更细的 regional task code 结论。本次新增核到的 `sg_to_va` replica_sync 已读 code / outputs，未发现 DECC / DES-HDFS 信息。

## 上下游（1级）

- SQL 直接读表：`ad_dim.dim_adengine_ad_analytics_brief_df_utc0`、`ad_dim.dim_adengine_advertiser_analytics_brief_df_utc0`、`ad_dim.dim_adengine_campaign_analytics_brief_df_utc0`、`ad_dim.dim_crm_cdl_account_df_utc0`、[ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)、`ad_dim.dim_overseas_account_vertical_tag_alignment_df_utc0`、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、`ad_dim.dim_overseas_overture_creative_product_relation_brief_df_utc0`、`ad_dim.dim_overseas_overture_creative_product_tag_brief_df_utc0`、`ad_dim.dim_overseas_pub_exchange_rate`、`ad_dim.dim_pub_enumeration_value_df_utc0`、`ad_dim.dim_se_focused_account_df_utc0`、`dm_crm_va.dim_crm_gcrm_account_utc0`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)：sql node 来源表；DataHub 展示名 `Search Intent  Ads Analysis`
- [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)：sql node 来源表；DataHub 展示名 `Search Delivery Funnel`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)：同属 TTSA Intent Ad Stats (Only Search)_SG model 来源表；本表角色为 DIM / 维表属性补充，对方用于同一消费模型的其他事实、维度或补充信息。
- 相比 [ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)：同属 TTSA Intent Ad Stats (Only Search)_SG model 来源表；本表角色为 DIM / 维表属性补充，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)：消费本表作为 dataset model 来源。
- [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)：消费本表作为 dataset model 来源。
- [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)

## 证据

- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：补充本表 replica_sync Global node、outputs/code 和已有 DECC caveat 的复核结果。
- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
- [search-table-decc-sync-evidence-2026-07-27.md](/raw/references/search-table-decc-sync-evidence-2026-07-27.md)：支撑本表 cross-region Oceanus metadata 中的 DECC Endpoint / Data ID，以及 regional task code 权限 caveat。
- [search-table-decc-source-setting-evidence-2026-07-27.md](/raw/references/search-table-decc-source-setting-evidence-2026-07-27.md)：支撑本表当前只核到 Oceanus Global metadata 的 DECC data id，不按 DES-HDFS outbound 源机房设置写同步表名。
