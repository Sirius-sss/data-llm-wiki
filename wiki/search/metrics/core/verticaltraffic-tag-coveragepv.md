---
business: search
type: metric
title: "Vertical流量标签覆盖PV"
created: "2026-07-27"
updated: "2026-07-27"
metric_level: "core"
description: "Search 业务字段 `Vertical流量标签覆盖PV` 的指标页，记录消费层计算表达式、来源 dataset 和使用边界。"
status: "partial"
tags:
  - metric
  - "local"
---

# Metric: `Vertical流量标签覆盖PV`

## 原子指标

- 原子指标：`Vertical流量标签覆盖PV`
- 来源表 / 字段：未核到已建 table wiki 页；以 dataset 字段表达式为当前证据。
- 聚合方式：读取 dataset 消费层字段；是否已预聚合需结合来源表 SQL 补证

## 业务定义

- 定义：字段表未提供更完整业务定义；本页按 Aeolus dataset 暴露字段沉淀消费层指标口径。
- 指标类型：core
- 统计粒度：以所在 dataset 的行粒度、分区和预聚合状态为准。
- 维护类型：`local`。未命中基础公共指标，按局部指标维护。
- core / other 判定：`core`。满足指标 core 条件：Top 20% 热度、基础公共指标，或多 dataset 复用。

## 口径

- 分子：`if([ent_intent] is not null or [travel_intent] is not null or[gaming_intent] is not null or [gaming_intent] is not null or [travel_tag] is not null or [ent_tag] is not null or [gaming_tag] is not null or [auto_tag] is not null ,[search_pv],0)`
- 分母：如为比率类指标，分母需回到对应 dataset / table SQL 补证；字段表未单独导出分母字段。
- 时间 / 分区：默认跟随所在 dataset 的 `p_date` / `zone` / UTC0 口径。
- 过滤条件：以 dataset 默认过滤、dashboard 过滤和查询条件为准。
- 消费层默认口径：最大 heat=`108`，指标页 Top 20% 阈值=`7`。

## SQL 证据片段

```sql
-- Aeolus 消费层字段表达式
if([ent_intent] is not null or [travel_intent] is not null or[gaming_intent] is not null or [gaming_intent] is not null or [travel_tag] is not null or [ent_tag] is not null or [gaming_tag] is not null or [auto_tag] is not null ,[search_pv],0)
```

## 边界说明

- 适用范围：用于 Search 相关 dataset 中查询 `Vertical流量标签覆盖PV` 的消费层指标。
- 不适用范围：不能仅凭 Aeolus 字段表达式替代生产 SQL、DataPi 官方指标或 Dorado 任务口径。
- 相近指标差异：同名 / 近似字段在不同 dataset 中可能有展示名、表达式或预聚合差异，见下表。
- 证据状态：`partial`；本页已核字段表和 dataset 链接，生产 SQL / DataPi 官方定义需要后续补证。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `Vertical流量标签覆盖PV` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `if([ent_intent] is not null or [travel_intent] is not null or[gaming_intent] is not null or [gaming_intent] is not null or [travel_tag] is not null or [ent_tag] is not null or [gaming_tag] is not null or [auto_tag] is not null ,[search_pv]…` | 来源字段：`auto_tag, ent_intent, ent_tag, gaming_intent, gaming_tag, search_pv, travel_intent, travel_tag`；heat=108。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)
- 相关 tables：暂无已建 table wiki 链接。
- 缺失 table 链接：无；或字段表只返回 Hive placeholder / 消费层表达式。
## 证据

- raw 证据：[aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `1` 条字段行，覆盖 `1` 个 dataset。
