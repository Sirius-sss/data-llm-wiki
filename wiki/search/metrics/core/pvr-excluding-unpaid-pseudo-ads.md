---
business: search
type: metric
title: "PVR (Excluding Unpaid Pseudo Ads)"
created: "2026-07-27"
updated: "2026-07-27"
metric_level: "derived"
description: "Search 业务字段 `PVR (Excluding Unpaid Pseudo Ads)` 的指标页，记录消费层计算表达式、来源 dataset 和使用边界。"
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `PVR (Excluding Unpaid Pseudo Ads)`

## 原子指标

- 原子指标：`PVR (Excluding Unpaid Pseudo Ads)`
- 来源表 / 字段：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)
- 聚合方式：sum

## 业务定义

- 定义：字段表未提供更完整业务定义；本页按 Aeolus dataset 暴露字段沉淀消费层指标口径。
- 指标类型：derived
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。命中基础公共指标：基础 PV/展现/点击/转化/成本/收入/比率类指标，或基础指标在多个 dataset 中复用。
- core / other 判定：`core`。满足指标 core 条件：Top 20% 热度、基础公共指标，或多 dataset 复用。

## 口径

- 分子：`sum(if([Search Tab]='inner_flow_video',[Inner Ad Show PV],[ad_show_pv_without_pseudo_ads_no_lift1])) / sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))`；`sum([Ad Show PV (Excluding Unpaid Pseudo Ads)]) / sum([Search PV])`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；字段表未单独导出分母字段。
- 时间 / 分区：默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 口径。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：最大 heat=`21`，指标页 Top 20% 阈值=`7`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式
sum(if([Search Tab]='inner_flow_video',[Inner Ad Show PV],[ad_show_pv_without_pseudo_ads_no_lift1])) / sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))
-- variant 2
sum([Ad Show PV (Excluding Unpaid Pseudo Ads)]) / sum([Search PV])
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `PVR (Excluding Unpaid Pseudo Ads)` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段表和 dataset 链接，生产 SQL / DataPi 官方定义需要后续补证。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `PVR (Excluding Unpaid Pseudo Ads)` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `sum(if([Search Tab]='inner_flow_video',[Inner Ad Show PV],[ad_show_pv_without_pseudo_ads_no_lift1])) / sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))` | 来源字段：`ad_show_pv_without_pseudo_ads_no_lift1, ecom_content_show_pv, inner_ad_show_pv, inner_search_pv, search_pv, search_tab`；heat=21。 |
| `PVR (Excluding Unpaid Pseudo Ads)` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `sum([Ad Show PV (Excluding Unpaid Pseudo Ads)]) / sum([Search PV])` | 来源字段：`ad_show_pv_without_pseudo_ads_no_lift1, search_pv`；heat=7。 |
| `PVR (Excluding Unpaid Pseudo Ads)` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `sum([Ad Show PV (Excluding Unpaid Pseudo Ads)]) / sum([Search PV])` | 来源字段：`ad_show_pv_without_pseudo_ads_no_lift1, search_pv`；heat=0。 |

## 相关页面

- 相关 datasets：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)、[Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md)、[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)
- 相关 tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)
- 缺失 table 链接：无；或字段表只返回 Hive placeholder / 消费层表达式。
## 证据

- raw 证据：[aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md)、[aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md)、[aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `3` 条字段行，覆盖 `3` 个 dataset。
