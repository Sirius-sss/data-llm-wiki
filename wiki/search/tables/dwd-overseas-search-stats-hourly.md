---
business: search
type: table
title: "ad_dwd.dwd_overseas_search_stats_hourly"
created: "2026-07-29"
updated: "2026-08-07"
description: "海外搜索广告 stats 小时明细，是 session ad profile 表的直接输入。"
owner: "gezhipeng"
region: "sg"
data_layer: "DWD"
dorado_task_id: "fFzxGbNJ"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/fFzxGbNJ?project=global_1156"
status: "partial"
tags:
  - table
  - terminal
  - "dwd"
  - search
---

## Table: `ad_dwd.dwd_overseas_search_stats_hourly`

## 表描述

海外搜索广告 stats 小时明细，是 session ad profile 表的直接输入。

本页来自 Search Ads Traffic Metrics upstream lineage ingest；字段样例：`req_id`(string)、`user_id`(string)、`uid`(string)、`vid`(string)、`search_id`(string)、`query`(string)、`search_tab`(string)、`search_new_source`(string)。Catalog 30 天查询量 `17`，30 天浏览量 `0`。

## 表粒度

- 粒度：req_id,creative_id；本次未跑唯一性校验。
- 时间粒度：hourly。
- 粒度证据：Catalog primary key / latest partition / producer SQL direct-read evidence；未核到时保留待验证。

## 主键

- 主键 / 去重键：req_id,creative_id
- 常用 join key：req_id,creative_id
- 唯一性 caveat：本次只做血缘型 ingest，未跑数据唯一性校验；消费时以具体 producer SQL group by 为准。

## 分区

- 分区字段：p_date、hour、zone
- 必带过滤：建议查询时至少带最新分区对应字段；dataset source node 统一按 `p_date` 做 required row filter。
- 分区 caveat：latest partition `p_date=20260729/hour=00/zone=row`；跨区 / zone 语义未在本页深挖。

## 开发任务链接

- 优先入口：[dwd_overseas_search_stats_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/fFzxGbNJ?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：`dwd_overseas_search_stats_hourly`=`303015816`；`DR-delete-batch29_ad_dwd__dwd_overseas_search_stats_hourly_convert2ByteLake`=`303542942`；`DR-delete-hive-summary-commerical_ad_dwd__dwd_overseas_search_stats_hourly_convert2ByteLake`=`303947197`；`DR-delete-hive-age-gate-batch2_ad_dwd__dwd_overseas_search_stats_hourly_convert2ByteLake`=`303894000`；`DR-delete-hive-age-gate_ad_dwd__dwd_overseas_search_stats_hourly_DR`=`303849840`；`DR-bytelake-batch1_ad_dwd__dwd_overseas_search_stats_hourly_convert2ByteLake`=`303762730`
- 任务 caveat：Global node 由 local task `303015816` 通过 Oceanus `global-node-uid get --region Singapore` 反查得到；local Dorado projectId 为 `150000021`，不要与 Oceanus Global project `1156` 混用。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区已核到，latest partition `p_date=20260729/hour=00/zone=row`。
- 副本 / 同步：主 producer `303015816`；另核到 rtsync replica task `304512354` / Global `N2e63cBvH`，outputs 为 `zone=${dynamic}`。
- 同步表 / 传输表：rtsync 输出 `ad_dwd.dwd_overseas_search_stats_hourly(p_date=${date}, hour=${hour}, zone=${dynamic})`。
- 同步 / 传输任务链接：[rtsync_ad_dwd_dwd_overseas_search_stats_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N2e63cBvH?project=global_1156)
- DECC 工单与链接：不适用；主 producer / rtsync code 已读，未发现 DECC / DES-HDFS 信息。
- 同步 caveat：rtsync 为 replica_sync 形态，不按 DES-HDFS outbound 工单处理。

## 上下游（1级）

- SQL 直接读表：未深挖；本页只记录其作为 Search Ads Traffic Metrics 上游链路中的输入角色。
- 调度直接上游：未深挖；producer task 摘要见 raw 证据。
- 直接下游：[ad_dwa.dwa_search_session_ad_profile_di_utc0](/wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md)
- Lineage caveat：本页只写 Search Ads Traffic Metrics 相关链路中已由 producer SQL / dataset model 核到的一级关系；更上游 transitive lineage 未继续展开。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：本表是其上游输入或同一 dataset 的旁路 source，不等同于最终消费层 traffic metrics 聚合表。
- 相比 [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：dataset 是消费层 joined model，本表是其中一个物理或视图来源。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：本表属于该 dataset 的上游血缘范围。
- [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)：本次血缘图补充本表节点。

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dwd.dwd_overseas_search_stats_hourly` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 main producer、rtsync Global node、outputs/code 和 DECC 未发现结论。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics upstream lineage 的来源、metadata 摘要和 SQL direct-read 关系。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 pipeline spot check 中的 transitive lineage 摘要。
