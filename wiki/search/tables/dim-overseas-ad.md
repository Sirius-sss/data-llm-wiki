---
business: search
type: table
title: "ad_dim.dim_overseas_ad"
created: "2026-07-26"
updated: "2026-08-07"
description: "归属ad_dim数据库，属于火山引擎业务线，由全球变现产品技术-变现数据-数据解决方案-数仓与基础-核心数据团队维护，是基础维度层的海外广告组维度表，按日期分区存储，分区键p_date为字符串类型，格式yyyyMMdd，用于按日期划分数据，最新分区为20260712。表数据清洗整合自上游4张表，分别为ad_ods库的ods_db_ad_galaxy_ad_u"
owner: "wanpengcheng.wan"
region: "sg"
data_layer: "DIM"
dorado_task_id: "3jl5wdFN"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/3jl5wdFN?project=global_1156"
status: "partial"
tags:
  - table
  - terminal
  - dim
---

## Table: `ad_dim.dim_overseas_ad`

## 表描述

归属ad_dim数据库，属于火山引擎业务线，由全球变现产品技术-变现数据-数据解决方案-数仓与基础-核心数据团队维护，是基础维度层的海外广告组维度表，按日期分区存储，分区键p_date为字符串类型，格式yyyyMMdd，用于按日期划分数据，最新分区为20260712。表数据清洗整合自上游4张表，分别为ad_ods库的ods_db_ad_galaxy_ad_u

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`ad_id`(bigint)、`ad_name`(string)、`inventory_types`(array<bigint>)、`advertiser_id`(bigint)、`campaign_id`(bigint)、`pricing_type`(bigint)、`create_time`(string)、`modify_time`(string)。Coral 30 天查询量 `3164`，30 天浏览量 `556`。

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
- 分区 caveat：latest partition `p_date=20260728`；本次未展开更上游 ODS 链路。

## 开发任务链接

- 优先入口：[dim_overseas_ad](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/3jl5wdFN?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dim_overseas_ad`=`150868330`；replica_sync `replica_sg_to_va_dim_overseas_ad`=`304113531`；hive_partition-sensor 候选保留为非主 producer。
- 同步 / 传输任务链接：已用 local task + `--region Singapore`、表名 / producer task name 检索 Oceanus Global，未核到同步 / 传输 Global node。
- 任务 caveat：本链接由 local Dorado task id 使用 Oceanus `global-node-uid get --region Singapore` 反查得到；同一 local task id 传短 region key `sg` 可能返回空，不能据此判定无 Global。Coral local Dorado task 只作为 regional mapping 摘要。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：未核到明确 zone 字段；分区字段为 `p_date`。
- 副本 / 同步：主 hsql `150868330` / Global `3jl5wdFN` 输出 `ad_dim.dim_overseas_ad(p_date=${date})`；另核到 replica_sync local task `304113531`，code 为 `copy overwrite ad_dim.dim_overseas_ad from primary ... to (VA)`，未返回 Global mapping。
- 同步表 / 传输表：`ad_dim.dim_overseas_ad` primary -> VA replica。
- 同步 / 传输任务链接：未核到 replica_sync Global node。
- DECC 工单与链接：不适用；已读取主 producer / replica_sync code 和 outputs，未发现 DECC / DES-HDFS 信息。
- 同步 caveat：replica_sync 为 Hive replica copy 形态，不按 DES-HDFS outbound 工单处理；最终页不构造 local URL。

## 上下游（1级）

- SQL 直接读表：`ad_dwi.dwi_overseas_ad_product_position_mapping_utc0`、`ad_dwi.dwi_overseas_inventory_type_ad_product_position_mapping_utc0`、`ad_ods.ods_db_ad_data_adv_convert_utc0`、`ad_ods.ods_db_ad_galaxy_ad_utc0`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：sql node 来源表；DataHub 展示名 `Search Adengine Stats`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)：同属 search_adengine_stats_sg model 来源表；本表角色为 DIM / 维表属性补充，对方用于同一消费模型的其他事实、维度或补充信息。
- 相比 [ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)：同属 search_adengine_stats_sg model 来源表；本表角色为 DIM / 维表属性补充，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：消费本表作为 dataset model 来源。
- [ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)、[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dim.dim_overseas_ad` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 latest metadata、main producer、replica_sg_to_va local task、outputs/code 和 DECC 未发现结论。
- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
