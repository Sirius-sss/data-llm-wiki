---
business: search
type: metric
title: "show_count"
created: "2026-07-24"
updated: "2026-07-24"
metric_level: "core"
description: "TTSA Adgap&Start Position 数据集中的 show_count 指标，heat=143，用于 search adgap / start position 看板消费。"
owner: "liuhaotian.leeyx"
status: "verified"
tags:
  - metric
  - adgap
  - show
---

# Metric: `show_count`

## 原子指标

- 原子指标：`show_count`。
- 来源表 / 字段：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md) / `show_count`。
- 聚合方式：生产 SQL 先在底层明细聚合 `show_count`，DWA / Aeolus 消费层读取或汇总预聚合字段 `show_count`。

## 业务定义

- 定义：统计当前 adgap / start position 分组下广告在屏展现次数，用于和 PV、成本、UV 一起观察 gap 分布下的广告供给和展示规模。
- 指标类型：core；Aeolus 字段热度 `heat=143`，按本次 ingest 规则 `heat > 0` 为 core，`heat = 0` 为 other。
- 统计粒度：DWA 表日分区预聚合行；在 Aeolus 中按查询维度继续聚合。

## 口径

- 分子：`sum(show_count)` 或读取 DWA 已聚合字段，取决于查询层级。
- 分母：不适用。
- 时间 / 分区：`p_date` 日分区，`zone` 区域分区；Aeolus required row filter 为 `p_date=${date}`。
- 过滤条件：继承 `tag` 数据范围、`Adgap Or Start Position(必选)` 模式选择，以及看板查询条件。
- 消费层默认口径：Aeolus dataset `1292403` 字段表达式为 `show_count`。

## SQL 证据片段

```sql
-- 生产 SQL 片段：Dorado task 304619927 / adgap part
SELECT
    search_tab,
    search_new_source,
    country_code,
    rit,
    sum(show_count) AS show_count
FROM (...)
GROUP BY search_tab, search_new_source, country_code, rit, g_pos, ad_gap, tag, ecom_intent_cate, is_local_service_poi_strong_intent;
```

## 边界说明

- 适用范围：TTSA adgap / start position 看板，以及基于 DWA 预聚合表的 search adgap 分析。
- 不适用范围：需要重算底层 show 事件、pseudo / soft 排除逻辑、或重新定义用户去重时，应回到 producer SQL 和底层 DWD 表。
- 相近指标差异：`search_pv` 是搜索 PV，`show_count` 是广告展现次数，`detection_uv` 是去重用户覆盖，`avgstartpos` 是首广告位置加权均值。
- 证据状态：verified；字段角色、表达式和热度来自 Aeolus 字段检查，底表关系来自 dataset / table / pipeline 证据。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `show_count` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | show_count | Aeolus dataset 1274164 消费层字段，type=`int`，heat=159；底表来源见新增 table 页面。 |
| `show_count` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | `show_count` | Aeolus 消费层字段，heat=143。 |

## 相关页面

- 相关 datasets：[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md), [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)
- 相关 tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md), [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- 相关维度：[adgap](/wiki/search/dimensions/core/adgap.md)、[start_position](/wiki/search/dimensions/core/start-position.md)、[Search Tab](/wiki/search/dimensions/core/search-tab-display.md)、[tag](/wiki/search/dimensions/core/tag.md)、[is_ecom_intent](/wiki/search/dimensions/core/is-ecom-intent.md)、[is_local_service_poi_strong_intent](/wiki/search/dimensions/core/is-local-service-poi-strong-intent.md)
- 相关 pipeline / 血缘：[search-adgap-intent-demo-lineage](/wiki/search/pipelines/search-adgap-intent-demo-lineage.md)

## 证据

- raw 证据：[aeolus-dataset-1292403-field-check-2026-07-24.md](/raw/references/aeolus-dataset-1292403-field-check-2026-07-24.md)；[search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md)；[pasted_file1_search_gap.sql](/raw/code/pasted_file1_search_gap.sql), [aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)；[ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md](/raw/references/ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md)
- 线上入口：[Aeolus dataset 1292403](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292403?appId=801258&belong=1), [Aeolus dataset 1274164](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1)
