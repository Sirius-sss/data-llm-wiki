---
business: "search"
type: pipeline
title: "pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0"
created: "2026-07-27"
updated: "2026-07-27"
description: "TTSA Daily Query Dataset(Global,UTC0) pipeline，上推到 query info、session DIM、doc summary、brand mapping 和 category 分类分支；query L200D 与 brand_ads 分类 producer 仍有缺口。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111
    query_tag["ad_search.dwa_query_intent_tag_lang"]
    dim_session["ad_dim.dim_search_session_info_di_utc0"]
    doc_sum["dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d"]
    query_info["ad_dwa.dwa_search_traffic_query_info_di_utc0"]
    l200d["ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0"]
    main["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0"]
    brand_src["ad_search.dwd_search_query_brand_di"]
    brand_mapping["ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0"]
    category_cls["brand_ads.ttsa_query_category_industry_cls_result"]
    l200d_gap["L200D local producer not yet traced"]
    category_gap["brand_ads category producer not yet traced"]
    dataset["TTSA Daily Query Dataset(Global,UTC0)
Aeolus dataset 1252739"]

    query_tag --> query_info
    dim_session --> query_info
    query_info --> main
    doc_sum --> main
    l200d_gap --> l200d
    l200d --> main
    brand_src --> brand_mapping
    category_gap --> category_cls
    main --> dataset
    brand_mapping --> dataset
    category_cls --> dataset

    class query_tag,dim_session,doc_sum,brand_src upstream
    class query_info,l200d,main,brand_mapping,category_cls mid
    class l200d_gap,category_gap gap
    class dataset dataset

    click query_info "/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md" "打开表页面"
    click main "/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md" "打开表页面"
    click brand_mapping "/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md" "打开表页面"
    click category_cls "/wiki/search/tables/ttsa-query-category-industry-cls-result.md" "打开表页面"
    click dataset "/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md" "打开 dataset 页面"
```

## SQL 血缘

- `ad_search.dwa_query_intent_tag_lang` + `ad_dim.dim_search_session_info_di_utc0` -> [ad_dwa.dwa_search_traffic_query_info_di_utc0](/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md)：query info 分支。
- query info + `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` + `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` -> [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)：query daily 主事实分支。
- `ad_search.dwd_search_query_brand_di` -> [ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)：brand query mapping 分支。
- 主事实 + brand mapping + [brand_ads.ttsa_query_category_industry_cls_result](/wiki/search/tables/ttsa-query-category-industry-cls-result.md) -> [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)。
- SQL caveat：`ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` 只核到 cross-region 汇总任务，`brand_ads.ttsa_query_category_industry_cls_result` producer 未核到；因此本页保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)，producer 摘要为 `dwa_search_traffic_query_daily_stats_global_di_utc0` / `304651960`；Aeolus dataset 入口为 [TTSA Daily Query Dataset(Global,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1252739?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304651960` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | DWD / ODS / DIM / DWI 输入 | daily / hourly | 未获取到 | 未获取到 | 未获取到 | source 已核到，部分维表未逐表展开 |
| 1 | `dwa_search_traffic_query_daily_stats_global_di_utc0` / `304651960` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 2 | Aeolus dataset `1252739` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_info_di_utc0](/wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md)、[ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)、[brand_ads.ttsa_query_category_industry_cls_result](/wiki/search/tables/ttsa-query-category-industry-cls-result.md)
- Datasets：[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。

