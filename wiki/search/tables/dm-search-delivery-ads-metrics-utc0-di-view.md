---
business: search
type: table
title: "ad_dm.dm_search_delivery_ads_metrics_utc0_di_view"
created: "2026-07-29"
updated: "2026-08-21"
description: "Search delivery ad-side Fabric 聚合视图，是 Search Ads Traffic Metrics dataset 的广告投放 source node。"
owner: "lizhuorui.7716"
region: "sg"
data_layer: "DM"
dorado_task_id: "NtLv1kxdk"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NtLv1kxdk?project=global_1156"
status: "partial"
tags:
  - table
  - "dm"
  - search
---

## Table: `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view`

## 表描述

Search delivery ad-side Fabric 聚合视图，是 Search Ads Traffic Metrics dataset 的广告投放 source node。

本页来自 Search Ads Traffic Metrics upstream lineage ingest；字段样例：`search_tab`(string)、`search_new_source`(string)、`shop_monetization_ads_format`(string)、`direct_onsite_shopping_value_usd`(double)、`country_code`(string)、`zone`(string)、`app_code`(bigint)、`g_pos_fold`(bigint)。Catalog 30 天查询量 `0`，30 天浏览量 `0`。

## 表粒度

- 粒度：待验证；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Catalog primary key / latest partition / producer SQL direct-read evidence；未核到时保留待验证。

## 主键

- 主键 / 去重键：待验证
- 常用 join key：待验证
- 唯一性 caveat：本次只做血缘型 ingest，未跑数据唯一性校验；消费时以具体 producer SQL group by 为准。

## 分区

- 分区字段：未核到
- 必带过滤：建议查询时至少带最新分区对应字段；dataset source node 统一按 `p_date` 做 required row filter。
- 分区 caveat：latest partition `未核到`；跨区 / zone 语义未在本页深挖。

## 开发任务链接

- 优先入口：[dm_search_delivery_ads_metrics_utc0_di_view](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NtLv1kxdk?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：`dm_search_delivery_ads_metrics_utc0_di_view`=`307052044`
- 任务 caveat：Global node 由 local task `307052044` 通过 Oceanus `global-node-uid get --region Singapore` 反查得到；local Dorado projectId 为 `150000021`，不要与 Oceanus Global project `1156` 混用。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：Hive exact metadata 未核到分区；producer outputs 为 view/table output，无 partition 明细。
- 副本 / 同步：已查 Oceanus Global tree-node，仅核到主 hsql node `NtLv1kxdk`，未发现 `cross_region` / `des_hdfs` / `outbound` / `replica` 同步候选。
- 同步表 / 传输表：不适用；当前证据显示本表为 Fabric / delivery ads 聚合 view source node。
- 同步 / 传输任务链接：未核到独立同步 / 传输 Global node。
- DECC 工单与链接：不适用；已读取 local task `307052044` code / data outputs，未发现 DECC / DES-HDFS 信息。
- 同步 caveat：本页按当前需求链路核到主 producer；如果后续平台新增跨区同步节点，需要按表模板重新读取对应 task code / data outputs / DECC detail。

## 上下游（1级）

- SQL 直接读表：[ad_dm.dm_search_delivery_adengine_stats_di_utc0](/wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md)
- 调度直接上游：未深挖；producer task 摘要见 raw 证据。
- 直接下游：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)
- Lineage caveat：本页只写 Search Ads Traffic Metrics 相关链路中已由 producer SQL / dataset model 核到的一级关系；更上游 transitive lineage 未继续展开。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：本表是其上游输入或同一 dataset 的旁路 source，不等同于最终消费层 traffic metrics 聚合表。
- 相比 [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：dataset 是消费层 joined model，本表是其中一个物理或视图来源。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：本表属于该 dataset 的上游血缘范围。
- [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)：本次血缘图补充本表节点。
- [traffic-dataset-fabric-model](/wiki/search/playbooks/traffic-dataset-fabric-model.md)：沉淀本 view 作为 Search Ads Traffic Metrics Fabric 广告节点时，纯广告指标和流量指标的分类规则。

## 证据

- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 Hive exact metadata、Global node、local task outputs/code 已读且未发现同步 / DECC 候选。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics upstream lineage 的来源、metadata 摘要和 SQL direct-read 关系。
- [traffic-dataset-fabric-model-tech-design-2026-08-21.md](/raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md)：支撑本表作为 Traffic Metrics ad-side Fabric view、view 任务 `NtLv1kxdk` 和 `0.04%` diff caveat。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 pipeline spot check 中的 transitive lineage 摘要。
