---
business: search
type: metric
title: "Search CPM1"
created: "2026-07-27"
updated: "2026-07-28"
metric_level: "core"
description: "单位搜索pv下的平均广告消耗, 衡量搜索大盘的整体变现能力"
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `Search CPM1`

## 原子指标

- 原子指标：`Search CPM1`
- 来源表 / 字段：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 聚合方式：以 Aeolus dataset 字段表达式为准；如需 verified 口径，仍需回到生产 SQL / DataPi 补证。

## 业务定义

- 定义：单位搜索pv下的平均广告消耗, 衡量搜索大盘的整体变现能力
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。
- core / other 判定：`core`。在同 dataset 指标日志热度 Top 20%。

## 口径

- 分子：`sum([Dollar Revenue])*1000/sum([search_pv])`; `sum([Dollar Cost]) / sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV])) * 1000`; `sum([Dollar Revenue]) / sum([Realizable PV]) * 1000`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；日志快照不单独证明分母生产口径。
- 时间 / 分区：日志热度窗口为 `2026-01-28` 至 `2026-07-26`，字段业务口径默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 设置。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：采用 Aeolus query log 的 `dataset_field_uv` 作为主热度、`dataset_field_pv` 作为辅热度；最大 log UV=`85`，最大 log PV=`15458`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式；生产 SQL 口径需后续补证
sum([Dollar Revenue])*1000/sum([search_pv])
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `Search CPM1` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式、默认过滤或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段日志热度、dataset 链接和 Aeolus 表达式，生产 SQL / DataPi 官方定义需要后续补证。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `Search CPM1` | 15458 | 85 | 1/875 | 是 | core | foundation |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `Search CPM1` | 1223 | 58 | 32/609 | 是 | core | foundation |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `Search CPM1` | 7201 | 46 | 15/362 | 是 | core | foundation |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `Search CPM1` | 93 | 7 | 44/875 | 是 | core | foundation |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `Search CPM1` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `sum([Dollar Revenue])*1000/sum([search_pv])` | log PV=7201；log UV=46；rank=15；Top20阈值=73。 |
| `Search CPM1` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `sum([Dollar Cost]) / sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV])) * 1000` | log PV=1223；log UV=58；rank=32；Top20阈值=122。 |
| `Search CPM1` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `sum([Dollar Revenue]) / sum([Realizable PV]) * 1000` | log PV=15458；log UV=85；rank=1；Top20阈值=175。 |
| `Search CPM1` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `sum([Dollar Revenue]) / sum([Realizable PV]) * 1000` | log PV=93；log UV=7；rank=44；Top20阈值=175。 |
| `search_cpm1` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | `sum([dollar_revenue])*1000/sum([search_pv])` | 来源字段：`bpm_dollar_cost, bpm_dollar_grant_cost, search_tab, user_pv`；heat=411。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md), [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md), [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md), [search-core-metrics-by-country](/wiki/search/datasets/search-core-metrics-by-country.md)
- 相关 tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 相关维度：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md), [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md), [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `4` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
