---
business: "search"
type: table
title: "ad_dwa.dwa_search_traffic_ad_metrics_di_utc0"
created: "2026-07-29"
updated: "2026-07-29"
description: "Search Intent 广告侧 DWA 指标表，按国家、search tab、app、intent 标签等维度聚合广告展示、点击、转化、成本和 GMV。"
owner: "liuhaotian.leeyx"
region: "sg, us-ttp, eu-ttp2"
data_layer: "DWA"
dorado_task_id: "fvkBU5QZ"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/fvkBU5QZ?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - intent
---

## Table: `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0`

## 表描述

`ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` 是 Search Intent Analysis 的广告侧聚合表。SG producer 从 [ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md) 读取，按 intent / app / country / search tab 等维度聚合广告投放指标，并与 user metrics 分支一起进入 DM 消费表。

## 表粒度

- 粒度：`country_code`、`search_tab`、`is_active_search`、`app_code`、`label_level1/2/3`、`ecom_intent_cate`、`has_brand_intent`、类目字段等维度的天级聚合。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral primary key、producer `304620065` SQL 和 DataHub pipeline raw。

## 主键

- 主键 / 去重键：`country_code,search_tab,is_active_search,app_code,label_level1,label_level2,label_level3,ecom_intent_cate,has_brand_intent,lvl1_cate_name,lvl2_cate_name,lvl3_cate_name`。
- 常用 join key：`p_date`、`zone`、`country_code`、`search_tab`、`is_active_search`、`app_code`、intent / category 维度。
- 唯一性 caveat：SG producer 还会按部分指标条件过滤 `detection_uv`；跨区汇入时注意不同 zone 的 UV masking / threshold 语义。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：查询必须带 `p_date`；跨区分析必须明确 `zone`。
- 分区 caveat：latest partition 为 `p_date=20260727/zone=eu`；`row/us/eu` 分区来自 SG 主产出和 DES-HDFS / regional 分支。

## 开发任务链接

- 优先入口：[dwa_search_traffic_ad_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/fvkBU5QZ?project=global_1156)；Oceanus Global node（project `global_1156`）。
- Regional local task ids：Singapore=`304620065`，US-TTP=`102447228`，EU-TTP2=`100006756`；DES-HDFS outbound local tasks：US=`304570752` / Global `NHmiH1319`，EU=`304570664` / Global `Nw25afx4n`。
- 任务 caveat：主 hsql 与 DES-HDFS outbound 是不同角色；主 hsql 负责 SG 聚合，outbound 负责把 US / EU 源分区汇入 SG 目标表。

## 表机房同步信息

- 平台展示机房：Singapore / US-TTP / EU-TTP2。
- DC / Zone：SG target table 写 `p_date / zone` 动态分区；US 分支写 `zone=us`，EU 分支写 `zone=eu`。
- 副本 / 同步：DES-HDFS outbound / global_hsql；US node [des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_ad_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NHmiH1319?project=global_1156)，EU node [des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_ad_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nw25afx4n?project=global_1156)。
- 同步表 / 传输表：task code 从 `US.ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` / `EU2.ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` 汇入 SG `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0`；sourceRegionInfos 的 DECC data id 对应共享源设置表，见下一行 caveat。
- 同步 / 传输任务链接：[US outbound](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NHmiH1319?project=global_1156)、[EU outbound](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nw25afx4n?project=global_1156)。
- DECC 工单与链接：sourceRegionInfos 核到 US-TTP `DES-HDFS Database=7008798765637370159`、`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`、[DECC data 7569191967385534732](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569191967385534732)；EU-TTP2 `DES-HDFS Database=7224003337207841030`、`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`、[DECC data 7569204888463245580](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569204888463245580)。
- 同步 caveat：`dorado decc datas` 在相同 endpoint 下也能查到目标表同名 data id（US `7382792781858799877`、EU `7382820507143471366`），但它不是本次 sourceRegionInfos 返回的 source data id；最终页按源机房设置口径写 DECC。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md)。
- 调度直接上游：SG Global node dependency 为 `304569580`；US / EU regional nodes 依赖各自 region 的 `dwd_search_traffic_ad_stats_di_utc0`。
- 直接下游：[ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md)。
- Lineage caveat：US / EU 同名源表的本地生产 SQL 未在本次逐条展开；跨区同步明细以 sourceRegionInfos 和 data outputs 为准。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md)：本表是完整 intent 维度广告指标；ecom intent ad metrics 更聚焦电商意图维度，主键更窄。

## 相关页面

- [Search Intent Dataset New SG pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md)：本表是 ad metrics 分支。
- [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md)：消费本表并和 user metrics 分支合并。

## 证据

- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本表 metadata、producer、Global node、同步和 DECC source setting caveat。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本表在 Search Intent pipeline 中的位置。
