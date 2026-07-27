---
business: search
type: metric
title: "bpm_dollar_rebate_cost"
created: "2026-07-27"
updated: "2026-07-27"
metric_level: "core"
description: "The amount of rebate money you have spent on your ads.The exchange rate used is the rate closest to when the billing record was updated . The currency is USD and the unit is 1/100000 dollar"
status: "partial"
tags:
  - metric
  - "foundation"
---

# Metric: `bpm_dollar_rebate_cost`

## 原子指标

- 原子指标：`bpm_dollar_rebate_cost`
- 来源表 / 字段：未核到已建 table wiki 页；以 dataset 字段表达式为当前证据。
- 聚合方式：读取 dataset 消费层字段；是否已预聚合需结合来源表 SQL 补证

## 业务定义

- 定义：The amount of rebate money you have spent on your ads.The exchange rate used is the rate closest to when the billing record was updated . The currency is USD and the unit is 1/100000 dollar
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`foundation`。命中基础公共指标：基础 PV/展现/点击/转化/成本/收入/比率类指标，或基础指标在多个 dataset 中复用。
- core / other 判定：`core`。满足指标 core 条件：Top 20% 热度、基础公共指标，或多 dataset 复用。

## 口径

- 分子：`bpm_dollar_rebate_cost`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；字段表未单独导出分母字段。
- 时间 / 分区：默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 口径。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：最大 heat=`0`，指标页 Top 20% 阈值=`7`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式
bpm_dollar_rebate_cost
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `bpm_dollar_rebate_cost` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段表和 dataset 链接，生产 SQL / DataPi 官方定义需要后续补证。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `bpm_dollar_rebate_cost` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | `bpm_dollar_rebate_cost` | heat=0；data_type=`float`。 |
| `bpm_dollar_rebate_cost` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `bpm_dollar_rebate_cost` | heat=0；data_type=`float`。 |
| `bpm_dollar_rebate_cost` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `bpm_dollar_rebate_cost` | heat=0；data_type=`float`。 |
| `bpm_dollar_rebate_cost` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `bpm_dollar_rebate_cost` | heat=0；data_type=`float`。 |

## 相关页面

- 相关 datasets：[Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)、[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)、[Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md)、[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)
- 相关 tables：暂无已建 table wiki 链接。
- 缺失 table 链接：`dm_ad.hive_sql-table-1`
## 证据

- raw 证据：[aeolus-dataset-1291871-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1291871-field-check-2026-07-27.md)、[aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)、[aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md)、[aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `4` 条字段行，覆盖 `4` 个 dataset。
