---
business: search
type: dimension
title: "Region"
created: "2026-07-24"
updated: "2026-07-24"
description: "TTSA Adgap&Start Position 数据集中的 Region 维度，heat=15，用于 search adgap / start position 看板拆分。"
owner: "liuhaotian.leeyx"
status: "verified"
tags:
  - dimension
  - adgap
---

# Dimension: `Region`

## 维度定义

- 定义：`if(country_code = 'US', 'US', 'ROW')`。
- 业务对象：country grouping / dataset row。
- 默认口径：`if(country_code = 'US', 'US', 'ROW')`。

## 拆分规则

- 拆分方式：按 US 与 ROW 分组。
- 生成逻辑：Aeolus dataset `1292403` 字段表达式为 `if(country_code = 'US', 'US', 'ROW')`。
- 新增值处理：新枚举或新分桶应先回到 Aeolus 字段配置、底表生产 SQL 或 PRD 证据核验，再更新本页。

## 枚举含义

- `US`：country_code 为 US。
- `ROW`：非 US 国家。
- 枚举 caveat：除本页列明的固定枚举外，其余取值以 Aeolus 字段配置和底表实际枚举为准。

## 取值口径

- 来源字段 / 表达式：`if(country_code = 'US', 'US', 'ROW')`。
- 来源表：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)。
- 过滤条件：继承 `p_date=${date}`、`zone`、`tag` 和看板查询过滤。
- 时间 / 分区要求：`p_date` 日分区，`zone` 区域分区。
- 生成任务：Dorado / Oceanus producer `dwa_search_traffic_adgap_di_utc0`；消费层由 Aeolus dataset `1292403` 暴露。

## 适用范围

- 适用业务问题：search adgap / start position 看板的过滤、分组和字段解释。
- 适用统计粒度：DWA 表日分区预聚合行和 Aeolus 查询结果行。
- 适用过滤条件：必须结合 `p_date`，并按需要选择 `tag` 与 `Adgap Or Start Position(必选)`。
- 不适用范围：其他 search 数据集、其他业务线或底层明细重算场景不能直接复用本页口径。
- 常见误解：Region 是国家分组，不是底表物理 `zone` 分区。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `Region` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | CASE WHEN`country_code`in ('ID','MY','PH','SG','TH','VN') THEN 'SEA' WHEN `country_code` in ('US') THEN 'US' WHEN `country_code`in ('GB','UK') THEN 'UK' WHEN `country_code`in ('ES','IE','DE','IT','FR') THEN 'EU(Exclud... | Aeolus dataset 1274164 消费层字段，type=`string`，heat=323；底表来源见新增 table 页面。 |
| `Region` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | `if(country_code = 'US', 'US', 'ROW')` | Aeolus 消费层字段，heat=15。 |

## 相关页面

- 相关 datasets：[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md), [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)
- 相关 tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md), [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- 相关指标：[search_pv](/wiki/search/metrics/core/search-pv.md)、[show_count](/wiki/search/metrics/core/show-count.md)、[dollar_cost](/wiki/search/metrics/core/dollar-cost.md)、[detection_uv](/wiki/search/metrics/other/detection-uv.md)
- 相关 pipeline / 血缘：[search-adgap-intent-demo-lineage](/wiki/search/pipelines/search-adgap-intent-demo-lineage.md)

## 证据

- raw 证据：[aeolus-dataset-1292403-field-check-2026-07-24.md](/raw/references/aeolus-dataset-1292403-field-check-2026-07-24.md)；[search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md)；[adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md), [aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)；[ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md](/raw/references/ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md)
- 线上入口：[Aeolus dataset 1292403](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292403?appId=801258&belong=1), [Aeolus dataset 1274164](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1)
