---
business: "search"
type: table
title: "dw_ies_search.dwm_impr_mt_search_session_1d"
created: "2026-08-25"
updated: "2026-08-25"
description: "TikTok Search session 粒度 DWM 明细表，按单次搜索会话 `search_id` 存储 query、入口、tab、app、国家、主动搜索和看后搜等会话属性及行为指标。"
owner: "yueliming"
region: "sg"
data_layer: "DWM"
dorado_task_id: "304835768"
dorado_project_id: "300003636"
dorado_task_url: "https://dataleap-sg.tiktok-row.net/dorado/development/ide?projectId=300003636&taskId=304835768"
sla: "未获取到"
topic: "未获取到"
status: "partial"
tags:
  - table
  - dwm
  - session
---

## Table: `dw_ies_search.dwm_impr_mt_search_session_1d`

## 表描述

`dw_ies_search.dwm_impr_mt_search_session_1d` 是 TikTok Search session 粒度 DWM 表，Coral 描述为 `Tiktok session表`。它以搜索会话 `search_id` 为主键，沉淀用户 / 设备、query、搜索入口、search tab、app、国家、主动搜索、看后搜、意图标签和会话行为计数字段。

在 EUI Search 与 Daily Keyword Search 合并重建需求中，本表承担 session 侧指标来源角色：按 `search_id` / `visitor_id` 或 `device_id` 去重后，聚合搜索 UV、入口、主动搜索、看后搜等指标，再回到 query daily 的 query / country / search tab / app 粒度。

## 表粒度

- 粒度：单搜索会话 `search_id`。
- 时间粒度：daily。
- 粒度证据：Coral primaryKey 为 `search_id`；Coral AI 描述写明表粒度为单搜索会话；producer SQL 为 `INSERT OVERWRITE ... PARTITION (date = '${date}')`。

## 主键

- 主键 / 去重键：`search_id`。
- 常用 join key：`search_id`、`date`、`query`、`country_code`、`channel`、`is_active_search`、`app_id`。
- 唯一性 caveat：本表适合在 session 层先聚合，再与 query daily 主表按目标粒度关联；如果直接把 session 明细 join 到 query daily，容易按 session 明细放大 query 粒度行数。

## 分区

- 分区字段：`date`。
- 必带过滤：查询必须带 `date`。
- 分区 caveat：Coral 最新分区为 `date=20260823`，最近分区行数约 44.9 亿到 47.3 亿；表本身没有 `zone` 分区，但 Coral regionTags 包含 `ROW`、`EU`、`US`，并存在 Global table `HiveTable:///dw_ies_search/dwm_impr_mt_search_session_1d@100`。

## 开发任务链接

- 优先入口：[【search实体指标】dwm_impr_mt_search_session_1d](https://dataleap-sg.tiktok-row.net/dorado/development/ide?projectId=300003636&taskId=304835768)；Coral `dorado-tasks` 返回的 SG hsql task。
- Regional local task ids：本次 Coral 只稳定核到 SG task `304835768`；task description 提到 US-East / US-TTP / US-EastRed 同名 session 表，但未逐个核到 local task id。
- SLA：未获取到；本次只核到最新可读分区和 producer SQL，没有核 producer 最新成功实例。
- SLA 证据：Coral partitions 显示最新分区 `date=20260823`；未查询 Dorado instance。
- 任务 caveat：该表属于 TikTok Search BP / `dw_ies_search`，不在广告数仓 `global_1156` 项目内；本需求开发不能直接套用广告 DWA 表的 project / DECC 设置。

## 表机房同步信息

- 平台展示机房：Coral 当前取证区域为 SG；regionTags 标记 ROW / EU / US。
- DC / Zone：表分区仅 `date`，未核到 `zone` 分区。
- 副本 / 同步：Coral metadata 中存在 `globalTables` 且 `syncFlag=true`；具体 regional producer / replica_sync / DECC 链路本次未核到。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到。
- 同步 caveat：本表看起来是多 region 可用的同名 session 表，但它不是 `p_date + zone` 形态；如果新需求要产出 global query 表，应优先在各机房本地聚合 session 指标后再汇入 SG，而不是在 SG 直接把全局 query daily join ROW-only session 数据。

## 上下游（1级）

- SQL 直接读表：`dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`、`dw_ies_search.dim_mt_tiktok_search_session_info_di`、`dw_ies_search.dwd_impr_mt_launch_conversion_di`、`dw_ies_search.dwm_log_cons_query_intents_di`。
- 调度直接上游：未核到；Coral dorado-tasks 只返回 producer SQL，没有展开 scheduler upstream。
- 直接下游：本需求计划新建 query 观测底表；现有下游未在本次完整展开。
- Lineage caveat：本页只沉淀本需求需要的 session 表一级 SQL 输入和核心字段，未递归 ingest 上游 session / intent 表。

## 相近表差异

- 相比 [dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md)：本表是 session 粒度，一行代表一次搜索会话；doc 表是搜索会话下 doc / 内容粒度，需要先按 `search_id` 聚合后才能与 session 或 query 粒度表合并。
- 相比 [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)：本表是 Search BP DWM 明细，按 `date` 分区且无 `zone` 分区；query daily 是广告 DWA Global 聚合表，按 `p_date + zone` 分区并已包含 query 日粒度指标。

## 相关页面

- [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)：本需求主事实表参考。
- [dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md)：本需求 doc 行为指标来源之一。

## 证据

- [eui-search-query-upstream-tables-ingest-2026-08-25.md](/raw/references/eui-search-query-upstream-tables-ingest-2026-08-25.md)：支撑本表 metadata、分区、字段、producer SQL 摘要和跨机房 caveat。
