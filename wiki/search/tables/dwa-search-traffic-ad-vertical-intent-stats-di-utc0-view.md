---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view"
created: "2026-07-24"
updated: "2026-08-21"
description: "Search traffic ad vertical intent UTC0 日级统计视图，聚合广告 stats 并补充广告与 app 维度，是 TTSA vertical traffic dataset 的 joined view node。"
owner: "xiangfeng.2025"
region: "sg"
data_layer: "DWA"
dorado_task_id: "Njfekj09B"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Njfekj09B?project=global_1156"
status: "verified"
tags:
  - table
  - dwa
  - vertical-intent
---

## Table: `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view`

## 表描述

`ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view` 是 Hive virtual view。Coral AI 描述显示它面向 search traffic advertising vertical intent analysis：从搜索广告 stats 表读取事实指标，left join 广告维表和 app 维表补齐业务属性，再按 search、国家、app、位置、NLP label、vertical intent/tag 等维度聚合。

## 表粒度

- 粒度：按 view SQL `GROUP BY` 中的 search、国家、app、广告位置折叠、NLP label、业务 tag、vertical intent/tag、`p_date` 等维度聚合。
- 时间粒度：daily / UTC0 view。
- 粒度证据：Dorado task `307052059` 的 `CREATE OR REPLACE VIEW` SQL。

## 主键

- 主键 / 去重键：view 未声明主键；常用去重键应按 `GROUP BY` 维度组合理解。
- 常用 join key：`search_tab`、`country_code`、`app_code`、`zone`、`p_date`、vertical intent/tag、NLP label 字段。
- 唯一性 caveat：view 聚合粒度来自 SQL，未做数据唯一性测试。

## 分区

- 分区字段：view 暴露 `p_date` 字段；底层来源表按 `p_date` join / 聚合。
- 必带过滤：Aeolus model 对该 view node 配置 row filter `p_date = ${date}`。
- 分区 caveat：view metadata 没有 `partitionKeys`，但 SQL 和 Aeolus filter 均依赖 `p_date`。

## 开发任务链接

- 优先入口：[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Njfekj09B?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：Singapore=`307052059`，projectId=`150000021`。
- 同步 / 传输任务链接：已用表名 / producer task name 检索 Oceanus Global，未核到同步 / 传输 Global node。
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；Coral local Dorado task 只作为 regional mapping 摘要，未在本次补查中深挖 task code / outputs。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：view 暴露 `zone` 维度。
- 副本 / 同步：已按 Oceanus Global project `1156` 搜索初筛；未核到同步 / 传输 Global node。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到。
- 同步 caveat：本次补充重点是 Global 开发入口和同步 / 传输 Global node；未读取任务代码、outputs 或 DECC 工单，因此不要把这些入口直接理解为完整同步链路。

## 上下游（1级）

- SQL 直接读表：`ad_dwa.dwa_search_traffic_ad_stats_di_utc0`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dim.dim_overseas_pub_app`。
- 调度直接上游：未核到 scheduler upstream；view SQL 通过 left join 引用上面三张表。
- 直接下游：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) 的 table node 读取本 view；与 [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md) 在 Aeolus model 中 join。
- Lineage caveat：上游表名来自 view SQL；没有在本次 ingest 中为三张上游表创建 canonical 表页。

## 相近表差异

- 相比 [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md)：本 view 是 DWA 聚合视图，字段数 48，负责广告 stats 与维表拼接后的聚合；`ad_dm` 物理表字段更宽，是 dataset SQL node 的主输入。

## 相关页面

- [DataHub Common table inventory](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：本表出现在 Common dataset model 底表清单中。
- [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)：消费层 dataset 通过 table node 读取本 view。
- [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md)：同一 dataset 的 SQL node 来源表。
- [traffic-dataset-fabric-model](/wiki/search/playbooks/traffic-dataset-fabric-model.md)：沉淀本 view 作为 TTSA Vertical Traffic Analysis Fabric 广告节点时，vertical intent 字段、cross-region 和纯广告指标分类规则。

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表在 DataHub Common dataset model 中的消费关系。
- [traffic-dataset-fabric-model-tech-design-2026-08-21.md](/raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md)：支撑本表作为 Vertical Intent ad-side Fabric view、view 任务 `Njfekj09B`、vertical intent/tag 字段和 cross-region / DECC caveat。
- [ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md](/raw/references/ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md)：支撑 owner、字段数、view 类型、row filter、view task 和上游摘要。
- [dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view-producer-307052059-sg-2026-07-24.sql](/raw/code/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view-producer-307052059-sg-2026-07-24.sql)：支撑 view SQL、聚合字段、上游表和指标缩放逻辑。
- [aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)：支撑字段在 Aeolus dataset 中的暴露和热度分类。
