---
business: "search"
type: pipeline
title: "pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0"
created: "2026-07-27"
updated: "2026-07-29"
description: "TTSA Vertical Traffic Dataset( Global ,UTC0) pipeline，消费 vertical intent DM 表和 ad vertical intent view；DM producer SQL 未核到，只能补 view 分支到 search ad stats DWD。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111
    dwd_ad_stats["ad_dwd.dwd_search_traffic_ad_stats_di_utc0"]
    dim_session["ad_dim.dim_search_session_info_di_utc0"]
    view_table["ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view"]
    main["ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0"]
    dm_gap["DM producer SQL not yet traced"]
    dataset["TTSA Vertical Traffic Dataset( Global ,UTC0)
Aeolus dataset 1274164"]

    dwd_ad_stats --> view_table
    dim_session --> view_table
    dm_gap --> main
    main --> dataset
    view_table --> dataset

    class dwd_ad_stats,dim_session upstream
    class main,view_table mid
    class dm_gap gap
    class dataset dataset

    click main "/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md" "打开表页面"
    click view_table "/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md" "打开表页面"
    click dwd_ad_stats "/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md" "打开表页面"
    click dim_session "/wiki/search/tables/dim-search-session-info-di-utc0.md" "打开表页面"
    click dataset "/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md" "打开 dataset 页面"
```

## SQL 血缘

- [ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md) + [ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md) -> [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)：Aeolus view 分支能上推到 search ad stats DWD 和 session DIM。
- [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md) + view 分支 -> [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)：Aeolus dataset 按 vertical / intent / country / zone 等字段 join。
- SQL caveat：`ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` 本次只核到 HPSensor / producer 摘要，未核到可展开 producer SQL 直接读表；因此本页保持 `partial`，不能伪装为完整链路。

## 调度与基线

- 调度入口：主消费表 [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md)，producer 摘要为 `dm_search_traffic_vertical_intent_metrics_di_utc0` / `307012356`；Aeolus dataset 入口为 [TTSA Vertical Traffic Dataset( Global ,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 307012356` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / ODS / DIM / DWI 输入 | daily / hourly | 未获取到 | 未获取到 | 未获取到 | source 已核到，缺口见 SQL caveat |
| 1 | `dm_search_traffic_vertical_intent_metrics_di_utc0` / `307012356` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 2 | Aeolus dataset `1274164` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md)、[ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)、[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- Datasets：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。
- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本次新增 upstream table 页和 vertical view 上游表链接补齐。
