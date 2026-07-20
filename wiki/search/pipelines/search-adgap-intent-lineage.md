---
business: search
type: pipeline
title: "Search Adgap Table Lineage"
created: "2026-07-14"
description: "Current lineage for ad_dwa.dwa_search_traffic_adgap_di_utc0 from raw search-ad stats and session dim to downstream consumer and replica sync, including the draft-vs-online dependency caveat."
tags:
  - pipeline
  - lineage
  - adgap
---

# Pipeline: `Search Adgap Table Lineage`

## 这页回答什么问题

当你要回答“`ad_dwa.dwa_search_traffic_adgap_di_utc0` 这张表从哪来、当前到底直接读哪些表、调度上直接依赖哪些任务、以及它再往下游流到哪里”时，先看这页。

## 主干路径

```mermaid
flowchart LR
    A["ad_dwd.dwd_overseas_search_stats_hourly\nraw search ad stats"] --> D["main CTE\nlabel='show' + detection_uv filter"]
    B["ad_dim.dim_search_session_info_di_utc0\nsession dimension"] --> D
    C["ad_dim.dim_overseas_ad\nad dimension"] --> D
    T["dw_ies_search.dwm_log_cons_query_intents_di\ntransitive intent source / draft-unified dependency"] -.-> B
    D --> E["ad_dwa.dwa_search_traffic_adgap_di_utc0\nadgap + start_position daily aggregate"]
    E --> F["304950615\nTTMPSearchAds_TTSAAdgapStartPosition_1763706375715_PROD"]
    E --> G["305122983\nreplica_sync"]
    G --> H["va.ad_dwa.dwa_search_traffic_adgap_di_utc0"]
    F -. consumer artifact .-> I["TTSA Adgap&Start Position (1292403)"]
```

## 关键转换步骤

1. 当前 SG draft SQL 在 `main` CTE 中直接读取 `ad_dwd.dwd_overseas_search_stats_hourly`，再左连 `ad_dim.dim_search_session_info_di_utc0` 和 `ad_dim.dim_overseas_ad`。
2. `main` 明确带了 `label = 'show'`、`p_date = '${date}'` 以及 `detection_uv` 过滤，所以它只保留满足当前广告展示与 region 过滤条件的输入。
3. `ad_dwa.dwa_search_traffic_adgap_di_utc0` 基于 `main` 继续产出两类 bucket 行：`adgap` 行和 `start_position` 行。
4. 当前 SG local online 任务 `304619927` 已确认的 direct scheduler upstream 只有两个：`303015816` 和 `304571239`。
5. `dw_ies_search.dwm_log_cons_query_intents_di` 在 Oceanus unified payload 里仍然出现为 SG-shaped dependency signal，但本次没有把它升级成“当前 SG online direct scheduler upstream”；当前最安全的写法是“transitive intent source / draft-unified dependency”。
6. 下游当前至少分成两支：一个是消费任务 `304950615`，另一个是 `replica_sync 305122983`，后者明确写到 `va.ad_dwa.dwa_search_traffic_adgap_di_utc0`。

## 产出实体 / 指标

- 实体：`ad_dwa.dwa_search_traffic_adgap_di_utc0`、consumer task `304950615`、副本表 `va.ad_dwa.dwa_search_traffic_adgap_di_utc0`
- 指标 / 字段：`adgap`, `start_position`, `search_pv`, `show_count`, `dollar_cost`, `detection_uv`, `ecom_intent_cate`
- 当前已验证产出：`adgap`、`start_position`、`search_pv`、`ecom_intent_cate` 以及当前上下游任务骨架
- 当前未验证产出：`is_ecom_intent` / `is_local_service_*` 的 direct materialization，以及 `pv_min_gap` / `mingap`

## 分支 / Caveats

- 已验证主干：当前 SG draft SQL direct-read tables、当前 SG local online direct upstream tasks、当前 direct downstream tasks。
- 最关键的 caveat：**SQL 直接读表** 和 **scheduler direct upstream task** 不是同一层证据，不能混写成一条“直接上游”。
- `ad_dim.dim_overseas_ad`：本次是 **已验证 SQL direct-read table**，但不是本次已验证出来的 SG local direct scheduler upstream task。
- `dw_ies_search.dwm_log_cons_query_intents_di`：本次是 **已验证 transitive intent source / draft-unified dependency signal**，但不是本次已验证出来的 SG local online direct scheduler upstream task。
- Hive catalog 在 SG 对目标表直查返回 `34013 not found`，所以本页故意以 Oceanus / Dorado 一手证据为主，不把 catalog 缺口误写成“表不存在”。

## 当前使用结论

- 如果目标是解释“这张 DWA 表当前怎么被生产、怎么被消费”：这页已经足够。
- 如果目标是解释 raw 字段语义（例如 `roi2_ad_type`、`is_soft_ad`）：需要回到 [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)。
- 如果目标是解释 intent 真值来源：需要回到 [ad_dim.dim_search_session_info_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dim-search-session-info-di-utc0.md) 以及其 transitive source [dw_ies_search.dwm_log_cons_query_intents_di](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwm-log-cons-query-intents-di.md)。
- 当前最安全的结论：`ad_dwa.dwa_search_traffic_adgap_di_utc0` 现在处在“hourly raw stats + session dim + ad dim”与“consumer task + replica sync”之间；读血缘时必须把 SQL 直读层和调度依赖层拆开看。

## 相关页面

- [ad_dwd.dwd_overseas_search_stats_hourly](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md)
- [ad_dim.dim_search_session_info_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dim-search-session-info-di-utc0.md)
- [dw_ies_search.dwm_log_cons_query_intents_di](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwm-log-cons-query-intents-di.md)
- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- [TTSA Adgap&Start Position](/Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/ttsa-adgap-start-position-1292403.md)

## Evidence

- [dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql)
- [dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md](/Users/bytedance/Desktop/data-llm-wiki/raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md)
