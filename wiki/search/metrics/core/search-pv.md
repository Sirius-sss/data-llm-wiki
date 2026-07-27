---
business: search
type: metric
title: "search_pv"
created: "2026-07-27"
updated: "2026-07-27"
metric_level: "core"
description: "search volume"
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `search_pv`

## 原子指标

- 原子指标：`search_pv`
- 来源表 / 字段：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- 聚合方式：sum

## 业务定义

- 定义：search volume
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。命中基础公共指标：基础 PV/展现/点击/转化/成本/收入/比率类指标，或基础指标在多个 dataset 中复用。
- core / other 判定：`core`。满足指标 core 条件：Top 20% 热度、基础公共指标，或多 dataset 复用。

## 口径

- 分子：`search_pv`；``user_pv``；`sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))`；`case when ( search_tab in ( 'tiktok_general', 'musically_general', 'tiktok_video', 'musically_video', 'tiktok_mall', 'tiktok_ecom', 'musically_live', 'tiktok_live', 'tiktok_product_detail', 'tiktok_product', 'tiktok_store', 'tiktok_store_tab', 'tiktok_mall_ph…`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；字段表未单独导出分母字段。
- 时间 / 分区：默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 口径。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：最大 heat=`17170`，指标页 Top 20% 阈值=`7`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式
search_pv
-- variant 2
`user_pv`
-- variant 3
sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))
-- variant 4
case when ( search_tab in ( 'tiktok_general', 'musically_general', 'tiktok_video', 'musically_video', 'tiktok_mall', 'tiktok_ecom', 'musically_live', 'tiktok_live', 'tiktok_product_detail', 'tiktok_product', 'tiktok_store', 'tiktok_store_tab', 'tiktok_mall_ph…
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `search_pv` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段表和 dataset 链接，生产 SQL / DataPi 官方定义需要后续补证。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `search_pv` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | `search_pv` | heat=17170；data_type=`int`。 |
| `search_pv` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `search_pv` | heat=4387；data_type=`int`。 |
| `Search PV` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `search_pv` | heat=1858；data_type=`int`。 |
| `search_pv` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | `search_pv` | heat=739；data_type=`int`。 |
| `Search PV` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `search_pv` | heat=537；data_type=`int`。 |
| `Search PV` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | ``user_pv`` | 来源字段：`user_pv`；heat=275。 |
| `Search PV` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))` | 来源字段：`ecom_content_show_pv, inner_search_pv, search_pv, search_tab`；heat=199。 |
| `search_pv` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | `case when ( search_tab in ( 'tiktok_general', 'musically_general', 'tiktok_video', 'musically_video', 'tiktok_mall', 'tiktok_ecom', 'musically_live', 'tiktok_live', 'tiktok_product_detail', 'tiktok_product', 'tiktok_store', 'tiktok_store_t…` | 来源字段：`search_tab, user_pv`；heat=93。 |
| `search_pv` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `search_pv` | heat=65；data_type=`int`。 |

## 相关页面

- 相关 datasets：[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)、[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)、[Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md)、[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md)、[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)、[Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)；`foundation` 指标只保留少量核心消费资产链接，全量来源见上方差异表和 raw 字段表。
- 相关 tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- 缺失 table 链接：`dm_ad.hive_sql-table-1`
## 证据

- raw 证据：[aeolus-dataset-1252739-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1252739-field-check-2026-07-27.md)、[aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md)、[aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md)、[aeolus-dataset-1292403-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292403-field-check-2026-07-27.md)、[aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)、[aeolus-dataset-1291871-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1291871-field-check-2026-07-27.md)、[aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `9` 条字段行，覆盖 `7` 个 dataset。
