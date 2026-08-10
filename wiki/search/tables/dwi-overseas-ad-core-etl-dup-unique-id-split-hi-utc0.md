---
business: "search"
type: table
title: "ad_dwi.dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0"
created: "2026-08-06"
updated: "2026-08-06"
description: "Overseas ad core ETL dedup unique id split 小时表，直接读取 SG BTS ODS 并作为 core ETL split 的去重分支输入。"
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "DWI"
dorado_task_id: "304776348"
dorado_project_id: "150000021"
status: "partial"
tags:
  - table
  - dwi
  - core-etl
---

## Table: `ad_dwi.dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0`

## 表描述

Core ETL pb 的 dedup / unique_id split 小时表。producer task `304776348` 直接读取 [ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md)，并作为 [ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md) 的输入分支。

## 表粒度

- 粒度：ad core ETL dedup unique id split / sharding_id / hour 级数据。
- 时间粒度：hourly。
- 粒度证据：SQL `INSERT OVERWRITE TABLE ... PARTITION (p_date='${date}',hour='${hour}',sharding_id)`。

## 主键

- 主键 / 去重键：未声明强主键；unique_id 相关逻辑以 producer SQL 为准。
- 常用 join key：`p_date`, `hour`, `sharding_id` 及 unique id / ad event id。
- 唯一性 caveat：不能仅凭表名假设业务唯一，需按 dedup SQL 口径校验。

## 分区

- 分区字段：`p_date`, `hour`, `sharding_id`。
- 必带过滤：查询需带分区过滤。
- 分区 caveat：本页未拉 Hive 全 schema，分区来自 producer SQL。

## 开发任务链接

- 优先入口：Dorado task `304776348` / `dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0`，project `150000021`，region `sg`。
- Regional local task ids：Singapore=`304776348`。
- 任务 caveat：上游 `304643184` 当前账号无项目权限，无法获取任务名 / SQL。

## 表机房同步信息

- 平台展示机房：SG。
- DC / Zone：`sg`。
- 副本 / 同步：本次未核到本表自身 sourceRegionInfos / DES-HDFS。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到；已尝试 Dorado task get / upstream，本表主任务未返回 sourceRegionInfos。
- 同步 caveat：上游已达到 sensor / 权限边界，见上下游说明。

## 上下游（1级）

- SQL 直接读表：[ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md)。
- 调度直接上游：`304643184` 权限受限任务、`304644064` HDFS sensor、`304760912` HDFS sensor、`304644083` Hive partition sensor。
- 直接下游：[ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md)。

## 相近表差异

- 相比 [ad_dwi.dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md)：两者都读 SG BTS ODS；本表是 dedup / unique_id 分支。

## 相关页面

- [Search Adengine Stats pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)。

## 证据

- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑 SQL 直接读 ODS、调度上游和权限边界。

