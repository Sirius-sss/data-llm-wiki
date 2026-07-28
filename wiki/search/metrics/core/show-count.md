---
business: search
type: metric
title: "show_count"
created: "2026-07-27"
updated: "2026-07-28"
metric_level: "core"
description: "The number of times your ads were on screen."
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `show_count`

## 原子指标

- 原子指标：`show_count`
- 来源表 / 字段：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 聚合方式：以 Aeolus dataset 字段表达式为准；如需 verified 口径，仍需回到生产 SQL / DataPi 补证。

## 业务定义

- 定义：The number of times your ads were on screen.
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。
- core / other 判定：`core`。在同 dataset 指标日志热度 Top 20%。；基础公共指标或跨多个核心 dataset 复用的通用指标。

## 口径

- 分子：`show_count`; `` `show_count[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]` ``; `` `show_count[dwa_search_traffic_ad_intent_stats_di_utc0_view]` ``; `` `show_count[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]` ``
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；日志快照不单独证明分母生产口径。
- 时间 / 分区：日志热度窗口为 `2026-01-28` 至 `2026-07-26`，字段业务口径默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 设置。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：采用 Aeolus query log 的 `dataset_field_uv` 作为主热度、`dataset_field_pv` 作为辅热度；最大 log UV=`182`，最大 log PV=`20875`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式；生产 SQL 口径需后续补证
show_count
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `show_count` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式、默认过滤或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段日志热度、dataset 链接和 Aeolus 表达式，生产 SQL / DataPi 官方定义需要后续补证。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `show_count` | 20875 | 182 | 4/609 | 是 | core | foundation |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `show_count` | 14811 | 32 | 29/362 | 是 | core | foundation |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `show_count[stats]` | 0 | 0 | 206/362 | 否 | core | foundation |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `show_count[stats]` | 0 | 0 | 412/875 | 否 | core | foundation |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `show_count[stats]` | 0 | 0 | 298/875 | 否 | core | foundation |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `show_count` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `show_count` | log PV=14811；log UV=32；rank=29；Top20阈值=73。 |
| `show_count[stats]` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `` `show_count[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]` `` | log PV=0；log UV=0；rank=206；Top20阈值=73。 |
| `show_count` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `show_count` | log PV=20875；log UV=182；rank=4；Top20阈值=122。 |
| `show_count[stats]` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `` `show_count[dwa_search_traffic_ad_intent_stats_di_utc0_view]` `` | log PV=0；log UV=0；rank=412；Top20阈值=175。 |
| `show_count[stats]` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `` `show_count[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]` `` | log PV=0；log UV=0；rank=298；Top20阈值=175。 |
| `show_count` | [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) | `show_count` | heat=3365；data_type=`int`。 |
| `show_count` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | `show_count` | heat=1238；data_type=`int`。 |
| `show_count` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `show_count` | heat=328；data_type=`int`。 |
| `show_count` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | `show_count` | heat=84；data_type=`int`。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md), [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md), [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md), [ttsa-ads-query-analysis-dataset-global-utc0](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md), [ttsa-daily-query-dataset-global-utc0](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md), [search-adengine-stats-sg](/wiki/search/datasets/search-adengine-stats-sg.md), [ttsa-adgap-start-position](/wiki/search/datasets/ttsa-adgap-start-position.md)
- 相关 tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 相关维度：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md), [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md), [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `5` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
