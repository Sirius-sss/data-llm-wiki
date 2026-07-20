---
business: search
type: table
title: "ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0"
created: "2026-07-15"
description: "Accessible upstream detail layer for search traffic metrics; it carries pseudo / soft / roi2 counts and the user-side Top4/4+ fields into the final DWA table."
owner: "liuhaotian.leeyx"
dorado_task_id: "o5wUX95M"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/o5wUX95M?project=global_1156"
tags:
  - table
  - search-traffic
  - upstream
---

# Table: `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`

## 这张表回答什么问题

当你要确认“pseudo / soft / roi2 在进入最终 DWA 之前是在哪一层一起出现的、能不能在可访问表上做 overlap 证明、user-side Top4 字段是不是已经在上游明细层存在”时，先看这页。

## 开发任务定位规则

### 默认环境

- 先按 `BYTEDCLI_CLOUD_SITE=i18n-tt + bytedcli oceanus ...` 查 Oceanus Global。
- 这张表的 canonical 开发入口是 Oceanus Global node `o5wUX95M`，不是 `Singapore=304585200` 这种 regional local task id。
- 这次 overlap 排查依赖这张表的 published DDL 和可访问分区查询，但开发入口仍然回到 Oceanus Global。

### 标准查找顺序

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id o5wUX95M
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid o5wUX95M
```

### 本表已定位结果

- Global node uid：`o5wUX95M`
- Project id：`1156`
- Owner：`liuhaotian.leeyx`
- Regional local task ids：`Singapore=304585200`, `US-TTP=102320105`, `EU-TTP2=100003384`

## 行粒度

- 粒度：`search-level joined detail`
- 时间粒度：`daily`
- 为什么这件事重要：不要把它误当成严格的一行一个 `search_id`。生产 SQL 仍然会在更上游按 `search_id` 再聚一次，说明这里只有“可用于排查的 detail 层”，不是绝对唯一主键事实表。

## 关键列 / Join Keys

- 分区：`p_date`, `zone`
- 主键族：`search_id`, `search_tab`, `search_new_source`, `country_code`, `is_standalone_toko`, `rit`
- 常用 join keys：`search_id`, `search_tab`, `search_new_source`, `country_code`, `is_standalone_toko`
- 高风险字段：`pseudo_ads_show_count`, `shop_soft_ads_show_count`, `roi2_ads_show_count`, `user_side_g_pos_0_to_3_ads_show_count`, `user_side_g_pos_4_plus_ads_show_count`, `position_0_to_3_search_result_show_cnt`, `position_4_plus_search_result_show_cnt`

## Data Layer

`DWD`

## Entry Condition

- 至少带：`p_date = '${date}'` 与 `zone`
- 不要忽略：这里已经是 pseudo / soft / roi2 的聚合结果，不再暴露 raw field `roi2_ad_type` / `is_soft_ad`。
- 使用前先确认：如果你要的是 raw 字段定义，回到 [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)；如果你要的是最终消费层 KPI，回到 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)。

## 开发入口

- 优先入口：`Oceanus Global`
- 生产任务 / 开发任务：`dwd_search_traffic_user_metrics_detail_di_utc0`
- Global node uid / Dorado task id：`o5wUX95M`
- 项目 / project id：`1156`
- Regional local task ids：`Singapore=304585200`, `US-TTP=102320105`, `EU-TTP2=100003384`
- 链接：`https://dataleap-oceanus.tiktok-row.net/dorado/development/node/o5wUX95M?project=global_1156`
- 备注：本页的 overlap 证据来自这张表可访问分区；要追 producer draft SQL 和 region 映射，应先回 Global node `o5wUX95M`，不要直接从 catalog 暴露的旧 task id 反推。

## 上下游 Lineage

- 直接上游：[ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md), `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`, `ad_dim.dim_search_ad_info_df_utc0`, `ad_dim.dim_overseas_pub_app`
- 直接下游：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)
- 当前角色：把 raw field 语义沉淀成可消费的 pseudo / soft / roi2 / user-side aggregate，供最终 DWA 再汇总。

证据：

- [search-ads-traffic-metrics-platform-check-2026-07-15.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md)
- [search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql)
- [pseudo-soft-overlap-check-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/pseudo-soft-overlap-check-2026-07-15.sql)

## 最容易 silent wrong 的地方

- `pseudo_ads_show_count > 0` 和 `shop_soft_ads_show_count > 0` 不是同一集合。可访问分区 `20260714 / row` 的计数结果是：`pseudo_only_rows = 109,008,267`，`soft_only_rows = 39,612,136`，`both_rows = 49,712,542`。
- 这里能证明“下游聚合后不是同一集合”，但 raw 字段口径仍要回到 `dwd_overseas_search_stats_hourly` 的 DDL 注释。
- 这张表不是最终 dashboard 层；如果直接拿这里的明细列去解释 dataset 指标，容易把粒度和去重口径混掉。

## 和相近表的区别

- 相比 [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)：这张表不再直接暴露 `roi2_ad_type` / `is_soft_ad` 原始字段，而是暴露 pseudo / soft / roi2 的聚合计数字段。
- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：这张表还处在上游 detail / intermediate 层，更适合做 overlap 排查，不适合直接当最终消费层 KPI 表。

## 相关页面

- [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)
- [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)
- [Search Ads Traffic Metrics](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/search-ads-traffic-metrics-1276137.md)
- [Inner Top4 Adload(User side)](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/inner-top4-adload-user-side.md)
