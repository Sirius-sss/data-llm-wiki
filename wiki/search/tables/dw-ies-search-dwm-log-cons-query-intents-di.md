---
business: search
type: table
title: dw_ies_search.dwm_log_cons_query_intents_di
created: 2026-07-10
description: 搜索 query 意图标签 DWM 表，是 adgap 场景里电商 / 生服意图口径的候选上游源。
dorado_task_id: NeGn6Qw89
dorado_project_id: 1396
dorado_task_url: https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NeGn6Qw89?project=global_1396
regional_task_ids:
  - Singapore:304480955
tags:
  - table
  - dwm
  - search-intent
  - intent
---

# Table: `dw_ies_search.dwm_log_cons_query_intents_di`

## 这张表回答什么问题

当你要追“是否电商意图 / 是否生服意图”的原始产出口径，而不是只想找一个方便 join 的下游维表时，先看这页。

## 行粒度

这是**search session / query intent 标签表**。

从当前生产 SQL 证据看，它按 `search_id` 产出搜索 query 的结构化意图标签，并把电商、生服、时效、经验决策等意图相关字段写入同一张 DWM 表。

当前仓库已不再保留 task-level SQL 快照，所以这里保留的是工作结论；需要精确字段核对时回到 Dorado。

## 关键列 / Join Keys

- 分区：`date`
- 主 join key：`search_id`
- 当前 repo 内可稳定讨论的电商口径：`is_ecom_intent`
- 当前 repo 内可稳定讨论的生服口径：`is_local_service_intent`
- 其他意图强度字段要不要纳入 canonical 口径，需要回到 Dorado 再核对

## Data Layer

`DWM`

## Entry Condition

- 取数时显式带 `date`
- 和下游 `ad_dim.dim_search_session_info_di_utc0` / `ad_dwa.dwa_search_traffic_adgap_di_utc0` 关联时，当前已验证主键是 `search_id`
- 如果只是要用稳定下游 join，不一定直接查这张表；但如果要定意图口径，这张表优先级更高

## 开发入口

- Oceanus global node uid: `NeGn6Qw89`
- Oceanus global project id: `1396`
- 开发链接：[dwm_log_cons_query_intents_di](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NeGn6Qw89?project=global_1396)
- Singapore local task: `304480955`
- 仓库已不再保留 task-level SQL 快照；需要精确核对时回到 Dorado

## 上下游 Lineage

- 当前 repo 内保留的工作理解：这张表是 `ad_dim.dim_search_session_info_di_utc0` 的意图候选上游之一。
- 在 adgap 场景里，它的字段会进一步影响 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的维度可用性。
- 更细的上下游路径需要回到 Dorado 重新核对。

证据：

- [raw/references/oceanus-global-draft-dev-workflow-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/oceanus-global-draft-dev-workflow-2026-07-10.md)

## 最容易 silent wrong 的地方

- 这张表里“生服意图”不是单一字段，而是至少三种不同强度 / 语义：`is_local_service_intent`、`is_local_service_strong_intent`、`is_local_service_poi_strong_intent`。
- 如果没有先定业务口径，就直接把任一字段下传到底表，后续看板筛选会 silently wrong。
- 当前 adgap 链路之前只接了 `ecom_intent_cate`，所以“数据源里没有生服意图”这个判断是错的；真实问题是下游没有继续透传。

## 和相近表的区别

- 相比 `ad_dim.dim_search_session_info_di_utc0`，这张表更接近意图口径源头，适合做口径确认。
- 相比 `ad_dwa.dwa_search_traffic_adgap_di_utc0`，这张表不负责最终 adgap 聚合，而是提供 join 维度和意图标签。
