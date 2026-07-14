---
type: metric
title: PV MinGap Distribution
created: 2026-07-10
description: adgap 离线看板 PRD 新增指标。目标是按 PV 取最小 ad gap，再看 gap 分布，并支持电商意图 / 生服意图筛选。
tags:
  - metric
  - adgap
  - prd
---

# Metric: `PV MinGap Distribution`

## 业务定义

按 PRD 语义，`PV MinGap Distribution` 的计算问题是：

- 先在单个 PV 内找到最小的广告间隔 `MinGap`
- 再统计不同 `MinGap` 桶对应的 PV 分布
- 最终支持 `是否电商意图`、`是否生服意图` 两个筛选

这和当前 adgap 看板已有的“按 gap 桶统计 `search_pv`”不是同一个问题。

## Canonical Source Tables

当前最可靠的重算入口是：

- `ad_dwd.dwd_overseas_search_stats_hourly`
- `ad_dim.dim_search_session_info_di_utc0`（当前已验证只用于带入 `ecom_intent_cate`）

当前 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 不是这个指标的最终 canonical source，因为它已经按 gap 桶做过聚合。

## Producing Task / SQL 证据

- PRD 明确要求新增 PV 粒度 mingap 分布
- 当前生产任务 `304619927` 生成的是**按 gap 桶聚合后的 `search_pv`**，不是先按 PV 取 `min(gap)` 再分布
- 当前生产任务同时证明了 `ecom_intent_cate` 已有接入，但没有证明生服意图字段已经落地

Evidence:

- [raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md)
- [raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md)
- [raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-303015816-dwd-overseas-search-stats-hourly-2026-07-10.md)

## 精确过滤条件 / 边界

- 继承当前 adgap 生产链路的基础过滤：`label = 'show'`
- 继承当前 adgap 生产链路的区域逻辑：`zone` 不能省略
- 对 `us/eu` 当前生产链路要求 `detection_uv > 1000`
- 横滑卡场景当前生产逻辑会先把 `g_pos` 做归一化再算 gap
- `是否电商意图` 当前只拿到了原始字段 `ecom_intent_cate`，布尔映射规则还需要和现网口径对齐
- `是否生服意图` 的 canonical 字段来源当前未定位，不能假装已经可用

## 可运行 SQL 示例

下面 SQL 不是现网生产 SQL，而是按当前已验证字段整理出的**实现骨架**，用于说明为什么必须回到 DWD 级别重算：

```sql
WITH show_ads AS (
    SELECT
        stats.search_id,
        stats.search_tab,
        stats.search_new_source,
        stats.country_code,
        stats.rit,
        CASE
            WHEN CAST(stats.dimension_data['search_format_type'] AS BIGINT) = 5 THEN stats.g_pos - 1
            ELSE stats.g_pos
        END AS normalized_g_pos,
        sess.ecom_intent_cate
    FROM ad_dwd.dwd_overseas_search_stats_hourly stats
    LEFT JOIN ad_dim.dim_search_session_info_di_utc0 sess
      ON stats.search_id = sess.search_id
     AND sess.p_date = '${date}'
    WHERE stats.p_date = '${date}'
      AND stats.hour IS NOT NULL
      AND stats.zone = '{{zone}}'
      AND stats.label = 'show'
),
pv_gap AS (
    SELECT
        search_id,
        ecom_intent_cate,
        normalized_g_pos - LAG(normalized_g_pos) OVER (
            PARTITION BY search_id
            ORDER BY normalized_g_pos
        ) AS ad_gap
    FROM show_ads
),
pv_mingap AS (
    SELECT
        search_id,
        ecom_intent_cate,
        MIN(ad_gap) AS min_gap
    FROM pv_gap
    GROUP BY search_id, ecom_intent_cate
)
SELECT
    min_gap,
    COUNT(*) AS pv_cnt
FROM pv_mingap
GROUP BY min_gap
ORDER BY min_gap;
```

## Confidence

- 业务定义：`High`
- 当前现网不满足该指标的原因：`High`
- 电商意图原始字段接入状态：`High`
- 电商意图布尔映射规则：`Medium`
- 生服意图字段来源：`Low`

## 相关页面

- [wiki/tables/ad-dwd-dwd-overseas-search-stats-hourly.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/wiki/tables/ad-dwd-dwd-overseas-search-stats-hourly.md)
- [wiki/tables/ad-dwa-dwa-search-traffic-adgap-di-utc0.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/wiki/tables/ad-dwa-dwa-search-traffic-adgap-di-utc0.md)
- [wiki/datasets/ttsa-adgap-start-position-1292403.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/wiki/datasets/ttsa-adgap-start-position-1292403.md)
- [wiki/pipelines/ttsa-adgap-start-position-lineage.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/wiki/pipelines/ttsa-adgap-start-position-lineage.md)
