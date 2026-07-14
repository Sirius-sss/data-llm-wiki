---
business: search
type: dataset
title: TTSA Adgap&Start Position
created: 2026-07-10
description: 搜索广告 adgap / start position 分析使用的 Aeolus 数据集，基于 `ad_dwa.dwa_search_traffic_adgap_di_utc0`，已暴露电商意图类目字段但未见生服意图字段。
tags:
  - dataset
  - aeolus
  - adgap
---

# Dataset: `TTSA Adgap&Start Position` (`1292403`)

## Owner / Team

- Owning group: `Search Ads DE`
- Owner: `liuhaotian.leeyx`

## Backing Table

- `ad_dwa.dwa_search_traffic_adgap_di_utc0`

## 关键字段

- 分区与范围：`p_date`, `zone`, `Region`
- 维度：`search_tab`, `search_new_source`, `country_code`, `rit`, `g_pos`, `adgap`, `start_position`
- 模式区分：`Adgap Or Start Position(必选)`
- 过滤相关：`tag(必选)`, `is_contain_pseudo[可必选tag]`
- 意图相关：`ecom_intent_cate`
- 指标：`show_count`, `search_pv`, `dollar_cost`, `detection_uv`, `avgstartpos`

## 已知默认过滤条件 / Caveats

- 模型信息要求 `p_date = ${date}`
- 这是单张混合数据集，同时承载 adgap 分布和 start position 分布
- 当前 schema 快照里已经能看到 `ecom_intent_cate`
- 当前 schema 快照里**还看不到** life-service intent 对应字段

## 使用边界

- 这张数据集已经能支撑“电商意图类目”维度下钻，但不等于已经具备 `是否电商意图` 的布尔口径
- 这张数据集当前不能证明 `是否生服意图` 已经落地
- 这张数据集也不是 PV 级 `MinGap` 的 canonical 数据集，因为当前基表已经按 gap 桶聚合过

## 相关页面

- [wiki/search/tables/ad-dwa-dwa-search-traffic-adgap-di-utc0.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/ad-dwa-dwa-search-traffic-adgap-di-utc0.md)
- [wiki/search/metrics/pv-mingap-distribution.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/pv-mingap-distribution.md)
- [wiki/search/pipelines/ttsa-adgap-start-position-lineage.md](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/ttsa-adgap-start-position-lineage.md)

## Evidence

- [raw/references/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md)
