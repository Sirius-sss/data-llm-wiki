---
business: "search"
type: pipeline
title: "pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg"
created: "2026-07-27"
updated: "2026-07-27"
description: "TTSA Intent Ad Stats (Only Search)_SG pipeline，上推到 search ad stats DWD、query info DWA 和广告 / inventory 维表，再沉淀到 Aeolus dataset。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111
    dwd_ad_stats["ad_dwd.dwd_search_traffic_ad_stats_di_utc0"]
    query_tag["ad_search.dwa_query_intent_tag_lang"]
    dim_session["ad_dim.dim_search_session_info_di_utc0"]
    query_info["ad_dwa.dwa_search_traffic_query_info_di_utc0"]
    main["ad_dwa.dwa_search_traffic_ad_stats_di_utc0"]
    dim_creative["ad_dim.dim_overseas_creative"]
    vertical_adv["ad_dim.dim_overseas_vertical_advertiser_utc0"]
    pub_app["ad_dim.dim_overseas_pub_app"]
    dim_ad_info["ad_dim.dim_search_ad_info_df_utc0"]
    dataset["TTSA Intent Ad Stats (Only Search)_SG
Aeolus dataset 1275749"]

    query_tag --> query_info
    dim_session --> query_info
    query_info --> main
    dwd_ad_stats --> main
    main --> dataset
    dim_creative --> dataset
    vertical_adv --> dataset
    pub_app --> dataset
    dim_ad_info --> dataset

    class dwd_ad_stats,query_tag,dim_session,dim_creative,vertical_adv,pub_app,dim_ad_info upstream
    class query_info,main mid
    class dataset dataset

    click query_info "/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md" "打开表页面"
    click main "/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md" "打开表页面"
    click dim_creative "/wiki/search/tables/dim-overseas-creative.md" "打开表页面"
    click vertical_adv "/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md" "打开表页面"
    click pub_app "/wiki/search/tables/dim-overseas-pub-app.md" "打开表页面"
    click dim_ad_info "/wiki/search/tables/dim-search-ad-info-df-utc0.md" "打开表页面"
    click dataset "/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md" "打开 dataset 页面"
```

## SQL 血缘

- `ad_search.dwa_query_intent_tag_lang` + `ad_dim.dim_search_session_info_di_utc0` -> [ad_dwa.dwa_search_traffic_query_info_di_utc0](/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md)：生成 query intent / session 相关信息。
- `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` + query info -> [ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)：广告 stats 主事实链路。
- 主事实表 + creative / advertiser / pub app / ad info 维表 -> [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)。
- SQL caveat：creative / advertiser / app 维表 producer upstream 未逐表展开，故保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)，producer 摘要为 `dwa_search_traffic_ad_stats_di_utc0` / `304618522`；Aeolus dataset 入口为 [TTSA Intent Ad Stats (Only Search)_SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1275749?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304618522` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / ODS / DIM / DWI 输入 | daily / hourly | 未获取到 | 未获取到 | 未获取到 | source 已核到，部分维表未逐表展开 |
| 1 | `dwa_search_traffic_ad_stats_di_utc0` / `304618522` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 2 | Aeolus dataset `1275749` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_info_di_utc0](/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)
- Datasets：[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。

