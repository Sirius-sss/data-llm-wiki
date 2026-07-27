---
business: search
type: metric
title: "Ad Show PV"
created: "2026-07-27"
updated: "2026-07-27"
metric_level: "core"
description: "valid show pv"
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `Ad Show PV`

## 原子指标

- 原子指标：`Ad Show PV`
- 来源表 / 字段：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)
- 聚合方式：sum

## 业务定义

- 定义：valid show pv
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。命中基础公共指标：基础 PV/展现/点击/转化/成本/收入/比率类指标，或基础指标在多个 dataset 中复用。
- core / other 判定：`core`。满足指标 core 条件：Top 20% 热度、基础公共指标，或多 dataset 复用。

## 口径

- 分子：`show_valid_pv`；``show_valid_pv``；`sum(if([Search Tab]='inner_flow_video',[Inner Ad Show PV],[Outer Ad Show PV]))`；`ad_show_pv`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；字段表未单独导出分母字段。
- 时间 / 分区：默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 口径。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：最大 heat=`142`，指标页 Top 20% 阈值=`7`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式
show_valid_pv
-- variant 2
`show_valid_pv`
-- variant 3
sum(if([Search Tab]='inner_flow_video',[Inner Ad Show PV],[Outer Ad Show PV]))
-- variant 4
ad_show_pv
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `Ad Show PV` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段表和 dataset 链接，生产 SQL / DataPi 官方定义需要后续补证。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `Ad Show PV` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `show_valid_pv` | heat=142；data_type=`int`。 |
| `Ad Show PV` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | ``show_valid_pv`` | 来源字段：`show_valid_pv`；heat=21。 |
| `Ad Show PV` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `show_valid_pv` | heat=1；data_type=`int`。 |
| `Ad Show PV` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `sum(if([Search Tab]='inner_flow_video',[Inner Ad Show PV],[Outer Ad Show PV]))` | 来源字段：`ad_show_pv, inner_ad_show_pv, search_tab`；heat=0。 |
| `ad_show_pv` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `ad_show_pv` | heat=0；data_type=`int`。 |

## 相关页面

- 相关 datasets：[Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md)、[Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)、[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)、[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)
- 相关 tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)
- 缺失 table 链接：`dm_ad.hive_sql-table-1`
## 证据

- raw 证据：[aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md)、[aeolus-dataset-1291871-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1291871-field-check-2026-07-27.md)、[aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)、[aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `5` 条字段行，覆盖 `4` 个 dataset。
