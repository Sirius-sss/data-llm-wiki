---
business: "search"
type: table
title: "ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0"
created: "2026-07-29"
updated: "2026-07-29"
description: "Search Ecom Intent 广告侧 DWA 指标表，按电商意图、国家、search tab 和 app 聚合广告展示、点击、转化、成本和 GMV。"
owner: "gezhipeng"
region: "sg, us-ttp, eu-ttp2"
data_layer: "DWA"
dorado_task_id: "Na7L0x7dQ"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Na7L0x7dQ?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - ecom-intent
---

## Table: `ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0`

## 表描述

`ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0` 是 Search Ecom Intent Analysis 的广告侧聚合表。SG producer 从 [ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md) 读取，并按 ecom intent、search source、app、country 和 active search 维度聚合广告指标。

## 表粒度

- 粒度：`country_code`、`search_tab`、`is_active_search`、`app_code`、`ecom_intent_cate`、`has_brand_intent`、`search_new_source` 等维度的天级聚合。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral primary key、producer `304618331` SQL 和 pipeline raw。

## 主键

- 主键 / 去重键：`country_code,search_tab,is_active_search,app_code,ecom_intent_cate,has_brand_intent`。
- 常用 join key：`p_date`、`zone`、`country_code`、`search_tab`、`is_active_search`、`app_code`、`ecom_intent_cate`、`has_brand_intent`。
- 唯一性 caveat：producer SQL 还包含 `search_new_source` 折叠逻辑；实际消费 join key 以 dataset / DM 表 SQL 为准。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：查询必须带 `p_date`；跨区分析必须明确 `zone`。
- 分区 caveat：latest partition 为 `p_date=20260727/zone=us`；SG 主任务产出 `zone=row`，cross-region 任务汇入 US / EU 分区。

## 开发任务链接

- 优先入口：[dwa_search_traffic_ecom_intent_ad_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Na7L0x7dQ?project=global_1156)；Oceanus Global node（project `global_1156`）。
- Regional local task ids：Singapore=`304618331`，US-TTP=`102676063`，EU-TTP2=`100034315`；cross-region local task `304618594` / Global `Nfww0Lx54`。
- 任务 caveat：主 hsql 负责 SG row 分区，cross-region node 将 US / EU 同名表汇入 SG 目标表。

## 表机房同步信息

- 平台展示机房：Singapore / US-TTP / EU-TTP2。
- DC / Zone：SG main output `p_date=${date}, zone=row`；cross-region output `p_date=${dynamic}, zone=${dynamic}`。
- 副本 / 同步：cross-region global_hsql；[dwa_search_traffic_ecom_intent_ad_metrics_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nfww0Lx54?project=global_1156) 从 `US` / `EU2` 同名表汇入 SG。
- 同步表 / 传输表：`US.ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0`、`EU2.ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0` -> SG `ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0`。
- 同步 / 传输任务链接：[cross-region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nfww0Lx54?project=global_1156)。
- DECC 工单与链接：sourceRegionInfos 核到 US-TTP `DES-HDFS Database=7008798765637370159`、`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`、[DECC data 7569191967385534732](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569191967385534732)；EU-TTP2 `DES-HDFS Database=7224003337207841030`、`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`、[DECC data 7569204888463245580](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569204888463245580)。
- 同步 caveat：`dorado decc datas` 在相同 endpoint 下能查到目标同名表 data id（US `7483494524648702213`、EU `7483498282980262149`），但 sourceRegionInfos 的 source data id 指向 `dwa_search_traffic_overall_metrics_di_utc0`，所以最终 DECC 口径按源机房设置写。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md)。
- 调度直接上游：SG Global node dependency 为 `304569580`；cross-region task dependency 为 SG main task `304618331`，并依赖 US / EU outer tasks。
- 直接下游：[ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)。
- Lineage caveat：US / EU 同名源表的本地生产 SQL未在本次逐条展开；本页只写已核到的 Global region mapping 和 cross-region source setting。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-metrics-di-utc0.md)：本表面向电商意图分析，主键和聚合维度更聚焦 `ecom_intent_cate` / `has_brand_intent` / `search_new_source`。

## 相关页面

- [Search Ecom Intent Traffic Dataset pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md)：本表是 ad metrics 分支。
- [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)：消费本表并和 user metrics 分支合并。

## 证据

- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本表 metadata、producer、Global node、cross-region 和 DECC source setting caveat。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本表在 Search Ecom Intent pipeline 中的位置。
