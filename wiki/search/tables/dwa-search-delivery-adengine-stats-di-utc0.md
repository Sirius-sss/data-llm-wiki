---
business: search
type: table
title: "ad_dwa.dwa_search_delivery_adengine_stats_di_utc0"
created: "2026-07-29"
updated: "2026-08-07"
description: "DWA 搜索广告投放统计表，是 DM search delivery stats 聚合的主要输入。"
owner: "liuhaotian.leeyx"
region: "sg"
data_layer: "DWA"
dorado_task_id: "iqZvOT7f"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/iqZvOT7f?project=global_1156"
status: "partial"
tags:
  - table
  - terminal
  - "dwa"
  - search
---

## Table: `ad_dwa.dwa_search_delivery_adengine_stats_di_utc0`

## 表描述

DWA 搜索广告投放统计表，是 DM search delivery stats 聚合的主要输入。

本页来自 Search Ads Traffic Metrics upstream lineage ingest；字段样例：`ad_id`(bigint)、`advertiser_id`(bigint)、`creative_id`(bigint)、`search_tab`(string)、`search_new_source`(string)、`data_center`(string)、`country_code`(string)、`external_action`(string)。Catalog 30 天查询量 `6`，30 天浏览量 `0`。

## 表粒度

- 粒度：待验证；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Catalog primary key / latest partition / producer SQL direct-read evidence；未核到时保留待验证。

## 主键

- 主键 / 去重键：待验证
- 常用 join key：待验证
- 唯一性 caveat：本次只做血缘型 ingest，未跑数据唯一性校验；消费时以具体 producer SQL group by 为准。

## 分区

- 分区字段：p_date、zone
- 必带过滤：建议查询时至少带最新分区对应字段；dataset source node 统一按 `p_date` 做 required row filter。
- 分区 caveat：latest partition `p_date=20260728/zone=row`；跨区 / zone 语义未在本页深挖。

## 开发任务链接

- 优先入口：[dwa_search_delivery_adengine_stats_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/iqZvOT7f?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dwa_search_delivery_adengine_stats_di_utc0`=`304619961`；global_hsql `des_hdfs_us_outbound_ad_dwa_dwa_search_delivery_adengine_stats_di_utc0`=`304571070`；global_hsql `des_hdfs_eu_outbound_ad_dwa_dwa_search_delivery_adengine_stats_di_utc0`=`304571321`；replica_sync `fission_ad_dwa_dwa_search_delivery_adengine_stats_di_utc0_replica_table_sync`=`304906587`
- 任务 caveat：Global node 由 local task `304619961` 通过 Oceanus `global-node-uid get --region Singapore` 反查得到；local Dorado projectId 为 `150000021`，不要与 Oceanus Global project `1156` 混用。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区已核到，latest partition `p_date=20260728/zone=row`。
- 副本 / 同步：主 producer `304619961` 输出 `zone=row`；US / EU 分区通过 DES-HDFS outbound global_hsql 写回目标表；另核到 replica_sync local task `304906587`，outputs 为 `zone=${dynamic}`，未返回 Global mapping。
- 同步表 / 传输表：`US.ad_dwa.dwa_search_delivery_adengine_stats_di_utc0 -> ad_dwa.dwa_search_delivery_adengine_stats_di_utc0(zone=us)`；`EU2.ad_dwa.dwa_search_delivery_adengine_stats_di_utc0 -> ad_dwa.dwa_search_delivery_adengine_stats_di_utc0(zone=eu)`。
- 同步 / 传输任务链接：[des_hdfs_us_outbound_ad_dwa_dwa_search_delivery_adengine_stats_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NddtxPmf3?project=global_1156)；[des_hdfs_eu_outbound_ad_dwa_dwa_search_delivery_adengine_stats_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NBPPjR28u?project=global_1156)
- DECC 工单与链接：DECC datas exact lookup 核到 `dwa_search_delivery_adengine_stats_di_utc0`。US `DES-HDFS Database/Endpoint=7008798765637370159`、[DECC data 7343167357118054662](https://decc.tiktok-row.net/des_hdfs/data/7343167357118054662)、Transfer Job ID `7522778366274126085`、Channel Data ID `7343167357118054662`、Channel ID `7008798765637370159`；EU `DES-HDFS Database/Endpoint=7224003337207841030`、[DECC data 7343192685009699078](https://decc.tiktok-row.net/des_hdfs/data/7343192685009699078)、Transfer Job ID `7522745047410835768`、Channel Data ID `7343192685009699078`、Channel ID `7224003337207841030`。
- 同步 caveat：本次用 task code 注释 + `dorado decc datas` exact lookup 复核 data id；未通过 UI 单独读取源机房设置页面。若源机房设置与 code 注释冲突，仍应以源机房设置为准。replica_sync 仅记录 local task id，不构造 local URL。

## 上下游（1级）

- SQL 直接读表：未深挖；本页只记录其作为 Search Ads Traffic Metrics 上游链路中的输入角色。
- 调度直接上游：未深挖；producer task 摘要见 raw 证据。
- 直接下游：[ad_dm.dm_search_delivery_adengine_stats_di_utc0](/wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md)
- Lineage caveat：本页只写 Search Ads Traffic Metrics 相关链路中已由 producer SQL / dataset model 核到的一级关系；更上游 transitive lineage 未继续展开。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：本表是其上游输入或同一 dataset 的旁路 source，不等同于最终消费层 traffic metrics 聚合表。
- 相比 [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：dataset 是消费层 joined model，本表是其中一个物理或视图来源。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：本表属于该 dataset 的上游血缘范围。
- [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)：本次血缘图补充本表节点。

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dwa.dwa_search_delivery_adengine_stats_di_utc0` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 DES-HDFS outbound Global node、DECC data exact lookup、replica_sync local task 和 caveat。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics upstream lineage 的来源、metadata 摘要和 SQL direct-read 关系。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 pipeline spot check 中的 transitive lineage 摘要。
