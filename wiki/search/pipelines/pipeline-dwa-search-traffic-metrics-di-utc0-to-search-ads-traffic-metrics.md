---
business: "search"
type: pipeline
title: "pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics"
created: "2026-07-27"
updated: "2026-08-10"
description: "Search Ads Traffic Metrics pipeline，当前核到 search traffic、ecom traffic 和 delivery ads / Fabric 三条 source 分支的 producer 直接读表；更上游未逐支线追到日志表 / ETL 链路，保持 partial。"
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

    dwd_user["ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0"]
    dwi_request["ad_dwi.dwi_overseas_search_adengine_request_log_hourly"]
    dim_session["ad_dim.dim_search_session_info_di_utc0"]
    dim_ad["ad_dim.dim_overseas_ad"]
    dwd_ad_stats["ad_dwd.dwd_overseas_search_stats_hourly"]
    session_profile["ad_dwa.dwa_search_session_ad_profile_di_utc0"]
    main["ad_dwa.dwa_search_traffic_metrics_di_utc0"]

    dwd_ecom["ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0"]
    ecom_metrics["ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0"]

    dwa_delivery["ad_dwa.dwa_search_delivery_adengine_stats_di_utc0"]
    dim_search_ad["ad_dim.dim_search_ad_info_df_utc0"]
    audit_adv["ad_audit_data.traffic_arbitrage_adv_daily_raw"]
    dim_inventory["ad_dim.dim_overseas_inventory_type"]
    dim_pub_app["ad_dim.dim_overseas_pub_app"]
    dim_creative_analytics["ad_dim.dim_adengine_creative_analytics_df_utc0"]
    dm_delivery["ad_dm.dm_search_delivery_adengine_stats_di_utc0"]
    fabric_view["ad_dm.dm_search_delivery_ads_metrics_utc0_di_view"]

    dataset["Search Ads Traffic Metrics
Aeolus dataset 1276137"]

    dwd_user --> main
    dwi_request --> main
    dim_session --> main
    dim_ad --> main
    dwd_ad_stats --> session_profile
    session_profile --> main

    dwd_ecom --> ecom_metrics
    dwd_user --> ecom_metrics
    dim_session --> ecom_metrics

    dwa_delivery --> dm_delivery
    dim_search_ad --> dm_delivery
    audit_adv --> dm_delivery
    dim_inventory --> dm_delivery
    dim_pub_app --> dm_delivery
    dim_creative_analytics --> dm_delivery
    dm_delivery --> fabric_view

    main --> dataset
    ecom_metrics --> dataset
    fabric_view --> dataset

    class dwd_user,dwi_request,dim_session,dim_ad,dwd_ad_stats,dwd_ecom,dwa_delivery,dim_search_ad,audit_adv,dim_inventory,dim_pub_app,dim_creative_analytics upstream
    class session_profile,main,ecom_metrics,dm_delivery,fabric_view mid
    class dataset dataset

    click main "/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md" "打开表页面"
    click ecom_metrics "/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md" "打开表页面"
    click fabric_view "/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md" "打开表页面"
    click dataset "/wiki/search/datasets/search-ads-traffic-metrics.md" "打开 dataset 页面"
```

## SQL 血缘

- [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md) + [ad_dwi.dwi_overseas_search_adengine_request_log_hourly](/wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md) + [ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md) + [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md) + [ad_dwa.dwa_search_session_ad_profile_di_utc0](/wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md) -> [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：搜索流量主 metrics 聚合。
- [ad_dwd.dwd_overseas_search_stats_hourly](/wiki/search/tables/dwd-overseas-search-stats-hourly.md) -> [ad_dwa.dwa_search_session_ad_profile_di_utc0](/wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md)：补 search_id 下 ad / creative / room / dup 等重复度画像。
- [ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md) + [ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md) + [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md) -> [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)：ecom traffic metrics 分支。
- [ad_dwa.dwa_search_delivery_adengine_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md) + [ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md) + [ad_audit_data.traffic_arbitrage_adv_daily_raw](/wiki/search/tables/traffic-arbitrage-adv-daily-raw.md) + [ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md) + [ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md) + [ad_dim.dim_adengine_creative_analytics_df_utc0](/wiki/search/tables/dim-adengine-creative-analytics-df-utc0.md) -> [ad_dm.dm_search_delivery_adengine_stats_di_utc0](/wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md) -> [ad_dm.dm_search_delivery_ads_metrics_utc0_di_view](/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md)：delivery ads / Fabric source 分支。
- 三个 source nodes -> [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：Aeolus dataset joined model；traffic/ecom 分支按 `p_date / zone / country_code / app_id / search_tab / search_new_source / is_standalone_toko` 等 join key 合并，delivery ads view 作为独立 table node 暴露广告投放聚合字段。
- SQL caveat：本页展开到 source producer SQL 的直接读表；更上游日志表 / ETL / ODS / DR / ByteLake 转储链路未继续递归展开，故保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)，producer 摘要为 `dwa_search_traffic_metrics_di_utc0` / `304620016`；Aeolus dataset 入口为 [Search Ads Traffic Metrics](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1276137?appId=801258&belong=1)。
- 新增核到的 Fabric view producer：`dm_search_delivery_ads_metrics_utc0_di_view` / `307052044`，其直接输入为 `ad_dm.dm_search_delivery_adengine_stats_di_utc0`。
- 基线链接：未获取到。`dorado task alarms --task-id 304620016` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。

| 层级 | 资产 / 任务 | 频率 | 状态与 caveat |
|---|---|---|---|
| 0 | DWD / DWI / DIM / audit 直接输入 | daily / hourly | source table 已补页；未逐支线追到日志表 / ETL 链路 |
| 1 | `dwa_search_traffic_metrics_di_utc0` / `304620016` | daily | 主 traffic metrics source node |
| 1 | `dwa_search_traffic_ecom_metrics_di_utc0` / `304585842` | daily | ecom metrics source node |
| 1 | `dm_search_delivery_ads_metrics_utc0_di_view` / `307052044` | view | delivery ads / Fabric source node |
| 2 | Aeolus dataset `1276137` | dataset refresh | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、[ad_dm.dm_search_delivery_ads_metrics_utc0_di_view](/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md)
- Datasets：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑当前 3 个 dataset source nodes、producer SQL direct-read lineage 和新增 upstream table 页。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑历史中间 DWA / DM / DWS 表 producer SQL spot check。
