---
business: search
type: metric
title: "TR"
created: "2026-07-27"
updated: "2026-08-18"
metric_level: "core"
description: "Search shop ads TR 的消费层 revenue 口径，分子为 Shop Ads Dollar Revenue，分母为 normal_loose_gmv；当前无已证实的 cost 版 TR。"
status: "partial"
tags:
  - metric
  - "local"
---

# Metric: `TR`

## 原子指标

- 原子指标：`TR`
- 来源表 / 字段：[ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 聚合方式：以 Aeolus dataset 字段表达式为准；如需 verified 口径，仍需回到生产 SQL / DataPi 补证。

## 业务定义

- 定义：TR 会高估一些，原因是电商GMV(normal_loose_gmv)是流量口径，存在部分gmv 没法拼接到搜索query。 具体原因背景：https://bytedance.larkoffice.com/wiki/HcoiwoOWOinXj4k1fcqc4fBBnkd
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`local`。
- core / other 判定：`core`。局部低频或长尾组合指标，按 local 维护。；在同 dataset 指标日志热度 Top 20%。
- 口径归属：当前已沉淀的 `TR` 是 Search Intent / Search Ecom Intent 数据集里的 shop ads revenue / normal loose GMV 比率，不是 Search Core Metrics 与 Search Ads Traffic Metrics 之间成对存在的 revenue / cost 双口径字段。

## 口径

- 分子：`sum([Shop Ads Dollar Revenue])/sum([normal_loose_gmv])`; ``sum([Shop Ads Dollar Revenue])/sum(`normal_loose_gmv`)``
- 分母：`normal_loose_gmv`；该字段属于流量口径 GMV，存在部分 GMV 无法拼接到搜索 query 的高估 caveat。
- 时间 / 分区：日志热度窗口为 `2026-01-28` 至 `2026-07-26`，字段业务口径默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 设置。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：采用 Aeolus query log 的 `dataset_field_uv` 作为主热度、`dataset_field_pv` 作为辅热度；最大 log UV=`3`，最大 log PV=`71`。字段预览中 `Search Ecom Intent Traffic Dataset(Global,UTC0)` 的相近展示名为 `Shop Card TR`，但日志 / canonical 指标页记录为 `TR`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式；生产 SQL 口径需后续补证
sum([Shop Ads Dollar Revenue])/sum([normal_loose_gmv])
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `TR` 的消费层指标。
- 不适用范围：不能把 [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) 中的 `Dollar Cost` / `dollar_cost` 当成 cost 版 `TR`；当前字段检查没有证明 Core / Traffic 两条链路各自暴露一份 `TR`。也不能用 Real time `Shop TR / ROI2` mirror dataset 判断口径，因为当前缺源 dataset read_role。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式、默认过滤或预聚合差异；Core / Traffic 的 revenue / cost 口径选择只适用于大盘 PV / PVR / Revenue / CPM1、Adload 等场景，不能自动外推到 `TR`。
- 证据状态：`partial`；本页已核字段日志热度、dataset 链接、Aeolus 表达式和相近 dataset 字段预览，生产 SQL / DataPi 官方定义以及 Real time Shop TR 源 dataset 字段仍需后续补证。

## 日志热度

| Dataset | Field | Log PV | Log UV | Role Rank | Top20 | 分类 | 维护类型 |
| --- | --- | ---: | ---: | --- | --- | --- | --- |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `TR` | 71 | 3 | 79/875 | 是 | core | local |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `TR` | 0 | 0 | 367/875 | 否 | other | local |

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `TR` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `sum([Shop Ads Dollar Revenue])/sum([normal_loose_gmv])` | log PV=0；log UV=0；rank=367；Top20阈值=175。 |
| `TR` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | ``sum([Shop Ads Dollar Revenue])/sum(`normal_loose_gmv`)`` | log PV=71；log UV=3；rank=79；Top20阈值=175。 |
| `Shop Card TR` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | 字段预览仅返回展示名和说明；说明与 `TR` 的 GMV 拼接 caveat 一致。 | 近似展示名；当前作为 `TR` 的消费层近似字段处理，不单独新建指标页。 |
| `dollar_revenue` / revenue 类字段 | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | 大盘 Search revenue / CPM1 相关字段。 | Core 是大盘实扣 / revenue 推荐入口，但未证明包含 shop ads `TR` 或 `normal_loose_gmv` 分母。 |
| `Dollar Cost` / `dollar_cost` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | Search Traffic / 内外流分析里的 cost 字段。 | Traffic 是应扣 / cost 口径入口，但当前没有 cost 版 `TR`；不要用 cost 字段替代 `Shop Ads Dollar Revenue / normal_loose_gmv`。 |
| `Shop TR` / `TR/ROI2` | [【Realtime】Shop M10n TR/ROI2 data（UTC0,Global）（TikTok & Toko）](/wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md) | 未获取到字段和表达式；source dataset `1270728` 需要 `read_role`。 | 只能识别 Real time mirror 入口，不能用于判断 TR 字段含义、source table、实时口径或 cost / revenue 差异。 |

## 相关页面

- 相关 datasets：[Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md), [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md), [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md), [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md), [【Realtime】Shop M10n TR/ROI2 data（UTC0,Global）（TikTok & Toko）](/wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md)
- 相关 tables：[ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md), [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- 相关维度：暂无本次新增反链。
- 相关 pipeline / 血缘：见对应 dataset 页面中的 pipeline 链接。

## 证据

- raw 证据：[aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md), [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md), [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md), [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md), [aeolus-dataset-1291871-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1291871-field-check-2026-07-27.md), [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md), [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)
- 日志来源：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- 字段覆盖：本次日志 ingest 合并 `2` 条目标字段行；日志窗口 `2026-01-28` 至 `2026-07-26`。
