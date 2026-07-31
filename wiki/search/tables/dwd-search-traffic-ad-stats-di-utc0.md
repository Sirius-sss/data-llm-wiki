---
business: "search"
type: table
title: "ad_dwd.dwd_search_traffic_ad_stats_di_utc0"
created: "2026-07-29"
updated: "2026-07-29"
description: "搜索广告流量 DWD 明细表，按 search_id 粒度补齐广告、session、app 和广告维度，是 intent / ecom intent 广告指标分支的关键事实来源。"
owner: "xiangfeng.2025"
region: "sg, us-ttp, eu-ttp2"
data_layer: "DWD"
dorado_task_id: "F24baosl"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/F24baosl?project=global_1156"
status: "partial"
tags:
  - table
  - dwd
  - traffic
---

## Table: `ad_dwd.dwd_search_traffic_ad_stats_di_utc0`

## 表描述

`ad_dwd.dwd_search_traffic_ad_stats_di_utc0` 是搜索广告流量明细层表。Producer SQL 从广告 overture 明细、广告维表、session 维表、request log、app 维表和广告主维表读取，并写入 `p_date / zone` 分区；下游 DWA intent / ecom intent ad metrics 均以该表作为广告事实来源。

## 表粒度

- 粒度：以 `search_id` 为核心明细粒度，携带 ad / creative / campaign / advertiser / app / country / search tab / intent 相关维度和展示、点击、转化、成本等指标。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral metadata primary key、producer `304569580` SQL 和 Oceanus Global node `F24baosl`。

## 主键

- 主键 / 去重键：`search_id`。
- 常用 join key：`search_id`、`ad_id`、`app_code`、`p_date`、`zone`、`country_code`、`search_tab`。
- 唯一性 caveat：平台 primary key 声明为 `search_id`；本次未跑数据唯一性校验，按 producer SQL 明细口径理解。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：查询和下游聚合应至少带 `p_date`；跨区分析需显式处理 `zone`。
- 分区 caveat：latest partition 为 `p_date=20260727/zone=row`；`zone=row` 表示 Non-US，`zone=us` 表示 US，EU/US regional task 由 Oceanus region mapping 表达。

## 开发任务链接

- 优先入口：[dwd_search_traffic_ad_stats_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/F24baosl?project=global_1156)；Oceanus Global node（project `global_1156`）。
- Regional local task ids：Singapore=`304569580`，US-TTP=`102414538`，EU-TTP2=`100004303`。
- 任务 caveat：本页只读核到 Global node 的 region mapping 和 SG producer SQL；US / EU local code 未逐条展开。

## 表机房同步信息

- 平台展示机房：Singapore / US-TTP / EU-TTP2。
- DC / Zone：SG task 写 `p_date / zone` 分区；US / EU local task 由 Global node region mapping 返回。
- 副本 / 同步：未核到单独 DES-HDFS outbound / cross-region 汇聚任务；该表表现为多 region local producer。
- 同步表 / 传输表：不适用。
- 同步 / 传输任务链接：不适用。
- DECC 工单与链接：不适用；本次未发现该表自身的 DES-HDFS / DECC outbound 源机房设置。
- 同步 caveat：下游 DWA 表有 DES-HDFS / cross-region 汇聚任务，不能反推成本表自身也存在同类同步链路。

## 上下游（1级）

- SQL 直接读表：`ad_dwd.dwd_overseas_search_overture_detail_daily_utc0`（本次未单独落 exact 表页）、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)、[ad_dwi.dwi_overseas_search_adengine_request_log_hourly](/wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)。
- 调度直接上游：SG Global node dependencies 包含 request log hourly、app dim、session dim、search ad info 和 overseas ad 等任务；详见 raw 证据。
- 直接下游：[ad_dwa.dwa_search_traffic_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)。
- Lineage caveat：`ad_dwd.dwd_overseas_search_overture_detail_daily_utc0` 这张 exact 上游表尚未在本次递归落页；现有 `dwd-overseas-search-stats-hourly.md` 只是相关同源广告日志页，不等价替代。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)：本表是 DWD 明细事实来源；DWA 表是更面向消费层的搜索广告统计聚合 / 视图上游。

## 相关页面

- [Search Intent Dataset New SG pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md)：本表支撑 intent 广告指标分支。
- [Search Ecom Intent Traffic Dataset pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md)：本表支撑 ecom intent 广告指标分支。
- [TTSA Vertical Traffic Dataset pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md)：本表间接支撑 vertical ad view 分支。

## 证据

- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本表 metadata、Global node、region mapping、producer SQL 直接读表和下游关系。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本表在 intent / ecom intent pipeline 中的上游位置。
