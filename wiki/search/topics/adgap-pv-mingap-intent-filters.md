---
business: search
type: topic
title: "Adgap PV MinGap & Intent Filters"
created: "2026-07-14"
description: "Entry page for the search-business requirement that adds pv-level min-gap distribution and ecom/local-service intent filters to the adgap analysis flow."
tags:
  - topic
  - adgap
  - intent
---

# Topic: Adgap PV MinGap & Intent Filters

## 这页回答什么问题

当你要回答“搜索 adgap 看板这次需求到底改哪几层、哪些部分已经落地、哪些还停留在草稿或 PRD”时，先看这页。

## 为什么现在写

- 这次需求已经同时涉及 `source intent table -> session dim -> adgap aggregate -> Aeolus dataset` 四层。
- 平台证据显示“已发布 schema”“当前 Oceanus draft SQL”“PRD/tech design”三者不一致；如果不先整理入口页，开发时很容易拿错源头口径。

## 覆盖范围

- 覆盖：`search` 业务下，`adgap` 离线分析链路里 `pv min-gap` 指标与 `is_ecom_intent / is_local_service_intent` 维度的当前实现状态。
- 不覆盖：非 `search` 业务的 adgap 看板、通用 search intent 全量口径梳理、以及未进入这条链路的其他消费层。

## 当前开发结论

1. `dw_ies_search.dwm_log_cons_query_intents_di` 是这次需求里两个 bool intent 维度的当前 source of truth。
2. `ad_dim.dim_search_session_info_di_utc0` 的已发布 schema 有 `is_local_service_intent`，但没有 `is_ecom_intent`；不要把它误当成两个 bool 维度都齐的统一收口层。
3. `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的当前 Oceanus draft SQL 已经在透传 `is_ecom_intent` 和 `is_local_service_intent`，但已发布 DDL 还没有这两个字段。
4. Aeolus dataset `1292403` (`TTSA Adgap&Start Position`) 当前仍只暴露 `adgap` / `search_pv` / `ecom_intent_cate` 等旧字段，没有两个 bool intent 维度。
5. 当前平台证据里没有找到 `pv_min_gap` / `mingap` 字段或 SQL token；`PV MinGap Distribution` 仍然是 PRD / tech design 口径，不能写成已上线事实。

## Canonical Tables

- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)：最终消费层最接近的数据表，当前 adgap / start_position 分析都围绕它展开。
- [dw_ies_search.dwm_log_cons_query_intents_di](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwm-log-cons-query-intents-di.md)：两个 bool intent 维度当前最可靠的源头表。

## 相关 Metrics

- [PV MinGap Distribution](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/pv-mingap-distribution.md)：这次需求新增指标的当前证据状态。

## 相关 Tables

- [ad_dim.dim_search_session_info_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dim-search-session-info-di-utc0.md)：中间 session 维表；适合拿 session 画像，但不是 `is_ecom_intent` 的已发布 source of truth。

## 相关 Datasets

- [TTSA Adgap&Start Position](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/ttsa-adgap-start-position-1292403.md)：当前实际消费这条链路的 Aeolus 数据集。

## 相关 Pipelines

- [Search Adgap Intent Lineage](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/search-adgap-intent-lineage.md)：说明 source intent -> dim -> dwa -> dataset 的主干路径，以及草稿 / 已发布的断点位置。

## 当前最短开发路径

1. 先决定 `pv_min_gap` 到底在哪层计算：直接进 `dwa_search_traffic_adgap_di_utc0`，还是更早的上游聚合层。
2. 补齐 `dwa_search_traffic_adgap_di_utc0` 的已发布 schema，使其与当前 intent 相关 draft SQL 对齐。
3. 在 Aeolus dataset `1292403` 同步新增 `is_ecom_intent`、`is_local_service_intent` 和最终选定的 `pv_min_gap` 维度 / 指标。
4. 最后再去看板层补筛选器和图表，不要先动 dashboard 再倒推底表。

## Evidence

- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/Users/bytedance/Desktop/data-llm-wiki/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)
- [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md)
- [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md)

## 使用边界 / 下一跳

- 如果问题是“两个 bool intent 维度到底从哪来”：先看 `tables/dwm-log-cons-query-intents-di.md`
- 如果问题是“当前 consumer table 有没有发布这两个维度”：先看 `tables/dwa-search-traffic-adgap-di-utc0.md`
- 如果问题是“dataset 现在线上能不能直接筛这两个维度”：先看 `datasets/ttsa-adgap-start-position-1292403.md`
- 如果问题是“pv min-gap 现在算出来了吗”：先看 `metrics/pv-mingap-distribution.md`
