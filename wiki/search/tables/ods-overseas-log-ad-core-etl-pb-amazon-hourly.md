---
business: "search"
type: table
title: "ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly"
created: "2026-08-06"
updated: "2026-08-07"
description: "Overseas ad core ETL pb Amazon ODS hourly 分支，作为 dwd_adengine_ad_log_hi_utc0_view 的 Amazon source branch。"
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "ODS"
dorado_task_id: "304672122"
dorado_project_id: "150000021"
status: "partial"
tags:
  - table
  - terminal
  - ods
  - core-etl
---

## Table: `ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly`

## 表描述

Ad log view 的 Amazon ODS hourly 分支。producer task `304672122` 写本表，并作为 [ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md) 的 `UNION ALL` 来源之一。

## 表粒度

- 粒度：Amazon ad core ETL pb ODS / hour 级数据。
- 时间粒度：hourly。
- 粒度证据：task `304672122` frequency=`hourly`；ad log view SQL `UNION ALL` 读取本表。

## 主键

- 主键 / 去重键：未声明强主键。
- 常用 join key：`p_date`, `hour` 及 ad event id。
- 唯一性 caveat：ODS branch 不能单独代表完整 ad log view，需要与 DWD core branch 合并理解。

## 分区

- 分区字段：`p_date`, `hour`。
- 必带过滤：查询需带分区过滤。
- 分区 caveat：本页未拉 Hive 全 schema，分区来自任务命名和下游 view SQL。

## 开发任务链接

- 优先入口：Dorado task `304672122` / `ods_overseas_log_ad_core_etl_pb_amazon_hourly`，project `150000021`，region `sg`。
- Regional local task ids：Singapore=`304672122`。
- 任务 caveat：上游 `304643184` 当前账号无项目权限，无法获取任务名 / SQL。

## 表机房同步信息

- 平台展示机房：SG。
- DC / Zone：`sg`。
- 副本 / 同步：本次未核到本表自身 sourceRegionInfos / DES-HDFS；上游以 sensor / 权限边界呈现。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：`304644064` HDFS sensor、`304644084` Hive partition sensor；`304643184` 权限受限 producer。
- DECC 工单与链接：未核到；需具备 `304643184` 所属项目权限后继续核 producer / DECC。
- 同步 caveat：本表是 ad log view 的 Amazon branch，不应与 SG BTS ODS 主表混成同一个节点。

## 上下游（1级）

- SQL 直接读表：上游 relation 到 `304643184` 权限受限任务和 sensors；未取得 SQL。
- 调度直接上游：`304643184`, `304644064`, `304644084`。
- 直接下游：[ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)。

## 相近表差异

- 相比 [ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md)：本表是 Amazon hourly branch；SG BTS ODS 是 src split / dedup split 的 ODS 边界表。

## 相关页面

- [Search Adengine Stats pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)。

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑 Amazon branch、producer task 和 upstream sensor / 权限边界。
