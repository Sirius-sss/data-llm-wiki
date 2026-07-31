---
business: search
type: table
title: "ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0"
created: "2026-07-26"
updated: "2026-07-29"
description: "搜索电商意图流量表"
owner: "gezhipeng"
region: "sg"
data_layer: "DM"
dorado_task_id: "NxynvRc6k"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NxynvRc6k?project=global_1156"
status: "partial"
tags:
  - table
  - dm
  - intent
---

## Table: `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0`

## 表描述

搜索电商意图流量表

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`country_code`(string)、`search_tab`(string)、`is_active_search`(bigint)、`app_code`(bigint)、`ecom_intent_cate`(string)、`has_brand_intent`(int)、`search_pv`(bigint)、`enter_inner_search_pv`(bigint)。Coral 30 天查询量 `7`，30 天浏览量 `3`。

## 表粒度

- 粒度：消费层事实 / 指标来源粒度，按 dataset model 暴露字段与 producer SQL 聚合粒度理解；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata、分区信息、字段样例，以及 DataHub Common dataset model 对本表的引用。

## 主键

- 主键 / 去重键：待验证；本次未从 Coral metadata 中稳定核到 primary key。
- 常用 join key：`country_code`、`search_new_source`、`search_tab`、`zone`、`app_code`、`is_active_search`、`ecom_intent_cate`、`has_brand_intent`、`p_date`
- 唯一性 caveat：本页只沉淀表级 metadata 和 dataset model 关系；唯一性需要后续用生产 SQL 或数据校验补证。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：建议查询时至少带 `p_date`、`zone`；dataset model 中的 required filters 以对应 dataset 页面为准。
- 分区 caveat：latest partition `p_date=20260724/zone=us`，oldest partition `p_date=20250824/zone=eu`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dm_search_traffic_ecom_intent_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NxynvRc6k?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dm_search_traffic_ecom_intent_metrics_di_utc0`=`304618666`
- 同步 / 传输任务链接：已用表名 / producer task name 检索 Oceanus Global，未核到同步 / 传输 Global node。
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；Coral local Dorado task 只作为 regional mapping 摘要，未在本次补查中深挖 task code / outputs。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区已核到；具体枚举以分区和生产 SQL 为准。
- 副本 / 同步：已按 Oceanus Global project `1156` 搜索初筛；未核到同步 / 传输 Global node。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到。
- 同步 caveat：本次补充重点是 Global 开发入口和同步 / 传输 Global node；未读取任务代码、outputs 或 DECC 工单，因此不要把这些入口直接理解为完整同步链路。

## 上下游（1级）

- SQL 直接读表：[ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md)
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)：sql node 来源表；DataHub 展示名 `Search Ecom Intent Analysis`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)：同属 Search Ecom Intent Traffic Dataset(Global,UTC0) model 来源表；本表角色为 DM / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)：消费本表作为 dataset model 来源。
- [ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md)：广告侧 ecom intent metrics 上游。
- [ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md)：用户侧 ecom intent metrics 上游。
- [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本次补齐的上游 DWA 表页、Global node 和同步 caveat。
