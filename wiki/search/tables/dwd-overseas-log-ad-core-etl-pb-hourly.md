---
business: "search"
type: table
title: "ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly"
created: "2026-08-06"
updated: "2026-08-07"
description: "Overseas ad core ETL pb DWD hourly 表，汇总 0-4 split DWI 输入并供 adengine ad log view 消费。"
owner: "zhangkaiye.0209"
region: "sg"
data_layer: "DWD"
dorado_task_id: "304252754"
dorado_project_id: "150000021"
status: "partial"
tags:
  - table
  - terminal
  - dwd
  - core-etl
---

## Table: `ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly`

## 表描述

Overseas ad core ETL pb 的 DWD hourly 表。producer task `304252754` 依赖 `0_dwi_overseas_log_ad_core_etl_pb_split_hi_utc0` 到 `4_dwi_overseas_log_ad_core_etl_pb_split_hi_utc0`，并作为 [ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md) 的主来源分支。

## 表粒度

- 粒度：ad core ETL pb event / hour 级 DWD 数据，具体粒度以 producer SQL 和 split 输入为准。
- 时间粒度：hourly。
- 粒度证据：task `304252754` frequency=`hourly`，依赖 0-4 split tasks。

## 主键

- 主键 / 去重键：未声明强主键。
- 常用 join key：`p_date`, `hour`, `ad_id`, `creative_id`, `campaign_id`, `advertiser_id` 等。
- 唯一性 caveat：上游 split / dedup 逻辑会影响唯一性，使用前需按事件口径校验。

## 分区

- 分区字段：`p_date`, `hour`。
- 必带过滤：查询需带分区过滤。
- 分区 caveat：本页未拉 Hive 全 schema；分区结论来自上下游 SQL 和任务命名。

## 开发任务链接

- 优先入口：Dorado task `304252754` / `dwd_overseas_log_ad_core_etl_pb_hourly`，project `150000021`，region `sg`。
- Regional local task ids：Singapore=`304252754`。
- 任务 caveat：上游 split task 有 0-4 多个分片，本页只为 Search Adengine 主链路沉淀代表关系。

## 表机房同步信息

- 平台展示机房：SG。
- DC / Zone：`sg`。
- 副本 / 同步：本次未核到本表自身 sourceRegionInfos / DES-HDFS。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到；已尝试 Dorado task get / upstream，本表主任务未返回 sourceRegionInfos。
- 同步 caveat：跨区消费主要在下游 adengine / DWA 链路体现，字段上线需继续核表级 schema 传播。

## 上下游（1级）

- SQL 直接读表：[ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md) 0-4 split tasks。
- 调度直接上游：`304837201`, `304864727`, `304864728`, `304864729`, `304864731`。
- 直接下游：[ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)。

## 相近表差异

- 相比 [ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md)：本表是 DWD 汇总层，split 表是上游分片 / 清洗层。

## 相关页面

- [Search Adengine Stats pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)。

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑 producer task、split upstream 和 downstream view。
