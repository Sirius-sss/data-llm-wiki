---
business: search
type: dimension
title: "zone"
created: "2026-07-27"
updated: "2026-07-28"
description: "zone, row means Non-US,us means US"
status: "partial"
tags:
  - dimension
  - "public_large"
---

# Dimension: `zone`

## 维度定义

- 定义：zone, row means Non-US,us means US
- 业务对象：day / hour partition
- 默认口径：读取已导入字段日志和 Aeolus 消费层字段；最大 log UV=`108`，最大 log PV=`15169`。
- 维护类型：`public_large`。
- core / other 判定：`other`。分区 / 时间 / 技术过滤字段，按公共大维度维护但不作为 core 维度。

## 拆分规则

- 拆分方式：按该字段取值分组 / 过滤。
- 生成逻辑：`` `zone` ``; `` `zone[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]` ``; `` `zone[dwa_search_traffic_ecom_metrics_di_utc0]` ``; `` `zone[dwa_search_traffic_ad_intent_stats_di_utc0_view]` ``; `` `zone[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]` ``
- 新增值处理：字段日志未提供枚举治理规则；新增枚举应优先回到来源 dataset / table 验证。

## 枚举含义

- 枚举来源：本次字段日志未导出稳定枚举全集。
- 默认值 / 兜底值：如表达式中出现 `Other`、`Unknown`、`-1`、`-2`，需按所在 dataset 的表达式解释。
- 枚举 caveat：本页不把消费层展示名推断为生产枚举定义。

## 取值口径

- 来源字段 / 表达式：`` `zone` ``; `` `zone[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]` ``; `` `zone[dwa_search_traffic_ecom_metrics_di_utc0]` ``; `` `zone[dwa_search_traffic_ad_intent_stats_di_utc0_view]` ``; `` `zone[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]` ``
- 来源表：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 过滤条件：以所在 dataset 的默认过滤和查询条件为准；字段日志本身不提供额外过滤语义。
- 时间 / 分区要求：如字段为 `p_date` / `date` / `hour` / `zone`，按 dataset / table 分区说明使用。
- 生成任务：未在本次字段导入中展开 Dorado / Oceanus 生产任务。

## 适用范围

- 适用业务问题：用于 Search 相关 dataset 中按 `zone` 做拆分、过滤或下钻。
- 适用统计粒度：以所在 dataset 暴露的行粒度和指标预聚合状态为准。
- 适用过滤条件：复用前先确认 dataset 默认过滤、时区和分区。
- 不适用范围：不能仅凭本页将同名字段推广到其他业务目录或未导入的 dataset。
- 常见误解：dataset 展示名、表达式字段和底表字段可能不同；同名不必然代表完全同口径。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `zone` | 15169 | 108 | 3/87 | 是 | other | public_large |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `zone` | 2838 | 39 | 13/26 | 否 | other | public_large |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `zone[dwa_search_traffic_ecom_metrics_di_utc0]` | 17 | 2 | 22/26 | 否 | other | public_large |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `zone[stats]` | 1 | 1 | 22/41 | 否 | other | public_large |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `zone[stats]` | 0 | 0 | 45/87 | 否 | other | public_large |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `zone[stats]` | 0 | 0 | 30/50 | 否 | other | public_large |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `zone` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `` `zone` `` | log PV=15169；log UV=108；rank=3；Top20阈值=18。 |
| `zone[stats]` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `` `zone[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]` `` | log PV=0；log UV=0；rank=45；Top20阈值=18。 |
| `zone` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `` `zone` `` | log PV=2838；log UV=39；rank=13；Top20阈值=6。 |
| `zone[dwa_search_traffic_ecom_metrics_di_utc0]` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `` `zone[dwa_search_traffic_ecom_metrics_di_utc0]` `` | log PV=17；log UV=2；rank=22；Top20阈值=6。 |
| `zone[stats]` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `` `zone[dwa_search_traffic_ad_intent_stats_di_utc0_view]` `` | log PV=0；log UV=0；rank=30；Top20阈值=10。 |
| `zone[stats]` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `` `zone[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]` `` | log PV=1；log UV=1；rank=22；Top20阈值=9。 |
| `zone` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | ``zone`` | heat=1540；data_type=`string`。 |
| `zone` | [TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) | `[data_center_category]` | 来源字段：`data_center`；heat=767。 |
| `zone` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | ``zone`` | heat=452；data_type=`string`。 |
| `zone` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | ``zone`` | heat=7；data_type=`string`。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md), [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md), [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md), [ttsa-daily-query-dataset-global-utc0](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md), [ttsa-model-diff-v3-sg](/wiki/search/datasets/ttsa-model-diff-v3-sg.md), [ttsa-intent-ad-stats-only-search-sg](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md), [ttsa-adgap-start-position](/wiki/search/datasets/ttsa-adgap-start-position.md)
- 相关 tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 相关指标：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md), [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md), [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `6` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
