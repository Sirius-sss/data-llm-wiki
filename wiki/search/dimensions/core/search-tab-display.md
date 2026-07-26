---
business: search
type: dimension
title: "Search Tab"
created: "2026-07-24"
updated: "2026-07-24"
description: "TTSA Adgap&Start Position 数据集中的 Search Tab 维度，heat=925，用于 search adgap / start position 看板拆分。"
owner: "liuhaotian.leeyx"
status: "verified"
tags:
  - dimension
  - adgap
---

# Dimension: `Search Tab`

## 维度定义

- 定义：`if([If Monetize] = 1, [search_tab], 'Other')`。
- 业务对象：dataset row / search entrance。
- 默认口径：`if([If Monetize] = 1, [search_tab], 'Other')`。

## 拆分规则

- 拆分方式：先判断入口是否属于可商业化搜索入口，命中时保留 `search_tab`，否则归为 `Other`。
- 生成逻辑：Aeolus dataset `1292403` 字段表达式为 `if([If Monetize] = 1, [search_tab], 'Other')`。
- 新增值处理：新枚举或新分桶应先回到 Aeolus 字段配置、底表生产 SQL 或 PRD 证据核验，再更新本页。

## 枚举含义

- 具体 search tab：可商业化入口原值。
- `Other`：不在 If Monetize 入口集合内的搜索入口。
- 枚举 caveat：除本页列明的固定枚举外，其余取值以 Aeolus 字段配置和底表实际枚举为准。

## 取值口径

- 来源字段 / 表达式：`if([If Monetize] = 1, [search_tab], 'Other')`。
- 来源表：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)。
- 过滤条件：继承 `p_date=${date}`、`zone`、`tag` 和看板查询过滤。
- 时间 / 分区要求：`p_date` 日分区，`zone` 区域分区。
- 生成任务：Dorado / Oceanus producer `dwa_search_traffic_adgap_di_utc0`；消费层由 Aeolus dataset `1292403` 暴露。

## 适用范围

- 适用业务问题：search adgap / start position 看板的过滤、分组和字段解释。
- 适用统计粒度：DWA 表日分区预聚合行和 Aeolus 查询结果行。
- 适用过滤条件：必须结合 `p_date`，并按需要选择 `tag` 与 `Adgap Or Start Position(必选)`。
- 不适用范围：其他 search 数据集、其他业务线或底层明细重算场景不能直接复用本页口径。
- 常见误解：不同于底层原始字段 `search_tab`，该展示字段会把非商业化入口折叠为 `Other`。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `Search Tab` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | `if([If Monetize] = 1, [search_tab], 'Other')` | Aeolus 消费层字段，heat=925。 |

## 相关页面

- 相关 datasets：[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md)
- 相关 tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- 相关指标：[search_pv](/wiki/search/metrics/core/search-pv.md)、[show_count](/wiki/search/metrics/core/show-count.md)、[dollar_cost](/wiki/search/metrics/core/dollar-cost.md)、[detection_uv](/wiki/search/metrics/other/detection-uv.md)
- 相关 pipeline / 血缘：[search-adgap-intent-demo-lineage](/wiki/search/pipelines/search-adgap-intent-demo-lineage.md)

## 证据

- raw 证据：[aeolus-dataset-1292403-field-check-2026-07-24.md](/raw/references/aeolus-dataset-1292403-field-check-2026-07-24.md)；[search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md)；[adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)
- 线上入口：[Aeolus dataset 1292403](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292403?appId=801258&belong=1)
