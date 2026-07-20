---
business: search
type: dataset
title: "TTSA Adgap&Start Position"
created: "2026-07-14"
description: "Current Aeolus consumer dataset for search adgap analysis; it still lags the new bool intent fields and pv min-gap requirement."
owner: "liuhaotian.leeyx"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1292403"
aeolus_report_url: "https://aeolus-sg.tiktok-row.net/aeolus/pages/dataManage/detail/1292403?appId=801258&dashboardId=517587&inline=false&isDefault=1&reportQuerySchemaKey=bac8c8b8-42f5-4765-be9d-bd69378ff54c&waitForDataReady=0"
tags:
  - dataset
  - aeolus
  - adgap
---

# Dataset: `TTSA Adgap&Start Position` (`1292403`)

## 这页回答什么问题

当你要确认“当前线上消费层 dataset 到底暴露了哪些字段、缺了哪些字段、能不能直接支持这次需求”时，先看这页。

## Owner / Team

- Owner: `liuhaotian.leeyx`
- Team / group: `Search Ads DE`
- Aeolus region: `sg`
- Aeolus app id: `801258`
- Aeolus dataset id: `1292403`
- 入口：`https://aeolus-sg.tiktok-row.net/aeolus/pages/dataManage/detail/1292403?appId=801258&dashboardId=517587&inline=false&isDefault=1&reportQuerySchemaKey=bac8c8b8-42f5-4765-be9d-bd69378ff54c&waitForDataReady=0`

## Backing Table / Dataset

- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)

## 关键字段

- `p_date`：必带分区字段，模型里有 required row filter
- `zone`：下游常见分区条件
- `Search Tab` / `search_tab`：一个是加工后的展示字段，一个是原始字段
- `adgap`：当前 dataset 的 adgap 维度，表达式为 `coalesce(adgap-1 , -2)`
- `ecom_intent_cate`：当前 dataset 已上线的意图相关字段
- `tag(必选)`：当前消费口径必选字段

## 关键指标

- `search_pv`
- `show_count`
- `dollar_cost`
- `detection_uv`
- `avgstartpos`

## 已知默认过滤条件 / Caveats

- 默认过滤：`p_date = ${date}`
- 当前 backing table：`ad_dwa.dwa_search_traffic_adgap_di_utc0`
- 当前还看不到 / 不能确认：`is_ecom_intent`, `is_local_service_intent`, `pv_min_gap`, `mingap`
- 当前 `Search Tab` 不是纯原始字段，而是 `if([If Monetize] = 1, [search_tab], 'Other')`

## 使用边界

- 适合回答：当前线上 adgap / start_position 看板的消费层字段是否已上线
- 不适合回答：这次需求里两个 bool intent 字段是否已经发布到 dataset，以及 `pv min-gap` 是否已实现
- 需要回退时：先回 [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)，再回 [dw_ies_search.dwm_log_cons_query_intents_di](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwm-log-cons-query-intents-di.md)

## 相关页面

- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- [PV MinGap Distribution](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/pv-mingap-distribution.md)
- [Search Adgap Intent Lineage](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/search-adgap-intent-lineage.md)

## Evidence

- [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md)
- [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md)
- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/Users/bytedance/Desktop/data-llm-wiki/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)

## 取证命令记录

```bash
bytedcli aeolus dataset-fields -r sg 1292403
bytedcli aeolus dataset-model-info -r sg --app-id 801258 --dataset-id 1292403
```
