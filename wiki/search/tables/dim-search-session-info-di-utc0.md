---
business: search
type: table
title: "ad_dim.dim_search_session_info_di_utc0"
created: "2026-07-29"
updated: "2026-08-14"
description: "Search session 粒度 DIM 表，按 p_date / zone 产出搜索 session 画像、意图、query 类目与 Textnet 行业标记，供 Search traffic / ecom / intent 聚合链路消费。"
owner: "liuhaotian.leeyx, kanwaldeep.kaur"
region: "sg, us-ttp, eu-ttp2"
data_layer: "DIM"
dorado_task_id: "xe0CbL2C"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156"
status: "partial"
tags:
  - table
  - "dim"
  - search
---

## Table: `ad_dim.dim_search_session_info_di_utc0`

## 表描述

`ad_dim.dim_search_session_info_di_utc0` 是 search session 画像维表，按天和 `zone` 分区写入 search_id 级记录。生产 SQL 从 search session 汇总、搜索 session 天级维表、query 类目表和 query intents 表拼接字段，输出搜索入口、query、国家、用户、类目、local service / time sensitive intent、Textnet travel / hotel 等标签。

本表在 Search traffic 相关 DWD / DWA / DM 链路中作为 session 画像来源，不承载广告 show、cost、PV 聚合本身；下游通过 `search_id` join 或聚合后生成 traffic / ecom / intent / query / adgap 等指标。

## 表粒度

- 粒度：预期为 `search_id` 粒度；未重新跑唯一性数据校验。
- 时间粒度：daily / UTC0。
- 粒度证据：Hive metadata primary key 返回 `search_id`；Oceanus Global HSQL 以 `search_id` 为主键从 session 汇总与 intent 表拼接输出。

## 主键

- 主键 / 去重键：`search_id`
- 常用 join key：`search_id`
- 唯一性 caveat：生产 SQL 的 query intent 子查询按 `search_id` 聚合，但主驱动 `session_tb` 来自 `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`；唯一性仍以具体分区数据校验为准。

## 分区

- 分区字段：`p_date`、`zone`
- 必带过滤：查询必须带 `p_date`；跨机房 / 跨区分析时必须显式确认 `zone`。
- 分区 caveat：Oceanus Global node 的三机房 local task 分别写不同 `zone`：Singapore=`row`，US-TTP=`us`，EU-TTP2=`eu`。Hive 取证时 SG latest partition 为 `p_date=20260812/zone=row`，US-TTP latest partition 为 `p_date=20260812/zone=us`。

## 开发任务链接

- 优先入口：[dim_search_session_info_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156)；Oceanus Global node，project `global_1156`。
- Regional local task ids：Singapore=`304571239`（`zone=row`），US-TTP=`102418830`（`zone=us`），EU-TTP2=`100003842`（`zone=eu`）；SG -> VA replica_sync local task `304916917`，未核到 Oceanus Global node。
- 任务 caveat：Global node `xe0CbL2C` 通过 `global-node-uid get --local-task-id 304571239 --region Singapore` 和 `local-task-id get --global-node-uid xe0CbL2C` 核到三机房映射。US-TTP 运维入口按 local task `102418830`、project `tx_1156` 构造；本次 direct US-TTP Dorado `task get / data-outputs` 因站点认证返回 `AUTH_REQUIRED`，US-TTP SQL、依赖和 `zone=us` 参数来自 Oceanus Global node 取证。

## 表机房同步信息

