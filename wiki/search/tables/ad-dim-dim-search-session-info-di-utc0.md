---
business: search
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

从当前仓库仍保留的材料看，它按 `search_id` 聚合，并且仍是 adgap 链路里最直接的意图 join 入口。

## 关键列 / Join Keys

- 分区：`p_date`, `zone`
- 主 join key：`search_id`
- 当前 repo 内稳定可见的意图相关字段：`ecom_intent_cate`
- 其他 intent 派生字段是否已经在这张表中稳定暴露，需要回到 Dorado 再核对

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
- 仓库已不再保留 task-level SQL 快照；需要精确核对时回到 Dorado

## 上下游 Lineage

- 开发主入口：Oceanus global node `xe0CbL2C` `dim_search_session_info_di_utc0`
- 当前 repo 内可稳定追到的下游：`ad_dwa.dwa_search_traffic_adgap_di_utc0`
- 更细的上游字段来源需要回到 Dorado 重新核对

证据：

- [raw/references/adgap-pv-intent-lineage-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-intent-lineage-2026-07-10.md)
- [raw/references/oceanus-global-draft-dev-workflow-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/oceanus-global-draft-dev-workflow-2026-07-10.md)

## 最容易 silent wrong 的地方

- 当前 repo 能稳定证明的是 `ecom_intent_cate` 这类 join 输入存在，但**不能直接推出所有生服口径都已下传**。
- 如果需求要的是“是否生服意图”，不要把任意局部强意图字段当成等价字段；先回到现网任务确认。
- 这是 session 粒度维表，不是 adgap 聚合结果表。用它补维度可以，但不能直接替代 adgap DWA 做看板汇总。

## 和相近表的区别

- 相比 `dw_ies_search.dwm_log_cons_query_intents_di`，这张表更适合作为下游按 `search_id` 的直接 join 来源。
- 相比 `ad_dwa.dwa_search_traffic_adgap_di_utc0`，这张表负责“带维度”，不是“产最终 adgap 聚合口径”。
