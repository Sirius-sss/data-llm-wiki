---
business: "search"
type: table
title: "ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly"
created: "2026-08-05"
updated: "2026-08-06"
description: "From Ad Event Hourly Deduplication Table. Aggregate Hourly. The data are provided to local ad statistics detail table (UTC0) and local ad statistics detail table (UTC12)"
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "DWA"
dorado_task_id: "250018719"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/cV9LxMkD?project=global_1156"
status: "partial"
tags:
  - table
  - "dwa"
  - overture
---

## Table: `ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly`

## 表描述

From Ad Event Hourly Deduplication Table. Aggregate Hourly. The data are provided to local ad statistics detail table (UTC0) and local ad statistics detail table (UTC12)

## 表粒度

- 粒度：按广告事件 / 小时 / 分区聚合或明细，具体 grain 以 producer SQL group by 为准。
- 时间粒度：hourly
- 粒度证据：Hive detail latest partition `p_date=20260805/hour=00/zone=row`；Dorado task `250018719` frequency `hourly`；SQL 直接读表见本页上下游。

## 主键

- 主键 / 去重键：未声明强主键；常按广告主 / ad / creative / campaign / p_date 等业务键使用
- 常用 join key：`advertiser_id`, `ad_id`, `creative_id`, `campaign_id`, `p_date` 中与本表字段相交的键。
- 唯一性 caveat：本次未对全字段唯一性跑数；如用于新维度回填，需按目标粒度做回卷校验。

## 分区

- 分区字段：p_date, hour, zone
- 必带过滤：查询时必须带分区过滤；dataset model 使用 `${date}` / `${hour}` 依赖上游任务时间。
- 分区 caveat：TTP / EU / US 汇聚表和 `zone` 分区容易混淆；跨机房字段新增必须同步核 schema。

## 开发任务链接

- 优先入口：[dwa_overseas_overture_creative_hour_stats_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/cV9LxMkD?project=global_1156) (`cV9LxMkD`)；Oceanus Global node（project `1156`），由 local task id + `--region Singapore` 反查。
- Regional local task ids：Singapore=`250018719`
- 任务 caveat：已读取 Oceanus Global node metadata；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置，主生产任务与同步任务不混写。

## 表机房同步信息

- 平台展示机房：Singapore / Global table 信息以 Hive detail 为准。
- DC / Zone：sg；如表含 `zone` 分区，常见 `row/us` 等值需以实际分区为准。
- 副本 / 同步：Hive detail 显示 replicaType=PRIMARY，globalTables=1。 已读取主 Oceanus Global node metadata：`dwa_overseas_overture_creative_hour_stats_hourly` (`cV9LxMkD`)；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置。
- 同步表 / 传输表：不适用；本页未核到表自身 DES-HDFS / distcp / replica_sync 传输节点。
- 同步 / 传输任务链接：不适用；主开发入口见上方开发任务链接。
- DECC 工单与链接：不适用；Global node metadata 不含 DES-HDFS Database / Hive Table / dataId。
- 同步 caveat：本结论只覆盖本表自身同步 / DECC；若下游消费跨区表，需在对应下游表页查看同步信息。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_overseas_overture_event_log_hourly_full_view](/wiki/search/tables/dwd-overseas-overture-event-log-hourly-full-view.md), [ad_dwd.dwd_overseas_overture_event_log_amazon_hourly_full_view](/wiki/search/tables/dwd-overseas-overture-event-log-amazon-hourly-full-view.md), [ad_dim.dim_overseas_ad_hourly](/wiki/search/tables/dim-overseas-ad-hourly.md)
- 调度直接上游：`303024574`, `303063491`, `303063465`
- 直接下游：见 [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md) 中从本表向下的边。
- Lineage caveat：已按 `250018719` producer SQL 和 Dorado upstream 复核，本表不读取 [ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0](/wiki/search/tables/dwd-overseas-overture-adjusted-bid-event-cost-utc0.md)。`dwd_overseas_overture_adjusted_bid_event_cost_utc0` 与本表是 [ad_dwa.dwa_overseas_overture_bid_creative_hour_stats_daily_utc0](/wiki/search/tables/dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md) 的并行上游，不是本表上游。SQL 直接读表来自 Dorado producer SQL；非持久化 CTE 不单独落页。

## 相近表差异

- 相比 [Search Adengine Stats 主链路](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)：本页属于 TTSA Overture / cost-show 链路，不等同于 Search Adengine 相关性数据集。

## 相关页面

- [Search Overture Stats](/wiki/search/datasets/search-overture-stats-sg.md)：本表属于该 dataset 的生产 / 模型链路。
- [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md)：本表在全链路血缘图中出现。

## 证据

- [search-overture-creative-hour-lineage-correction-2026-08-06.md](/raw/references/search-overture-creative-hour-lineage-correction-2026-08-06.md)：支撑本表直接上游只有 event full views + hourly ad dim，并纠正 adjusted bid cost 与本表的 sibling 关系。
- [search-overture-stats-sync-decc-followup-2026-08-06.md](/raw/references/search-overture-stats-sync-decc-followup-2026-08-06.md)：支撑本页 Oceanus Global 反查、sourceRegionInfos / DECC exact lookup、distcp 检查和 DECC 不适用 / 未核到结论。
- [search-overture-stats-lineage-ingest-2026-08-05.md](/raw/references/search-overture-stats-lineage-ingest-2026-08-05.md)：支撑本表的 Hive metadata、Dorado producer、SQL 直接读表和 lineage caveat。
