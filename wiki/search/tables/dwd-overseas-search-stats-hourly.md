---
business: search
type: table
title: "ad_dwd.dwd_overseas_search_stats_hourly"
created: "2026-07-15"
description: "Hourly raw search ads stats table; it is the source of truth for the raw field definitions of roi2_ad_type and is_soft_ad."
owner: "gezhipeng"
dorado_task_id: "fFzxGbNJ"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/fFzxGbNJ?project=global_1156"
tags:
  - table
  - raw-source
  - search-traffic
---

# Table: `ad_dwd.dwd_overseas_search_stats_hourly`

## 这张表回答什么问题

当你要回答“`roi2_ad_type` 到底怎么定义、`is_soft_ad` 到底是不是 pseudo ad、这两个字段最原始的口径写在哪”时，先看这页。

## 开发任务定位规则

### 默认环境

- 先按 `BYTEDCLI_CLOUD_SITE=i18n-tt + bytedcli oceanus ...` 查 Oceanus Global。
- 这张表的 canonical 开发入口是 `fFzxGbNJ`，不是 `dwd_overseas_search_stats_hourly_view` 对应的 `_view` 节点。
- `Singapore=303015816` 这类 regional local task id 仍然要保留，但 frontmatter 的 `dorado_task_id` 应写 global node uid `fFzxGbNJ`。

### 标准查找顺序

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id fFzxGbNJ
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid fFzxGbNJ
```

### 本表已定位结果

- Global node uid：`fFzxGbNJ`
- Project id：`1156`
- Owner：`gezhipeng`
- Regional local task ids：`Singapore=303015816`, `US-TTP=101545258`, `EU-TTP2=100011228`
- 备注：另一个候选 node `isT6SECz` 解析成 `dwd_overseas_search_stats_hourly_view`；本页应使用 exact-name 命中的 `fFzxGbNJ`。

## 行粒度

- 粒度：`hourly raw stats row`，更接近请求 / 广告 / 创意 / offset 级事实记录，而不是最终聚合 KPI
- 时间粒度：`hourly`
- 为什么这件事重要：这张表是 raw field definition 的 source of truth，但它不是最终 KPI 消费层；直接拿 raw 列解释 aggregate 指标，很容易把定义层和消费层混掉。

## 关键列 / Join Keys

- 分区：`p_date`, `hour`, `zone`
- 主键族：`req_id`, `search_id`, `ad_id`, `creative_id`, `offset`, `g_pos`
- 常用 join keys：`search_id`, `ad_id`, `creative_id`, `req_id`
- 高风险字段：`roi2_ad_type`, `is_soft_ad`, `show_count`, `user_side_g_pos`, `search_format_type`

## Data Layer

`DWD`

## Entry Condition

- 至少带：`p_date = '${date}'`, `hour = '${hour}'`, `zone`
- 不要忽略：`zone=row` 与 `zone=us` 是不同分区口径；不要跨区混查。
- 使用前先确认：当前用户对 QE 直查这些字段存在列权限限制，因此本次 numeric overlap proof 只能在下游可访问 detail table 上完成。

## 开发入口

- 优先入口：`Oceanus Global`
- 生产任务 / 开发任务：`dwd_overseas_search_stats_hourly`
- Global node uid / Dorado task id：`fFzxGbNJ`
- 项目 / project id：`1156`
- Regional local task ids：`Singapore=303015816`, `US-TTP=101545258`, `EU-TTP2=100011228`
- 链接：`https://dataleap-oceanus.tiktok-row.net/dorado/development/node/fFzxGbNJ?project=global_1156`
- 备注：本页关心的是 raw field definition，不需要回溯整条 producer 链；但如果要看 draft SQL，应该先开 `fFzxGbNJ`，不要误跳到 `_view` 节点。

## 上下游 Lineage

- 直接上游：`ad_dwd.dwd_adengine_ad_log_hi_utc0_view`
- 直接下游（语义承接层）：[ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)
- 当前角色：给 downstream aggregate 提供 raw field semantics，尤其是 `roi2_ad_type` 和 `is_soft_ad` 的原子定义。

证据：

- [search-ads-traffic-metrics-platform-check-2026-07-15.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md)

## 最容易 silent wrong 的地方

- `roi2_ad_type = 2` 不等于 `is_soft_ad = 1`。DDL 原文已经把两者定义成不同概念：
  - `roi2_ad_type BIGINT COMMENT '2:pseudo ad, 1:roi2 ads.'`
  - `is_soft_ad BIGINT COMMENT 'Whether to search for soft ads (ROI2 Normal Ads without ad labels)'`
- 按当前 DDL comment，`roi2_ad_type` 已直接确认的枚举值只有两类：`1 = roi2 ads`, `2 = pseudo ad`。没有拿到更完整上游文档前，不要自行扩展更多枚举含义。
- `is_soft_ad` 当前证据只证明它是一个 soft-ad flag，含义是“ROI2 Normal Ads without ad labels”；它不是 `roi2_ad_type` 的别名，也不是同一层级的枚举字段。
- 由于 raw table 的 QE 列权限受限，本次没有直接在 raw 行级上做 overlap count；但下游可访问聚合表已经证明 pseudo-only 和 soft-only 都大量存在。

## 和相近表的区别

- 相比 [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)：这张表保存的是 raw field definition；detail table 保存的是 pseudo / soft / roi2 聚合计数字段。
- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：这张表不适合直接拿来做最终 dashboard KPI；DWA 才是消费层聚合表。

## 相关页面

- [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)
- [ad_dwa.dwa_search_traffic_metrics_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)
- [Search Ads Traffic Metrics](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/search-ads-traffic-metrics-1276137.md)
