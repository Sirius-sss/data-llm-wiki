---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0"
created: "2026-07-26"
updated: "2026-07-27"
description: "电商侧流量聚合数据"
owner: "xiangfeng.2025"
region: "sg"
data_layer: "DWA"
dorado_task_id: "Nfni1jGPf"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nfni1jGPf?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - traffic
---

## Table: `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`

## 表描述

电商侧流量聚合数据

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`search_tab`(string)、`search_new_source`(string)、`country_code`(string)、`search_result_show_cnt`(bigint)、`ecom_content_show_cnt`(bigint)、`ecom_content_show_pv`(bigint)、`normal_loose_gmv`(double)、`normal_loose_live_gmv`(double)。Coral 30 天查询量 `0`，30 天浏览量 `6`。

## 表粒度

- 粒度：消费层事实 / 指标来源粒度，按 dataset model 暴露字段与 producer SQL 聚合粒度理解；本次未跑唯一性校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata、分区信息、字段样例，以及 DataHub Common dataset model 对本表的引用。

## 主键

- 主键 / 去重键：待验证；本次未从 Coral metadata 中稳定核到 primary key。
- 常用 join key：`p_date`、`search_new_source`、`zone`、`country_code`、`app_id`、`is_standalone_toko`
- 唯一性 caveat：本页只沉淀表级 metadata 和 dataset model 关系；唯一性需要后续用生产 SQL 或数据校验补证。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：建议查询时至少带 `p_date`、`zone`；dataset model 中的 required filters 以对应 dataset 页面为准。
- 分区 caveat：latest partition `p_date=20260725/zone=us`，oldest partition `p_date=20250811/zone=row`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dwa_search_traffic_ecom_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nfni1jGPf?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：global_hsql `dwa_search_traffic_ecom_metrics_di_utc0_cross_region`=`304585900`；hsql `dwa_search_traffic_ecom_metrics_di_utc0`=`304585842`
- 同步 / 传输任务链接：[dwa_search_traffic_ecom_metrics_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naeu8LtLo?project=global_1156)
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；cross-region local task 已读取 code / outputs，local transfer 细节见 raw 证据。

## 表机房同步信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区已核到；具体枚举以分区和生产 SQL 为准。
- 副本 / 同步：已读取 cross-region task code / data outputs；`dwa_search_traffic_ecom_metrics_di_utc0_cross_region` outputs 写入 SG 分区。
- 同步表 / 传输表：任务名显示与本表跨机房同步 / 传输相关：`dwa_search_traffic_ecom_metrics_di_utc0_cross_region`；本次 task code 未发现 DES-HDFS outbound 注释。
- 同步 / 传输任务链接：[dwa_search_traffic_ecom_metrics_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naeu8LtLo?project=global_1156)
- DECC 工单与链接：已读取 cross-region local task code / data outputs，未发现 `DECC Link`、`DECC Transfer Job ID` 或工单链接。
- 同步 caveat：本表同步链路不是 DES-HDFS outbound 形态；当前只能写成已核但未发现 DECC 信息，不能写成已有 DECC 工单。

## 上下游（1级）

- SQL 直接读表：`ad_dim.dim_search_session_info_di_utc0`、`ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0`、`ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：table node 来源表；DataHub 展示名 `Search Traffic Metrics(Inner &Out Flow)`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：同属 Search Ads Traffic Metrics model 来源表；本表角色为 DWA / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：消费本表作为 dataset model 来源。
- [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
- [search-table-decc-sync-evidence-2026-07-27.md](/raw/references/search-table-decc-sync-evidence-2026-07-27.md)：支撑本表 cross-region task code / outputs 已读且未发现 DECC Link / Transfer Job ID 的结论。
- [search-table-decc-source-setting-evidence-2026-07-27.md](/raw/references/search-table-decc-source-setting-evidence-2026-07-27.md)：支撑本表同步节点不是 DES-HDFS outbound，不能构造 DES-HDFS Hive Table 工单链接。
