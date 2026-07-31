---
business: search
type: table
title: "ad_audit_data.traffic_arbitrage_adv_daily_raw"
created: "2026-07-29"
updated: "2026-07-29"
description: "Traffic arbitrage advertiser 日表，在 search delivery stats producer SQL 中作为审计 / 仲裁侧补充来源；本次已核到 SG Hive exact metadata。"
owner: "chao.zhang"
region: "sg"
data_layer: "other"
dorado_task_id: "未获取到"
dorado_project_id: "未获取到"
dorado_task_url: "未获取到"
status: "partial"
tags:
  - table
  - "other"
  - search
---

## Table: `ad_audit_data.traffic_arbitrage_adv_daily_raw`

## 表描述

Traffic arbitrage advertiser 日表，在 search delivery stats producer SQL 中作为审计 / 仲裁侧补充来源；Catalog SG 未命中详细 metadata。

本页来自 Search Ads Traffic Metrics upstream lineage ingest；字段样例：未核到字段样例。Catalog 30 天查询量 `未核到`，30 天浏览量 `未核到`。

## 表粒度

- 粒度：待验证；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Catalog primary key / latest partition / producer SQL direct-read evidence；未核到时保留待验证。

## 主键

- 主键 / 去重键：待验证
- 常用 join key：待验证
- 唯一性 caveat：本次只做血缘型 ingest，未跑数据唯一性校验；消费时以具体 producer SQL group by 为准。

## 分区

- 分区字段：date
- 必带过滤：建议查询时至少带最新分区对应字段；dataset source node 统一按 `p_date` 做 required row filter。
- 分区 caveat：latest partition `date=20260615`；本表使用 `date` 而不是 `p_date`。

## 开发任务链接
- 优先入口：未获取到
- Regional local task ids：Dorado project `150000021` keyword search total `0`，未核到 exact producer。
- 任务 caveat：已核到 Hive exact metadata，但未定位 Dorado / Oceanus producer；如需深挖，需要从 `ad_dm.dm_search_delivery_adengine_stats_di_utc0` producer SQL owner 或表 owner 侧人工确认生产链路。

## 表机房同步信息
- 平台展示机房：Singapore / `sg`。
- DC / Zone：未核到 zone；Hive exact metadata 仅核到 `date` 分区。
- 副本 / 同步：未核到；Dorado project `150000021` keyword search 未返回 producer / sync task。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到；原因是未定位 producer / sync task，无法继续读取 task code / data outputs / DECC detail。
- 同步 caveat：本页只能证明该表被 delivery stats producer SQL 直接引用，以及 Hive exact metadata 存在；同步链路需人工从 owner 或生产平台进一步确认。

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

- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表 SG Hive exact metadata、Dorado/Oceanus producer 未核到和同步 caveat。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics upstream lineage 的来源、metadata 摘要和 SQL direct-read 关系。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 pipeline spot check 中的 transitive lineage 摘要。
