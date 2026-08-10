---
business: "search"
type: table
title: "ad_dwd.dwd_overseas_creative_cost_adjust_record_hourly"
created: "2026-08-05"
updated: "2026-08-06"
description: "Billing charge detail view used by Overture bid event cost hourly tasks to provide creative-level adjusted cost."
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "DWD"
dorado_task_id: "303838437"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xC8Cidh0?project=global_1156"
status: "partial"
tags:
  - table
  - "dwd"
  - overture
---

## Table: `ad_dwd.dwd_overseas_creative_cost_adjust_record_hourly`

## 表描述

`ad_dwd.dwd_overseas_creative_cost_adjust_record_hourly` 是基于 `ad_addrd_billing.dwa_overseas_bill_charge_detail_hourly` 的 DWD view，抽取 creative / ad / campaign / advertiser 维度下的成本调整字段，并按 `global_dsp_source` 映射出 `zone`。

## 表粒度

- 粒度：按 billing charge detail 明细映射到 creative / ad / campaign / advertiser / hour / zone，保留 `id`、`split_id` 等明细键。
- 时间粒度：hourly
- 粒度证据：Hive detail 显示 table type 为 `VIRTUAL_VIEW`，分区为 `p_date`, `p_hour`；Dorado task `303838437` frequency `hourly`；producer SQL 从 billing charge detail hourly 直接创建 view。

## 主键

- 主键 / 去重键：SQL 字段注释标记 `id` 为 primary key，并保留 `split_id`；本次未跑数验证唯一性。
- 常用 join key：`creative_id`, `ad_id`, `campaign_id`, `advertiser_id`, `p_date`, `p_hour`, `zone`。
- 唯一性 caveat：作为 view 被多个 Overture cost task 读取，使用前需按 `id` / `split_id` 与目标表 grain 做去重和汇总校验。

## 分区

- 分区字段：p_date, p_hour
- 必带过滤：查询时必须带分区过滤；下游 hourly task 依赖 `${date}` / `${hour}`。
- 分区 caveat：本表输出 `zone` 字段但分区字段不是 `zone`；下游 TTP / EU / ROW 聚合时需避免把 `p_hour` 与 `hour`、`zone` 分区混用。

## 开发任务链接

- 优先入口：[dwd_overseas_creative_cost_adjust_record_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xC8Cidh0?project=global_1156) (`xC8Cidh0`)；Oceanus Global node（project `1156`），由 local task id + `--region Singapore` 反查。
- Regional local task ids：Singapore=`303838437`
- 任务 caveat：已读取 Oceanus Global node metadata；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置，主生产任务与同步任务不混写。

## 表机房同步信息

- 平台展示机房：Singapore / Global table 信息以 Hive detail 为准。
- DC / Zone：sg；如表含 `zone` 分区，常见 `row/us` 等值需以实际分区为准。
- 副本 / 同步：Hive detail 显示 replicaType=None，globalTables=1。 已读取主 Oceanus Global node metadata：`dwd_overseas_creative_cost_adjust_record_hourly` (`xC8Cidh0`)；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置。
- 同步表 / 传输表：不适用；本页未核到表自身 DES-HDFS / distcp / replica_sync 传输节点。
- 同步 / 传输任务链接：不适用；主开发入口见上方开发任务链接。
- DECC 工单与链接：不适用；Global node metadata 不含 DES-HDFS Database / Hive Table / dataId。
- 同步 caveat：本结论只覆盖本表自身同步 / DECC；若下游消费跨区表，需在对应下游表页查看同步信息。

## 上下游（1级）

- SQL 直接读表：[ad_addrd_billing.dwa_overseas_bill_charge_detail_hourly](/wiki/search/tables/dwa-overseas-bill-charge-detail-hourly.md)
- 调度直接上游：`304001129`
- 直接下游：[ad_dwd.dwd_overseas_overture_bid_event_cost_hourly](/wiki/search/tables/dwd-overseas-overture-bid-event-cost-hourly.md), [ad_dwi.dwi_overseas_overture_bid_event_cost_hourly_ttp](/wiki/search/tables/dwi-overseas-overture-bid-event-cost-hourly-ttp.md), [ad_dwi.dwi_overseas_overture_bid_event_cost_hourly_ttp_eu](/wiki/search/tables/dwi-overseas-overture-bid-event-cost-hourly-ttp-eu.md)
- Lineage caveat：SQL 直接读表来自 Dorado producer SQL 粗解析；非持久化 CTE 不单独落页。

## 相近表差异

- 相比 [ad_dwd.dwd_overseas_adbilling_overture_brand_cost_adjust_record_hourly](/wiki/search/tables/dwd-overseas-adbilling-overture-brand-cost-adjust-record-hourly.md)：本表支撑 Overture bid event cost 链路；后者支撑 brand cost / brand split 链路。

## 相关页面

- [Search Overture Stats](/wiki/search/datasets/search-overture-stats-sg.md)：本表属于该 dataset 的生产 / 模型链路。
- [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md)：本表在全链路血缘图中出现。

## 证据

- [search-overture-stats-sync-decc-followup-2026-08-06.md](/raw/references/search-overture-stats-sync-decc-followup-2026-08-06.md)：支撑本页 Oceanus Global 反查、sourceRegionInfos / DECC exact lookup、distcp 检查和 DECC 不适用 / 未核到结论。
- [search-overture-stats-lineage-ingest-2026-08-05.md](/raw/references/search-overture-stats-lineage-ingest-2026-08-05.md)：支撑本表的 Hive metadata、Dorado producer、SQL 直接读表和 lineage caveat。
