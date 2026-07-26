---
business: search
type: dimension
title: "Ind_Cate_Manual(电商开国)"
created: "2026-07-24"
updated: "2026-07-24"
description: "TTSA Vertical Traffic Dataset( Global ,UTC0) 中的 Ind_Cate_Manual(电商开国) 维度，heat=0，按字段热度维护在 dimensions/other。"
owner: "gezhipeng"
status: "partial"
tags:
  - dimension
  - vertical-intent
---

# Dimension: `Ind_Cate_Manual(电商开国)`

## 维度定义

- 定义：Aeolus 字段未填写业务说明；按字段名、表达式和底表字段理解。
- 业务对象：TTSA vertical traffic dataset row / search ad traffic aggregate。
- 默认口径：Aeolus dataset `1274164` 字段表达式为 `case when [ecom_intent_cate] in( 'strong_intent', 'weak_intent', 'addr_intent' ) then 'Commerce' when [travel_intent] in('强', '中强') then 'Travel' when [auto_intent] in('强', '中强'...`。

## 拆分规则

- 拆分方式：按 `Ind_Cate_Manual(电商开国)` 的取值分组、筛选或折叠。
- 生成逻辑：case when (ecom_intent_cate) in( 'strong_intent', 'weak_intent', 'addr_intent' ) then 'Commerce' when (travel_intent) in('强', '中强') then 'Travel' when (auto_intent) in('强', '中强') then 'Auto' when (gaming_intent) in('强', '中强') then 'Gaming' when (ent_intent)...。
- 新增值处理：新枚举或新分桶应先回到 Aeolus 字段配置、底表 SQL 或 owner 说明核验，再更新本页。

## 枚举含义

- 已核枚举：本次未调用枚举分布查询；字段表达式和平台注释未覆盖的枚举不在本页硬编码。
- 默认值 / 兜底值：如果表达式包含 `else` / `Other` / `Others`，以字段表达式为准；否则未核到。
- 枚举 caveat：维度字段可能来自 SQL node，也可能来自 view node join；不要脱离 dataset / table 关系复用。

## 取值口径

- 来源字段 / 表达式：`auto_intent`、`gaming_intent`、`travel_intent`、`ent_intent`、`ecom_intent_cate`、`label_level2`、`label_level1`。
- 来源表：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)。
- 过滤条件：Aeolus model required filter / row filter 为 `p_date=${date}`。
- 时间 / 分区要求：UTC0 `p_date`；`ad_dm` 物理表还包含 `zone` 分区。
- 生成任务：Aeolus dataset `1274164` 暴露；view node 生产 SQL 见 table 页面。

## 适用范围

- 适用业务问题：TTSA vertical traffic / Search Ads 垂直意图分析中的筛选、分组和下钻。
- 适用统计粒度：dataset 查询结果行和底表日级预聚合行。
- 适用过滤条件：必须结合 `p_date`，按需结合 `zone`、`search_tab`、垂直意图/tag 等上下文字段。
- 不适用范围：其他业务或其他 search dataset 的同名字段不能默认复用。
- 常见误解：字段名相似不代表枚举或表达式相同；同名 / 近似字段差异见下表。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `Ind_Cate_Manual(电商开国)` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | case when [ecom_intent_cate] in( 'strong_intent', 'weak_intent', 'addr_intent' ) then 'Commerce' when [travel_intent] in('强', '中强') then 'Travel' when [auto_intent] in('强', '中强') then 'Auto' when [gaming_intent] in('强... | Aeolus 消费层字段，role=`dimension`，type=`string`，heat=0。 |

## 相关页面

- 相关 datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)
- 相关 tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md), [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- 相关指标：见 [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) 的字段分类。
- 相关 pipeline / 血缘：未单独沉淀；当前以 dataset / table 页面和 raw SQL 为准。

## 证据

- raw 证据：[aeolus-dataset-1274164-field-check-2026-07-24.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-24.md)；[aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)；[ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md](/raw/references/ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md)
- 线上入口：[Aeolus dataset 1274164](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1)
