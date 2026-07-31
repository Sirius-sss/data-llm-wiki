---
business: "search"
type: table
title: "ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0"
created: "2026-07-29"
updated: "2026-07-29"
description: "Search Intent 用户侧 DWA 指标表，按 session intent、doc summary 和 ecom metrics 聚合 PV、UV、内容展现和电商行为指标。"
owner: "liuhaotian.leeyx"
region: "sg, us-ttp, eu-ttp2"
data_layer: "DWA"
dorado_task_id: "b7c7Khlf"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/b7c7Khlf?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - intent
---

## Table: `ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0`

## 表描述

`ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0` 是 Search Intent Analysis 的用户侧聚合表。SG producer 读取 session 维表、TT Search doc 粒度 DWM 和 search ecom DWD metrics，按 intent / app / country / search tab 聚合 `search_pv`、`detection_uv`、content show、GMV / order 等指标。

## 表粒度

- 粒度：`country_code`、`search_tab`、`is_active_search`、`app_code`、`label_level1/2/3`、`ecom_intent_cate`、brand / category / local service 等维度的天级聚合。
- 时间粒度：daily / UTC0。
- 粒度证据：producer `304620061` group by、Coral 分区信息和 pipeline raw。

## 主键

- 主键 / 去重键：未显式声明；按 producer SQL `GROUP BY` 维度组合理解。
- 常用 join key：`date`、`zone`、`country_code`、`search_tab`、`is_active_search`、`app_code`、intent / category 维度。
- 唯一性 caveat：该表分区字段为 `date` 而不是 `p_date`；和同 pipeline 其他表 join 时需注意字段名差异。

## 分区

- 分区字段：`date`、`zone`。
- 必带过滤：查询必须带 `date`；跨区分析必须明确 `zone`。
- 分区 caveat：latest partition 为 `date=20260727/zone=row`；SG producer 对 `zone=row` 使用 `1001` masking 处理 `detection_uv`，并在 `HAVING` 中进行 UV threshold 过滤。

## 开发任务链接

- 优先入口：[dwa_search_traffic_intent_user_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/b7c7Khlf?project=global_1156)；Oceanus Global node（project `global_1156`）。
- Regional local task ids：Singapore=`304620061`，US-TTP=`102427712`，EU-TTP2=`100004394`；DES-HDFS outbound local tasks：US=`304571325` / Global `Naw7vjjGf`，EU=`304571389` / Global `Nkn9waR1d`；另核到 `distcp_va_to_sg` local task `305813006`。
- 任务 caveat：主 hsql、DES-HDFS outbound 和 distcp 不是同一类任务；本页只沉淀它们对表读写边界的影响。

## 表机房同步信息

- 平台展示机房：Singapore / US-TTP / EU-TTP2。
- DC / Zone：SG target table 写 `date / zone` 动态分区；US 分支写 `zone=us`，EU 分支写 `zone=eu`。
- 副本 / 同步：DES-HDFS outbound / global_hsql；US node [des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_intent_user_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naw7vjjGf?project=global_1156)，EU node [des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_intent_user_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nkn9waR1d?project=global_1156)。
- 同步表 / 传输表：task code 从 `US.ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0` / `EU2.ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0` 汇入 SG 目标表；sourceRegionInfos 的 DECC data id 对应共享源设置表。
- 同步 / 传输任务链接：[US outbound](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naw7vjjGf?project=global_1156)、[EU outbound](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nkn9waR1d?project=global_1156)。
- DECC 工单与链接：sourceRegionInfos 核到 US-TTP `DES-HDFS Database=7008798765637370159`、`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`、[DECC data 7569191967385534732](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569191967385534732)；EU-TTP2 `DES-HDFS Database=7224003337207841030`、`DES-HDFS Hive Table=dwa_search_traffic_overall_metrics_di_utc0`、[DECC data 7569204888463245580](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569204888463245580)。
- 同步 caveat：`dorado decc datas` 在相同 endpoint 下也能查到目标表同名 data id（US `7369221737466216709`、EU `7369343069474537734`），但最终 DECC 表名以 sourceRegionInfos 返回的 source data id 为准。

## 上下游（1级）

- SQL 直接读表：[ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)、[dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md)、[ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md)。
- 调度直接上游：SG Global node dependencies 为 `304571239`、`304481002`、`304585672`。
- 直接下游：[ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md)。
- Lineage caveat：doc summary 表的更上游 Search BP 链路本次未继续递归补页；详见 doc summary 表页 caveat。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md)：本表保留完整 intent / category 维度；ecom intent user metrics 聚焦电商意图维度和 `search_new_source` 相关聚合。

## 相关页面

- [Search Intent Dataset New SG pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md)：本表是 user metrics 分支。
- [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md)：消费本表并和 ad metrics 分支合并。

## 证据

- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本表 metadata、producer、Global node、同步和 DECC source setting caveat。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本表在 Search Intent pipeline 中的位置。
