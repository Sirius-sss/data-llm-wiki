---
business: search
type: table
title: "ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0"
created: "2026-07-24"
updated: "2026-07-26"
description: "Search Ads vertical intent 指标物理表，按 UTC0 日期和 zone 分区，承载 TTSA vertical traffic dataset 的主 SQL node 输入。"
owner: "gezhipeng"
region: "sg"
data_layer: "DM"
dorado_task_id: "NP0jeydkB"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NP0jeydkB?project=global_1156"
status: "verified"
tags:
  - table
  - dm
  - vertical-intent
---

## Table: `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0`

## 表描述

`ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` 是 Search Ads vertical intent 指标物理表；Coral 描述为“流量行业意图指标数据”，英文别名为 `search ads traffic data ，including vertical intent metrics `。本次作为 Aeolus SQL node 的主物理输入沉淀。

## 表粒度

- 粒度：按 `country_code`、`search_tab`、`is_active_search`、`app_code`、NLP label、行业意图/tag 等维度预聚合；唯一性仍以实际查询分组为准。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral primary key 和 Aeolus SQL node / join fields。

## 主键

- 主键 / 去重键：`country_code,search_tab,is_active_search,app_code,label_level1,label_level2,label_level3,ecom_intent_cate,has_brand_intent,lvl1_cate_name,travel_intent,travel_tag,ent_intent,ent_tag,gaming_intent,gaming_tag,auto_intent,auto_tag`。
- 常用 join key：`country_code`、`search_tab`、`is_active_search`、`label_level1/2/3`、`ecom_intent_cate`、`zone`、vertical intent/tag、`p_date`、`app_code`。
- 唯一性 caveat：平台 primary key 是 metadata 声明；本次未跑数据校验或唯一性测试。

## 分区

- 分区字段：`p_date`, `zone`。
- 必带过滤：Aeolus SQL node 使用 `p_date = ${date}`，并配置 dynamic `zone` 分区。
- 分区 caveat：`zone` 中 `row` 表示 Non-US，`us` 表示 US；查询时避免只带 `p_date` 漏掉 zone 语义。

## 开发任务链接

- 优先入口：[dm_search_traffic_vertical_intent_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NP0jeydkB?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：`307012356`（`hive_partition-sensor`，owner `SYSTEM`）。
- 同步 / 传输任务链接：已用表名 / producer task name 检索 Oceanus Global，未核到同步 / 传输 Global node。
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；Coral local Dorado task 只作为 regional mapping 摘要，未在本次补查中深挖 task code / outputs。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区包含 `row`、`us` 语义。
- 副本 / 同步：已按 Oceanus Global project `1156` 搜索初筛；未核到同步 / 传输 Global node。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到。
- 同步 caveat：本次补充重点是 Global 开发入口和同步 / 传输 Global node；未读取任务代码、outputs 或 DECC 工单，因此不要把这些入口直接理解为完整同步链路。

## 上下游（1级）

- SQL 直接读表：未核到该物理表的直接上游生产 SQL。
- 调度直接上游：未核到；Coral 仅返回自动 partition sensor。
- 直接下游：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) 的 SQL node 读取本表；与 [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md) 在 Aeolus model 中 join。
- Lineage caveat：dataset model info 可证明消费层读取本表，但不能替代表生产 lineage。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)：本表是物理 managed table，字段更宽，作为 Aeolus SQL node 输入；DWA view 是 SQL 视图，聚合广告 stats 并补充广告 / app 维度。

## 相关页面

- [DataHub Common table inventory](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：本表出现在 Common dataset model 底表清单中。
- [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)：消费层 dataset 通过 SQL node 读取本表。
- [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)：同一 dataset 的 joined view node。

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表在 DataHub Common dataset model 中的消费关系。
- [ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md](/raw/references/ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md)：支撑 owner、字段数、分区、primary key、sensor 和 dataset source node。
- [aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)：支撑字段在 Aeolus dataset 中的暴露和热度分类。
- [ttsa-vertical-traffic-dataset-sql-node-2026-07-24.sql](/raw/code/ttsa-vertical-traffic-dataset-sql-node-2026-07-24.sql)：支撑 dataset SQL node 对本表的读取。
