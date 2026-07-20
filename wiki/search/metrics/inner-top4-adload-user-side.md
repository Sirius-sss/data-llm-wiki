---
business: search
type: metric
title: "Inner Top4 Adload(User side)"
created: "2026-07-15"
description: "Top4 inner-flow ad fill rate on the user side, computed from user-side Top4 ad impressions over Top4 search-result impressions."
tags:
  - metric
  - search-traffic
  - adload
---

# Metric: `Inner Top4 Adload(User side)`

## 这页回答什么问题

当你要回答“`Inner Top4 Adload(User side)` 到底怎么算、它是不是等于 overall inner adload、为什么 SEA 和 US 的整体内流 adload 量级不一样时这个比例仍可能接近甚至反超”时，先看这页。

## 当前落地状态

- 状态：`已验证落地`
- 说明：Aeolus dataset `1276137` 已直接暴露该 metric，且 dataset field metadata 给出了明确表达式。

## 业务定义

- 定义：`sum(user_side_g_pos_0_to_3_ads_show_count) / sum(position_0_to_3_search_result_show_cnt)`
- 统计粒度：消费层 aggregate metric；按你在 dataset 上选择的维度聚合后再算比值。
- 业务目标：看 user side 的 Top4 位置广告填充率，而不是看全部 inner positions 的整体填充率。

## Canonical Source Tables

- [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：最终消费层 source，直接存放分子 / 分母字段。
- [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)：上游 detail / intermediate 层，user-side Top4 字段已经在这里存在。

## Producing Task / SQL 证据

- 生产任务：`dwa_search_traffic_metrics_di_utc0 (SG task_id=304620016)`
- 证据结论：
  - dataset field metadata 直接定义该 metric 为 `sum([user_side_g_pos_0_to_3_ads_show_count]) / sum([position_0_to_3_search_result_show_cnt])`
  - dataset model metadata 直接证明这两个字段属于 `ad_dwa.dwa_search_traffic_metrics_di_utc0`
  - DWA producer SQL 直接保留了这两个字段的上游汇总链路

Evidence:

- [search-ads-traffic-metrics-platform-check-2026-07-15.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md)
- [search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql)

## 精确过滤条件 / 边界

- 时间 / 分区：dataset model 要求 `p_date = ${date}`；底表至少带 `p_date`、`zone`。
- 对象过滤：这个指标名字已经限定在 `Top4` 与 `User side` 范围，分子 / 分母字段本身就不是“全位置 overall inner adload”。
- 必须排除：不要把它和 `Adload` 或“overall inner adload”直接一一对比。
- 不能越界解释成：如果 US 整体 inner adload 量级大于 SEA，并不推出 `Inner Top4 Adload(User side)` 也必须同步大很多；两者的分母范围不同，`Top4` 与 `4+` 的位置结构也可能不同。

## 可运行 SQL 示例

```sql
-- 重算骨架：验证某个维度下的 user-side Top4 adload
SELECT
    search_tab,
    sum(user_side_g_pos_0_to_3_ads_show_count) * 1.0
        / nullif(sum(position_0_to_3_search_result_show_cnt), 0) AS inner_top4_adload_user_side
FROM ad_dwa.dwa_search_traffic_metrics_di_utc0
WHERE p_date = '${date}'
  AND zone = '${zone}'
GROUP BY search_tab;
```

## Confidence

- 业务定义：`High`
- 来源表判断：`High`
- 过滤条件：`Medium`
- SQL 落地状态：`High`

## 相关页面

- [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)
- [Search Ads Traffic Metrics](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/search-ads-traffic-metrics-1276137.md)
- [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)
- [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)
