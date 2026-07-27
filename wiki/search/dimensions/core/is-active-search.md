---
business: search
type: dimension
title: "is_active_search"
created: "2026-07-27"
updated: "2026-07-27"
description: "1. user active search 0，not active search"
status: "partial"
tags:
  - dimension
  - "public_large"
---

# Dimension: `is_active_search`

## 维度定义

- 定义：1. user active search 0，not active search
- 业务对象：dataset row
- 默认口径：读取已导入字段表中的 Aeolus 消费层字段；最大 heat=`3367`，维度页 Top 20% 阈值=`36`。
- 维护类型：`public_large`。命中公共大维度：分区 / 时间 / 区域字段，或在大量 dataset 中复用。
- core / other 判定：`core`。满足维度 core 条件：Top 20% 热度、多 dataset 复用，或高价值业务切分。

## 拆分规则

- 拆分方式：按该字段取值分组 / 过滤。
- 生成逻辑：`is_active_search`；`CASE WHEN [search_new_source] IN ('normal_search', 'search_sug', 'search_history', 'voice_input','interest_point_module') THEN 1 ELSE 0 end`；``is_active_search[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]``；``is_active_search[dwa_search_traffic_ad_intent_stats_di_utc0_view]``；``is_active_search[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]``
- 新增值处理：字段表未提供枚举治理规则；新增枚举应优先回到来源 dataset / table 验证。

## 枚举含义

- 枚举来源：本次字段表未导出稳定枚举全集。
- 默认值 / 兜底值：如表达式中出现 `Other`、`Unknown`、`-1`、`-2`，需按所在 dataset 的表达式解释。
- 枚举 caveat：本页不把消费层展示名推断为生产枚举定义。

## 取值口径

- 来源字段 / 表达式：`is_active_search`；`CASE WHEN [search_new_source] IN ('normal_search', 'search_sug', 'search_history', 'voice_input','interest_point_module') THEN 1 ELSE 0 end`；``is_active_search[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]``；``is_active_search[dwa_search_traffic_ad_intent_stats_di_utc0_view]``；``is_active_search[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]``
- 来源表：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 过滤条件：以所在 dataset 的默认过滤和查询条件为准；字段表本身不提供额外过滤语义。
- 时间 / 分区要求：如字段为 `p_date` / `date` / `hour` / `zone`，按 dataset / table 分区说明使用。
- 生成任务：未在本次字段导入中展开 Dorado / Oceanus 生产任务。

## 适用范围

- 适用业务问题：用于 Search 相关 dataset 中按 `is_active_search` 做拆分、过滤或下钻。
- 适用统计粒度：以所在 dataset 暴露的行粒度和指标预聚合状态为准。
- 适用过滤条件：复用前先确认 dataset 默认过滤、时区和分区。
- 不适用范围：不能仅凭本页将同名字段推广到其他业务目录或未导入的 dataset。
- 常见误解：dataset 展示名、表达式字段和底表字段可能不同；同名不必然代表完全同口径。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `is_active_search` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `is_active_search` | heat=3367；data_type=`string`。 |
| `is_active_search` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | `is_active_search` | heat=1617；data_type=`string`。 |
| `Is Active Search` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `is_active_search` | heat=1103；data_type=`int`。 |
| `is_active_search` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `CASE WHEN [search_new_source] IN ('normal_search', 'search_sug', 'search_history', 'voice_input','interest_point_module') THEN 1 ELSE 0 end` | 来源字段：`search_new_source`；heat=215。 |
| `is_active_search` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `CASE WHEN [search_new_source] IN ('normal_search', 'search_sug', 'search_history', 'voice_input','interest_point_module') THEN 1 ELSE 0 end` | 来源字段：`search_new_source`；heat=24。 |
| `Is Active Search` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `is_active_search` | heat=22；data_type=`int`。 |
| `is_active_search[stats]` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | ``is_active_search[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]`` | heat=0；data_type=`int`。 |
| `is_active_search[stats]` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | ``is_active_search[dwa_search_traffic_ad_intent_stats_di_utc0_view]`` | heat=0；data_type=`int`。 |
| `Is Active Search` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | `is_active_search` | heat=0；data_type=`int`。 |
| `is_active_search[stats]` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | ``is_active_search[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]`` | heat=0；data_type=`string`。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)、[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)；维护类型要求只保留代表性链接，全量来源见上方差异表和 raw 字段表。
- 相关 tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 缺失 table 链接：无；或字段表只返回 Hive placeholder / 消费层表达式。
## 证据

- raw 证据：[aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md)、[aeolus-dataset-1252739-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1252739-field-check-2026-07-27.md)、[aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md)、[aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md)、[aeolus-dataset-1281437-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1281437-field-check-2026-07-27.md)、[aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)、[aeolus-dataset-1275749-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1275749-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `10` 条字段行，覆盖 `7` 个 dataset。
