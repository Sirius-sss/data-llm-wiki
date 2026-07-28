---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0"
created: "2026-07-26"
updated: "2026-07-26"
description: "该表为ad_dwa库下的数仓应用层表，归属非中商业化业务线，表负责人为gezhipeng，别名是搜索每天增量query数据（Global，UTC0），存储全球范围UTC0时区的搜索查询日度增量统计数据。表采用双分区键存储，p_date为日期分区，格式为yyyyMMdd，从任务参数获取当日值写入；zone为区域分区，枚举值为row（非美国）、eu（欧洲）、us"
owner: "gezhipeng"
region: "sg"
data_layer: "DWA"
dorado_task_id: "N08nd4zd9"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N08nd4zd9?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - query
---

## Table: `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`

## 表描述

该表为ad_dwa库下的数仓应用层表，归属非中商业化业务线，表负责人为gezhipeng，别名是搜索每天增量query数据（Global，UTC0），存储全球范围UTC0时区的搜索查询日度增量统计数据。表采用双分区键存储，p_date为日期分区，格式为yyyyMMdd，从任务参数获取当日值写入；zone为区域分区，枚举值为row（非美国）、eu（欧洲）、us

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`query`(string)、`search_tab`(string)、`is_active_search`(string)、`country_code`(string)、`app_code`(string)、`query_lang`(string)、`search_pv`(bigint)、`ad_request_pv`(bigint)。Coral 30 天查询量 `56`，30 天浏览量 `67`。

## 表粒度

- 粒度：消费层事实 / 指标来源粒度，按 dataset model 暴露字段与 producer SQL 聚合粒度理解；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata、分区信息、字段样例，以及 DataHub Common dataset model 对本表的引用。

## 主键

- 主键 / 去重键：待验证；本次未从 Coral metadata 中稳定核到 primary key。
- 常用 join key：`query`、`brand_query`、`country_code`、`query_country`、`category_term_query`、`p_date`
- 唯一性 caveat：本页只沉淀表级 metadata 和 dataset model 关系；唯一性需要后续用生产 SQL 或数据校验补证。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：建议查询时至少带 `p_date`、`zone`；dataset model 中的 required filters 以对应 dataset 页面为准。
- 分区 caveat：latest partition `p_date=20260724/zone=us`，oldest partition `p_date=20250819/zone=us`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dwa_search_traffic_query_daily_stats_global_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N08nd4zd9?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dwa_search_traffic_query_daily_stats_global_di_utc0`=`304651960`
- 同步 / 传输任务链接：已用表名 / producer task name 检索 Oceanus Global，未核到同步 / 传输 Global node。
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；Coral local Dorado task 只作为 regional mapping 摘要，未在本次补查中深挖 task code / outputs。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区已核到；具体枚举以分区和生产 SQL 为准。
- 副本 / 同步：已按 Oceanus Global project `1156` 搜索初筛；未核到同步 / 传输 Global node。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到。
- 同步 caveat：本次补充重点是 Global 开发入口和同步 / 传输 Global node；未读取任务代码、outputs 或 DECC 工单，因此不要把这些入口直接理解为完整同步链路。

## 上下游（1级）

- SQL 直接读表：`ad_dwa.dwa_search_traffic_query_info_di_utc0`、`ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0`、`ad_dwd.dwd_overseas_search_pv_detail_daily_utc0`、`dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)：sql node 来源表；DataHub 展示名 `Search Ads&Organic Query`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)：同属 TTSA Daily Query Dataset(Global,UTC0) model 来源表；本表角色为 DWA / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。
- 相比 [brand_ads.ttsa_query_category_industry_cls_result](/wiki/search/tables/ttsa-query-category-industry-cls-result.md)：同属 TTSA Daily Query Dataset(Global,UTC0) model 来源表；本表角色为 DWA / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)：消费本表作为 dataset model 来源。
- [ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)、[brand_ads.ttsa_query_category_industry_cls_result](/wiki/search/tables/ttsa-query-category-industry-cls-result.md)

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
