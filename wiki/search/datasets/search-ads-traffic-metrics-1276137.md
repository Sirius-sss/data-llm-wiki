---
business: search
type: dataset
title: "Search Ads Traffic Metrics"
created: "2026-07-15"
description: "Hybrid Aeolus consumer dataset for search ads traffic KPIs; it joins traffic metrics with ecom traffic metrics and exposes the user-side Top4/4+ adload fields from the traffic-metrics node."
owner: "liuhaotian.leeyx"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1276137"
aeolus_report_url: "https://aeolus-sg.tiktok-row.net/aeolus-open/pages/dataManage/detail/1276137?appId=801258"
tags:
  - dataset
  - aeolus
  - search-traffic
---

# Dataset: `Search Ads Traffic Metrics` (`1276137`)

## 这页回答什么问题

当你要回答“`Search Ads Traffic Metrics` 到底基于哪几张底表、`Inner Top4 Adload(User side)` 从哪来、能不能直接用它判断 pseudo / soft ads 口径”时，先看这页。

## Owner / Team

- Owner: `liuhaotian.leeyx`
- Team / group: `Search Ads DE`
- Aeolus region: `sg`
- Aeolus app id: `801258`
- Aeolus dataset id: `1276137`
- 入口：`https://aeolus-sg.tiktok-row.net/aeolus-open/pages/dataManage/detail/1276137?appId=801258`

## Backing Table / Dataset

- [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：主 traffic 指标节点；`Inner Top4 Adload(User side)` 与 `Inner 4+ Adload(User side)` 都来自这张表。
- `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`：hybrid model 的第二个 backing node，主要承接电商内容展示 / GMV / order 指标；这次问题不依赖它的字段重算，因此暂不单独编译 table 页。

Join keys（dataset model info 直接给出）：

- `p_date`
- `search_new_source`
- `zone`
- `country_code`
- `search_tab`（traffic-metrics 侧对 `app_id = 573733` 会把 `search_tab` 调整成 `toko_mall` 再参与 join）
- `app_id`
- `is_standalone_toko`

## 关键字段

- `p_date`：两个 backing node 都带 `p_date = ${date}` required row filter。
- `Region`：dataset 派生维度，表达式是 `if(country_code = 'US', 'US', 'ROW')`。
- `is_inner(必选)`：dataset 派生维度，按 `search_tab = 'inner_flow_video'` 划成 `inner_flow` / `outer_flow`。
- `Search Tab`：消费层展示字段；非 monetize search tab 会被映射到 `Other`。
- `Search Channel`：把 `search_tab` 派生成 `General Search` / `Vertical Search` / `Toko Mall` / `Others`。
- `Country Code`：dataset 清洗后的国家码维度，不等于底表原始 `country_code` 文本。
- `zone`、`search_tab`、`search_new_source`、`country_code`、`app_id`、`is_standalone_toko`：当前 hybrid join 的关键原始维度。

## 关键指标

- `Adload`：`sum([show_count]) / sum([search_result_show_cnt])`
- `Adload(去重)`：`sum([show_num]) / sum([search_result_show_num])`
- `PVR`
- `IPPV(去重)`
- `Inner PVR`
- `Top4 PVR`
- `Inner Top4 Adload(User side)`：`sum([user_side_g_pos_0_to_3_ads_show_count]) / sum([position_0_to_3_search_result_show_cnt])`
- `Inner 4+ Adload(User side)`：`sum([user_side_g_pos_4_plus_ads_show_count]) / sum([position_4_plus_search_result_show_cnt])`

## 已知默认过滤条件 / Caveats

- Required row filter：两个 backing node 都要求 `p_date = ${date}`。
- `Inner Top4 Adload(User side)` 的分子分母字段只出现在 `dwa_search_traffic_metrics_di_utc0`，不在 ecom node。
- `Region`、`Country Region`、`operation_region` 都是 dataset 派生分组，不是底表原始分区字段。
- 这个 dataset 适合消费层 KPI 对比，不适合反查 `roi2_ad_type` / `is_soft_ad` 这类原子字段定义；这类问题要回退到 [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)。
- 本次调查里 `sg` Hive catalog 对部分 backing table 返回 `404`，所以 table schema 证据使用了 `va` catalog mirror；dataset 元数据和 producer SQL 仍来自 `sg`。

## 使用边界

- 适合回答：search traffic 消费层 KPI、`Inner Top4 Adload(User side)` 的公式和归属、dataset 级维度 / 指标是否已暴露。
- 不适合回答：`roi2_ad_type`、`is_soft_ad` 的原子字段定义，以及 pseudo vs soft 的底层枚举口径。
- 需要回退时：先回 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)，再回 [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md) 和 [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)。

## 相关页面

- [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)
- [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)
- [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)
- [Inner Top4 Adload(User side)](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/inner-top4-adload-user-side.md)

## Evidence

- [search-ads-traffic-metrics-platform-check-2026-07-15.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md)
- [search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql)
- [pseudo-soft-overlap-check-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/pseudo-soft-overlap-check-2026-07-15.sql)

## 取证命令记录

```bash
bytedcli aeolus dataset-fields -r sg 1276137
bytedcli aeolus dataset-model-info -r sg --app-id 801258 --dataset-id 1276137
```
