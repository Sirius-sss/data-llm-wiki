---
business: search
type: table
title: "ad_dim.dim_overseas_creative"
created: "2026-07-26"
updated: "2026-08-07"
description: "海外广告创意维度表，基于ods_ad_galaxy_creative_utc0等上游表加工生成，包含创意基础属性（创意ID、标题、素材类型、视频时长）、状态信息（创意状态、操作状态）、关联信息（广告计划ID、广告主ID、模板ID）、素材信息（图片信息、视频ID、视频URL）和扩展数据（购买类型、SPC模式、创作者模式）等维度数据。数据按创意ID、日期分区和广"
owner: "waileong"
region: "sg"
data_layer: "DIM"
dorado_task_id: "iEuuiOeR"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/iEuuiOeR?project=global_1156"
status: "partial"
tags:
  - table
  - terminal
  - dim
  - creative
---

## Table: `ad_dim.dim_overseas_creative`

## 表描述

海外广告创意维度表，基于ods_ad_galaxy_creative_utc0等上游表加工生成，包含创意基础属性（创意ID、标题、素材类型、视频时长）、状态信息（创意状态、操作状态）、关联信息（广告计划ID、广告主ID、模板ID）、素材信息（图片信息、视频ID、视频URL）和扩展数据（购买类型、SPC模式、创作者模式）等维度数据。数据按创意ID、日期分区和广

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`creative_id`(bigint)、`ad_id`(bigint)、`advertiser_id`(bigint)、`create_time`(string)、`modify_time`(string)、`creative_status`(bigint)、`opt_status`(bigint)、`opt_time`(string)。Coral 30 天查询量 `3281`，30 天浏览量 `454`。

## 表粒度

- 粒度：维度 / 属性表粒度，通常以实体 id 或编码为主；具体唯一性待按生产 SQL 或主键进一步验证。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata、分区信息、字段样例，以及 DataHub Common dataset model 对本表的引用。

## 主键

- 主键 / 去重键：待验证；本次未从 Coral metadata 中稳定核到 primary key。
- 常用 join key：未核到；请以具体 dataset model 的 joinConf 为准。
- 唯一性 caveat：本页只沉淀表级 metadata 和 dataset model 关系；唯一性需要后续用生产 SQL 或数据校验补证。

## 分区

- 分区字段：`p_date`、`ad_version`。
- 必带过滤：建议查询时至少带 `p_date`、`ad_version`；dataset model 中的 required filters 以对应 dataset 页面为准。
- 分区 caveat：latest partition `p_date=20260725/ad_version=1`，oldest partition `p_date=20231210/ad_version=0`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[[1_VA]dim_overseas_creative](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/iEuuiOeR?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dim_overseas_creative`=`303061883`；hsql `[1_VA]dim_overseas_creative`=`150870878`；hsql `[0_VA]dim_overseas_creative`=`150870876`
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

- SQL 直接读表：`ad_dim.dim_oversear_material_ref`、`ad_dim.dim_overseas_ttcdm_tiktok_item_utc0`、`ad_ods.ods_ad_galaxy_ad_material_utc0`、`ad_ods.ods_ad_galaxy_creative_utc0`、`ad_ods.ods_db_ad_galaxy_ad_utc0`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：sql node 来源表；DataHub 展示名 `Search Adengine Stats`
- [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)：sql node 来源表；DataHub 展示名 `Search Intent  Ads Analysis`
- [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)：sql node 来源表；DataHub 展示名 `Search Delivery Funnel`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)：同属 search_adengine_stats_sg model 来源表；本表角色为 DIM / 维表属性补充，对方用于同一消费模型的其他事实、维度或补充信息。
- 相比 [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)：同属 search_adengine_stats_sg model 来源表；本表角色为 DIM / 维表属性补充，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：消费本表作为 dataset model 来源。
- [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)：消费本表作为 dataset model 来源。
- [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)：消费本表作为 dataset model 来源。
- [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)、[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dim.dim_overseas_creative` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
