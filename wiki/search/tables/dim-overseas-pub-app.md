---
business: search
type: table
title: "ad_dim.dim_overseas_pub_app"
created: "2026-07-26"
updated: "2026-08-07"
description: "ad_dim.dim_overseas_pub_app 是 DIM 层表，作为 TTSA Intent Ad Stats (Only Search)_SG、TTSA Delivery Debug by Ad Group 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。"
owner: "tiancheng.liu"
region: "sg"
data_layer: "DIM"
dorado_task_id: "8BWfsLJH"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/8BWfsLJH?project=global_1156"
status: "partial"
tags:
  - table
  - terminal
  - dim
---

## Table: `ad_dim.dim_overseas_pub_app`

## 表描述

ad_dim.dim_overseas_pub_app 是 DIM 层表，作为 TTSA Intent Ad Stats (Only Search)_SG、TTSA Delivery Debug by Ad Group 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`app_code`(bigint)、`app_name`(string)、`app_code_name`(string)、`product_name`(string)、`interior_media_id`(bigint)、`product_level1`(string)、`product_level1_id`(bigint)、`l1_traffic_placement`(string)。Coral 30 天查询量 `152`，30 天浏览量 `28`。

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
- 分区 caveat：latest partition `p_date=20260728`；本次未展开更上游 ODS 链路。

## 开发任务链接

- 优先入口：[dim_overseas_pub_app](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/8BWfsLJH?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dim_overseas_pub_app`=`250013894`；hsql `[latest]dim_overseas_pub_app`=`250014118`
- 同步 / 传输任务链接：已用 local task + `--region Singapore`、表名 / producer task name 检索 Oceanus Global，未核到同步 / 传输 Global node。
- 任务 caveat：本链接由 local Dorado task id 使用 Oceanus `global-node-uid get --region Singapore` 反查得到；同一 local task id 传短 region key `sg` 可能返回空，不能据此判定无 Global。Coral local Dorado task 只作为 regional mapping 摘要。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：未核到明确 zone 字段；分区字段为 `p_date`。
- 副本 / 同步：已核到主 hsql `250013894` / Global `8BWfsLJH` 和 latest hsql `250014118` / Global `3pKcxZMr`；未发现独立 cross-region / DES-HDFS / replica_sync 同步候选。
- 同步表 / 传输表：主任务输出 `ad_dim.dim_overseas_pub_app(p_date=${date})`；latest 任务输出 `ad_dim.dim_overseas_pub_app(p_date=latest)`。
- 同步 / 传输任务链接：未核到独立同步 / 传输 Global node。
- DECC 工单与链接：不适用；已读取主 / latest task code / outputs，未发现 DECC / DES-HDFS 信息。
- 同步 caveat：主任务和 latest 任务均为 hsql，不按 DES-HDFS outbound 工单处理。

## 上下游（1级）

- SQL 直接读表：`ad_ods.ods_file_overseas_pub_app_interior_media_mapping`、`ad_ods.ods_overseas_db_adstyle_api_app_info_utc0`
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
- [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dim.dim_overseas_pub_app` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 main / latest Global node、outputs/code 和 DECC 未发现结论。
- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
