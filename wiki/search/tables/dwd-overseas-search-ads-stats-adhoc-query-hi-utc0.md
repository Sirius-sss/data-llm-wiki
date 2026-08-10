---
business: search
type: table
title: "ad_dwd.dwd_overseas_search_ads_stats_adhoc_query_hi_utc0"
created: "2026-08-04"
updated: "2026-08-04"
description: "海外 Search Ads 投放 DWD 小时级 adhoc 宽表，透传通用 adengine stats 字段并展开 search external_json 字段，适合 debug 和明细追查，不替代语义层口径。"
owner: "gezhipeng"
region: "sg, va"
data_layer: "DWD"
dorado_task_id: "ZKYQ6Yck"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ZKYQ6Yck?project=global_1156"
status: "partial"
tags:
  - table
  - "dwd"
  - search-ads
  - adhoc
---

## Table: `ad_dwd.dwd_overseas_search_ads_stats_adhoc_query_hi_utc0`

## 表描述

这是海外 Search Ads 投放小时级 DWD 宽表。平台 alias 明确写作“搜索投放小时表(有external_json,专门adhoc场景查询)”，生产 SQL 从 `ad_dwd.dwd_overseas_adengine_stats_hourly_view` 读取通用广告 stats 字段，并用 Search 广告位过滤条件保留 Search 流量：`orit = 10000531` 或 `rit` 命中 `ad_dim.dim_overseas_search_placement_rit_df_utc0`。

它会把 `external_json` 中的 Search 专属字段展开成列，例如 `search_id`、`query`、`search_tab`、`search_new_source`、`predict_relevance`、`recall_relevance`、`search_recall_type`、`bid_word_recall_type`、`bid_word_id`、`is_brand_word`、`is_onsite`、`show_time` 等；同时保留大量通用投放统计字段，例如 `send_count`、`show_count`、`click_count`、`convert_count`、`cost`、`dollar_cost`、`log_extra`、`external_json`。

因此 DataPi / dataset 上能看到的 Search Ads 字段，在这张物理表里经常也能找到：它们通常来自同一套 adengine stats 底层 schema，或来自本表已经展开的 `external_json` Search keys。使用上可以把它当作 adhoc/debug/detail tracing 表，但最终指标口径、看板答数和稳定消费应优先走 DataPi/Aeolus 语义层 dataset 或 Search DM/DWA canonical 表。

## 表粒度

- 粒度：预期为 Search Ads 投放事件 / 请求侧小时明细宽表；Catalog primary key metadata 为 `req_id`，但本次未跑唯一性校验。
- 时间粒度：hourly。
- 粒度证据：DDL comment、分区字段 `p_date/hour/zone`、producer SQL 的 `INSERT OVERWRITE ... PARTITION(p_date='${date}', hour='${hour}', zone='{{zone}}')`。

## 主键

- 主键 / 去重键：`req_id`。
- 常用 join key：`req_id`、`creative_id`、`ad_id`、`campaign_id`、`advertiser_id`、`rit`、`orit`、`search_id`。
- 唯一性 caveat：`req_id` 是 Catalog metadata 主键，不代表所有分析场景下单行唯一；广告事件粒度还会受到 `label`、`ad_label`、`creative_id`、`event_type`、`hour` 等字段影响，消费前建议按目标场景做去重或聚合校验。

## 分区

- 分区字段：`p_date`、`hour`、`zone`。
- 必带过滤：查询必须带 `p_date`、`hour`、`zone`；大表场景还应叠加 `ad_label` / `label`、`rit` / `orit`、`ad_id`、`creative_id`、`campaign_id`、`advertiser_id`、`req_id` 或 `search_id` 等业务过滤。
- 分区 caveat：DDL 中 `zone` comment 为 `row means Non-US, us means US`；本次 SG latest partition 证据主要落在 `zone=row`。表行数和分区数很大，Hive rows 返回 `totalRows=959961698572`、`partitionCount=1073`，不建议无约束扫表。

## 开发任务链接

- 优先入口：[dwd_overseas_search_ads_stats_adhoc_query_hi_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ZKYQ6Yck?project=global_1156)；Oceanus Global node（project `1156`）。
- Regional local task ids：Singapore=`304282571`，US-TTP=`102480810`，EU-TTP2=`100014111`。
- 任务 caveat：local Dorado projectId 为 `150000021`，不要与 Oceanus Global project `1156` 混用；本页生产 SQL 取自 Singapore local task `304282571`。

