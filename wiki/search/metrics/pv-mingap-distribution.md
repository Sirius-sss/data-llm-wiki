---
business: search
type: metric
title: "PV MinGap Distribution"
created: "2026-07-14"
description: "Planned search-adgap metric for pv-level minimum-gap distribution; currently only verified in PRD / tech design, not in published schema or draft SQL."
tags:
  - metric
  - planned
  - adgap
---

# Metric: `PV MinGap Distribution`

## 这页回答什么问题

当你要确认“`PV MinGap Distribution` 到底是什么、现在有没有落地、能不能直接从现有 dataset 读出来”时，先看这页。

## 当前落地状态

- 状态：`仅来自 PRD`
- 说明：PRD 和 tech design 都明确要求新增 `pv 粒度 mingap 分布`；但当前平台取证没有在 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的 published DDL、current draft SQL、或 Aeolus dataset `1292403` 里找到 `pv_min_gap` / `mingap` 字段或 token。

## 业务定义

- 定义：按 PRD 口径，这个指标用于按 `pv` 视角观察“每个 PV 的最小广告间隔”分布。
- 统计粒度：`PV bucket`
- 业务目标：补齐当前 adgap 看板缺失的 `pv 粒度` 最小 gap 分布能力，并允许按 `is_ecom_intent` / `is_local_service_intent` 细分。

## Canonical Source Tables

- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)：预期最可能承接这个指标的 consumer 层，但当前尚未验证到 `pv_min_gap` 字段。
- [dw_ies_search.dwm_log_cons_query_intents_di](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwm-log-cons-query-intents-di.md)：两个 bool intent 维度的当前 source of truth。

## Producing Task / SQL 证据

- 生产任务：`zkWTwT3r`
- 证据结论：当前 DWA draft SQL 已经透传两个 bool intent 字段，但没有 `pv_min_gap` / `mingap` token；因此这个指标还不能写成“已验证落地”。

Evidence:

- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/Users/bytedance/Desktop/data-llm-wiki/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)
- [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md)
- [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md)
- [dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql)

## 精确过滤条件 / 边界

- 时间 / 分区：当前至少要对齐 `p_date` / `date` 与 `zone`
- 对象过滤：PRD 期望支持 `Search Channel / Search Tag`, `country_code`, `app_code`, `is_ecom_intent`, `is_local_service_intent`
- 必须排除：不能把当前 published `adgap` bucket 直接解释成 `pv min-gap`
- 不能越界解释成：现网已经有 `pv_min_gap` 维度并能直接在 dataset 里筛选

## 可运行 SQL 示例

当前没有生产 SQL 证据；不要把猜测 SQL 写成现网 SQL。

```sql
-- No verified producing SQL yet.
-- Current draft of `ad_dwa.dwa_search_traffic_adgap_di_utc0`
-- contains `search_pv`, `ecom_intent_cate`, `is_ecom_intent`,
-- and `is_local_service_intent`, but no `pv_min_gap` / `mingap` token.
```

## Confidence

- 业务定义：`Medium`
- 来源表判断：`Medium`
- 过滤条件：`Low`
- SQL 落地状态：`Low`

## 相关页面

- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- [TTSA Adgap&Start Position](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/ttsa-adgap-start-position-1292403.md)
- [Search Adgap Intent Lineage](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/search-adgap-intent-lineage.md)
