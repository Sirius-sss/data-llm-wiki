---
business: search
type: table
title: "ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0"
created: "2026-07-29"
updated: "2026-07-29"
description: "搜索流量电商指标明细，是 ecom metrics 聚合表的 ecom_content_show、GMV 和订单等指标来源。"
owner: "xiangfeng.2025"
region: "sg"
data_layer: "DWD"
dorado_task_id: "N2e87onBk"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N2e87onBk?project=global_1156"
status: "partial"
tags:
  - table
  - "dwd"
  - search
---

## Table: `ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0`

## 表描述

搜索流量电商指标明细，是 ecom metrics 聚合表的 ecom_content_show、GMV 和订单等指标来源。

本页来自 Search Ads Traffic Metrics upstream lineage ingest；字段样例：`search_id`(string)、`nest_doc`(bigint)、`inner_search_id`(string)、`is_ecom_content`(int)、`search_tab`(string)、`source`(string)、`new_source`(string)、`app_name`(string)。Catalog 30 天查询量 `44`，30 天浏览量 `0`。

## 表粒度

- 粒度：search_id,nest_doc,inner_search_id,is_ecom_content；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Catalog primary key / latest partition / producer SQL direct-read evidence；未核到时保留待验证。

## 主键

- 主键 / 去重键：search_id,nest_doc,inner_search_id,is_ecom_content
- 常用 join key：search_id,nest_doc,inner_search_id,is_ecom_content
- 唯一性 caveat：本次只做血缘型 ingest，未跑数据唯一性校验；消费时以具体 producer SQL group by 为准。

## 分区

- 分区字段：p_date
- 必带过滤：建议查询时至少带最新分区对应字段；dataset source node 统一按 `p_date` 做 required row filter。
- 分区 caveat：latest partition `p_date=20260727`；跨区 / zone 语义未在本页深挖。

## 开发任务链接

- 优先入口：[dwd_search_traffic_ecom_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N2e87onBk?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：`dwd_search_traffic_ecom_metrics_di_utc0`=`304585672`；`DR-delete-hive-summary-commercial_ad_dwd__dwd_search_traffic_ecom_metrics_di_utc0_convert2ByteLake`=`307084691`；`DR-delete-commerical-auto-hive-20260524_ad_dwd__dwd_search_traffic_ecom_metrics_di_utc0_convert2ByteLake`=`306812145`
- 任务 caveat：Global node 由 local task `304585672` 通过 Oceanus `global-node-uid get --region Singapore` 反查得到；local Dorado projectId 为 `150000021`，不要与 Oceanus Global project `1156` 混用。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：本表 Hive exact metadata 仅核到 `p_date` 分区，无 `zone` 分区。
- 副本 / 同步：主 producer `304585672` 写入 `ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0(p_date=${date})`；另核到 replica_sync local task `304939405`，但未返回 Global mapping / outputs / code 片段。
- 同步表 / 传输表：主 producer 输出 `ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0(p_date=${date})`。
- 同步 / 传输任务链接：未核到 replica_sync Global node。
- DECC 工单与链接：不适用；已读取主 producer code / outputs，未发现 DECC / DES-HDFS 信息。
- 同步 caveat：replica_sync 仅作为同步候选记录 local task id，最终页不构造 local URL。

## 上下游（1级）

- SQL 直接读表：未深挖；本页只记录其作为 Search Ads Traffic Metrics 上游链路中的输入角色。
- 调度直接上游：未深挖；producer task 摘要见 raw 证据。
- 直接下游：[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)
- Lineage caveat：本页只写 Search Ads Traffic Metrics 相关链路中已由 producer SQL / dataset model 核到的一级关系；更上游 transitive lineage 未继续展开。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：本表是其上游输入或同一 dataset 的旁路 source，不等同于最终消费层 traffic metrics 聚合表。
- 相比 [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：dataset 是消费层 joined model，本表是其中一个物理或视图来源。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：本表属于该 dataset 的上游血缘范围。
- [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)：本次血缘图补充本表节点。

## 证据

- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 main producer、replica_sync local task、outputs/code 和 DECC 未发现结论。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics upstream lineage 的来源、metadata 摘要和 SQL direct-read 关系。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 pipeline spot check 中的 transitive lineage 摘要。
