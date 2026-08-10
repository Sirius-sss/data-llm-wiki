---
business: "search"
type: table
title: "ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0"
created: "2026-08-06"
updated: "2026-08-06"
description: "Overseas ad core ETL pb DWI split 小时表，代表 0-4 split 任务族，读取 src split、dedup split 和广告维表后供 DWD core ETL pb hourly 消费。"
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "DWI"
dorado_task_id: "304837201"
dorado_project_id: "150000021"
status: "partial"
tags:
  - table
  - dwi
  - core-etl
---

## Table: `ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0`

## 表描述

Overseas ad core ETL pb 的 DWI split 小时表。`304837201` 是 `0_dwi_overseas_log_ad_core_etl_pb_split_hi_utc0`，代表 0-4 split 任务族之一；其 SQL 读取 src split、dedup split、inventory type、pub app 后写 split 表。

## 表粒度

- 粒度：ad core ETL pb split / sharding_id / hour 级数据。
- 时间粒度：hourly。
- 粒度证据：SQL `INSERT OVERWRITE TABLE ... PARTITION (...)`，task `304837201` frequency=`hourly`。

## 主键

- 主键 / 去重键：未声明强主键。
- 常用 join key：`p_date`, `hour`, `sharding_id` 及 ad event 相关 id。
- 唯一性 caveat：本表包含 split / dedup 处理，唯一性需结合 `sharding_id` 和上游 dedup 口径判断。

## 分区

- 分区字段：`p_date`, `hour`, `sharding_id`。
- 必带过滤：查询需带分区过滤。
- 分区 caveat：0-4 split 任务族共同支撑下游，单看 `304837201` 不代表所有分片实例。

## 开发任务链接

- 优先入口：Dorado task `304837201` / `0_dwi_overseas_log_ad_core_etl_pb_split_hi_utc0`，project `150000021`，region `sg`。
- Regional local task ids：Singapore=`304837201`, `304864727`, `304864728`, `304864729`, `304864731`。
- 任务 caveat：本页以 `0_` split SQL 为代表，其他 split 任务未逐个拉 SQL diff。

## 表机房同步信息

- 平台展示机房：SG。
- DC / Zone：`sg`。
- 副本 / 同步：本次未核到本表自身 sourceRegionInfos / DES-HDFS。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到；已尝试 Dorado task get / upstream，本表主任务未返回 sourceRegionInfos。
- 同步 caveat：上游达到 ODS sensor / 权限边界，详见 ODS 表页。

## 上下游（1级）

- SQL 直接读表：[ad_dwi.dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md), [ad_dwi.dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0](/wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md), [ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md), [ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)。
- 调度直接上游：`304776348`, `304840661`, `250014123`, `250013894`。
- 直接下游：[ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly](/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md)。

## 相近表差异

- 相比 [ad_dwi.dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md)：本表是 join / clean 后的 split 层；src split 直接读 ODS。

## 相关页面

- [Search Adengine Stats pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)。

## 证据

- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑 split task 族、SQL 直接读表和上下游。

