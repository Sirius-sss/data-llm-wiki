---
business: "search"
type: table
title: "ad_dwd.dwd_adengine_ad_log_hi_utc0_view"
created: "2026-08-06"
updated: "2026-08-07"
description: "Adengine ad log DWD view，统一 core ETL pb hourly 与 Amazon ODS 分支，并暴露 user_id、uid、vid、tag、refer、label、creative_id、ad_id 等原始 ad event 字段。"
owner: "wangyuhan.linfin"
region: "sg"
data_layer: "DWD"
dorado_task_id: "303988756"
dorado_project_id: "150000021"
status: "partial"
tags:
  - table
  - terminal
  - dwd
  - adlog
---

## Table: `ad_dwd.dwd_adengine_ad_log_hi_utc0_view`

## 表描述

Adengine ad log 统一 view。producer task `303988756` `CREATE OR REPLACE VIEW`，把 [ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly](/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md) 与 [ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md) 通过 `UNION ALL` 统一到 adengine ad log 字段口径。

## 表粒度

- 粒度：ad event row / hour 级 view，具体字段和事件标签以 view SQL 为准。
- 时间粒度：hourly。
- 粒度证据：task `303988756` frequency=`hourly`；SQL `CREATE OR REPLACE VIEW` 字段列表包含 `p_date`, `hour`。

## 主键

- 主键 / 去重键：未声明强主键；`req_id`, `unique_id`, `ad_id`, `creative_id`, `event_type`, `label`, `p_date`, `hour` 等需按业务场景使用。
- 常用 join key：`ad_id`, `creative_id`, `campaign_id`, `advertiser_id`, `p_date`, `hour`。
- 唯一性 caveat：view 聚合 / 去重口径由上游 core ETL split 控制，不能按单字段假设唯一。

## 分区

- 分区字段：`p_date`, `hour`。
- 必带过滤：查询需带分区过滤。
- 分区 caveat：view 同时包含 DWD core branch 与 Amazon ODS branch，跨分支对账需按来源分支核 SQL。

## 开发任务链接

- 优先入口：Dorado task `303988756` / `dwd_adengine_ad_log_hi_utc0_view`，project `150000021`，region `sg`。
- Regional local task ids：Singapore=`303988756`。
- 任务 caveat：任务描述中含 US-TTP 架构升级需求链接；本页仅沉淀 Search Adengine Stats 所需主链路。

## 表机房同步信息

- 平台展示机房：SG。
- DC / Zone：`sg`。
- 副本 / 同步：本次未核到 view 自身 sourceRegionInfos / DES-HDFS；其上游 core ETL / Amazon branch 各自有生产和 sensor 边界。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到；已尝试 Dorado task get / upstream，本 view 主任务未返回 sourceRegionInfos。
- 同步 caveat：字段新增时需同时确认 DWD core branch 和 Amazon branch 的 schema / 表达式。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly](/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md), [ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md)。
- 调度直接上游：`304252754`, `304672122`。
- 直接下游：[ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)。

## 相近表差异

- 相比 [ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly](/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md)：本页是 view 口径，负责统一并展开 adengine ad log 字段；core ETL pb hourly 是 DWD 主输入表。

## 相关页面

- [Search Adengine Stats pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)。

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dwd.dwd_adengine_ad_log_hi_utc0_view` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑 view SQL、字段列表、来源分支和 downstream。
