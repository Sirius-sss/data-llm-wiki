---
business: search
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
- 当前数据集 `TTSA Adgap&Start Position` 的快照直接暴露 `adgap`、`search_pv`、`ecom_intent_cate`，说明当前对外消费结果仍是桶级聚合结果
- 当前数据集快照没有清晰暴露 `Is Life Service Intent` 对应字段

Evidence:

- [raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md)
- [raw/references/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md)
- [raw/references/adgap-pv-intent-lineage-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-intent-lineage-2026-07-10.md)

## 精确过滤条件 / 边界

当前仓库不再保留 task-level SQL 快照，所以这里不能把现网过滤条件写死成 canonical。

- 这类指标必须回到更细粒度明细重算，不能直接把当前数据集里的桶级 `search_pv` 结果当成 PV MinGap Distribution。
- `是否电商意图` 当前 repo 内稳定可见的输入仍是 `ecom_intent_cate`，但布尔映射规则需要回到现网口径确认。
- `是否生服意图` 在当前数据集快照里没有清晰暴露字段，不能写成已落地。
- 如果要落生产 SQL，精确过滤条件和位置归一化逻辑必须回到 Dorado 重新核对。

## 可运行 SQL 示例

下面 SQL 不是现网生产 SQL，而是按现存材料整理出的**实现骨架**，用于说明为什么必须回到更细粒度明细重算：

```sql
WITH show_ads AS (
    SELECT
        stats.search_id,
        stats.search_tab,
        stats.search_new_source,
        stats.country_code,
        stats.rit,
        stats.g_pos,
        sess.ecom_intent_cate
    FROM ad_dwd.dwd_overseas_search_stats_hourly stats
    LEFT JOIN ad_dim.dim_search_session_info_di_utc0 sess
      ON stats.search_id = sess.search_id
     AND sess.p_date = '${date}'
    WHERE stats.p_date = '${date}'
),
pv_gap AS (
    SELECT
        search_id,
        ecom_intent_cate,
        g_pos - LAG(g_pos) OVER (
            PARTITION BY search_id
            ORDER BY g_pos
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
- 当前数据集不等于该指标的原因：`High`
- 电商意图输入现状：`Medium`
- 电商意图布尔映射规则：`Low`
- 生服意图字段来源：`Low`

## 相关页面

- [wiki/tables/ad-dwd-dwd-overseas-search-stats-hourly.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/ad-dwd-dwd-overseas-search-stats-hourly.md)
- [wiki/tables/ad-dwa-dwa-search-traffic-adgap-di-utc0.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/ad-dwa-dwa-search-traffic-adgap-di-utc0.md)
- [wiki/datasets/ttsa-adgap-start-position-1292403.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/ttsa-adgap-start-position-1292403.md)
- [wiki/pipelines/ttsa-adgap-start-position-lineage.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/ttsa-adgap-start-position-lineage.md)
