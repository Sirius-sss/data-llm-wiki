---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_ad_stats_di_utc0"
created: "2026-07-26"
updated: "2026-07-27"
description: "搜索广告流量统计天级表，包含广告维度（如广告ID、广告组ID、广告活动ID、广告主ID、国家代码、应用代码等）、广告位置（如实际推广位置、广告组内位置等）、广告类型（如投放类型、定价类型、广告形式等）、搜索意图（如品牌意图、体验意图、搜索类别等）、统计指标（如请求次数、展示次数、点击次数、转化次数、GMV等）以及区域（按非美、美、全球分区）和日期维度的数据"
owner: "liuhaotian.leeyx"
region: "sg"
data_layer: "DWA"
dorado_task_id: "AiBuQODQ"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/AiBuQODQ?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - traffic
---

## Table: `ad_dwa.dwa_search_traffic_ad_stats_di_utc0`

## 表描述

搜索广告流量统计天级表，包含广告维度（如广告ID、广告组ID、广告活动ID、广告主ID、国家代码、应用代码等）、广告位置（如实际推广位置、广告组内位置等）、广告类型（如投放类型、定价类型、广告形式等）、搜索意图（如品牌意图、体验意图、搜索类别等）、统计指标（如请求次数、展示次数、点击次数、转化次数、GMV等）以及区域（按非美、美、全球分区）和日期维度的数据

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`search_tab`(string)、`search_new_source`(string)、`creative_id`(bigint)、`ad_id`(bigint)、`campaign_id`(bigint)、`advertiser_id`(bigint)、`country_code`(string)、`app_code`(bigint)。Coral 30 天查询量 `0`，30 天浏览量 `17`。

## 表粒度

- 粒度：消费层事实 / 指标来源粒度，按 dataset model 暴露字段与 producer SQL 聚合粒度理解；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata、分区信息、字段样例，以及 DataHub Common dataset model 对本表的引用。

## 主键

- 主键 / 去重键：待验证；本次未从 Coral metadata 中稳定核到 primary key。
- 常用 join key：未核到；请以具体 dataset model 的 joinConf 为准。
- 唯一性 caveat：本页只沉淀表级 metadata 和 dataset model 关系；唯一性需要后续用生产 SQL 或数据校验补证。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：建议查询时至少带 `p_date`、`zone`；dataset model 中的 required filters 以对应 dataset 页面为准。
- 分区 caveat：latest partition `p_date=20260725/zone=us`，oldest partition `p_date=20240821/zone=row`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dwa_search_traffic_ad_stats_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/AiBuQODQ?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：global_hsql `dwa_search_traffic_ad_stats_di_utc0_cross_region`=`304618522`；hsql `dwa_search_traffic_ad_stats_di_utc0`=`304618293`
- 同步 / 传输任务链接：[dwa_search_traffic_ad_stats_di_utc0_cross_region_Norway](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nuni63xjj?project=global_1156)；[dwa_search_traffic_ad_stats_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4dGfBi8d?project=global_1156)
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；cross-region local task 已读取 code / outputs，Norway 相关 node 已读取 Oceanus node 信息但未反查到 local mapping。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区已核到；具体枚举以分区和生产 SQL 为准。
- 副本 / 同步：已读取 cross-region task code / data outputs；`dwa_search_traffic_ad_stats_di_utc0_cross_region` outputs 写入 `ad_dwa.dwa_search_traffic_ad_stats_di_utc0` 的 SG 分区。
- 同步表 / 传输表：任务名显示与本表跨机房同步 / 传输相关：`dwa_search_traffic_ad_stats_di_utc0_cross_region_Norway`、`dwa_search_traffic_ad_stats_di_utc0_cross_region`；Norway 节点本次只核到 Oceanus node 信息，未反查到 local task id。
- 同步 / 传输任务链接：[dwa_search_traffic_ad_stats_di_utc0_cross_region_Norway](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nuni63xjj?project=global_1156)；[dwa_search_traffic_ad_stats_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4dGfBi8d?project=global_1156)
- DECC 工单与链接：已读取 cross-region local task code / data outputs，未发现 `DECC Link`、`DECC Transfer Job ID` 或工单链接；Norway 相关 node code 显示为 remote view / direct transfer 相关逻辑，未发现 DECC Link。
- 同步 caveat：本表同步链路不是 DES-HDFS outbound 形态；当前只能写成已核但未发现 DECC 信息，不能写成已有 DECC 工单。

## 上下游（1级）

- SQL 直接读表：`ad_dwa.dwa_search_traffic_query_info_di_utc0`、`ad_dwd.dwd_search_traffic_ad_stats_di_utc0`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)：sql node 来源表；DataHub 展示名 `Search Intent  Ads Analysis`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)：同属 TTSA Intent Ad Stats (Only Search)_SG model 来源表；本表角色为 DWA / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。
- 相比 [ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)：同属 TTSA Intent Ad Stats (Only Search)_SG model 来源表；本表角色为 DWA / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)：消费本表作为 dataset model 来源。
- [ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
- [search-table-decc-sync-evidence-2026-07-27.md](/raw/references/search-table-decc-sync-evidence-2026-07-27.md)：支撑本表 cross-region task code / outputs 已读且未发现 DECC Link / Transfer Job ID 的结论。
- [search-table-decc-source-setting-evidence-2026-07-27.md](/raw/references/search-table-decc-source-setting-evidence-2026-07-27.md)：支撑本表同步节点不是 DES-HDFS outbound，不能构造 DES-HDFS Hive Table 工单链接。
