---
business: "search"
type: pipeline
title: "pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0"
created: "2026-07-27"
updated: "2026-08-10"
description: "Search Ecom Intent Traffic Dataset(Global,UTC0) pipeline，当前只核到 search ad stats DWD、session DIM、doc summary 和 ecom metrics DWD 等直接输入；未逐支线追到日志表 / ETL 链路，保持 partial。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff

    dwd_ad_stats["ad_dwd.dwd_search_traffic_ad_stats_di_utc0"]
    dim_session["ad_dim.dim_search_session_info_di_utc0"]
    doc_sum["dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d"]
    dwd_ecom["ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0"]

    subgraph ad_metrics_sync["ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0 机房同步组"]
        ad_metrics_main["ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0
ad metrics aggregate"]
        ad_metrics_us["US.ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0"]
        ad_metrics_eu["EU2.ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0"]
    end

    subgraph user_metrics_sync["ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0 机房同步组"]
        user_metrics_main["ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0
user metrics aggregate"]
        user_metrics_us["US.ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0"]
        user_metrics_eu["EU2.ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0"]
    end

    dm_table["ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0
join ad and user intent metrics"]
    view_table["ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view
consumer view branch"]
    dataset["Search Ecom Intent Traffic Dataset(Global,UTC0)
Aeolus dataset 1292417"]

    dwd_ad_stats --> ad_metrics_main
    ad_metrics_us --> ad_metrics_main
    ad_metrics_eu --> ad_metrics_main
    dim_session --> user_metrics_main
    doc_sum --> user_metrics_main
    dwd_ecom --> user_metrics_main
    user_metrics_us --> user_metrics_main
    user_metrics_eu --> user_metrics_main
    ad_metrics_main --> dm_table
    user_metrics_main --> dm_table
    dwd_ad_stats --> view_table
    dm_table --> dataset
    view_table --> dataset

    class dwd_ad_stats,dim_session,doc_sum,dwd_ecom upstream
    class ad_metrics_main,ad_metrics_us,ad_metrics_eu,user_metrics_main,user_metrics_us,user_metrics_eu sync
    class dm_table,view_table mid
    class dataset dataset

    click dm_table "/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md" "打开表页面"
    click view_table "/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md" "打开表页面"
    click dwd_ad_stats "/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md" "打开表页面"
    click dim_session "/wiki/search/tables/dim-search-session-info-di-utc0.md" "打开表页面"
    click doc_sum "/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md" "打开表页面"
    click dwd_ecom "/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md" "打开表页面"
    click ad_metrics_main "/wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md" "打开表页面"
    click user_metrics_main "/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md" "打开表页面"
    click dataset "/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md" "打开 dataset 页面"
```

## SQL 血缘

- [ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md) -> [ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md)：广告侧 ecom intent metrics 分支，按 country / search tab / app / ecom intent 维度聚合广告展示、点击、转化、成本等指标；US / EU 同名表通过 cross-region 任务进入 Global 资产框。
- [ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md) + [dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md) + [ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md) -> [ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md)：用户侧 ecom intent metrics 分支，按 search_id 拼接 session、doc summary 和 ecom metrics 后聚合 PV / UV / content show / GMV 等指标；US / EU 同名表通过 cross-region 任务进入 Global 资产框。
- [ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md) + [ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md) -> [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)：DM 层按 ecom intent 维度合并广告侧和用户侧指标，作为 dataset 主消费表。
- [ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md) -> [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)：Aeolus 第二个 source node 的 view 分支，提供 ad intent stats 消费层视图。
- [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md) + [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md) -> [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)：Aeolus dataset 通过 join key 合并主 DM 表和 view 分支；join key 以 raw 中 model info 为准。
- SQL caveat：本页只画当前 dataset 直接支撑链路；`ad_dim.dim_search_session_info_di_utc0` 在 adgap pipeline 中可继续上推，但本页未把所有 DWD / DIM / doc summary / view 分支逐支线追到日志表 / ETL 链路；view 的底层 SQL 本次按 direct read 摘要表达，未单独新建 view producer 页面，故保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)，producer 摘要为 `dm_search_traffic_ecom_intent_metrics_di_utc0` / `304618666`；Aeolus dataset 入口为 [Search Ecom Intent Traffic Dataset(Global,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292417?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304618666` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未逐任务取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / DIM / doc summary 直接输入 | daily | 未获取到 | 未获取到 | 未获取到 | 已核直接输入，未逐支线追到日志表 / ETL 链路 |
| 1 | `ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0` / `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0` | daily | 见 raw spot check | 未获取到 | 未获取到 | 含 US / EU 同步分支 |
| 2 | `dm_search_traffic_ecom_intent_metrics_di_utc0` / `304618666` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 3 | Aeolus dataset `1292417` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dwd.dwd_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md)、[dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d](/wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md)、[ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- Datasets：[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、历史 DWD / ODS / DIM 上推结果，以及按新规则仍未追到日志表 / ETL 链路的缺口。
- [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](/raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md)：支撑本次新增 upstream table 页、Global node、region mapping 和同步 / DECC caveat。
