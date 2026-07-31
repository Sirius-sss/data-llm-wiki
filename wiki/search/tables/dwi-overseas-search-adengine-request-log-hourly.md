---
business: search
type: table
title: "ad_dwi.dwi_overseas_search_adengine_request_log_hourly"
created: "2026-07-29"
updated: "2026-07-29"
description: "海外搜索广告请求日志小时表，为 traffic metrics 主表提供 request/log 侧基础信息。"
owner: "gezhipeng"
region: "sg"
data_layer: "DWI"
dorado_task_id: "N9AAoCmm"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N9AAoCmm?project=global_1156"
status: "partial"
tags:
  - table
  - "dwi"
  - search
---

## Table: `ad_dwi.dwi_overseas_search_adengine_request_log_hourly`

## 表描述

海外搜索广告请求日志小时表，为 traffic metrics 主表提供 request/log 侧基础信息。

本页来自 Search Ads Traffic Metrics upstream lineage ingest；字段样例：`search_id`(string)、`query`(string)、`search_tab`(string)、`search_new_source`(string)、`app_id`(bigint)、`rit`(bigint)、`os_version`(string)、`ac`(bigint)。Catalog 30 天查询量 `2`，30 天浏览量 `0`。

## 表粒度

- 粒度：search_id；本次未跑唯一性校验。
- 时间粒度：hourly。
- 粒度证据：Catalog primary key / latest partition / producer SQL direct-read evidence；未核到时保留待验证。

## 主键

- 主键 / 去重键：search_id
- 常用 join key：search_id
- 唯一性 caveat：本次只做血缘型 ingest，未跑数据唯一性校验；消费时以具体 producer SQL group by 为准。

## 分区

- 分区字段：p_date、hour
- 必带过滤：建议查询时至少带最新分区对应字段；dataset source node 统一按 `p_date` 做 required row filter。
- 分区 caveat：latest partition `p_date=20260729/hour=02`；跨区 / zone 语义未在本页深挖。

## 开发任务链接

- 优先入口：[dwi_overseas_search_adengine_request_log_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N9AAoCmm?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：`dwi_overseas_search_adengine_request_log_hourly`=`303014018`；`Clover-delete-hive-batch-1-20180701-20231031-supplement-id_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_DR`=`304001895`；`DR-delete-hive-init_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_convert2ByteLake`=`303558138`；`DR-agegate-hive-partition-commerial_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_convert2ByteLake`=`303968576`；`DR-delete-hive-summary-broadcast_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_convert2ByteLake`=`303573052`；`Clover-delete-hive-batch-5-20180701-20231031_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_DR`=`303979112`；`DR-delete-hive-summary-commerical_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_convert2ByteLake`=`303944454`
- 任务 caveat：Global node 由 local task `303014018` 通过 Oceanus `global-node-uid get --region Singapore` 反查得到；local Dorado projectId 为 `150000021`，不要与 Oceanus Global project `1156` 混用。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：hourly 分区 `p_date` / `hour` 已核到；本表无 `zone` 分区。
- 副本 / 同步：主 producer `303014018` 写入 SG hourly 分区；另核到 rtsync replica task `305059368` / Global `N0HHfQmsR`，任务名 `rtsync_ad_dwi_dwi_overseas_search_adengine_request_log_hourly_sg_to_va`。
- 同步表 / 传输表：主 producer 输出 `ad_dwi.dwi_overseas_search_adengine_request_log_hourly(p_date=${date}, hour=${hour})`；rtsync outputs 未返回。
- 同步 / 传输任务链接：[rtsync_ad_dwi_dwi_overseas_search_adengine_request_log_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N0HHfQmsR?project=global_1156)
- DECC 工单与链接：不适用；主 producer code / outputs 已读未发现 DECC / DES-HDFS 信息，rtsync 未返回 DECC 片段。
- 同步 caveat：rtsync 为 replica_sync 形态，不按 DES-HDFS outbound 工单处理。

## 上下游（1级）

- SQL 直接读表：未深挖；本页只记录其作为 Search Ads Traffic Metrics 上游链路中的输入角色。
- 调度直接上游：未深挖；producer task 摘要见 raw 证据。
- 直接下游：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)
- Lineage caveat：本页只写 Search Ads Traffic Metrics 相关链路中已由 producer SQL / dataset model 核到的一级关系；更上游 transitive lineage 未继续展开。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：本表是其上游输入或同一 dataset 的旁路 source，不等同于最终消费层 traffic metrics 聚合表。
- 相比 [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：dataset 是消费层 joined model，本表是其中一个物理或视图来源。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：本表属于该 dataset 的上游血缘范围。
- [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)：本次血缘图补充本表节点。

## 证据

- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 main producer、rtsync Global node 和同步 / DECC 未发现结论。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics upstream lineage 的来源、metadata 摘要和 SQL direct-read 关系。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 pipeline spot check 中的 transitive lineage 摘要。
