---
type: table
title: ad_dwd.dwd_overseas_search_stats_hourly
created: 2026-07-10
description: adgap 基表的关键上游 DWD 明细表，保留了 search_id、g_pos、rit 等可用于重算 PV 粒度 mingap 的字段。
dorado_task_id: 303015816
dorado_project_id: 150000021
dorado_task_url: https://dataleap-sg.tiktok-row.net/dorado/development/node/303015816?groupName=sg&project=sg_150000021
tags:
  - table
  - adgap
  - dwd
  - search-ads
---

# Table: `ad_dwd.dwd_overseas_search_stats_hourly`

## 这张表回答什么问题

当你要重新计算 PV 粒度的 mingap，或者要判断当前 adgap 基表到底丢掉了哪些细节时，先看这张表。

## 行粒度

这是**小时级搜索广告明细事实表**。

2026-07-10 的目录元数据快照显示其主键为 `req_id, creative_id`。结合生产 SQL，可把它理解成：一行对应一次搜索广告日志明细，携带后续 adgap 重算所需的搜索上下文和广告位置信息。

## 关键列 / Join Keys

- 分区：`p_date`, `hour`, `zone`
- 请求 / PV 相关：`req_id`, `search_id`, `inner_search_id`
- 分桶相关：`search_tab`, `search_new_source`, `rit`, `g_pos`, `country_code`
- 指标相关：`show_count`, `dollar_cost`
- 过滤相关：`label`, `is_soft_ad`, `roi2_ad_type`
- 内容类型相关：`external_type`, `ecom_card_type`, `search_format_type`
- 扩展字段容器：`dimension_data`

## Data Layer

`DWD`

## Entry Condition

- 必须带 `p_date`, `hour`, `zone`
- 当前生产 SQL 只保留搜索广告相关 `rit`
- 当前生产 SQL 过滤 `rit NOT IN (0,1)`

## 开发入口

- Dorado task id: `303015816`
- Dorado project id: `150000021`
- 开发链接：[dwd_overseas_search_stats_hourly](https://dataleap-sg.tiktok-row.net/dorado/development/node/303015816?groupName=sg&project=sg_150000021)
- Raw import evidence: [raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md)

## 上下游 Lineage

- 生产任务：Dorado `303015816` `dwd_overseas_search_stats_hourly`
- 当前已验证源表：`ad_dwd.dwd_adengine_ad_log_hi_utc0_view`
- 当前已验证筛选维表：`ad_dim.dim_overseas_search_placement_rit_df_utc0`
- 当前已验证下游：`ad_dwa.dwa_search_traffic_adgap_di_utc0`

证据：

- [raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md)
- [raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md)

## 最容易 silent wrong 的地方

- 不先按 `search_id` 折叠就直接看 `g_pos` / `adgap`，会把一个 PV 中的多次广告展示重复计入。
- `dimension_data` 中藏着 `inner_search_id`、`search_format_type` 等关键字段；漏掉这些字段会把横滑卡等场景算错。
- 这是小时明细层，不是可直接给看板用的最终口径。看板口径需要再做过滤和聚合。

## 和相近表的区别

- 相比 `ad_dwa.dwa_search_traffic_adgap_di_utc0`，这张表保留了重算 PV 最小 gap 所需的细节。
- 如果你的问题是“当前聚合口径怎么展示”，看 DWA；如果你的问题是“PV 粒度怎么实现”，先回到这张 DWD。
