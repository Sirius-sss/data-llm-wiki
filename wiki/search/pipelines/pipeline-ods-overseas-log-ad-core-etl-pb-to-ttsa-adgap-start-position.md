---
business: "search"
type: pipeline
title: "ad core ETL / session intent -> TTSA Adgap&Start Position"
created: "2026-08-10"
updated: "2026-08-10"
description: "从 ad core ETL ODS、search impression ODS/BMQ、LarkSheet category 和 DIM ETL 上推到 adgap DWA 与 TTSA Adgap&Start Position dataset 的完整生产链路。"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `ad core ETL / session intent -> TTSA Adgap&Start Position`

## 血缘图

```mermaid
flowchart TD
    classDef log fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef target fill:#FFE0B2,stroke:#EF6C00,stroke-width:2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111
    core_ods["ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0
ad core ETL ODS"]:::log
    adlog_view["ad_dwd.dwd_adengine_ad_log_hi_utc0_view"]
    search_stats["ad_dwd.dwd_overseas_search_stats_hourly
303015816"]
    dim_ad["ad_dim.dim_overseas_ad
DB ODS roots"]:::dim
    search_ods["search impression ODS / BMQ"]:::log
    session_hi["dw_ies_search.dim_mt_tiktok_search_session_info_hi"]
    session_day["dw_ies_search.dim_mt_tiktok_search_session_info_di"]
    merge_session["dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d"]
    larksheet_cat["LarkSheet category / Textnet category"]:::log
    query_intents["dw_ies_search.dwm_log_cons_query_intents_di
304480955"]
    ecom_cat["ecom query category ETL"]:::log
    dim_session["ad_dim.dim_search_session_info_di_utc0
304571239"]
    subgraph sync["ad_dwa.dwa_search_traffic_adgap_di_utc0 机房同步组"]
        adgap["SG/ROW ad_dwa.dwa_search_traffic_adgap_di_utc0
304619927"]
        us["US.ad_dwa.dwa_search_traffic_adgap_di_utc0"]
        eu["EU2.ad_dwa.dwa_search_traffic_adgap_di_utc0"]
    end
    dataset["TTSA Adgap&Start Position
Aeolus dataset 1292403"]:::dataset
    core_ods --> adlog_view --> search_stats --> adgap
    dim_ad --> adgap
    search_ods --> session_hi --> session_day --> dim_session --> adgap
    search_ods --> merge_session --> query_intents --> dim_session
    larksheet_cat --> query_intents
    ecom_cat --> dim_session
    us --> adgap
    eu --> adgap
    adgap --> dataset
    class adgap,us,eu sync
    click adgap "/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md" "打开页面"
    click dim_session "/wiki/search/tables/dim-search-session-info-di-utc0.md" "打开页面"
    click dataset "/wiki/search/datasets/ttsa-adgap-start-position.md" "打开页面"
```

## SQL 血缘

- ad core ETL ODS -> adlog view -> search stats hourly。
- search impression ODS / BMQ -> session hi -> session day；同源 ODS 经 flow/mario detail -> merge session。
- merge session + session day + LarkSheet / Textnet category -> query intents；query intents + ecom category + session day -> `ad_dim.dim_search_session_info_di_utc0`。
- search stats + session DIM + overseas ad DIM -> `ad_dwa.dwa_search_traffic_adgap_di_utc0`；US/EU 分区通过 DES-HDFS / cross-region 同步进入同一消费资产。
- adgap DWA 被 TTSA Adgap&Start Position dataset 消费。

## 调度与基线

- 调度入口：Dorado / Oceanus Global node；只记录平台只读核验到的 producer / sync / sensor / shell add-partition 入口。
- 基线链接：平台基线链接不在本次 pipeline 页重复维护；任务入口和实例运维以对应 table 页面或 Dorado task 为准。
- 监控规则：本页只沉淀生产血缘，不复制告警规则。
- 简版基线口径：来自 2026-08-10 `dorado-tasks` / `task code` / `lineage IN` 只读结果。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad core ETL ODS / search impression ODS / LarkSheet category / ecom category ETL | hourly / daily | producer 定义 | producer 定义 | 已核日志 / ODS / LarkSheet source | verified |
| 1 | search stats / session DIM / adgap DWA | hourly / daily | producer 定义 | producer 定义 | 已核 producer SQL | verified |
| 2 | TTSA Adgap&Start Position dataset | daily | dataset refresh | dataset refresh | 已核 backing table | verified |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)、[ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)
- Datasets：[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md)

## 证据

- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本页 2026-08-10 全量 log / ETL 上推、producer SQL 直接读表、HPSensor / shell / BMQ / LarkSheet 边界判断。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史 Common dataset / pipeline 种子范围和旧 pipeline 页面定位。
