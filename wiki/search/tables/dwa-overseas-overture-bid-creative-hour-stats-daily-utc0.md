---
business: "search"
type: table
title: "ad_dwa.dwa_overseas_overture_bid_creative_hour_stats_daily_utc0"
created: "2026-08-05"
updated: "2026-08-06"
description: "该表属于ad_dwa数仓应用层，是Compass平台按国家拆分的本地收入基础表，业务归属非中商业化，为核心业务表，按p_date（格式yyyyMMdd的日期分区）和zone（ttp标记分区）存储数据，统计粒度为UTC0时区小时级、广告创意维度。表内整合上游ad_dwd层明细事件表ad_dwd.dwd_overseas_overture_adjusted_bi"
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "DWA"
dorado_task_id: "250023936"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/3zDv3W50?project=global_1156"
status: "partial"
tags:
  - table
  - "dwa"
  - overture
---

## Table: `ad_dwa.dwa_overseas_overture_bid_creative_hour_stats_daily_utc0`

## 表描述

该表属于ad_dwa数仓应用层，是Compass平台按国家拆分的本地收入基础表，业务归属非中商业化，为核心业务表，按p_date（格式yyyyMMdd的日期分区）和zone（ttp标记分区）存储数据，统计粒度为UTC0时区小时级、广告创意维度。表内整合上游ad_dwd层明细事件表ad_dwd.dwd_overseas_overture_adjusted_bi

## 表粒度

- 粒度：按广告事件 / 小时 / 分区聚合或明细，具体 grain 以 producer SQL group by 为准。
- 时间粒度：daily
- 粒度证据：Hive detail latest partition `p_date=20260803/zone=row`；Dorado task `250023936` frequency `daily`；SQL 直接读表见本页上下游。

## 主键

- 主键 / 去重键：未声明强主键；常按广告主 / ad / creative / campaign / p_date 等业务键使用
- 常用 join key：`advertiser_id`, `ad_id`, `creative_id`, `campaign_id`, `p_date` 中与本表字段相交的键。
- 唯一性 caveat：本次未对全字段唯一性跑数；如用于新维度回填，需按目标粒度做回卷校验。

## 分区

- 分区字段：p_date, zone
- 必带过滤：查询时必须带分区过滤；dataset model 使用 `${date}` / `${hour}` 依赖上游任务时间。
- 分区 caveat：TTP / EU / US 汇聚表和 `zone` 分区容易混淆；跨机房字段新增必须同步核 schema。

## 开发任务链接

- 优先入口：[dwa_overseas_overture_bid_creative_hour_stats_daily_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/3zDv3W50?project=global_1156) (`3zDv3W50`)；Oceanus Global node（project `1156`），由 local task id + `--region Singapore` 反查。
- Regional local task ids：Singapore=`250023936`
- 任务 caveat：已读取 Oceanus Global node metadata；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置，主生产任务与同步任务不混写。

## 表机房同步信息

- 平台展示机房：Singapore / Global table 信息以 Hive detail 为准。
- DC / Zone：sg；如表含 `zone` 分区，常见 `row/us` 等值需以实际分区为准。
- 副本 / 同步：Hive detail 显示 replicaType=None，globalTables=1。 已读取主 Oceanus Global node metadata：`dwa_overseas_overture_bid_creative_hour_stats_daily_utc0` (`3zDv3W50`)；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置。
- 同步表 / 传输表：不适用；本页未核到表自身 DES-HDFS / distcp / replica_sync 传输节点。
- 同步 / 传输任务链接：不适用；主开发入口见上方开发任务链接。
- DECC 工单与链接：不适用；Global node metadata 不含 DES-HDFS Database / Hive Table / dataId。
- 同步 caveat：本结论只覆盖本表自身同步 / DECC；若下游消费跨区表，需在对应下游表页查看同步信息。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0](/wiki/search/tables/dwd-overseas-overture-adjusted-bid-event-cost-utc0.md), [ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly](/wiki/search/tables/dwa-overseas-overture-creative-hour-stats-hourly.md), [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md), [ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md), [ad_dim.dim_overseas_pub_exchange_rate](/wiki/search/tables/dim-overseas-pub-exchange-rate.md), [ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md), [ad_dim.dim_overseas_advertiser](/wiki/search/tables/dim-overseas-advertiser.md), [ad_dim.dim_overseas_advertiser_agent_relation_utc0](/wiki/search/tables/dim-overseas-advertiser-agent-relation-utc0.md), [ad_dim.dim_overseas_inventory_type_placement_relation_utc0](/wiki/search/tables/dim-overseas-inventory-type-placement-relation-utc0.md), [ad_dim.dim_crm_advertiser_extend_utc0](/wiki/search/tables/dim-crm-advertiser-extend-utc0.md), [ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md), [ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)
- 调度直接上游：`150868330`, `150867988`, `150970222`, `150871293`, `150973531`, `150870876`, `150870878`, `250019852`, `250022528`, `303009281`, `302999954`, `250018719`, `303061883`, `250013894`
- 直接下游：见 [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md) 中从本表向下的边。
- Lineage caveat：`303009281` / [ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0](/wiki/search/tables/dwd-overseas-overture-adjusted-bid-event-cost-utc0.md) 与 `250018719` / [ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly](/wiki/search/tables/dwa-overseas-overture-creative-hour-stats-hourly.md) 是本表的并行上游。`dwd_overseas_overture_adjusted_bid_event_cost_utc0` 不生产 `dwa_overseas_overture_creative_hour_stats_hourly`；producer SQL 分别从两条分支取数后写入本表。SQL 直接读表来自 Dorado producer SQL；非持久化 CTE 不单独落页。

## 相近表差异

- 相比 [Search Adengine Stats 主链路](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)：本页属于 TTSA Overture / cost-show 链路，不等同于 Search Adengine 相关性数据集。

## 相关页面

- [Search Overture Stats](/wiki/search/datasets/search-overture-stats-sg.md)：本表属于该 dataset 的生产 / 模型链路。
- [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md)：本表在全链路血缘图中出现。

## 证据

- [search-overture-creative-hour-lineage-correction-2026-08-06.md](/raw/references/search-overture-creative-hour-lineage-correction-2026-08-06.md)：支撑本表同时读取 adjusted bid cost 与 creative hour stats 两个 sibling 分支的纠错结论。
- [search-overture-stats-sync-decc-followup-2026-08-06.md](/raw/references/search-overture-stats-sync-decc-followup-2026-08-06.md)：支撑本页 Oceanus Global 反查、sourceRegionInfos / DECC exact lookup、distcp 检查和 DECC 不适用 / 未核到结论。
- [search-overture-stats-lineage-ingest-2026-08-05.md](/raw/references/search-overture-stats-lineage-ingest-2026-08-05.md)：支撑本表的 Hive metadata、Dorado producer、SQL 直接读表和 lineage caveat。
