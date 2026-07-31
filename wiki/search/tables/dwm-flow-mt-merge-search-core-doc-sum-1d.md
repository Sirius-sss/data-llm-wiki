---
business: "search"
type: table
title: "dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d"
created: "2026-07-29"
updated: "2026-07-29"
description: "TT Search doc 粒度 DWM 表，按搜索 session 中的 doc 聚合展现、点击、播放和电商内容行为，是 intent 用户侧 metrics 的 doc summary 输入。"
owner: "sunmingyuan.1"
region: "sg, us-eastred, us-ttp"
data_layer: "DWM"
dorado_task_id: "zjA8uLFl"
dorado_project_id: "300003636"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zjA8uLFl"
status: "partial"
tags:
  - table
  - dwm
  - doc-summary
---

## Table: `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`

## 表描述

`dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 是 TikTok Search doc 粒度 DWM 表，Coral 描述为整合服务端和客户端数据的搜索核心 doc 表。Intent / ecom intent user metrics 分支使用它按 `search_id` 聚合 search result show、inner video play、goods collect、shop card 等 doc / content 行为指标。

## 表粒度

- 粒度：每个搜索 session 中的 doc / `uniq_id` 粒度；下游 user metrics 会按 `search_id` 汇总。
- 时间粒度：daily。
- 粒度证据：Coral primary key `uniq_id`、partition `date`、producer `304481002` output 和 user metrics producer SQL。

## 主键

- 主键 / 去重键：`uniq_id`。
- 常用 join key：`search_id`、`date`、`doc_id` / doc 相关字段。
- 唯一性 caveat：下游以 `search_id` 聚合，不直接使用 doc 粒度作为消费层唯一键。

## 分区

- 分区字段：`date`。
- 必带过滤：查询必须带 `date`。
- 分区 caveat：latest partition 为 `date=20260728`；Coral partition comment 提示 VA / EU / US 不同机房可用起始日期不同。

## 开发任务链接

- 优先入口：[TT搜索拼接doc表 dwm_flow_mt_merge_search_core_doc_sum_1d](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zjA8uLFl)；Oceanus Global node `zjA8uLFl` 已核到，但本次未核到稳定的 `project=global_xxx` 参数。
- Regional local task ids：Singapore=`304481002`，US-EastRed=`600184595`，US-TTP=`102397882`。
- 任务 caveat：本表不在 `global_1156` 广告数仓项目下；SG local projectId 为 `300003636`，与广告链路项目不同。

## 表机房同步信息

- 平台展示机房：Singapore / US-EastRed / US-TTP。
- DC / Zone：partition 为 `date`，未核到 `zone` 分区。
- 副本 / 同步：未核到 DES-HDFS / DECC outbound；表现为多 region local producer。
- 同步表 / 传输表：不适用。
- 同步 / 传输任务链接：不适用。
- DECC 工单与链接：不适用；本次未发现该表自身 DES-HDFS / DECC sourceRegionInfos。
- 同步 caveat：本表属于 TT Search doc summary 上游，不应套用广告 DWA 表的 `zone` / DES-HDFS 同步口径。

## 上下游（1级）

- SQL 直接读表：`dw_ies_search.dwm_flow_mt_impression_search_doc_sum_1d`、`dw_ies_search.dwm_impr_mt_mario_search_doc_sum_1d`、`dw_ies_search.dwm_flow_mt_impression_search_session_sum_1d`、`dw_ies_search.dwm_impr_mt_mario_search_session_bucket_sum_1d`（来自 Coral AI 描述和 producer dependency 摘要，本次未继续逐表补页）。
- 调度直接上游：SG Global node dependencies 包含 `304480971`、`304480984`、`304480985`、`304480973`；US region 有对应 local dependencies。
- 直接下游：[ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-intent-user-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md)。
- Lineage caveat：本页只为四个流量 dataset 补到 user metrics 直接输入；doc summary 更上游 Search BP 链路未在本次 ingest 继续展开。

## 相近表差异

- 相比 [ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md)：本表是 Search doc / content 行为粒度，上游来自 TT Search；DWD ecom metrics 是广告搜索电商 metrics 明细，两者在 user metrics 中按 `search_id` 共同参与聚合。

## 相关页面

- [Search Intent Dataset New SG pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md)：本表支撑 user metrics 分支。
- [Search Ecom Intent Traffic Dataset pipeline](/wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md)：本表支撑 ecom intent user metrics 分支。

## 证据

- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本表 metadata、producer、region mapping 和下游关系。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本表在 intent / ecom intent user metrics 分支中的位置。
