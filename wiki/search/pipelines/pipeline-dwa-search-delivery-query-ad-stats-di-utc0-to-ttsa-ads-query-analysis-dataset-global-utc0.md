---
business: "search"
type: pipeline
title: "pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0"
created: "2026-07-27"
updated: "2026-07-27"
description: "TTSA Ads Query Analysis Dataset(Global ,UTC0) pipeline，上推到 delivery query ad stats DWD、query accumulate、query daily stats 和 CRM advertiser DIM，再沉淀到 Aeolus dataset。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111
    dwd_query_ad["ad_dwd.dwd_search_delivery_query_ad_stats_hi_utc0"]
    dim_ad_info["ad_dim.dim_search_ad_info_df_utc0"]
    main["ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0"]
    query_daily["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0"]
    query_acc["ad_dwa.dwa_search_traffic_query_accumulate_df_utc0"]
    crm_dim["ad_dim.dim_crm_cdl_advertiser_df_utc0"]
    dataset["TTSA Ads Query Analysis Dataset(Global ,UTC0)
Aeolus dataset 1227772"]

    dwd_query_ad --> main
    dim_ad_info --> main
    query_daily --> query_acc
    main --> dataset
    query_acc --> dataset
    crm_dim --> dataset

    class dwd_query_ad,dim_ad_info,query_daily,crm_dim upstream
    class main,query_acc mid
    class dataset dataset

    click main "/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md" "打开表页面"
    click query_acc "/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md" "打开表页面"
    click crm_dim "/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md" "打开表页面"
    click query_daily "/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md" "打开表页面"
    click dataset "/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md" "打开 dataset 页面"
```

## SQL 血缘

- `ad_dwd.dwd_search_delivery_query_ad_stats_hi_utc0` + `ad_dim.dim_search_ad_info_df_utc0` -> [ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)：delivery query ad stats 主事实分支。
- [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md) -> [ad_dwa.dwa_search_traffic_query_accumulate_df_utc0](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md)：query accumulate 维度分支。
- 主事实 + query accumulate + [ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md) -> [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)。
- SQL caveat：CRM DIM 和 query daily 的更上游分别在各自 table / pipeline 中维护，本页只画直接支撑 Ads Query Analysis 的可复用链路，保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)，producer 摘要为 `dwa_search_delivery_query_ad_stats_di_utc0` / `304538442`；Aeolus dataset 入口为 [TTSA Ads Query Analysis Dataset(Global ,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1227772?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304538442` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / ODS / DIM / DWI 输入 | daily / hourly | 未获取到 | 未获取到 | 未获取到 | source 已核到，缺口见 SQL caveat |
| 1 | `dwa_search_delivery_query_ad_stats_di_utc0` / `304538442` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 2 | Aeolus dataset `1227772` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_accumulate_df_utc0](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md)、[ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)、[ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)
- Datasets：[TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。

