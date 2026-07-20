---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_adgap_di_utc0"
created: "2026-07-14"
description: "Search ads daily consumer aggregate table whose current lineage has to be read separately at the SQL-read layer and the scheduler layer."
owner: "liuhaotian.leeyx"
dorado_task_id: "zkWTwT3r"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156"
tags:
  - table
  - canonical
  - adgap
  - lineage
---

# Table: `ad_dwa.dwa_search_traffic_adgap_di_utc0`

## 这张表回答什么问题

当你要确认“当前 adgap / start_position 看板到底围绕哪张 consumer table 在跑、它直接读哪些表、调度上实际依赖哪些任务、下游又流向哪里”时，先看这页。

## 开发入口

- 优先入口：`Oceanus Global`
- Global node uid：`zkWTwT3r`
- Global project：`global_1156`（`NCMD - Data Warehouse Global`）
- Regional local task ids：`Singapore=304619927`, `US-TTP=102340121`, `EU-TTP2=100016846`
- 本次 lineage refresh 锚定：`Singapore local task 304619927`（当前核到的 `zone=row` 本地任务）
- 链接：`https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156`

## 行粒度

- 粒度：聚合 bucket 行，不是一行一个 `search_id`
- 时间粒度：`daily`
- 语义上有两类行：
  - `adgap` 行：`g_pos` / `adgap` 有值，`start_position` 为空
  - `start_position` 行：`start_position` 有值，`g_pos` / `adgap` 为空
- 为什么这件事重要：把两类行混起来做一个分布，会 silently wrong。

## 关键列 / Join Keys

- 分区：`p_date`, `zone`
- 主键族：`search_tab`, `search_new_source`, `country_code`, `rit`, `g_pos`, `adgap`, `tag`, `ecom_intent_cate`
- 常用过滤：`p_date`, `zone`, `tag`, `search_tab`, `search_new_source`, `country_code`, `rit`
- 高风险字段：`adgap`, `start_position`, `search_pv`, `tag`

## Data Layer

`DWA`

## Entry Condition

- 至少带：`p_date = '${date}'` 与 `zone`
- 不要忽略：`tag`（看板里是必选口径）与 `zone`（SG 本地任务核到的是 `row`）
- 使用前先确认：你要的是 `adgap` 行还是 `start_position` 行，不要同时拿两种行解释成一个指标

## 已验证发布状态

- 已发布 DDL中明确存在：`adgap`, `search_pv`, `ecom_intent_cate`
- 已发布 DDL中**没有**：`is_ecom_intent`, `is_local_service_intent`, `pv_min_gap`, `mingap`
- 本次 `2026-07-15` SG draft SQL 复核里，当前直接读表仍然只有 `ad_dwd.dwd_overseas_search_stats_hourly`、`ad_dim.dim_search_session_info_di_utc0`、`ad_dim.dim_overseas_ad`
- 本次 `2026-07-15` SG draft SQL 复核里，没有重新核到直接 `join dw_ies_search.dwm_log_cons_query_intents_di` 或直接 materialize 两个 bool intent 字段的证据
- 本次 `2026-07-15` SG draft SQL 复核里，仍然没有找到 `pv_min_gap` / `mingap` token

## 上下游 Lineage

- SQL 直接读表：`ad_dwd.dwd_overseas_search_stats_hourly`, `ad_dim.dim_search_session_info_di_utc0`, `ad_dim.dim_overseas_ad`
- 当前 SG local online 直接调度上游：`303015816 -> ad_dwd.dwd_overseas_search_stats_hourly`, `304571239 -> ad_dim.dim_search_session_info_di_utc0`
- 需要单独标记的 transitive / draft signal：`304480955 -> dw_ies_search.dwm_log_cons_query_intents_di` 出现在 Oceanus unified payload 的 SG-shaped 配置中，但不在当前 `dorado task get 304619927 -r sg` 的 direct dependency 列表里；当前最安全的写法是“transitive intent source / draft-unified dependency signal”，不要直接写成已确认的 SG online direct upstream
- 当前 SG direct downstream：`304950615 -> TTMPSearchAds_TTSAAdgapStartPosition_1763706375715_PROD`（consumer task，未核到表输出），`305122983 -> va.ad_dwa.dwa_search_traffic_adgap_di_utc0`（replica sync）
- 当前角色：当前 search adgap / start_position 消费层的 canonical DWA base table，同时承担 TTSA consumer task 的上游与 `va` 区副本同步源

## 最容易 silent wrong 的地方

- `adgap` 不是“每个 PV 的最小 gap”；当前 SQL 是按连续广告展示位置差算的 bucket。
- `search_pv` 是 bucket 级 `count(distinct search_id)`，不是独立的 session 明细。
- 不要把“current SQL 直接读表”和“current local online 调度 direct upstream task”混成一层；`ad_dim.dim_overseas_ad` 和 `dwm_log_cons_query_intents_di` 恰好分落在这两侧的不同位置。

## 和相近表的区别

- 相比 [ad_dim.dim_search_session_info_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dim-search-session-info-di-utc0.md)：这张表是最终消费聚合层，不再是一行一个 session 的维表。
- 相比 [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)：这张表已经是按 bucket 聚合后的 DWA 消费层，不再保留 raw hourly 事件级字段语义。

## 相关页面

- [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)
- [ad_dim.dim_search_session_info_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dim-search-session-info-di-utc0.md)
- [TTSA Adgap&Start Position](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/ttsa-adgap-start-position-1292403.md)
- [PV MinGap Distribution](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/pv-mingap-distribution.md)
- [Search Adgap Intent Lineage](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/search-adgap-intent-lineage.md)

## Evidence

- [dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql)
- [dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md)
- [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md)
