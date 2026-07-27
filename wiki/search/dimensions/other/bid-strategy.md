---
business: search
type: dimension
title: "Bid Strategy"
created: "2026-07-27"
updated: "2026-07-27"
description: "Search 业务字段 `Bid Strategy` 的维度页，记录消费层取值、来源 dataset 和使用边界。"
status: "partial"
tags:
  - dimension
  - "local"
---

# Dimension: `Bid Strategy`

## 维度定义

- 定义：字段表未提供更完整业务定义；本页按 Aeolus dataset 暴露字段沉淀消费层维度口径。
- 业务对象：dataset row
- 默认口径：读取已导入字段表中的 Aeolus 消费层字段；最大 heat=`10`，维度页 Top 20% 阈值=`36`。
- 维护类型：`local`。未命中公共大维度或共享核心维度，按局部维度维护。
- core / other 判定：`other`。未满足 core 条件，作为 other 维度按需维护。

## 拆分规则

- 拆分方式：按该字段取值分组 / 过滤。
- 生成逻辑：`case when [deep_bid_type] = 108 then 'Min Roas' when [deep_bid_type] = 109 then 'High Value' when [smart_bid_type]=0 then 'Cost Cap' when [smart_bid_type]=7 then 'No Bid' end`；`bid_strategy`
- 新增值处理：字段表未提供枚举治理规则；新增枚举应优先回到来源 dataset / table 验证。

## 枚举含义

- 枚举来源：本次字段表未导出稳定枚举全集。
- 默认值 / 兜底值：如表达式中出现 `Other`、`Unknown`、`-1`、`-2`，需按所在 dataset 的表达式解释。
- 枚举 caveat：本页不把消费层展示名推断为生产枚举定义。

## 取值口径

- 来源字段 / 表达式：`case when [deep_bid_type] = 108 then 'Min Roas' when [deep_bid_type] = 109 then 'High Value' when [smart_bid_type]=0 then 'Cost Cap' when [smart_bid_type]=7 then 'No Bid' end`；`bid_strategy`
- 来源表：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)
- 过滤条件：以所在 dataset 的默认过滤和查询条件为准；字段表本身不提供额外过滤语义。
- 时间 / 分区要求：如字段为 `p_date` / `date` / `hour` / `zone`，按 dataset / table 分区说明使用。
- 生成任务：未在本次字段导入中展开 Dorado / Oceanus 生产任务。

## 适用范围

- 适用业务问题：用于 Search 相关 dataset 中按 `Bid Strategy` 做拆分、过滤或下钻。
- 适用统计粒度：以所在 dataset 暴露的行粒度和指标预聚合状态为准。
- 适用过滤条件：复用前先确认 dataset 默认过滤、时区和分区。
- 不适用范围：不能仅凭本页将同名字段推广到其他业务目录或未导入的 dataset。
- 常见误解：dataset 展示名、表达式字段和底表字段可能不同；同名不必然代表完全同口径。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `Bid Strategy` | [TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) | `case when [deep_bid_type] = 108 then 'Min Roas' when [deep_bid_type] = 109 then 'High Value' when [smart_bid_type]=0 then 'Cost Cap' when [smart_bid_type]=7 then 'No Bid' end` | 来源字段：`deep_bid_type, smart_bid_type`；heat=10。 |
| `bid_strategy` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `bid_strategy` | heat=0；data_type=`int`。 |

## 相关页面

- 相关 datasets：[TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md)、[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)
- 相关 tables：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)
- 缺失 table 链接：无；或字段表只返回 Hive placeholder / 消费层表达式。
## 证据

- raw 证据：[aeolus-dataset-1280608-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1280608-field-check-2026-07-27.md)、[aeolus-dataset-1281437-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1281437-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `2` 条字段行，覆盖 `2` 个 dataset。
