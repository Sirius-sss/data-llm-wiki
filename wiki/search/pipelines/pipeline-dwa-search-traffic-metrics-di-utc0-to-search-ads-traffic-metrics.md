---
business: "search"
type: pipeline
title: "pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics"
created: "2026-07-27"
updated: "2026-07-27"
description: "Search Ads Traffic Metrics pipeline，上推到 search traffic DWD / DWI / DIM / session profile 分支，并由 DWA traffic metrics 与 ecom metrics 沉淀到 Aeolus dataset。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111
    dwd_user["ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0"]
    dwi_request["ad_dwi.dwi_overseas_search_adengine_request_log_hourly"]
    dim_session["ad_dim.dim_search_session_info_di_utc0"]
    dim_ad["ad_dim.dim_overseas_ad"]
    dwd_ad_stats["ad_dwd.dwd_overseas_search_stats_hourly"]
    session_profile["ad_dwa.dwa_search_session_ad_profile_di_utc0"]
    main["ad_dwa.dwa_search_traffic_metrics_di_utc0"]
    ecom_metrics["ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0"]
    dataset["Search Ads Traffic Metrics
Aeolus dataset 1276137"]

    dwd_user --> main
    dwi_request --> main
    dim_session --> main
    dim_ad --> main
    dwd_ad_stats --> session_profile
    session_profile --> main
    dwd_user --> ecom_metrics
    dim_session --> ecom_metrics
    main --> dataset
    ecom_metrics --> dataset

    class dwd_user,dwi_request,dim_session,dim_ad,dwd_ad_stats upstream
    class session_profile,main,ecom_metrics mid
    class dataset dataset

    click main "/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md" "打开表页面"
    click ecom_metrics "/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md" "打开表页面"
    click dim_ad "/wiki/search/tables/dim-overseas-ad.md" "打开表页面"
    click dataset "/wiki/search/datasets/search-ads-traffic-metrics.md" "打开 dataset 页面"
```

## SQL 血缘

- `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0` + `ad_dwi.dwi_overseas_search_adengine_request_log_hourly` + `ad_dim.dim_search_session_info_di_utc0` + [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md) + `ad_dwa.dwa_search_session_ad_profile_di_utc0` -> [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：搜索流量主 metrics 聚合。
- `ad_dwd.dwd_overseas_search_stats_hourly` -> `ad_dwa.dwa_search_session_ad_profile_di_utc0`：补 search_id 下 ad / creative / room / dup 等重复度画像。
- DWD / DIM 输入 -> [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)：ecom traffic metrics 分支。
- 两个 DWA metrics 表 -> [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：Aeolus dataset 按 `p_date / zone / country_code / app_id / search_tab / search_new_source / is_standalone_toko` 等 join key 合并。
- SQL caveat：ecom metrics 的完整商品 / 内容侧 DWD 分支未在本页展开，故保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)，producer 摘要为 `dwa_search_traffic_metrics_di_utc0` / `304620016`；Aeolus dataset 入口为 [Search Ads Traffic Metrics](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1276137?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304620016` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / ODS / DIM / DWI 输入 | daily / hourly | 未获取到 | 未获取到 | 未获取到 | source 已核到，部分维表未逐表展开 |
| 1 | `dwa_search_traffic_metrics_di_utc0` / `304620016` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 2 | Aeolus dataset `1276137` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)
- Datasets：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。

