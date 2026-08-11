---
business: "search"
type: pipeline
title: "ad_dwa.dwa_search_traffic_ad_stats_di_utc0 -> TTSA Intent Ad Stats (Only Search)_SG"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad core / ad stats / query BMQ / search impression 日志上推到 TTSA Intent Ad Stats dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad_dwa.dwa_search_traffic_ad_stats_di_utc0 -> TTSA Intent Ad Stats (Only Search)_SG`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    query_bmq["query intent BMQ topic"]:::log
    query_info["ad_dwa.dwa_search_traffic_query_info_di_utc0"]
    ad_logs["ad core / ad stats ETL ODS"]:::log
    dwd_ad["ad_dwd.dwd_search_traffic_ad_stats_di_utc0"]
    main["ad_dwa.dwa_search_traffic_ad_stats_di_utc0
304618293"]:::target
    dims["creative / advertiser / pub app / ad info DIMs
ODS DB/file roots"]:::dim
    dataset["TTSA Intent Ad Stats (Only Search)_SG"]:::dataset
    query_bmq --> query_info --> main
    ad_logs --> dwd_ad --> main --> dataset
    dims --> dataset
    click main "/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md" "打开页面"
    click dataset "/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md" "打开页面"
```

## SQL 血缘

- ad core / ad stats ETL ODS 经 overture detail、session DIM、request log 和广告维表进入 `ad_dwd.dwd_search_traffic_ad_stats_di_utc0`。
- query intent BMQ topic -> `ad_search.dwa_query_intent_tag_lang` -> `ad_dwa.dwa_search_traffic_query_info_di_utc0`。
- `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` + query info -> `ad_dwa.dwa_search_traffic_ad_stats_di_utc0`。
- dataset 侧补 creative / advertiser / pub app / search ad info 维表；这些 DIM 在本轮核到 DB/file/ODS/LarkSheet 等外部 ETL 根。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad logs / query BMQ / DIM ODS roots | hourly / daily | producer 定义 | producer 定义 | 已核日志 / BMQ / ODS source | verified |
| 1 | search traffic ad stats | daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | TTSA Intent Ad Stats dataset | daily | dataset refresh | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_info_di_utc0](/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md)
- Datasets：[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
