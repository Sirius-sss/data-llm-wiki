---
business: search
type: metric
title: "Vertical流量标签覆盖PV"
created: "2026-07-24"
updated: "2026-07-24"
metric_level: "core"
description: "TTSA Vertical Traffic Dataset( Global ,UTC0) 中的 Vertical流量标签覆盖PV 指标，heat=108，按字段热度维护在 metrics/core。"
owner: "gezhipeng"
status: "partial"
tags:
  - metric
  - vertical-intent
---

# Metric: `Vertical流量标签覆盖PV`

## 原子指标

- 原子指标：`Vertical流量标签覆盖PV`。
- 来源表 / 字段：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)；字段来源摘要：`ent_tag`、`gaming_tag`、`gaming_intent`、`travel_intent`、`ent_intent`、`travel_tag`、`search_pv`、`auto_tag`。
- 聚合方式：预聚合字段透传或消费层直接字段。

## 业务定义

- 定义：Aeolus 字段未填写业务说明；按字段名和表达式理解其业务含义。
- 指标类型：core；Aeolus 字段热度 `heat=108`，本次 ingest 规则为 `heat > 0` 进 core，`heat = 0` 进 other。
- 统计粒度：TTSA vertical traffic dataset 查询结果行；底层来源包含 `ad_dm` 物理表与 `ad_dwa` view join 后的消费层聚合。

## 口径

- 分子：if([ent_intent] is not null or [travel_intent] is not null or[gaming_intent] is not null or [gaming_intent] is not null or [travel_tag] is not null or [ent_tag] is not null or [gaming_tag] is not null or [auto_tag] is not null ,[search_p...。
- 分母：不适用或未在字段表达式中配置。
- 时间 / 分区：UTC0 `p_date`；`ad_dm` 物理表还包含 `zone` 分区。
- 过滤条件：Aeolus model required filter / row filter 为 `p_date=${date}`。
- 消费层默认口径：Aeolus dataset `1274164` 字段表达式如下。

## SQL 证据片段

```sql
-- Aeolus dataset 1274164 字段表达式；不是可直接执行的完整生产 SQL
if((ent_intent) is not null or (travel_intent) is not null or(gaming_intent) is not null or (gaming_intent) is not null or
(travel_tag) is not null or (ent_tag) is not null or (gaming_tag) is not null or (auto_tag) is not null
,(search_pv),0)
```

## 边界说明

- 适用范围：TTSA vertical traffic / Search Ads 垂直意图流量和广告指标分析。
- 不适用范围：需要重算底层广告事件、修改生产 SQL、或跨 dataset 合并指标时，不能只依赖本消费层字段。
- 相近指标差异：同名或近似字段见下表；display 字段和底层字段可能存在缩放、过滤或 ratio 差异。
- 证据状态：partial；字段角色、表达式和热度已核，生产 SQL 级别口径仅在 table 页面保留摘要。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `Vertical流量标签覆盖PV` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | if([ent_intent] is not null or [travel_intent] is not null or[gaming_intent] is not null or [gaming_intent] is not null or [travel_tag] is not null or [ent_tag] is not null or [gaming_tag] is not null or [auto_tag] is... | Aeolus 消费层字段，role=`metric`，type=`int`，heat=108。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)
- 相关 tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- 相关维度：见 [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) 的字段分类。
- 相关 pipeline / 血缘：未单独沉淀；当前以 dataset / table 页面和 raw SQL 为准。

## 证据

- raw 证据：[aeolus-dataset-1274164-field-check-2026-07-24.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-24.md)；[aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)；[ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md](/raw/references/ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md)
- 线上入口：[Aeolus dataset 1274164](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1)
