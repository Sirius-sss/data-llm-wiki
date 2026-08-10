---
business: "search"
type: table
title: "ad_dwi.dwi_overseas_overture_event_log_amazon_agg_hourly_ttp_eu"
created: "2026-08-05"
updated: "2026-08-06"
description: "Advertising events detail aggreaated data"
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "DWI"
dorado_task_id: "303816597"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-sg.tiktok-row.net/dorado/development/node/303816597"
status: "partial"
tags:
  - table
  - "dwi"
  - overture
---

## Table: `ad_dwi.dwi_overseas_overture_event_log_amazon_agg_hourly_ttp_eu`

## 表描述

Advertising events detail aggreaated data

## 表粒度

- 粒度：按广告事件 / 小时 / 分区聚合或明细，具体 grain 以 producer SQL group by 为准。
- 时间粒度：hourly
- 粒度证据：Hive detail latest partition `p_date=20260805/hour=04`；Dorado task `303816597` frequency `hourly`；SQL 直接读表见本页上下游。

## 主键

- 主键 / 去重键：unique_id / req_id / event keys，待逐字段验证
- 常用 join key：`advertiser_id`, `ad_id`, `creative_id`, `campaign_id`, `p_date` 中与本表字段相交的键。
- 唯一性 caveat：本次未对全字段唯一性跑数；如用于新维度回填，需按目标粒度做回卷校验。

## 分区

- 分区字段：p_date, hour
- 必带过滤：查询时必须带分区过滤；dataset model 使用 `${date}` / `${hour}` 依赖上游任务时间。
- 分区 caveat：TTP / EU / US 汇聚表和 `zone` 分区容易混淆；跨机房字段新增必须同步核 schema。

## 开发任务链接

- 优先入口：legacy Dorado local task / Hive metadata；本轮未反查到可用 Oceanus Global node。
- Regional local task ids：Singapore=`303816597`
- 任务 caveat：已尝试 local task id + `--region Singapore` 反查 Global；未命中的 task 不作为 DES-HDFS / DECC 结论来源。

## 表机房同步信息

- 平台展示机房：Singapore / Global table 信息以 Hive detail 为准。
- DC / Zone：SG target；sourceRegionInfos source geo=`EU_TTP2`。
- 副本 / 同步：DES-HDFS outbound / Global HSQL 写入 SG 目标表；Hive detail 显示 replicaType=PRIMARY，globalTables=1。
- 同步表 / 传输表：EU_TTP2.ad_dwi.dwi_overseas_overture_event_log_agg_hourly_ttp_eu -> SG ad_dwi.dwi_overseas_overture_event_log_amazon_agg_hourly_ttp_eu，按 `p_date=${date}` / `hour=${hour}` 写入。
- 同步 / 传输任务链接：[dwi-overseas-overture-event-log-amazon-agg-hourly-ttp-eu](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N3Lf6tzk3?project=global_1156)（Global `N3Lf6tzk3` / local `304570974`）；distcp shell local `303816597` 也输出 SG 同名分区
- DECC 工单与链接：DES-HDFS Database=`ad_dwi`，DES-HDFS Hive Table=`dwi_overseas_overture_event_log_agg_hourly_ttp_eu`，[DECC data 7233601254080004358](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7233601254080004358)。 任务代码 / DECC exact lookup 另命中 `dwi_overseas_overture_event_log_amazon_agg_hourly_ttp_eu` / [DECC data 7233472426213163270](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7233472426213163270)，与 sourceRegionInfos 不完全一致。
- 同步 caveat：sourceRegionInfos 返回非 amazon 表名；任务代码、SQL FROM 与 DECC exact lookup 同时命中 amazon 表名。 上线字段前需人工打开 Oceanus 源机房设置确认 UI 当前值，以 sourceRegionInfos 为最终口径。

## 上下游（1级）

- SQL 直接读表：未核到 SQL 直接读表 / ODS 源头表
- 调度直接上游：`304570974`
- 直接下游：见 [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md) 中从本表向下的边。
- Lineage caveat：SQL 直接读表来自 Dorado producer SQL 粗解析；非持久化 CTE 不单独落页。

## 相近表差异

- 相比 [Search Adengine Stats 主链路](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)：本页属于 TTSA Overture / cost-show 链路，不等同于 Search Adengine 相关性数据集。

## 相关页面

- [Search Overture Stats](/wiki/search/datasets/search-overture-stats-sg.md)：本表属于该 dataset 的生产 / 模型链路。
- [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md)：本表在全链路血缘图中出现。

## 证据

- [search-overture-stats-sync-decc-followup-2026-08-06.md](/raw/references/search-overture-stats-sync-decc-followup-2026-08-06.md)：支撑本页 Oceanus Global 反查、sourceRegionInfos / DECC exact lookup、distcp 检查和 DECC 不适用 / 未核到结论。
- [search-overture-stats-lineage-ingest-2026-08-05.md](/raw/references/search-overture-stats-lineage-ingest-2026-08-05.md)：支撑本表的 Hive metadata、Dorado producer、SQL 直接读表和 lineage caveat。
