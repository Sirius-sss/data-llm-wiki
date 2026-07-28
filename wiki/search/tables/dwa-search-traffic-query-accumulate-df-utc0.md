---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_query_accumulate_df_utc0"
created: "2026-07-26"
updated: "2026-07-26"
description: "搜索query维度的分类标签累积表，存储query的多级分类标签、行业意图识别和变现价值评估信息，包括电商、旅游、娱乐、游戏、汽车等行业的意图分类和标签，以及变现价值和高价值标识，通过FULL OUTER JOIN方式将历史累积数据与当日新增数据进行合并更新，仅保留有标签信息的query数据以保证数据量级可控"
owner: "gezhipeng"
region: "sg"
data_layer: "DWA"
dorado_task_id: "Ntwvia073"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Ntwvia073?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - query
---

## Table: `ad_dwa.dwa_search_traffic_query_accumulate_df_utc0`

## 表描述

搜索query维度的分类标签累积表，存储query的多级分类标签、行业意图识别和变现价值评估信息，包括电商、旅游、娱乐、游戏、汽车等行业的意图分类和标签，以及变现价值和高价值标识，通过FULL OUTER JOIN方式将历史累积数据与当日新增数据进行合并更新，仅保留有标签信息的query数据以保证数据量级可控

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`query`(string)、`label_level1`(string)、`label_level2`(string)、`label_level3`(string)、`label_level4`(string)、`label_level5`(string)、`ecom_intent_cate`(string)、`is_experience_intent`(bigint)。Coral 30 天查询量 `3`，30 天浏览量 `14`。

## 表粒度

- 粒度：消费层事实 / 指标来源粒度，按 dataset model 暴露字段与 producer SQL 聚合粒度理解；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata、分区信息、字段样例，以及 DataHub Common dataset model 对本表的引用。

## 主键

- 主键 / 去重键：待验证；本次未从 Coral metadata 中稳定核到 primary key。
- 常用 join key：`lower_query`、`dim_query`、`advertiser_id`
- 唯一性 caveat：本页只沉淀表级 metadata 和 dataset model 关系；唯一性需要后续用生产 SQL 或数据校验补证。

## 分区

- 分区字段：`p_date`。
- 必带过滤：建议查询时至少带 `p_date`；dataset model 中的 required filters 以对应 dataset 页面为准。
- 分区 caveat：latest partition `p_date=20260724`，oldest partition `p_date=20250725`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dwa_search_traffic_query_accumulate_df_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Ntwvia073?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dwa_search_traffic_query_accumulate_df_utc0`=`304610132`
- 同步 / 传输任务链接：已用表名 / producer task name 检索 Oceanus Global，未核到同步 / 传输 Global node。
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；Coral local Dorado task 只作为 regional mapping 摘要，未在本次补查中深挖 task code / outputs。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：未核到明确 zone 字段。
- 副本 / 同步：已按 Oceanus Global project `1156` 搜索初筛；未核到同步 / 传输 Global node。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到。
- 同步 caveat：本次补充重点是 Global 开发入口和同步 / 传输 Global node；未读取任务代码、outputs 或 DECC 工单，因此不要把这些入口直接理解为完整同步链路。

## 上下游（1级）

- SQL 直接读表：[ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)：sql node 来源表；DataHub 展示名 `TTSA Ads Query  Analysis`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)：同属 TTSA Ads Query Analysis Dataset(Global ,UTC0) model 来源表；本表角色为 DWA / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。
- 相比 [ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)：同属 TTSA Ads Query Analysis Dataset(Global ,UTC0) model 来源表；本表角色为 DWA / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)：消费本表作为 dataset model 来源。
- [ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)、[ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
