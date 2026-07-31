---
business: "search"
type: table
title: "ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0"
created: "2026-07-29"
updated: "2026-07-29"
description: "Search Ecom Intent 用户侧 DWA 指标表，基于 session、doc summary 和 ecom DWD metrics 聚合电商意图下的 PV、UV、内容展现、GMV 与订单指标。"
owner: "xiangfeng.2025"
region: "sg, us-ttp, eu-ttp2"
data_layer: "DWA"
dorado_task_id: "Nmu5mGuia"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nmu5mGuia?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - ecom-intent
---

## Table: `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0`

## 表描述

`ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0` 是 Search Ecom Intent Analysis 的用户侧聚合表。SG producer 读取 session 维表、TT Search doc 粒度 DWM 和 search ecom DWD metrics，聚合搜索 PV、UV、电商内容曝光、GMV、订单数、PAC / goods collect 等电商意图指标。

## 表粒度

- 粒度：`country_code`、`search_tab`、`is_active_search`、`app_code`、`ecom_intent_cate`、`has_brand_intent`、`search_new_source` 等维度的天级聚合。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral primary key、producer `304585845` SQL 和 pipeline raw。

## 主键

- 主键 / 去重键：`country_code,search_tab,is_active_search,app_code,ecom_intent_cate,has_brand_intent`。
- 常用 join key：`p_date`、`zone`、`country_code`、`search_tab`、`is_active_search`、`app_code`、`ecom_intent_cate`、`has_brand_intent`。
- 唯一性 caveat：producer SQL 基于 `search_id` join 后再聚合；不同电商内容形态的指标可能来自 doc summary 和 ecom metrics 两条输入，不应单独按某一输入表理解口径。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：查询必须带 `p_date`；跨区分析必须明确 `zone`。
- 分区 caveat：latest partition 为 `p_date=20260727/zone=us`；SG main output 为 `zone=row`，cross-region 汇入 US / EU 分区。

## 开发任务链接

- 优先入口：[dwa_search_traffic_ecom_intent_user_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nmu5mGuia?project=global_1156)；Oceanus Global node（project `global_1156`）。
- Regional local task ids：Singapore=`304585845`，US-TTP=`102676005`，EU-TTP2=`100034312`；cross-region local task `304585913` / Global `Nyn88777a`。
- 任务 caveat：主 hsql 负责 SG row 分区，cross-region node 将 US / EU 同名表汇入 SG 目标表。

## 表机房同步信息

- 平台展示机房：Singapore / US-TTP / EU-TTP2。
- DC / Zone：SG main output `p_date=${date}, zone=row`；cross-region output `p_date=${dynamic}, zone=${dynamic}`。
- 副本 / 同步：cross-region global_hsql；[dwa_search_traffic_ecom_intent_user_metrics_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nyn88777a?project=global_1156) 从 `US` / `EU2` 同名表汇入 SG。
- 同步表 / 传输表：`US.ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0`、`EU2.ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0` -> SG `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0`。
- 同步 / 传输任务链接：[cross-region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nyn88777a?project=global_1156)。
- DECC 工单与链接：sourceRegionInfos 核到 US-TTP `DES-HDFS Database=7008798765637370159`、`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`、[DECC data 7569191967385534732](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569191967385534732)；EU-TTP2 `DES-HDFS Database=7224003337207841030`、`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`、[DECC data 7569204888463245580](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569204888463245580)。
- 同步 caveat：`dorado decc datas` 在相同 endpoint 下能查到目标同名表 data id（US `7483494123790500151`、EU `7483494123790696759`），但 sourceRegionInfos 的 source data id 指向 `dwa_search_traffic_overall_metrics_di_utc0`，所以最终 DECC 口径按源机房设置写。

## 上下游（1级）

- SQL 直接读表：[ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)、[dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md)、[ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md)。
- 调度直接上游：SG Global node dependencies 为 `304585672`、`304481002`、`304571239`；cross-region task dependency 包含 SG main task 和 US / EU outer tasks。
- 直接下游：[ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)。
- Lineage caveat：doc summary 表的更上游 Search BP 链路本次未继续递归补页；详见 doc summary 表页 caveat。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-intent-user-metrics-di-utc0.md)：本表面向电商意图分析，电商内容 / GMV / PAC / goods collect 相关指标更集中，消费下游是 ecom intent DM 表。

## 相关页面

- [Search Ecom Intent Traffic Dataset pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md)：本表是 user metrics 分支。
- [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)：消费本表并和 ad metrics 分支合并。

## 证据

- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本表 metadata、producer、Global node、cross-region 和 DECC source setting caveat。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本表在 Search Ecom Intent pipeline 中的位置。
