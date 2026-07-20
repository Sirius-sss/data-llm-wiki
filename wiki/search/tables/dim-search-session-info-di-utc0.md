---
business: search
type: table
title: "ad_dim.dim_search_session_info_di_utc0"
created: "2026-07-14"
description: "Session-level convenience dimension for search analysis; published schema already includes local-service intent fields but not bool ecom intent."
owner: "liuhaotian.leeyx"
dorado_task_id: "xe0CbL2C"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156"
tags:
  - table
  - dimension
  - session
---

# Table: `ad_dim.dim_search_session_info_di_utc0`

## 这张表回答什么问题

当你要确认“search session 画像维表里目前到底有什么 intent 字段，能不能直接拿来给 adgap 需求做筛选”时，先看这页。

## 开发入口

- 优先入口：`Oceanus Global`
- Global node uid：`xe0CbL2C`
- Project：`global_1156`
- Regional local task ids：`Singapore=304571239`, `US-TTP=102418830`, `EU-TTP2=100003842`
- 链接：`https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156`

## 行粒度

- 粒度：预期是一行一个 `search_id` 在一个 `p_date + zone` 分区下的 session 画像。
- 时间粒度：`daily`
- 为什么这件事重要：它是维表，不是 adgap 聚合表；适合补 session 画像，不适合直接拿来解释 bucket 级 adgap 指标。

## 关键列 / Join Keys

- 分区：`p_date`, `zone`
- 主键族：`search_id`
- 常用 join key：`search_id`
- 这次需求最关键的已发布字段：`ecom_intent_cate`, `is_local_service_intent`, `is_local_service_poi_strong_intent`

## Data Layer

`DIM`

## Entry Condition

- 至少带：`p_date = '${date}'` 与 `zone`
- 不要忽略：`zone` 口径直接影响是否命中正确分区
- 使用前先确认：你要的是 `ecom_intent_cate` 还是 bool `is_ecom_intent`

## 已验证发布状态

- 已发布 DDL中明确存在：`ecom_intent_cate`
- 已发布 DDL中明确存在：`is_local_service_intent`
- 已发布 DDL中明确存在：`is_local_service_poi_strong_intent`
- 已发布 DDL中**没有**：`is_ecom_intent`
- 当前 Oceanus draft SQL 也没有把 `is_ecom_intent` materialize 进这张表；它仍然只保留 `ecom_intent_cate` 和 local-service 相关字段

## 上下游 Lineage

- 直接上游：`dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`, `dw_ies_search.dim_mt_tiktok_search_session_info_di`, `ecom.dwm_flw_search_query_category_info_di`, `dw_ies_search.dwm_log_cons_query_intents_di`
- 直接下游：`ad_dwa.dwa_search_traffic_adgap_di_utc0`（当前只拿 `ecom_intent_cate`）
- 当前角色：为下游提供 session 粒度画像与类目/部分 intent 字段

## 最容易 silent wrong 的地方

- 不要把 `ecom_intent_cate` 当成 bool `is_ecom_intent`。
- 这张表的已发布 schema 里没有 `is_ecom_intent`；如果开发直接依赖这个字段会踩空。
- `is_local_service_poi_strong_intent` 比 `is_local_service_intent` 更窄。

## 和相近表的区别

- 相比 [dw_ies_search.dwm_log_cons_query_intents_di](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwm-log-cons-query-intents-di.md)：这张表是下游 convenience dimension，不是 bool ecom intent 的 source of truth。
- 相比 [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)：这张表不做 adgap 聚合，也不代表最终看板消费层。

## 相关页面

- [dw_ies_search.dwm_log_cons_query_intents_di](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwm-log-cons-query-intents-di.md)
- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- [Search Adgap Intent Lineage](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/search-adgap-intent-lineage.md)

## Evidence

- [dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql)
- [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md)
- [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md)
