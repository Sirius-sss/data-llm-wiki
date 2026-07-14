---
type: table
title: ad_dim.dim_search_session_info_di_utc0
created: 2026-07-10
description: 搜索 session 画像维表，当前 adgap 链路里最直接的意图类 join 来源，已验证带出电商类目和部分生服相关字段。
dorado_task_id: xe0CbL2C
dorado_project_id: 1156
dorado_task_url: https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156
regional_task_ids:
  - US-TTP:102418830
  - EU-TTP2:100003842
  - Singapore:304571239
tags:
  - table
  - dim
  - search-session
  - intent
---

# Table: `ad_dim.dim_search_session_info_di_utc0`

## 这张表回答什么问题

当你要判断 adgap 链路里“意图字段到底该从哪张表取”，或者要确认 `search_id` 这层是否已经有可直接 join 的 session 画像时，先看这页。

## 行粒度

这是**search session 粒度维表**。

从当前 raw 证据看，它按 `search_id` 聚合，并对下游暴露搜索画像字段、query 意图字段和部分生服相关字段。

## 关键列 / Join Keys

- 分区：`p_date`, `zone`
- 主 join key：`search_id`
- 当前已验证的意图相关字段：`ecom_intent_cate`, `is_local_service_poi_strong_intent`, `is_time_sensitive_intent`, `is_textnet_travel`
- 当前已验证的上下文字段：`search_new_source`

## Data Layer

`DIM`

## Entry Condition

- 取数时至少显式带 `p_date`
- 不要忽略 `zone`
- 当前 adgap 任务是按 `search_id` 左 join 这张表，不是按 query 直接 join

## 开发入口

- Oceanus global node uid: `xe0CbL2C`
- Oceanus global project id: `1156`
- 开发链接：[dim_search_session_info_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156)
- Regional local tasks: `US-TTP=102418830`, `EU-TTP2=100003842`, `Singapore=304571239`
- Raw import evidence: [raw/task-sql/dorado-task-304571239-dim-search-session-info-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304571239-dim-search-session-info-di-utc0-2026-07-10.md)

## 上下游 Lineage

- 开发主入口：Oceanus global node `xe0CbL2C` `dim_search_session_info_di_utc0`
- 当前已验证上游画像源：`dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`
- 当前已验证上游 session 扩展源：`dw_ies_search.dim_mt_tiktok_search_session_info_di`
- 当前已验证上游意图源：`dw_ies_search.dwm_log_cons_query_intents_di`
- 当前已验证上游 query 类目源：`ecom.dwm_flw_search_query_category_info_di`
- 当前已验证下游：`ad_dwa.dwa_search_traffic_adgap_di_utc0`

证据：

- [raw/task-sql/dorado-task-304571239-dim-search-session-info-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304571239-dim-search-session-info-di-utc0-2026-07-10.md)
- [raw/task-sql/dorado-task-304480955-dwm-log-cons-query-intents-di-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304480955-dwm-log-cons-query-intents-di-2026-07-10.md)

## 最容易 silent wrong 的地方

- 这张表当前已经证明“生服相关字段存在”，但**没有证明所有生服口径都已经下传**。当前 raw 只明确验证了 `is_local_service_poi_strong_intent` 等字段。
- 如果需求要的是“所有生服意图”，不能直接把 `is_local_service_poi_strong_intent` 当成等价字段。
- 这是 session 粒度维表，不是 adgap 聚合结果表。用它补维度可以，但不能直接替代 adgap DWA 做看板汇总。

## 和相近表的区别

- 相比 `dw_ies_search.dwm_log_cons_query_intents_di`，这张表更适合作为下游按 `search_id` 的直接 join 来源。
- 相比 `ad_dwa.dwa_search_traffic_adgap_di_utc0`，这张表负责“带维度”，不是“产最终 adgap 聚合口径”。
