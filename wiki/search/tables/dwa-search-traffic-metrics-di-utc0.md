---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_metrics_di_utc0"
created: "2026-07-26"
updated: "2026-07-26"
description: "非中商业化搜索广告流量与指标统计天级表，包含搜索标签、新来源、国家、广告位置、nlp意图标签等维度的PV、展示、点击、转化、成本等核心指标，按日期和区域分区存储"
owner: "liuhaotian.leeyx"
region: "sg"
data_layer: "DWA"
dorado_task_id: "ch9djKZ1"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ch9djKZ1?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - traffic
---

## Table: `ad_dwa.dwa_search_traffic_metrics_di_utc0`

## 表描述

非中商业化搜索广告流量与指标统计天级表，包含搜索标签、新来源、国家、广告位置、nlp意图标签等维度的PV、展示、点击、转化、成本等核心指标，按日期和区域分区存储

本页来自 DataHub Common 11 个 dataset model 的底表补充 ingest；字段样例：`search_tab`(string)、`search_new_source`(string)、`country_code`(string)、`rit`(bigint)、`label_level1`(string)、`label_level2`(string)、`label_level3`(string)、`search_pv`(bigint)。Coral 30 天查询量 `18`，30 天浏览量 `16`。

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
- 分区 caveat：latest partition `p_date=20260725/zone=us`，oldest partition `p_date=20250727/zone=us`；跨区 / zone 语义本次未展开 Dorado 同步链路深挖。

## 开发任务链接

- 优先入口：[dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ch9djKZ1?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：hsql `dwa_search_traffic_metrics_di_utc0`=`304620016`；shell `distcp_va_to_sg_ad_dwa_dwa_search_traffic_metrics_di_utc0`=`305813339`；global_hsql `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0`=`304571016`；global_hsql `des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0`=`304571044`
- 同步 / 传输任务链接：[des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NvjmwtsRf?project=global_1156)；[des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N7y6k0oGk?project=global_1156)
- 任务 caveat：Global node 来自 Oceanus `tree-node search --project-id 1156` 的表名 / 任务名匹配；Coral local Dorado task 只作为 regional mapping 摘要，未在本次补查中深挖 task code / outputs。

## 表机房信息

- 平台展示机房：Singapore / `sg`。
- DC / Zone：`zone` 分区已核到；具体枚举以分区和生产 SQL 为准。
- 副本 / 同步：已核到 Oceanus Global 同步 / 传输节点；具体同步方向需后续用 Dorado code / data outputs / DECC 继续确认。
- 同步表 / 传输表：任务名显示与本表跨机房同步 / 传输相关：`des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0`、`des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0`；source -> target 表和 storageRegion 待用 task outputs / DECC 补核。
- 同步 / 传输任务链接：[des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NvjmwtsRf?project=global_1156)；[des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N7y6k0oGk?project=global_1156)
- DECC 工单与链接：未核到。
- 同步 caveat：本次补充重点是 Global 开发入口和同步 / 传输 Global node；未读取任务代码、outputs 或 DECC 工单，因此不要把这些入口直接理解为完整同步链路。

## 上下游（1级）

- SQL 直接读表：[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、`ad_dim.dim_search_session_info_di_utc0`、`ad_dwa.dwa_search_session_ad_profile_di_utc0`、`ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`、`ad_dwi.dwi_overseas_search_adengine_request_log_hourly`
- 调度直接上游：本次未做 Dorado upstream/downstream 深挖；producer task 摘要见 raw 证据。
- 直接下游：
- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：table node 来源表；DataHub 展示名 `Search Traffic Metrics(Inner &Out Flow)`
- Lineage caveat：dataset model 能证明本表被消费层 dataset 读取；Dorado scheduler lineage 和跨区同步不在本次深挖范围内。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)：同属 Search Ads Traffic Metrics model 来源表；本表角色为 DWA / 事实或指标来源，对方用于同一消费模型的其他事实、维度或补充信息。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：消费本表作为 dataset model 来源。
- [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)

## 证据

- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑本表 Oceanus Global 主开发节点、同步 / 传输节点和未命中结论。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本表 metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。
- [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json)：结构化保存本次 31 张模型底表的 Coral / dataset model 取证摘要。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：支撑本表来自 DataHub Common dataset model。
