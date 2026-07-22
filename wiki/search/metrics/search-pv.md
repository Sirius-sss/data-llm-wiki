---
business: search
type: metric
title: "search_pv"
created: "2026-07-22"
updated: "2026-07-22"
metric_level: "core"
description: "搜索广告 adgap 分析中的 PV 指标，生产 SQL 在分组内按 search_id 去重计数，消费层 dataset 直接暴露预聚合字段 search_pv。"
owner: "liuhaotian.leeyx"
status: "verified"
tags:
  - metric
  - adgap
  - pv
---

# Metric: `search_pv`

## 原子指标

- 原子指标：`search_pv`。
- 来源表 / 字段：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md) / `search_pv`。
- 聚合方式：生产 SQL 在当前分组内 `count(DISTINCT search_id)`；Aeolus dataset 中作为预聚合 metric 字段 `search_pv` 暴露。

## 业务定义

- 定义：统计搜索广告 adgap / start position 分析口径下的搜索会话 PV 数，用来衡量某组 adgap、广告位置、搜索入口、国家、意图维度对应的搜索流量规模。
- 指标类型：core。
- 统计粒度：按 DWA 表的一行分组粒度预聚合；底层是 `search_id` 去重。

## 口径

- 分子：`count(DISTINCT search_id)`。
- 分母：不适用。
- 时间 / 分区：`p_date` 日分区，`zone` 区域分区。
- 过滤条件：继承 producer SQL 的 `label='show'`、`p_date='${date}'`，并按不同 `tag` 区分 `ALL`、`Exclude Pseudo Ads`、`Exclude Soft Ads`、`Exclude Pseudo&Soft Ads`。
- 消费层默认口径：Aeolus dataset `1292403` 中 `search_pv` metric 表达式为 `search_pv`，表示读取 DWA 表已聚合字段；dataset required row filter 为 `p_date=${date}`。

## SQL 证据片段

```sql
-- 生产 SQL 片段：Dorado task 304619927 / adgap part
SELECT
    search_tab,
    search_new_source,
    country_code,
    rit,
    if(search_format_type = 5, g_pos - 1, g_pos) AS g_pos,
    if(search_format_type = 5, g_pos - 1, g_pos)
      - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap,
    sum(show_count) AS show_count,
    count(DISTINCT search_id) AS search_pv,
    ecom_intent_cate,
    IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent,
    is_local_service_poi_strong_intent
FROM (...)
GROUP BY
    search_tab, search_new_source, country_code, rit,
    if(search_format_type = 5, g_pos - 1, g_pos),
    if(search_format_type = 5, g_pos - 1, g_pos)
      - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos),
    ecom_intent_cate,
    is_local_service_poi_strong_intent;
```

## 边界说明

- 适用范围：adgap / start_position 看板、TTSA Adgap&Start Position dataset，以及基于 [ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md) 的预聚合查询。
- 不适用范围：如果需要重新定义 show 过滤、soft/pseudo 排除逻辑、或从搜索日志明细重算 PV，应回到 producer SQL 和底层 DWD 表。
- 相近指标差异：`detection_uv` 是用户去重口径，`show_count` 是广告展现量，不能与 `search_pv` 混用。
- 证据状态：verified；生产 SQL、表字段、Aeolus dataset fields 三处均核到 `search_pv`。
