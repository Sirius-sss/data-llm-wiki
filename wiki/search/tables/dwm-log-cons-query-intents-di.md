---
business: search
type: table
title: "dw_ies_search.dwm_log_cons_query_intents_di"
created: "2026-07-14"
description: "Search intent source table that currently publishes the bool ecom/local-service intent fields used by this requirement."
owner: "sunmingyuan.1"
dorado_task_id: "NeGn6Qw89"
dorado_project_id: "1396"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NeGn6Qw89?project=global_1396"
tags:
  - table
  - source-of-truth
  - intent
---

# Table: `dw_ies_search.dwm_log_cons_query_intents_di`

## 这张表回答什么问题

当你要确认“`is_ecom_intent` / `is_local_service_intent` / `is_local_service_poi_strong_intent` 到底从哪来，以及这几个字段的源头口径是什么”时，先看这页。

## 开发入口

- 优先入口：`Oceanus Global`
- Global node uid：`NeGn6Qw89`
- Project：`global_1396`
- Regional local task ids：`Singapore=304480955`, `US-TTP=102585452`, `US-EastRed=600301610`
- 链接：`https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NeGn6Qw89?project=global_1396`

## 行粒度

- 粒度：预期是一行一个 `search_id` 在一个 `date` 分区下的 intent 画像。
- 时间粒度：`daily`
- 为什么这件事重要：这张表是 session/search 粒度的 intent 事实表，不是 adgap 聚合表；拿它直接解释 adgap 分布会错层。

## 关键列 / Join Keys

- 分区：`date`
- 主键族：`search_id`
- 常用 join key：`search_id`
- 这次需求最关键的字段：`is_ecom_intent`, `is_local_service_intent`, `is_local_service_poi_strong_intent`, `query_intent_v2`, `local_service_intent`

## Data Layer

`DWM`

## Entry Condition

- 至少带：`date = '${date}'`
- 不要忽略：这张表分区字段叫 `date`，不是下游常见的 `p_date`
- 使用前先确认：是否要区分 `is_local_service_intent` 和更窄的 `is_local_service_poi_strong_intent`

## 已验证发布状态

- 已发布 DDL中明确存在：`is_ecom_intent`
- 已发布 DDL中明确存在：`is_local_service_intent`
- 已发布 DDL中明确存在：`is_local_service_poi_strong_intent`
- 当前结论：这张表是本次需求里两个 bool intent 维度的 source of truth

## 上下游 Lineage

- 直接上游：`dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`, `dw_ies_search.dim_mt_tiktok_search_session_info_di`
- 直接下游：`ad_dim.dim_search_session_info_di_utc0`, `ad_dwa.dwa_search_traffic_adgap_di_utc0`（draft SQL 直接 join）
- 当前角色：提供 bool intent 维度与 local-service 细分口径

## 最容易 silent wrong 的地方

- `is_local_service_poi_strong_intent` 比 `is_local_service_intent` 更窄，额外受 `app_id` / `region` 条件限制。
- 这张表是 intent 真值层，不是 adgap 聚合层；不要直接把它当成看板底表。
- 分区字段叫 `date`，和下游 `p_date` / `zone` 分区体系不同。

## 和相近表的区别

- 相比 [ad_dim.dim_search_session_info_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dim-search-session-info-di-utc0.md)：这张表是 bool intent 源头口径；`dim_search_session_info_di_utc0` 是下游 convenience dimension。
- 相比 [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)：这张表仍是 session/search 粒度，不包含 adgap 聚合结果。

## 相关页面

- [ad_dim.dim_search_session_info_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dim-search-session-info-di-utc0.md)
- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- [Search Adgap Intent Lineage](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/search-adgap-intent-lineage.md)

## Evidence

- [dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql)
- [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md)
- [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md)
