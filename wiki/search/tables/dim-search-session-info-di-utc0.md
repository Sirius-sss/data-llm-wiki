---
business: search
type: table
title: "ad_dim.dim_search_session_info_di_utc0"
created: "2026-07-29"
updated: "2026-07-29"
description: "Search session 画像维表，向 traffic metrics 与 ecom metrics 分支提供 search_id 级画像、意图字段，并包含本需求关键字段 is_local_service_poi_strong_intent。"
owner: "liuhaotian.leeyx"
region: "sg"
data_layer: "DIM"
dorado_task_id: "xe0CbL2C"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156"
status: "partial"
tags:
  - table
  - "dim"
  - search
---

## Table: `ad_dim.dim_search_session_info_di_utc0`

## 表描述

Search session 画像维表，向 traffic metrics 与 ecom metrics 分支提供 search_id 级画像、意图和 authority 相关字段。

本页来自 Search Ads Traffic Metrics upstream lineage ingest；字段样例：`search_id`(string)、`search_tab`(string)、`is_active_search`(bigint)、`search_new_source`(string)、`ip_subdivision_name`(string)、`label_level1`(string)、`label_level2`(string)、`ecom_intent_cate`(string)。Catalog 30 天查询量 `3`，30 天浏览量 `0`。

## 表粒度

- 粒度：search_id；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Catalog primary key / latest partition / producer SQL direct-read evidence；未核到时保留待验证。

## 主键

- 主键 / 去重键：search_id
- 常用 join key：search_id
- 唯一性 caveat：本次只做血缘型 ingest，未跑数据唯一性校验；消费时以具体 producer SQL group by 为准。

## 分区

- 分区字段：p_date、zone
- 必带过滤：建议查询时至少带最新分区对应字段；dataset source node 统一按 `p_date` 做 required row filter。
- 分区 caveat：latest partition `p_date=20260727/zone=row`；跨区 / zone 语义未在本页深挖。

## 开发任务链接
- 优先入口：[dim_search_session_info_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dim_search_session_info_di_utc0`=`304571239`；replica_sync `fission_ad_dim_dim_search_session_info_di_utc0_replica_table_sync`=`304916917`
- 任务 caveat：Global node 由 local task `304571239` 通过 Oceanus `global-node-uid get --region Singapore` 反查得到；local Dorado projectId 为 `150000021`，不要与 Oceanus Global project `1156` 混用。producer SQL 已核到字段 `is_local_service_poi_strong_intent`。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区已核到，latest partition `p_date=20260727/zone=row`。
- 副本 / 同步：主 producer `304571239` 输出 `zone=row`；另核到 replica_sync local task `304916917`，outputs 为 `zone=${dynamic}`，未返回 Global mapping。
- 同步表 / 传输表：`ad_dim.dim_search_session_info_di_utc0(p_date=${date}, zone=row)`；replica_sync 输出同表动态 zone 分区。
- 同步 / 传输任务链接：未核到 replica_sync Global node；主生产入口为 [dim_search_session_info_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156)。
- DECC 工单与链接：不适用；已读取主 producer code / data outputs，未发现 DECC / DES-HDFS 信息；replica_sync 未返回可用 code 片段。
- 同步 caveat：replica_sync 仅作为同步候选记录 local task id，最终页不构造 local URL。

## 上下游（1级）

- SQL 直接读表：未深挖；本页只记录其作为 Search Ads Traffic Metrics 上游链路中的输入角色。
- 调度直接上游：未深挖；producer task 摘要见 raw 证据。
- 直接下游：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)
- Lineage caveat：本页只写 Search Ads Traffic Metrics 相关链路中已由 producer SQL / dataset model 核到的一级关系；更上游 transitive lineage 未继续展开。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：本表是其上游输入或同一 dataset 的旁路 source，不等同于最终消费层 traffic metrics 聚合表。
- 相比 [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：dataset 是消费层 joined model，本表是其中一个物理或视图来源。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：本表属于该 dataset 的上游血缘范围。
- [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)：本次血缘图补充本表节点。

## 证据

- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 Hive exact metadata、Global node、producer SQL 中 `is_local_service_poi_strong_intent` 字段、replica_sync local task 和 DECC 未发现结论。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics upstream lineage 的来源、metadata 摘要和 SQL direct-read 关系。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 pipeline spot check 中的 transitive lineage 摘要。
