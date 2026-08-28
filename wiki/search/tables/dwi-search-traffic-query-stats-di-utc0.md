---
business: "search"
type: table
title: "ad_dwi.dwi_search_traffic_query_stats_di_utc0"
created: "2026-08-26"
updated: "2026-08-26"
description: "搜索 query 粒度 DWI 中间承接表，已由需求方确认存在；当前主要作为 query 链路消费 doc 行为数据的待补证资产记录。"
owner: "未获取到"
region: "未获取到"
data_layer: "DWI"
dorado_task_id: "未获取到"
dorado_project_id: "未获取到"
dorado_task_url: "未获取到"
sla: "未获取到"
topic: "未获取到"
status: "partial"
tags:
  - table
  - dwi
  - query
  - search
---

## Table: `ad_dwi.dwi_search_traffic_query_stats_di_utc0`

## 表描述

`ad_dwi.dwi_search_traffic_query_stats_di_utc0` 是 search 业务里待补证的 query 粒度 DWI 中间承接表。它在 180 留存 DWI doc 表需求原文中被列为“query”链路使用 doc 表的消费任务之一；2026-08-26 用户在当前需求上下文中确认该表存在，因此本页先作为 partial 资产页落库。

当前页面只记录已确认到的业务角色和血缘疑点：它可能是 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 到 query 统计链路之间的 DWI 中间层，可能与 `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` 的本地生产来源有关；但本次未能通过 SG Coral / Hive 精确命中表 metadata，不能写成已核实的当前 SQL 直接上游。

## 表粒度

- 粒度：预期为 query 统计粒度，需 owner / DDL / producer SQL 进一步确认。
- 时间粒度：daily / UTC0，需以真实 DDL 和分区为准。
- 粒度证据：来自表名、历史 180 留存 raw 需求中“query”链路上下文，以及用户确认；尚未取得 Coral DDL 或 producer SQL。

## 主键

- 主键 / 去重键：待验证。
- 常用 join key：预期包含 `query`，可能包含 `search_tab`、`is_active_search`、`country_code`、`app_code`、日期分区等 query daily 对齐字段；以真实 DDL / SQL 为准。
- 唯一性 caveat：当前未跑唯一性校验，也未核到字段清单；不能假定与 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` 完全同粒度。

## 分区

- 分区字段：待验证。
- 必带过滤：预期必须带日期分区；实际字段名待 DDL 确认。
- 分区 caveat：SG metadata 精确查询未命中；可能存在非 SG catalog、未发布、权限不可见、表名 / 库名变体或平台索引未同步等情况。

## 开发任务链接

- 优先入口：未获取到。
- Regional local task ids：未核到。
- SLA：未获取到；缺少 producer task、实例和最新分区证据。
- SLA 证据：已尝试 SG `hive detail`、SG `ad_dwi` scoped Coral table list、SG Coral / Hive fuzzy search，均未命中该完整表名。
- 任务 caveat：用户确认该表存在，但当前平台只读检索未取得稳定开发链接；后续需要 owner 提供 Coral / DataLeap / Dorado 链接或精确 region。

## 表机房同步信息

- 平台展示机房：未获取到。
- DC / Zone：未核到。
- 副本 / 同步：未核到。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未获取到；当前没有 producer / sync task 可追。
- 同步 caveat：该表被纳入当前 query 链路排查的核心原因是多机房 query stats 链路存在 `l200d_acc` 收口缺口；但 DWI 表与 `l200d_acc`、`query_daily` 的真实边关系仍需补平台证据。

## 上下游（1级）

- SQL 直接读表：未核到；历史需求显示它属于消费 doc 表的 query 链路，因此 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 是待验证候选上游。
- 调度直接上游：未核到。
- 直接下游：待验证；当前 query daily 生产 SQL 未直接读取该表，历史链路排查显示 `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` 的本地生产来源仍是缺口。
- Lineage caveat：本页不能替代平台 metadata；在开发 / Tech Design 中引用该表时必须标注“用户确认存在，平台链接待补”，直到拿到 DDL / producer SQL / region。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)：query daily 是 TTSA Daily Query Dataset 的已核实 DWA 事实底表；本表是待补证 DWI 中间层，不能直接等同为 dataset 底表。
- 相比 `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0`：`l200d_acc` 是已核到的 DWA 近 200 天累计表，query daily 当前用它产出非 ROW 分区当日值；本表可能是其上游 query 统计承接层，但边关系待验证。
- 相比 [dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md)：doc sum 是已核实 doc 粒度行为来源表；本表预期是 query 粒度中间聚合 / 消费侧承接。

## 相关页面

- [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)
- `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0`
- [dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md)
- [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 -> TTSA Daily Query Dataset](/wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md)

## 证据

- [dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md](/raw/references/dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md)：支撑本页来自用户确认、历史 raw 需求和本次平台检索未命中的 caveat。
- [retention-180-dwi-doc-table-requirement-2026-07-27.md](/raw/prds/retention-180-dwi-doc-table-requirement-2026-07-27.md)：支撑 `ad_dwi.dwi_search_traffic_query_stats_di_utc0` 曾被列为 180 留存 DWI doc 表需求里的 query 链路消费任务。
