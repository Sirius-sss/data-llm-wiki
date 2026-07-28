---
business: search
type: metric
title: "CTR"
created: "2026-07-27"
updated: "2026-07-28"
metric_level: "core"
description: "点击率｜Click rate(Click count/Show count)"
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `CTR`

## 原子指标

- 原子指标：`CTR`
- 来源表 / 字段：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 聚合方式：以 Aeolus dataset 字段表达式为准；如需 verified 口径，仍需回到生产 SQL / DataPi 补证。

## 业务定义

- 定义：点击率｜Click rate(Click count/Show count)
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。
- core / other 判定：`core`。在同 dataset 指标日志热度 Top 20%。；基础公共指标或跨多个核心 dataset 复用的通用指标。

## 口径

- 分子：`sum([click_count])/sum([show_count])`; `sum([click_count]) / sum([show_count])`; `sum([Ad Click]) / sum([Ad Show])`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；日志快照不单独证明分母生产口径。
- 时间 / 分区：日志热度窗口为 `2026-01-28` 至 `2026-07-26`，字段业务口径默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 设置。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：采用 Aeolus query log 的 `dataset_field_uv` 作为主热度、`dataset_field_pv` 作为辅热度；最大 log UV=`26`，最大 log PV=`8329`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式；生产 SQL 口径需后续补证
sum([click_count])/sum([show_count])
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `CTR` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式、默认过滤或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段日志热度、dataset 链接和 Aeolus 表达式，生产 SQL / DataPi 官方定义需要后续补证。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `CTR` | 8329 | 26 | 55/362 | 是 | core | foundation |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `CTR` | 203 | 15 | 112/609 | 是 | core | foundation |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `CTR` | 13 | 2 | 152/875 | 是 | core | foundation |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `CTR` | 0 | 0 | 808/875 | 否 | core | foundation |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `CTR` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `sum([click_count])/sum([show_count])` | log PV=8329；log UV=26；rank=55；Top20阈值=73。 |
| `CTR` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `sum([click_count]) / sum([show_count])` | log PV=203；log UV=15；rank=112；Top20阈值=122。 |
| `CTR` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `sum([Ad Click]) / sum([Ad Show])` | log PV=13；log UV=2；rank=152；Top20阈值=175。 |
| `CTR` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `sum([Ad Click]) / sum([Ad Show])` | log PV=0；log UV=0；rank=808；Top20阈值=175。 |
| `CTR` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | `sum([Ad Click]) / sum([Ad Show])` | 来源字段：`click_count, show_count`；heat=635。 |
| `CTR` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | `sum(`click_count`)/sum(`show_count`)` | 来源字段：`click_count, show_count`；heat=419。 |
| `CTR` | [TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) | `SUM(`click_count_1d`)/SUM(`show_count_1d`)` | 来源字段：`click_count_1d, show_count_1d`；heat=385。 |
| `CTR` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `SUM(click_count)/SUM(show_count)` | 来源字段：`click_count, show_count`；heat=148。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md), [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md), [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md), [ttsa-intent-ad-stats-only-search-sg](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md), [ttsa-daily-query-dataset-global-utc0](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md), [ttsa-model-diff-v3-sg](/wiki/search/datasets/ttsa-model-diff-v3-sg.md), [search-adengine-stats-sg](/wiki/search/datasets/search-adengine-stats-sg.md)
- 相关 tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 相关维度：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md), [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md), [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `4` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
