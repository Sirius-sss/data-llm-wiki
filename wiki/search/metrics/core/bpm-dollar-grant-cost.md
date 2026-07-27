---
business: search
type: metric
title: "bpm_dollar_grant_cost"
created: "2026-07-27"
updated: "2026-07-27"
metric_level: "core"
description: "USD grant cost, refers to the USD consumption amount corresponding to platform grants (such as coupons, compensation, etc.)"
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `bpm_dollar_grant_cost`

## 原子指标

- 原子指标：`bpm_dollar_grant_cost`
- 来源表 / 字段：[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)、[ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md)、[ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- 聚合方式：sum

## 业务定义

- 定义：USD grant cost, refers to the USD consumption amount corresponding to platform grants (such as coupons, compensation, etc.)
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。命中基础公共指标：基础 PV/展现/点击/转化/成本/收入/比率类指标，或基础指标在多个 dataset 中复用。
- core / other 判定：`core`。满足指标 core 条件：Top 20% 热度、基础公共指标，或多 dataset 复用。

## 口径

- 分子：`bpm_dollar_grant_cost`；`bpm_dollar_grant_cost/100000`；``bpm_dollar_grant_cost[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]``；``bpm_dollar_grant_cost[dwa_search_traffic_ad_intent_stats_di_utc0_view]``；`sum([bpm_dollar_grant_cost])/100000`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；字段表未单独导出分母字段。
- 时间 / 分区：默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 口径。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：最大 heat=`7`，指标页 Top 20% 阈值=`7`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式
bpm_dollar_grant_cost
-- variant 2
bpm_dollar_grant_cost/100000
-- variant 3
`bpm_dollar_grant_cost[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]`
-- variant 4
`bpm_dollar_grant_cost[dwa_search_traffic_ad_intent_stats_di_utc0_view]`
-- variant 5
sum([bpm_dollar_grant_cost])/100000
-- variant 6
`bpm_dollar_grant_cost[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]`
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `bpm_dollar_grant_cost` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段表和 dataset 链接，生产 SQL / DataPi 官方定义需要后续补证。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `bpm_dollar_grant_cost` | [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) | `bpm_dollar_grant_cost` | heat=7；data_type=`float`。 |
| `bpm_dollar_grant_cost` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | `bpm_dollar_grant_cost/100000` | heat=3；data_type=`float`。 |
| `bpm_dollar_grant_cost` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | `bpm_dollar_grant_cost` | heat=2；data_type=`float`。 |
| `bpm_dollar_grant_cost` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | `bpm_dollar_grant_cost` | heat=0；data_type=`float`。 |
| `bpm_dollar_grant_cost[stats]` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | ``bpm_dollar_grant_cost[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]`` | heat=0；data_type=`float`。 |
| `bpm_dollar_grant_cost[stats]` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | ``bpm_dollar_grant_cost[dwa_search_traffic_ad_intent_stats_di_utc0_view]`` | heat=0；data_type=`float`。 |
| `Bpm Dollar Grant Cost` | [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) | `sum([bpm_dollar_grant_cost])/100000` | 来源字段：`bpm_dollar_grant_cost`；heat=0。 |
| `bpm_dollar_grant_cost` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `bpm_dollar_grant_cost/100000` | heat=0；data_type=`float`。 |
| `bpm_dollar_grant_cost[stats]` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | ``bpm_dollar_grant_cost[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]`` | heat=0；data_type=`float`。 |

## 相关页面

- 相关 datasets：[TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)、[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)、[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)、[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)、[Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)、[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)；`foundation` 指标只保留少量核心消费资产链接，全量来源见上方差异表和 raw 字段表。
- 相关 tables：[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)、[ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md)、[ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- 缺失 table 链接：`dm_ad.hive_sql-table-1`
## 证据

- raw 证据：[aeolus-dataset-1227772-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1227772-field-check-2026-07-27.md)、[aeolus-dataset-1252739-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1252739-field-check-2026-07-27.md)、[aeolus-dataset-1275749-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1275749-field-check-2026-07-27.md)、[aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md)、[aeolus-dataset-1291871-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1291871-field-check-2026-07-27.md)、[aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)、[aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `9` 条字段行，覆盖 `7` 个 dataset。
