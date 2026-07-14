---
type: table
title: ad_dwa.dwa_search_traffic_adgap_di_utc0
created: 2026-07-10
description: 搜索广告 adgap 分析使用的 DWA 基表，混合承载 adgap 分布与 start position 分布，并已接入电商意图类目字段。
dorado_task_id: zkWTwT3r
dorado_project_id: 1156
dorado_task_url: https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156
regional_task_ids:
  - US-TTP:102340121
  - EU-TTP2:100016846
  - Singapore:304619927
tags:
  - table
  - adgap
  - aeolus
  - search-ads
---

# Table: `ad_dwa.dwa_search_traffic_adgap_di_utc0`

## 这张表回答什么问题

当你要确认 adgap / start position 分析当前到底依赖哪张聚合表，以及这张表能不能安全下钻时，先看这页。

## 行粒度

这不是 PV 明细表，而是**按展示位置桶聚合后的日表**。

从当前生产 SQL 看，表内至少混合了两类记录：

- adgap 分布记录：按 `search_tab + search_new_source + country_code + rit + g_pos + adgap + tag + ecom_intent_cate + p_date + zone` 聚合
- start position 分布记录：按 `search_tab + search_new_source + country_code + rit + start_position + 各内容卡起始位置 + tag + ecom_intent_cate + p_date + zone` 聚合

最重要的事实是：**它已经不是单个 PV 一行**，因此不能直接从这张表还原“每个 PV 的最小 gap”。

## 关键列 / Join Keys

- 分区：`p_date`, `zone`
- 分析主键族：`search_tab`, `search_new_source`, `country_code`, `rit`, `tag`
- adgap 分支关键列：`g_pos`, `adgap`
- start position 分支关键列：`start_position`, `product_card_start_position`, `video_start_position`, `live_start_position`, `shop_card_start_position`
- 意图相关列：`ecom_intent_cate`

## Data Layer

`DWA`

## Entry Condition

- 取数时至少显式带 `p_date`
- 不要忽略 `zone`
- 当前生产 SQL 只保留 `label = 'show'` 的流量
- 对 `us/eu` 分区，当前生产逻辑还额外要求 `detection_uv > 1000`

## 开发入口

- Oceanus global node uid: `zkWTwT3r`
- Oceanus global project id: `1156`
- 开发链接：[dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156)
- Regional local tasks: `US-TTP=102340121`, `EU-TTP2=100016846`, `Singapore=304619927`
- Raw import evidence: [raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md)

## 上下游 Lineage

- 开发主入口：Oceanus global node `zkWTwT3r` `dwa_search_traffic_adgap_di_utc0`
- 当前 Singapore local task：`304619927`
- 当前直接上游事实表：`ad_dwd.dwd_overseas_search_stats_hourly`
- 当前直接上游维表：`ad_dim.dim_search_session_info_di_utc0`, `ad_dim.dim_overseas_ad`
- 下游数据集：Aeolus `1292403` `TTSA Adgap&Start Position`

证据：

- [raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md)
- [raw/datasets/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/datasets/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md)

## 最容易 silent wrong 的地方

- 这张表把 `adgap` 和 `start_position` 两种分析模式写在同一张表里。没有先区分模式就聚合，结果会混。
- 表里的 `search_pv` 是**按桶聚合后的去重 PV 数**，不是“每个 PV 的最小 gap”结果。
- 当前现网证据只显示 `ecom_intent_cate`，没有显示 life-service intent 字段。不要把“计划新增”误当成“表里已经有”。
- `ecom_intent_cate` 当前是类目字段，不是现成的布尔字段“是否电商意图”。布尔映射需要额外确认现网口径。

## 和相近表的区别

- 相比 `ad_dwd.dwd_overseas_search_stats_hourly`，这张表已经做过 adgap / start position 聚合，适合看板直接消费，但不适合做 PV 粒度重算。
- 如果目标是实现 PV 级 `MinGap` 分布，应优先回到更细的上游表重算，而不是试图从本表反推。
