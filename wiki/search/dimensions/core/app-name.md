---
business: search
type: dimension
title: "App Name"
created: "2026-07-27"
updated: "2026-07-28"
description: "Search 业务字段 `App Name` 的维度页，记录日志 PV/UV 热度、来源 dataset 和使用边界。"
status: "partial"
tags:
  - dimension
  - "shared_core"
---

# Dimension: `App Name`

## 维度定义

- 定义：Search 业务字段 `App Name` 的维度页，记录日志 PV/UV 热度、来源 dataset 和使用边界。
- 业务对象：dataset row
- 默认口径：读取已导入字段日志和 Aeolus 消费层字段；最大 log UV=`20`，最大 log PV=`434`。
- 维护类型：`shared_core`。
- core / other 判定：`core`。主要业务下钻维度或常用业务切分维度。

## 拆分规则

- 拆分方式：按该字段取值分组 / 过滤。
- 生成逻辑：`case when [app_id[dwa_search_traffic_metrics_di_utc0]] =1180 then 'Tiktok' when [app_id[dwa_search_traffic_metrics_di_utc0]] = '1233' then 'Musical.ly' when [app_id[dwa_search_traffic_metrics_di_utc0]] = '1340' then 'Tiktok-M lite' when [app_id[dwa_search_tra…`
- 新增值处理：字段日志未提供枚举治理规则；新增枚举应优先回到来源 dataset / table 验证。

## 枚举含义

- 枚举来源：本次字段日志未导出稳定枚举全集。
- 默认值 / 兜底值：如表达式中出现 `Other`、`Unknown`、`-1`、`-2`，需按所在 dataset 的表达式解释。
- 枚举 caveat：本页不把消费层展示名推断为生产枚举定义。

## 取值口径

- 来源字段 / 表达式：`case when [app_id[dwa_search_traffic_metrics_di_utc0]] =1180 then 'Tiktok' when [app_id[dwa_search_traffic_metrics_di_utc0]] = '1233' then 'Musical.ly' when [app_id[dwa_search_traffic_metrics_di_utc0]] = '1340' then 'Tiktok-M lite' when [app_id[dwa_search_tra…`
- 来源表：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)
- 过滤条件：以所在 dataset 的默认过滤和查询条件为准；字段日志本身不提供额外过滤语义。
- 时间 / 分区要求：如字段为 `p_date` / `date` / `hour` / `zone`，按 dataset / table 分区说明使用。
- 生成任务：未在本次字段导入中展开 Dorado / Oceanus 生产任务。

## 适用范围

- 适用业务问题：用于 Search 相关 dataset 中按 `App Name` 做拆分、过滤或下钻。
- 适用统计粒度：以所在 dataset 暴露的行粒度和指标预聚合状态为准。
- 适用过滤条件：复用前先确认 dataset 默认过滤、时区和分区。
- 不适用范围：不能仅凭本页将同名字段推广到其他业务目录或未导入的 dataset。
- 常见误解：dataset 展示名、表达式字段和底表字段可能不同；同名不必然代表完全同口径。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `App Name` | 434 | 20 | 16/26 | 否 | core | shared_core |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `App Name` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `case when [app_id[dwa_search_traffic_metrics_di_utc0]] =1180 then 'Tiktok' when [app_id[dwa_search_traffic_metrics_di_utc0]] = '1233' then 'Musical.ly' when [app_id[dwa_search_traffic_metrics_di_utc0]] = '1340' then 'Tiktok-M lite' when [app_id[dwa_search_tra…` | log PV=434；log UV=20；rank=16；Top20阈值=6。 |
| `App Name` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | `case when app_code ='1180' then 'Tiktok' when app_code = '1233' then 'Musical.ly' when app_code = '1340' then 'Tiktok-M lite' when app_code = '473824' then 'TikTok金币版' when app_code = '573733' then 'Tokopedia' when app_code = '567753' THEN…` | 来源字段：`app_code`；heat=41。 |
| `app_name` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `app_name` | heat=0；data_type=`string`。 |

## 相关页面

- 相关 datasets：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [search-core-metrics-by-country](/wiki/search/datasets/search-core-metrics-by-country.md), [search-adengine-stats-sg](/wiki/search/datasets/search-adengine-stats-sg.md)
- 相关 tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)
- 相关指标：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `1` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
