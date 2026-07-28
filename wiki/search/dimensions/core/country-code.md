---
business: search
type: dimension
title: "country_code"
created: "2026-07-27"
updated: "2026-07-28"
description: "Country code,two-character code with ISO_3166 standard"
status: "partial"
tags:
  - dimension
  - "shared_core"
---

# Dimension: `country_code`

## 维度定义

- 定义：Country code,two-character code with ISO_3166 standard
- 业务对象：dataset row
- 默认口径：读取已导入字段日志和 Aeolus 消费层字段；最大 log UV=`252`，最大 log PV=`24313`。
- 维护类型：`shared_core`。
- core / other 判定：`core`。主要业务下钻维度或常用业务切分维度。

## 拆分规则

- 拆分方式：按该字段取值分组 / 过滤。
- 生成逻辑：`case when country_code in ('CU','-us','SY','KP','IR','SD') or country_code in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(country_code,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(country_code) or length(country_code) > 2 th…`; `country_code`; `` `country_code[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]` ``; ``case when `country_code` in ('CU','-us','SY','KP','IR','SD') or `country_code` in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(`country_code`,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(`country_code`) or length(`country_cod…``; ``(CASE     WHEN match(`country_code`, '^[0-9]*$') THEN NULL   WHEN match(UPPER(`country_code`), '^[A-Z]{2}$') THEN UPPER(`country_code`)   WHEN `country_code`='other' THEN UPPER(`country_code`)   ELSE NULL END AS `country_code`)``; `` `country_code[dwa_search_traffic_ecom_metrics_di_utc0]` ``; `` `country_code[dwa_search_traffic_ad_intent_stats_di_utc0_view]` ``; `` `country_code[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]` ``
- 新增值处理：字段日志未提供枚举治理规则；新增枚举应优先回到来源 dataset / table 验证。

## 枚举含义

- 枚举来源：本次字段日志未导出稳定枚举全集。
- 默认值 / 兜底值：如表达式中出现 `Other`、`Unknown`、`-1`、`-2`，需按所在 dataset 的表达式解释。
- 枚举 caveat：本页不把消费层展示名推断为生产枚举定义。

## 取值口径

- 来源字段 / 表达式：`case when country_code in ('CU','-us','SY','KP','IR','SD') or country_code in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(country_code,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(country_code) or length(country_code) > 2 th…`; `country_code`; `` `country_code[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]` ``; ``case when `country_code` in ('CU','-us','SY','KP','IR','SD') or `country_code` in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(`country_code`,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(`country_code`) or length(`country_cod…``; ``(CASE     WHEN match(`country_code`, '^[0-9]*$') THEN NULL   WHEN match(UPPER(`country_code`), '^[A-Z]{2}$') THEN UPPER(`country_code`)   WHEN `country_code`='other' THEN UPPER(`country_code`)   ELSE NULL END AS `country_code`)``; `` `country_code[dwa_search_traffic_ecom_metrics_di_utc0]` ``; `` `country_code[dwa_search_traffic_ad_intent_stats_di_utc0_view]` ``; `` `country_code[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]` ``
- 来源表：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 过滤条件：以所在 dataset 的默认过滤和查询条件为准；字段日志本身不提供额外过滤语义。
- 时间 / 分区要求：如字段为 `p_date` / `date` / `hour` / `zone`，按 dataset / table 分区说明使用。
- 生成任务：未在本次字段导入中展开 Dorado / Oceanus 生产任务。

## 适用范围

- 适用业务问题：用于 Search 相关 dataset 中按 `country_code` 做拆分、过滤或下钻。
- 适用统计粒度：以所在 dataset 暴露的行粒度和指标预聚合状态为准。
- 适用过滤条件：复用前先确认 dataset 默认过滤、时区和分区。
- 不适用范围：不能仅凭本页将同名字段推广到其他业务目录或未导入的 dataset。
- 常见误解：dataset 展示名、表达式字段和底表字段可能不同；同名不必然代表完全同口径。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `country_code` | 24313 | 252 | 2/26 | 是 | core | shared_core |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `country_code` | 10570 | 105 | 3/50 | 是 | core | shared_core |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `Country Code` | 4733 | 105 | 6/26 | 是 | core | shared_core |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `COUNTRY_CODE` | 2986 | 59 | 11/26 | 否 | core | shared_core |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `country_code` | 2472 | 28 | 3/41 | 是 | core | shared_core |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `country_code` | 1527 | 27 | 23/87 | 否 | core | shared_core |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `Country Code` | 729 | 27 | 8/50 | 是 | core | shared_core |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `Country Code` | 571 | 21 | 24/87 | 否 | core | shared_core |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `Country Code` | 453 | 15 | 7/41 | 是 | core | shared_core |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `country_code[stats]` | 5 | 1 | 21/41 | 否 | core | shared_core |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `country_code[dwa_search_traffic_ecom_metrics_di_utc0]` | 4 | 1 | 24/26 | 否 | core | shared_core |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `country_code[stats]` | 0 | 0 | 84/87 | 否 | core | shared_core |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `country_code[stats]` | 0 | 0 | 49/50 | 否 | core | shared_core |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `country_code` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `country_code` | log PV=1527；log UV=27；rank=23；Top20阈值=18。 |
| `Country Code` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `case when country_code in ('CU','-us','SY','KP','IR','SD') or country_code in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(country_code,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(country_code) or length(country_code) > 2 th…` | log PV=571；log UV=21；rank=24；Top20阈值=18。 |
| `country_code[stats]` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `` `country_code[dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view]` `` | log PV=0；log UV=0；rank=84；Top20阈值=18。 |
| `country_code` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `country_code` | log PV=24313；log UV=252；rank=2；Top20阈值=6。 |
| `Country Code` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | ``case when `country_code` in ('CU','-us','SY','KP','IR','SD') or `country_code` in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(`country_code`,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(`country_code`) or length(`country_cod…`` | log PV=4733；log UV=105；rank=6；Top20阈值=6。 |
| `COUNTRY_CODE` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | ``(CASE     WHEN match(`country_code`, '^[0-9]*$') THEN NULL   WHEN match(UPPER(`country_code`), '^[A-Z]{2}$') THEN UPPER(`country_code`)   WHEN `country_code`='other' THEN UPPER(`country_code`)   ELSE NULL END AS `country_code`)`` | log PV=2986；log UV=59；rank=11；Top20阈值=6。 |
| `country_code[dwa_search_traffic_ecom_metrics_di_utc0]` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `` `country_code[dwa_search_traffic_ecom_metrics_di_utc0]` `` | log PV=4；log UV=1；rank=24；Top20阈值=6。 |
| `country_code` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `country_code` | log PV=10570；log UV=105；rank=3；Top20阈值=10。 |
| `Country Code` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `case when country_code in ('CU','-us','SY','KP','IR','SD') or country_code in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(country_code,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(country_code) or length(country_code) > 2 th…` | log PV=729；log UV=27；rank=8；Top20阈值=10。 |
| `country_code[stats]` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `` `country_code[dwa_search_traffic_ad_intent_stats_di_utc0_view]` `` | log PV=0；log UV=0；rank=49；Top20阈值=10。 |
| `country_code` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `country_code` | log PV=2472；log UV=28；rank=3；Top20阈值=9。 |
| `Country Code` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `case when country_code in ('CU','-us','SY','KP','IR','SD') or country_code in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(country_code,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(country_code) or length(country_code) > 2 th…` | log PV=453；log UV=15；rank=7；Top20阈值=9。 |
| `country_code[stats]` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `` `country_code[dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view]` `` | log PV=5；log UV=1；rank=21；Top20阈值=9。 |
| `country_code` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | `country_code` | heat=14560；data_type=`string`。 |
| `country_code` | [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) | `country_code` | heat=2191；data_type=`string`。 |
| `country_code` | [TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) | `country_code` | heat=323；data_type=`string`。 |
| `Country Code` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `country_code` | heat=256；data_type=`string`。 |
| `country_code` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | `country_code` | heat=202；data_type=`string`。 |
| `Country Code` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | `case when country_code in ('CU','-us','SY','KP','IR','SD') or country_code in ('NULL',',','(NULL)',' ','','OTHER','(Empty)') or substring(country_code,1,1) in ('1','2','3','4','5','6','7','8','9','0',',') or isNull(country_code) or length(…` | 来源字段：`country_code`；heat=137。 |
| `country_code` | [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) | `country_code` | heat=117；data_type=`string`。 |
| `country_code` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | `country_code` | heat=69；data_type=`string`。 |
| `country_code` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | `country_code` | heat=25；data_type=`string`。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md), [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md), [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md), [ttsa-daily-query-dataset-global-utc0](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md), [ttsa-ads-query-analysis-dataset-global-utc0](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md), [ttsa-model-diff-v3-sg](/wiki/search/datasets/ttsa-model-diff-v3-sg.md), [search-adengine-stats-sg](/wiki/search/datasets/search-adengine-stats-sg.md), [ttsa-adgap-start-position](/wiki/search/datasets/ttsa-adgap-start-position.md), [ttsa-intent-ad-stats-only-search-sg](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md), [ttsa-delivery-debug-by-ad-group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md), [search-core-metrics-by-country](/wiki/search/datasets/search-core-metrics-by-country.md)
- 相关 tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md), [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md), [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 相关指标：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md), [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md), [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `13` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
