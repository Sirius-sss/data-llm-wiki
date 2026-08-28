---
business: "search"
type: table
title: "ad_search.dwd_search_query_brand_di"
created: "2026-08-25"
updated: "2026-08-25"
description: "Search Ads 查询词品牌识别 DWD 表，按日期、query、country 提供品牌词、敏感词、品牌名和母品牌名等维度补充。"
owner: "gezhipeng"
region: "sg"
data_layer: "DWD"
dorado_task_id: "未获取到"
dorado_project_id: "未获取到"
dorado_task_url: "未获取到"
sla: "未获取到"
topic: "未获取到"
status: "partial"
tags:
  - table
  - dwd
  - brand
---

## Table: `ad_search.dwd_search_query_brand_di`

## 表描述

`ad_search.dwd_search_query_brand_di` 是 Search Ads 查询词品牌识别结果表，包含 `query`、`country`、`is_brand`、`is_offensive`、`brand_name`、`parent_brand_name` 等字段。它不提供流量指标，适合作为 query / country 粒度的品牌维度补充。

在 EUI Search 与 Daily Keyword Search 合并重建需求中，本表应作为维表左关联到 query 主表；若低 PV query 不在品牌识别表中，主表行应保留，品牌字段置空或默认非品牌，除非业务明确要求只保留品牌表命中 query。

## 表粒度

- 粒度：预期为 `date + query + country` 的品牌识别结果；唯一性仍需用数据校验确认。
- 时间粒度：daily。
- 粒度证据：Coral 字段、partition key、useCases 中按 `query` / `brand_name` / `is_brand` / `is_offensive` 查询的样例；Coral 未声明 primary key。

## 主键

- 主键 / 去重键：未声明；建议按 `date, query, country` 做唯一性校验。
- 常用 join key：`date`、`query`、`country`。
- 唯一性 caveat：如果同一 `date + query + country` 存在多品牌记录，join query daily 前需要先聚合或去重，否则会放大主表行数。

## 分区

- 分区字段：`date`。
- 必带过滤：查询必须带 `date`。
- 分区 caveat：Coral 最新分区为 `date=20260823`，最近单日行数约 31.5 万到 34.1 万；表没有 `zone` 分区，当前 Coral metadata 也没有 ROW/EU/US regionTags。

## 开发任务链接

- 优先入口：未获取到；Coral `dorado-tasks` 仅返回 HPSensor。
- Regional local task ids：未核到。
- SLA：未获取到；本次只核到最新可读分区，未核 producer 最新成功实例。
- SLA 证据：Coral partitions 显示最新分区 `date=20260823`；producer SQL 未获取到。
- 任务 caveat：该表当前更像外部 / 边界输入表；如果生产链路要依赖它，需要确认 owner 提供的产出 SLA、覆盖阈值和 US/EU 可用性。

## 表机房同步信息

- 平台展示机房：SG。
- DC / Zone：未核到；表分区仅 `date`。
- 副本 / 同步：未核到。
- 同步表 / 传输表：未核到。
- 同步 / 传输任务链接：未核到。
- DECC 工单与链接：未核到。
- 同步 caveat：本表没有 `zone` 分区，不能直接按 `zone=row/us/eu` join。若新需求目标表需要全球三机房口径，需先确认品牌识别结果是否在 US/EU 有同名可读产出，或是否允许使用 SG 品牌结果覆盖所有 zone。

## 上下游（1级）

- SQL 直接读表：未核到；Coral dorado-tasks 未返回主 producer。
- 调度直接上游：`HPSensor_ad_search.dwd_search_query_brand_di_#1`。
- 直接下游：[ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)；本需求计划新建 query 观测底表。
- Lineage caveat：已有 Daily Query Dataset pipeline 将本表视作外部 / HPSensor 边界，当前未获取到内部主 SQL producer。

## 相近表差异

- 相比 [ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)：本表是 DWD 品牌识别结果来源；`dim_brand_bsh_query_brand_mapping_df_utc0` 是进入既有 Daily Query Dataset 的品牌映射 DIM 表。
- 相比 [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)：本表只提供品牌属性，不提供 search PV / UV 等事实指标；query daily 是主事实聚合表。

## 相关页面

- [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 -> TTSA Daily Query Dataset](/wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md)：已有 pipeline 记录本表经 brand mapping 进入 Daily Query Dataset。
- [ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)：本表下游品牌映射维表。

## 证据

- [eui-search-query-upstream-tables-ingest-2026-08-25.md](/raw/references/eui-search-query-upstream-tables-ingest-2026-08-25.md)：支撑本表 metadata、分区、字段、sensor 摘要、join caveat 和低 PV query 覆盖风险。
