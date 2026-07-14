---
business: search
type: pipeline
title: TTSA Adgap&Start Position lineage
created: 2026-07-10
description: 从搜索广告日志明细到 `TTSA Adgap&Start Position` 数据集的主干血缘，以及当前已验证的意图字段接入状态。
tags:
  - pipeline
  - lineage
  - TTSA Adgap&Start Position
  - aeolus.dataset.1292403
  - ad_dwa.dwa_search_traffic_adgap_di_utc0
  - ad_dwd.dwd_overseas_search_stats_hourly
  - ad_dwd.dwd_adengine_ad_log_hi_utc0_view
  - ad_dim.dim_search_session_info_di_utc0
  - ad_dim.dim_overseas_ad
  - ad_dim.dim_overseas_search_placement_rit_df_utc0
---

# Pipeline: `TTSA Adgap&Start Position` lineage

## 主干路径

```mermaid
flowchart LR
    A["PRD: PV MinGap + intent filters"] -.-> B["ad_dwd.dwd_overseas_search_stats_hourly\n(进一步追溯入口)"]
    C["ad_dim.dim_search_session_info_di_utc0\n(当前 repo 内的意图 join 入口)"] --> D["ad_dwa.dwa_search_traffic_adgap_di_utc0"]
    B --> D
    D --> E["Aeolus Dataset 1292403\nTTSA Adgap&Start Position"]
    F["PRD 提及但未完全验证\norigin_log.dwm_ablog_uid_vid_df_view"] -.-> G["PV MinGap 新实现"]
    H["PRD 提及但未完全验证\ndw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d"] -.-> G
    B --> G
```

## 关键转换步骤

1. 当前对外消费的数据集 `1292403` 直接建立在 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 上。
2. PRD 把 `ad_dwd.dwd_overseas_search_stats_hourly` 点名为 PV 粒度重算的核心入口之一。
3. 当前 repo 内保留下来的工作结论里，`ad_dim.dim_search_session_info_di_utc0` 仍是 adgap 链路里最直接的意图 join 入口。
4. 任务级 SQL 快照已经不在仓库里，所以精确的 task-level 过滤条件和字段透传位置需要回到 Dorado 再核对。

## 这条链路当前产出了什么

- 已产出：按 adgap 桶或 start_position 桶聚合后的 `search_pv`、`show_count`、`dollar_cost` 等
- 已产出：`ecom_intent_cate`
- 未确认已产出：`是否生服意图` 的底层字段与最终暴露列
- 未产出：严格按“单个 PV 先取最小 gap，再做分布”的 canonical 指标结果

## 当前使用结论

- 如果你的目标是理解当前 Aeolus 数据集 `1292403` 的口径，这条链路已经足够。
- 如果你的目标是做 PV 级 `MinGap` 分布，需要从更细的 DWD 层或 PRD 提及的其他细表重新计算。
- 当前现网链路已经具备“电商意图类目”输入，但还不等于已经具备 `是否电商意图` 布尔口径。
- 当前现网链路还不能证明 `是否生服意图` 已经存在。

## Evidence

- [raw/references/adgap-pv-intent-lineage-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-intent-lineage-2026-07-10.md)
- [raw/references/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/aeolus-dataset-1292403-ttsa-adgap-start-position-2026-07-10.md)
- [raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md](/Users/bytedance/Desktop/data-llm-wiki/raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md)
