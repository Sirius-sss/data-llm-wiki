---
business: "search"
type: table
title: "ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0"
created: "2026-08-06"
updated: "2026-08-06"
description: "Overseas ad core ETL pb SG BTS ODS 小时表，是 Search Adengine ad log 主链路当前可核到的 ODS 边界表。"
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "ODS"
dorado_task_id: ""
dorado_project_id: "150000021"
status: "partial"
tags:
  - table
  - ods
  - core-etl
---

## Table: `ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0`

## 表描述

Overseas ad core ETL pb 的 SG BTS ODS 小时表。Search Adengine 主链路中，src split、dedup split、Amazon ODS branch 都从本表或其 sensor boundary 向上展开。本次能核到的再上游主要是 HPSensor / FSSensor 与一个权限受限 producer 节点。

## 表粒度

- 粒度：ad core ETL pb ODS event / hour 级数据。
- 时间粒度：hourly。
- 粒度证据：下游 producer SQL 使用 `p_date='${date}'` / `hour='${hour}'` 读取本表；upstream sensor 名称包含 `p_date` 和表名。

## 主键

- 主键 / 去重键：未声明强主键。
- 常用 join key：`p_date`, `hour` 及 ad event id / unique id。
- 唯一性 caveat：ODS 原始层不保证业务唯一，需使用下游 dedup / split 口径。

## 分区

- 分区字段：`p_date`, `hour`。
- 必带过滤：查询需带分区过滤。
- 分区 caveat：本页未拉 Hive 全 schema，分区来自下游 SQL 和 sensor 名称。

## 开发任务链接

- 优先入口：未核到常规 Dorado HSQL producer；上游关系显示为 sensor / 权限边界。
- Regional local task ids：`304644083`, `304644084` Hive partition sensors；`304760912` HDFS sensor；`304644064` HDFS sensor；`304643184` 权限受限 producer。
- 任务 caveat：`304643184` 当前账号无 `商业数据平台-非中国区-基础实时数仓` 项目访问权限，API 不返回任务名 / SQL。

## 表机房同步信息

- 平台展示机房：SG。
- DC / Zone：`sg`。
- 副本 / 同步：本次未核到本表自身 sourceRegionInfos / DES-HDFS；上游以 sensor / 权限边界呈现。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：`HPSensor_ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0_#1/#2`、`FSSensor_ad_ods.db_ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0_p_date_#1`、`FSSensor_warehouse_ad_dwd.db_dwd_event_log_lag_bts_label_success_tag_#1`。
- DECC 工单与链接：未核到；本次证据显示上游边界在 sensor 和权限受限任务，需具备对应项目权限后继续核 producer / DECC。
- 同步 caveat：这是当前可复现的平台边界，不写作“未深挖”；下一步人工方向是申请 `304643184` 所属项目权限后读取 task detail / SQL。

## 上下游（1级）

- SQL 直接读表：作为下游 [ad_dwi.dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md)、[ad_dwi.dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0](/wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md) 的 SQL 来源。
- 调度直接上游：`304643184` 权限受限任务、`304644064`, `304644083`, `304644084`, `304760912` sensors。
- 直接下游：[ad_dwi.dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md), [ad_dwi.dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0](/wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md), [ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md)。

## 相近表差异

- 相比 [ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md)：本表是 SG BTS ODS 边界表；Amazon hourly 是 ad log view 的另一个 ODS 分支输入。

## 相关页面

- [Search Adengine Stats pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)。

## 证据

- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑 ODS 边界、sensor 名称、权限受限 producer 和下游 SQL 读表。

