---
business: search
type: dimension
title: "Region"
created: "2026-07-27"
updated: "2026-07-28"
description: "Search 业务字段 `Region` 的维度页，记录日志 PV/UV 热度、来源 dataset 和使用边界。"
status: "partial"
tags:
  - dimension
  - "shared_core"
---

# Dimension: `Region`

## 维度定义

- 定义：Search 业务字段 `Region` 的维度页，记录日志 PV/UV 热度、来源 dataset 和使用边界。
- 业务对象：dataset row
- 默认口径：读取已导入字段日志和 Aeolus 消费层字段；最大 log UV=`166`，最大 log PV=`9700`。
- 维护类型：`shared_core`。
- core / other 判定：`core`。主要业务下钻维度或常用业务切分维度。

## 拆分规则

- 拆分方式：按该字段取值分组 / 过滤。
- 生成逻辑：``CASE WHEN`country_code`in ('ID','MY','PH','SG','TH','VN') THEN 'SEA' WHEN `country_code` in ('US') THEN 'US' WHEN `country_code`in ('GB','UK') THEN 'UK' WHEN `country_code`in ('ES','IE','DE','IT','FR') THEN 'EU(Exclude UK)' WHEN `country_code`in ('JP') THEN '…``; `if(country_code = 'US', 'US', 'ROW')`; `CASE   WHEN [Country Code] = 'US' THEN 'US'   WHEN [Country Code] = 'GB' THEN 'GB'   WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)'   else 'others' END`
- 新增值处理：字段日志未提供枚举治理规则；新增枚举应优先回到来源 dataset / table 验证。

## 枚举含义

- 枚举来源：本次字段日志未导出稳定枚举全集。
- 默认值 / 兜底值：如表达式中出现 `Other`、`Unknown`、`-1`、`-2`，需按所在 dataset 的表达式解释。
- 枚举 caveat：本页不把消费层展示名推断为生产枚举定义。

## 取值口径

- 来源字段 / 表达式：``CASE WHEN`country_code`in ('ID','MY','PH','SG','TH','VN') THEN 'SEA' WHEN `country_code` in ('US') THEN 'US' WHEN `country_code`in ('GB','UK') THEN 'UK' WHEN `country_code`in ('ES','IE','DE','IT','FR') THEN 'EU(Exclude UK)' WHEN `country_code`in ('JP') THEN '…``; `if(country_code = 'US', 'US', 'ROW')`; `CASE   WHEN [Country Code] = 'US' THEN 'US'   WHEN [Country Code] = 'GB' THEN 'GB'   WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)'   else 'others' END`
- 来源表：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 过滤条件：以所在 dataset 的默认过滤和查询条件为准；字段日志本身不提供额外过滤语义。
- 时间 / 分区要求：如字段为 `p_date` / `date` / `hour` / `zone`，按 dataset / table 分区说明使用。
- 生成任务：未在本次字段导入中展开 Dorado / Oceanus 生产任务。

## 适用范围

- 适用业务问题：用于 Search 相关 dataset 中按 `Region` 做拆分、过滤或下钻。
- 适用统计粒度：以所在 dataset 暴露的行粒度和指标预聚合状态为准。
- 适用过滤条件：复用前先确认 dataset 默认过滤、时区和分区。
- 不适用范围：不能仅凭本页将同名字段推广到其他业务目录或未导入的 dataset。
- 常见误解：dataset 展示名、表达式字段和底表字段可能不同；同名不必然代表完全同口径。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `Region` | 9700 | 166 | 5/26 | 是 | core | shared_core |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `Region` | 2877 | 58 | 5/50 | 是 | core | shared_core |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `Region` | 1318 | 23 | 6/41 | 是 | core | shared_core |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `Region` | 432 | 10 | 26/87 | 否 | core | shared_core |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `Region` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | ``CASE WHEN`country_code`in ('ID','MY','PH','SG','TH','VN') THEN 'SEA' WHEN `country_code` in ('US') THEN 'US' WHEN `country_code`in ('GB','UK') THEN 'UK' WHEN `country_code`in ('ES','IE','DE','IT','FR') THEN 'EU(Exclude UK)' WHEN `country_code`in ('JP') THEN '…`` | log PV=432；log UV=10；rank=26；Top20阈值=18。 |
| `Region` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `if(country_code = 'US', 'US', 'ROW')` | log PV=9700；log UV=166；rank=5；Top20阈值=6。 |
| `Region` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `CASE   WHEN [Country Code] = 'US' THEN 'US'   WHEN [Country Code] = 'GB' THEN 'GB'   WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)'   else 'others' END` | log PV=2877；log UV=58；rank=5；Top20阈值=10。 |
| `Region` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `CASE   WHEN [Country Code] = 'US' THEN 'US'   WHEN [Country Code] = 'GB' THEN 'GB'   WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)'   else 'others' END` | log PV=1318；log UV=23；rank=6；Top20阈值=9。 |
| `Region` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'others' END` | 来源字段：`country_code`；heat=469。 |
| `Region` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | `if(country_code = 'US','US','ROW')` | 来源字段：`country_code`；heat=388。 |
| `Region` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | `CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'Others' END` | 来源字段：`country_code`；heat=222。 |
| `Region` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | `if(country_code = 'US', 'US', 'ROW')` | 来源字段：`country_code`；heat=0。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md), [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md), [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md), [search-adengine-stats-sg](/wiki/search/datasets/search-adengine-stats-sg.md), [search-core-metrics-by-country](/wiki/search/datasets/search-core-metrics-by-country.md), [ttsa-intent-ad-stats-only-search-sg](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md), [ttsa-adgap-start-position](/wiki/search/datasets/ttsa-adgap-start-position.md)
- 相关 tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 相关指标：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md), [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md), [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `4` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
