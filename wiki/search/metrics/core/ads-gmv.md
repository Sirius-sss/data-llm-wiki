---
business: search
type: metric
title: "ads_gmv"
created: "2026-07-27"
updated: "2026-07-27"
metric_level: "core"
description: "Search 业务字段 `ads_gmv` 的指标页，记录消费层计算表达式、来源 dataset 和使用边界。"
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `ads_gmv`

## 原子指标

- 原子指标：`ads_gmv`
- 来源表 / 字段：[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)、[ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md)、[ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- 聚合方式：读取 dataset 消费层字段；是否已预聚合需结合来源表 SQL 补证

## 业务定义

- 定义：字段表未提供更完整业务定义；本页按 Aeolus dataset 暴露字段沉淀消费层指标口径。
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。命中基础公共指标：基础 PV/展现/点击/转化/成本/收入/比率类指标，或基础指标在多个 dataset 中复用。
- core / other 判定：`core`。满足指标 core 条件：Top 20% 热度、基础公共指标，或多 dataset 复用。

## 口径

- 分子：`ads_gmv`；``ads_gmv[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]``；``ads_gmv[dwa_search_traffic_ad_intent_stats_di_utc0_view]``；``ads_gmv[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]``
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；字段表未单独导出分母字段。
- 时间 / 分区：默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 口径。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：最大 heat=`24`，指标页 Top 20% 阈值=`7`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式
ads_gmv
-- variant 2
`ads_gmv[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]`
-- variant 3
`ads_gmv[dwa_search_traffic_ad_intent_stats_di_utc0_view]`
-- variant 4
`ads_gmv[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]`
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `ads_gmv` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段表和 dataset 链接，生产 SQL / DataPi 官方定义需要后续补证。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `ads_gmv` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | `ads_gmv` | heat=24；data_type=`float`。 |
| `ads_gmv` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | `ads_gmv` | heat=15；data_type=`int`。 |
| `ads_gmv[stats]` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | ``ads_gmv[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]`` | heat=0；data_type=`float`。 |
| `ads_gmv[stats]` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | ``ads_gmv[dwa_search_traffic_ad_intent_stats_di_utc0_view]`` | heat=0；data_type=`float`。 |
| `ads_gmv` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `ads_gmv` | heat=0；data_type=`float`。 |
| `ads_gmv[stats]` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | ``ads_gmv[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]`` | heat=0；data_type=`float`。 |

## 相关页面

- 相关 datasets：[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)、[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)、[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)、[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)、[Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md)
- 相关 tables：[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)、[ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md)、[ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- 缺失 table 链接：无；或字段表只返回 Hive placeholder / 消费层表达式。
## 证据

- raw 证据：[aeolus-dataset-1275749-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1275749-field-check-2026-07-27.md)、[aeolus-dataset-1252739-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1252739-field-check-2026-07-27.md)、[aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md)、[aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)、[aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `6` 条字段行，覆盖 `5` 个 dataset。