## 表机房同步信息

- 平台展示机房：Singapore / US-TTP / EU-TTP2；另核到 Singapore -> US-East / VA replica_sync。
- DC / Zone：主表 Hive region `sg`；分区字段 `zone` 用于区分 `row` / `us` 语义；replica output storageRegion=`va`。
- 副本 / 同步：主表 Hive 属性为 `PRIMARY`；副本同步任务为 `replica_sync`，从 Singapore primary 复制到 VA。
- 同步表 / 传输表：`ad_dwd.dwd_overseas_search_ads_stats_adhoc_query_hi_utc0(p_date=${date}, hour=${hour})` from primary -> VA，output 分区包含 `zone=${dynamic}`。
- 同步 / 传输任务链接：[rtsync_va2sg_ad_dwd_dwd_overseas_search_ads_stats_adhoc_query_hi_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NjL0vv514?project=global_1156)。
- DECC 工单与链接：不适用；本次核到的是 `replica_sync` 形态，Oceanus node 未暴露 DES-HDFS sourceRegionInfos，不按 DECC outbound 工单处理。
- 同步 caveat：主 producer Global node 与 replica_sync Global node 不同；主 producer 是 `ZKYQ6Yck`，复制任务是 `NjL0vv514`。

## 上下游（1级）

- SQL 直接读表：`ad_dwd.dwd_overseas_adengine_stats_hourly_view`、`ad_dim.dim_overseas_search_placement_rit_df_utc0`。
- 调度直接上游：`303269326` `dwd_overseas_adengine_stats_hourly_view`（hourly，owner `zhangyijia.97`）、`303301915` `distcp_va_to_sg_dim_overseas_search_placement_rit_df_utc0`（daily，owner `gezhipeng`）。
- 直接下游：`304510954` `rtsync_va2sg_ad_dwd_dwd_overseas_search_ads_stats_adhoc_query_hi_utc0_sg_to_va`、`304620093` `dm_search_delivery_retrevial_efficienct_di_utc0`、`304282910` `closed_loop_spu_posterior`、`304321269` `aid_cid_posterior_data`、`304507623` `gen_lc_raw_data_daily`、`307074523` `search_funnel_whitebox_cc`、`307121433` `search_relevance_with_search_intent`。
- Lineage caveat：Dorado 一跳下游返回 `downstream_count=61`，下游包含大量 PSA / CID / query analysis / creative delivery 类 adhoc 或分析任务；本页只列代表性直接下游，完整列表以 Dorado lineage 为准。

## 相近表差异

- 相比 [ad_dwd.dwd_overseas_search_stats_hourly](/wiki/search/tables/dwd-overseas-search-stats-hourly.md)：本表明确是带 `external_json` 的 Search Ads adhoc query 表，字段面更宽，适合临时追查；`dwd_overseas_search_stats_hourly` 是 Search Ads stats 小时明细的已有链路页。
- 相比 [ad_dwa.dwa_search_delivery_adengine_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md)：本表是 DWD 小时级明细 / adhoc 表，后者是 DWA 天级交付统计聚合层，更适合稳定口径消费。
- 相比 [ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)：本表不承担 DM 日级对外语义口径，只用于明细追查和实验 / query analysis 类任务。

## 相关页面

- [Search Adengine Stats SG](/wiki/search/datasets/search-adengine-stats-sg.md)：Search Ads adengine 统计语义层 dataset，最终答数优先参考该类 dataset 口径。
- [TTSA Delivery Debug By Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)：debug 类消费场景，可与本表的 adhoc 使用边界互相参照。
- [ad_dwd.dwd_overseas_search_stats_hourly](/wiki/search/tables/dwd-overseas-search-stats-hourly.md)：同属 Search Ads 小时级 stats 相关表。

## 证据

- [dwd-overseas-search-ads-stats-adhoc-query-hi-utc0-ingest-2026-08-04.md](/raw/references/dwd-overseas-search-ads-stats-adhoc-query-hi-utc0-ingest-2026-08-04.md)：支撑表 metadata、DDL、producer SQL、Global / local task mapping、一跳上下游、replica_sync 和使用边界结论。

