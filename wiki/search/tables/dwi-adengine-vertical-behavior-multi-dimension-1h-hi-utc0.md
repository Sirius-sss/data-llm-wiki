---
business: "search"
type: table
title: "ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0"
created: "2026-08-06"
updated: "2026-08-07"
description: "Search Adengine vertical behavior DWI 小时表，直接读取 ad_dwd.dwd_adengine_ad_log_hi_utc0_view 并向 DWA vertical_behavior 供数。"
owner: "wangyuhan.linfin"
region: "sg"
data_layer: "DWI"
dorado_task_id: "304609858"
dorado_project_id: "150000021"
status: "partial"
tags:
  - table
  - terminal
  - dwi
  - adengine
---

## Table: `ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`

## 表描述

Search Adengine vertical behavior 的 DWI 小时表。producer task `304609858` 直接读取 [ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)，再向 Global / DWA vertical behavior 供数。

## 表粒度

- 粒度：adengine vertical behavior 多维小时聚合，具体 group by 以 producer SQL 为准。
- 时间粒度：hourly。
- 粒度证据：task `304609858` frequency=`hourly`，SQL `INSERT OVERWRITE TABLE ... PARTITION(p_date='${date}',hour='${hour}')`。

## 主键

- 主键 / 去重键：未声明强主键。
- 常用 join key：`p_date`, `hour` 及 ad / campaign / creative / advertiser / rit 等业务维度。
- 唯一性 caveat：未跑数验证唯一性。

## 分区

- 分区字段：`p_date`, `hour`。
- 必带过滤：查询需带分区过滤。
- 分区 caveat：下游 DWA 表增加 `zone` 分区，跨层对账需注意分区口径差异。

## 开发任务链接

- 优先入口：Dorado task `304609858` / `dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`，project `150000021`，region `sg`。
- Regional local task ids：Singapore=`304609858`。
- 任务 caveat：本页只核主 SQL 链路，未展开所有下游消费。

## 表机房同步信息

- 平台展示机房：SG。
- DC / Zone：`sg`。
- 副本 / 同步：本次未核到本表自身 sourceRegionInfos / DES-HDFS；跨区写入体现在下游 DWA Global HSQL 页面。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到；已尝试 Dorado task get / upstream，本表主任务未返回 sourceRegionInfos。
- 同步 caveat：如字段在 DWI 层新增并需跨区消费，需继续核下游 DWA Global 同步任务。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)。
- 调度直接上游：`303988756` / [ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)。
- 直接下游：[ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)。

## 相近表差异

- 相比 [ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)：本表是 vertical behavior 聚合层；ad log view 是原始 ad event 字段 view。

## 相关页面

- [Search Adengine Stats pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)。

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑 producer task、SQL 直接读表和上下游关系。
