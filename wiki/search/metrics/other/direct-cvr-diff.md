---
business: search
type: metric
title: "direct_cvr_diff"
created: "2026-07-27"
updated: "2026-07-27"
metric_level: "derived"
description: "Difference in direct cvr"
status: "partial"
tags:
  - metric
  - "local"
---

# Metric: `direct_cvr_diff`

## 原子指标

- 原子指标：`direct_cvr_diff`
- 来源表 / 字段：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)
- 聚合方式：sum

## 业务定义

- 定义：Difference in direct cvr
- 指标类型：derived
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`local`。未命中基础公共指标，按局部指标维护。
- core / other 判定：`other`。未满足 core 条件，或属于低热局部 / 模型中间字段，落 other。

## 口径

- 分子：`sum([e_convert_count_1d])/sum([direct_shopping_cnt_1d]) - 1`；`sum([e_convert_count])/sum([direct_shopping_cnt]) - 1`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；字段表未单独导出分母字段。
- 时间 / 分区：默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 口径。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：最大 heat=`4`，指标页 Top 20% 阈值=`7`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式
sum([e_convert_count_1d])/sum([direct_shopping_cnt_1d]) - 1
-- variant 2
sum([e_convert_count])/sum([direct_shopping_cnt]) - 1
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `direct_cvr_diff` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段表和 dataset 链接，生产 SQL / DataPi 官方定义需要后续补证。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `direct_cvr_diff` | [TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) | `sum([e_convert_count_1d])/sum([direct_shopping_cnt_1d]) - 1` | 来源字段：`direct_shopping_cnt_1d, e_convert_count_1d`；heat=4。 |
| `direct_cvr_diff` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `sum([e_convert_count])/sum([direct_shopping_cnt]) - 1` | 来源字段：`direct_shopping_cnt, e_convert_count`；heat=0。 |

## 相关页面

- 相关 datasets：[TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md)、[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)
- 相关 tables：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)
- 缺失 table 链接：无；或字段表只返回 Hive placeholder / 消费层表达式。
## 证据

- raw 证据：[aeolus-dataset-1280608-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1280608-field-check-2026-07-27.md)、[aeolus-dataset-1281437-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1281437-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `2` 条字段行，覆盖 `2` 个 dataset。
