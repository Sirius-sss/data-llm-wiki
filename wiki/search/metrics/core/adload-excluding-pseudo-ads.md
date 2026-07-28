---
business: search
type: metric
title: "Adload(Excluding Pseudo Ads)"
created: "2026-07-27"
updated: "2026-07-28"
metric_level: "core"
description: "Search 业务字段 `Adload(Excluding Pseudo Ads)` 的指标页，记录日志 PV/UV 热度、来源 dataset 和使用边界。"
status: "partial"
tags:
  - metric
  - "local"
---

# Metric: `Adload(Excluding Pseudo Ads)`

## 原子指标

- 原子指标：`Adload(Excluding Pseudo Ads)`
- 来源表 / 字段：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 聚合方式：以 Aeolus dataset 字段表达式为准；如需 verified 口径，仍需回到生产 SQL / DataPi 补证。

## 业务定义

- 定义：Search 业务字段 `Adload(Excluding Pseudo Ads)` 的指标页，记录日志 PV/UV 热度、来源 dataset 和使用边界。
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`local`。
- core / other 判定：`core`。在同 dataset 指标日志热度 Top 20%。

## 口径

- 分子：`sum([show_count] - [pseudo_ads_show_count]) / sum([search_result_show_cnt])`; `sum([Ad Show] - [Pseudo Ads Show]) / sum([Search Result Show Count]+ [Inner Result Show Count])`; `sum([Ad Show] - [Pseudo Ads Show]) / sum([Search Result Show Count])`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；日志快照不单独证明分母生产口径。
- 时间 / 分区：日志热度窗口为 `2026-01-28` 至 `2026-07-26`，字段业务口径默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 设置。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：采用 Aeolus query log 的 `dataset_field_uv` 作为主热度、`dataset_field_pv` 作为辅热度；最大 log UV=`47`，最大 log PV=`1132`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式；生产 SQL 口径需后续补证
sum([show_count] - [pseudo_ads_show_count]) / sum([search_result_show_cnt])
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `Adload(Excluding Pseudo Ads)` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式、默认过滤或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段日志热度、dataset 链接和 Aeolus 表达式，生产 SQL / DataPi 官方定义需要后续补证。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `Adload(Excluding Pesudo Ads)` | 1027 | 47 | 38/609 | 是 | core | local |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `Adload(Excluding Pseudo Ads)` | 1132 | 36 | 64/609 | 是 | core | local |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `Adload (Excluding Pseudo Ads)` | 209 | 12 | 41/875 | 是 | core | local |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `Adload (Excluding Pseudo Ads)` | 39 | 3 | 83/875 | 是 | core | local |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `Adload(Excluding Pesudo Ads)` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `sum([show_count] - [pseudo_ads_show_count]) / sum([search_result_show_cnt])` | log PV=1027；log UV=47；rank=38；Top20阈值=122。 元数据按 `Adload(Excluding Pseudo Ads)` 匹配。 |
| `Adload(Excluding Pseudo Ads)` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `sum([show_count] - [pseudo_ads_show_count]) / sum([search_result_show_cnt])` | log PV=1132；log UV=36；rank=64；Top20阈值=122。 |
| `Adload (Excluding Pseudo Ads)` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `sum([Ad Show] - [Pseudo Ads Show]) / sum([Search Result Show Count]+ [Inner Result Show Count])` | log PV=209；log UV=12；rank=41；Top20阈值=175。 |
| `Adload (Excluding Pseudo Ads)` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `sum([Ad Show] - [Pseudo Ads Show]) / sum([Search Result Show Count])` | log PV=39；log UV=3；rank=83；Top20阈值=175。 |

## 相关页面

- 相关 datasets：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md), [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)
- 相关 tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 相关维度：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md), [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md), [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `4` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