- 平台展示机房：Singapore / US-TTP / EU-TTP2；另有 VA replica_sync。
- DC / Zone：Singapore local task 写 `zone=row`；US-TTP local task 写 `zone=us`；EU-TTP2 local task 写 `zone=eu`；VA replica_sync 输出 `zone=${dynamic}`。
- 副本 / 同步：主链路是 Oceanus Global HSQL 三机房同代码生产；SG local task `304571239` 还有 replica_sync `304916917`，将 primary partition `p_date='${date}'` copy 到 VA。
- 同步表 / 传输表：三机房 local task 均写 `ad_dim.dim_search_session_info_di_utc0(p_date=${date}, zone={{zone}})`；VA replica_sync 写同表 `p_date=${date}, zone=${dynamic}`。
- 同步 / 传输任务链接：[dim_search_session_info_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156)；SG -> VA replica_sync `304916917` 未核到 Oceanus Global node。
- DECC 工单与链接：未核到 DECC / DES-HDFS 工单。当前证据显示本表通过 Oceanus Global HSQL 在 Singapore / US-TTP / EU-TTP2 分别生产，而不是 DECC outbound 表；US-TTP local Dorado 详情因认证未取回，DECC 结论保留待复核。
- 同步 caveat：不要把 SG local task `304571239` 的默认 `zone=row` 实例当成 US-TTP 回溯入口；US-TTP 对应 local task 是 `102418830`，`zone=us`。SG -> VA replica_sync `304916917` 是 VA 副本同步，不是 US-TTP producer。

## 上下游（1级）

- SQL 直接读表：`dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`、`dw_ies_search.dim_mt_tiktok_search_session_info_di`、`ecom.dwm_flw_search_query_category_info_di`、`dw_ies_search.dwm_log_cons_query_intents_di`
- 调度直接上游：Singapore=`304353744` / `dwm_flw_search_query_category_info_di`、`304372201` / `[TT搜索session天级维表]dim_mt_tiktok_search_session_info_di`、`304481004` / `[TT搜索拼接session表]dwm_flow_mt_merge_search_core_session_sum_1d`、`304480955` / `[TT搜索意图模型标签表]dwm_log_cons_query_intents_di`；US-TTP task config 依赖 `102263205`、`102397872`、`102400454`、`102585452`；EU-TTP2 通过 GCP outerDependencies 依赖 `600239294`、`600238281`、`600246762`、`600428197`。
- 直接下游：Dorado SG downstream 返回 34 个一级下游；Search traffic 代表性下游包括 [ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_info_di_utc0](/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md)、[ad_dwa.dwa_search_traffic_intent_vertical_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-intent-user-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)、[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)。
- Lineage caveat：本页的 US-TTP / EU-TTP2 调度上游来自 Oceanus Global regional task config；SG 下游来自 Dorado local downstream。US-TTP Hive metadata 的 `producerDoradoTasks` 中混有下游消费任务与 DR 任务，不能直接当作本表 canonical producer。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：本表是 session 画像 DIM，保留 search_id 级标签；`dwa_search_traffic_metrics_di_utc0` 是下游聚合事实表，承载 PV、UV、show 等聚合指标。
- 相比 [ad_dwa.dwa_search_traffic_query_info_di_utc0](/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md)：本表保留 session 粒度；`dwa_search_traffic_query_info_di_utc0` 从本表抽取当天出现过的 query 并拼接行业 intent/tag，粒度是 query。

## 相关页面

- [pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0](/wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md)：本表是 vertical intent metrics 链路的 session intent 来源之一。
- [pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg](/wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md)：本表是 Search Intent Dataset 链路的上游画像节点。
- [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md)：本表为 adgap 起始位置链路提供 session / query intent 标签。

## 证据

- [dim-search-session-info-global-us-ttp-ingest-2026-08-14.md](/raw/references/dim-search-session-info-global-us-ttp-ingest-2026-08-14.md)：支撑 Oceanus Global node `xe0CbL2C`、三机房 local task mapping、US-TTP local task `102418830`、SG / US latest partition、SQL 直接上游、SG 调度上游、SG direct downstream 和 replica_sync caveat。
- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑历史 Hive exact metadata、producer SQL、`is_local_service_poi_strong_intent` 字段、replica_sync local task 和历史 DECC 未发现结论。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics upstream lineage 来源之一的历史链路背景。
