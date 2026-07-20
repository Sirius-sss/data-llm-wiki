---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_metrics_di_utc0"
created: "2026-07-15"
description: "Daily DWA aggregate for search ads traffic; it is the direct source of the user-side Top4/4+ adload fields and the consumer-layer rollup for pseudo / soft / roi2 metrics."
owner: "liuhaotian.leeyx"
dorado_task_id: "ch9djKZ1"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ch9djKZ1?project=global_1156"
tags:
  - table
  - canonical
  - search-traffic
---

# Table: `ad_dwa.dwa_search_traffic_metrics_di_utc0`

## 这张表回答什么问题

当你要确认“`Search Ads Traffic Metrics` 最终消费层到底基于哪张 traffic table、`Inner Top4 Adload(User side)` 的分子分母在哪一层落成、pseudo / soft / roi2 指标是在什么层一起汇总的”时，先看这页。

## 开发任务定位规则

### 默认环境

- 先按 `BYTEDCLI_CLOUD_SITE=i18n-tt + bytedcli oceanus ...` 查 Oceanus Global。
- 这张表的 canonical 开发入口是 Oceanus Global node，不要把 `Singapore=304620016` 这种 regional local task id 写进 frontmatter 的 `dorado_task_id`。
- 这次能直接读到的 producer SQL 证据来自 `Singapore=304620016`，但页面里的 `dorado_task_id` 仍应写 global node uid `ch9djKZ1`。

### 标准查找顺序

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id ch9djKZ1
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid ch9djKZ1
```

### 本表已定位结果

- Global node uid：`ch9djKZ1`
- Project id：`1156`
- Owner：`liuhaotian.leeyx`
- Regional local task ids：`Singapore=304620016`, `US-TTP=102320129`, `EU-TTP2=100006425`

## 行粒度

- 粒度：聚合 bucket 行，不是一行一个 `search_id`
- 时间粒度：`daily`
- 为什么这件事重要：`Inner Top4 Adload(User side)` 在这层已经变成聚合分子 / 分母；如果把它误当成明细层，最容易把 overall inner adload 和 top4 user-side adload 解释成同一个口径。

## 关键列 / Join Keys

- 分区：`p_date`, `zone`
- 主键族：`search_tab`, `search_new_source`, `country_code`, `app_id`, `is_standalone_toko`
- 常用 join keys：`p_date`, `zone`, `search_tab`, `search_new_source`, `country_code`, `app_id`, `is_standalone_toko`
- 高风险字段：`user_side_g_pos_0_to_3_ads_show_count`, `position_0_to_3_search_result_show_cnt`, `user_side_g_pos_4_plus_ads_show_count`, `position_4_plus_search_result_show_cnt`, `pseudo_ads_show_count`, `shop_soft_ads_show_count`, `roi2_ads_show_count`

## Data Layer

`DWA`

## Entry Condition

- 至少带：`p_date = '${date}'` 与 `zone`
- 不要忽略：如果你是从 [Search Ads Traffic Metrics](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/search-ads-traffic-metrics-1276137.md) 回溯下来，还要对齐 `app_id` 和 `is_standalone_toko` 这组 hybrid join keys。
- 使用前先确认：你要解释的是 `Inner Top4 Adload(User side)`，还是 overall inner adload。前者只看 user-side `0-3` 位置的 ads show / result show；整体内流 adload 更高，并不要求这个 top4 user-side 比例同步放大。

## 开发入口

- 优先入口：`Oceanus Global`
- 生产任务 / 开发任务：`dwa_search_traffic_metrics_di_utc0`
- Global node uid / Dorado task id：`ch9djKZ1`
- 项目 / project id：`1156`
- Regional local task ids：`Singapore=304620016`, `US-TTP=102320129`, `EU-TTP2=100006425`
- 链接：`https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ch9djKZ1?project=global_1156`
- 备注：这次 raw SQL 证据来自 SG local task `304620016` 的 producer excerpt；页面把 global node uid 和 local task id 同时保留，避免把两者混成一个 id。

## 上下游 Lineage

- 直接上游：[ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)
- 旁路输入：`ad_dwi.dwi_overseas_search_adengine_request_log_hourly`, `ad_dwa.dwa_search_session_ad_profile_di_utc0`, `ad_dim.dim_search_session_info_di_utc0`
- 直接下游：[Search Ads Traffic Metrics](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/search-ads-traffic-metrics-1276137.md)
- 当前角色：search traffic KPI 的主 aggregate node；user-side Top4/4+ adload、pseudo / soft / roi2 指标都在这里对外消费。

证据：

- [search-ads-traffic-metrics-platform-check-2026-07-15.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md)
- [search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql)

## 最容易 silent wrong 的地方

- `Inner Top4 Adload(User side)` 不是 overall inner adload。它只看 user-side `0-3` bucket 的 ads show / result show。
- `pseudo_ads_show_count`, `shop_soft_ads_show_count`, `roi2_ads_show_count` 是并列聚合字段，不是同一个概念的三个别名。
- dataset 名字只有一个，但实际是 hybrid model；如果只盯这张表，会漏掉第二个 ecom node 的 join 约束。

## 和相近表的区别

- 相比 [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)：这张表已经是最终 KPI 聚合层，更适合消费指标，不适合做 pseudo / soft overlap 排查。
- 相比 [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)：这张表不再暴露 raw field `roi2_ad_type` / `is_soft_ad`，只保留它们聚合后的消费字段。

## 相关页面

- [Search Ads Traffic Metrics](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/search-ads-traffic-metrics-1276137.md)
- [Inner Top4 Adload(User side)](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/inner-top4-adload-user-side.md)
- [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)
- [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)
