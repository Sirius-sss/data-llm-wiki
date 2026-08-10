---
business: search
type: pipeline
title: "pipeline-ods_overseas_log_ad_core_etl_pb-to-TTSA Adgap&Start Position"
created: "2026-07-22"
updated: "2026-08-10"
description: "search adgap / start position 生产血缘页，ad log 主事实链路已到 core ETL ODS / DWD，session intent 与 ad 维表分支未全部追到日志表 / ETL 链路，因此保持 partial。"
status: "partial"
tags:
  - pipeline
  - lineage
  - adgap
---

# Pipeline: `pipeline-ods_overseas_log_ad_core_etl_pb-to-TTSA Adgap&Start Position`

## 血缘图

```mermaid
flowchart TD
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff

    ods_sg_bts["ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0"]
    ods_amazon["ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly"]
    dwd_core["ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly"]
    dwd_view["ad_dwd.dwd_adengine_ad_log_hi_utc0_view"]
    dim_rit["ad_dim.dim_overseas_search_placement_rit_df_utc0"]
    dwd_stats["ad_dwd.dwd_overseas_search_stats_hourly\nsearch ad hourly stats"]

    mt_session_hi["dw_ies_search.dim_mt_tiktok_search_session_info_hi"]
    mt_session_di["dw_ies_search.dim_mt_tiktok_search_session_info_di"]
    merge_session["dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d"]
    ecom_session["ecom.dwd_flw_search_session_di"]
    ecom_audit["ecom.dwd_flw_search_tcs_query_audit_df"]
    query_category["ecom.dwm_flw_search_query_category_info_di"]
    group_category["dw_ies_search.dim_group_query_category_info"]
    ct_category["dw_ies_search.dim_ct_article_advantage_category_df"]
    query_intents["dw_ies_search.dwm_log_cons_query_intents_di"]
    dim_session["ad_dim.dim_search_session_info_di_utc0\nsession intent fields"]

    dim_ad["ad_dim.dim_overseas_ad"]

    subgraph adgap_sync["ad_dwa.dwa_search_traffic_adgap_di_utc0 机房同步组"]
        direction TB
        adgap_main["SG/ROW ad_dwa.dwa_search_traffic_adgap_di_utc0\nadgap and start position aggregation"]
        adgap_us["US.ad_dwa.dwa_search_traffic_adgap_di_utc0"]
        adgap_eu["EU2.ad_dwa.dwa_search_traffic_adgap_di_utc0"]
    end

    aeolus_dataset["TTSA Adgap&Start Position\nAeolus dataset 1292403"]

    ods_sg_bts --> ods_amazon
    ods_amazon --> dwd_view
    dwd_core --> dwd_view
    dwd_view --> dwd_stats
    dim_rit --> dwd_stats

    mt_session_hi --> mt_session_di
    mt_session_di --> dim_session
    merge_session --> dim_session
    ecom_session --> query_category
    ecom_audit --> query_category
    query_category --> dim_session
    merge_session --> query_intents
    mt_session_di --> query_intents
    group_category --> query_intents
    ct_category --> query_intents
    query_intents --> dim_session

    dwd_stats --> adgap_main
    dim_session --> adgap_main
    dim_ad --> adgap_main
    adgap_us --> adgap_main
    adgap_eu --> adgap_main
    adgap_main --> aeolus_dataset

    style adgap_sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px
    class adgap_main,adgap_us,adgap_eu sync
    class aeolus_dataset dataset

    click dim_ad "/wiki/search/tables/dim-overseas-ad.md" "打开 dim_overseas_ad 页面"
    click adgap_main "/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md" "打开 DWA 表页面"
    click adgap_us "/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md" "打开 DWA 表页面"
    click adgap_eu "/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md" "打开 DWA 表页面"
    click aeolus_dataset "/wiki/search/datasets/ttsa-adgap-start-position.md" "打开 Aeolus dataset 页面"
```

## SQL 血缘

- `ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0` -> `ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly`：task `304672122` 按小时写 Amazon ODS 分区，是 ad log 主事实链路能核到的最上游 ODS 输入之一。
- `ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly` + `ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly` -> `ad_dwd.dwd_adengine_ad_log_hi_utc0_view`：task `303988756` 创建 / 替换 view，统一 ad engine hourly log 的字段口径。
- `ad_dwd.dwd_adengine_ad_log_hi_utc0_view` + `ad_dim.dim_overseas_search_placement_rit_df_utc0` -> `ad_dwd.dwd_overseas_search_stats_hourly`：task `303015816` 小时级写搜索广告 stats，抽取 `search_id`、`g_pos`、`search_tab`、`country_code`、`show_count`、`dollar_cost`、`roi2_ad_type`、`is_soft_ad` 等字段，并用 search placement rit 过滤搜索广告流量。
- `dw_ies_search.dim_mt_tiktok_search_session_info_hi` -> `dw_ies_search.dim_mt_tiktok_search_session_info_di`：task `304372201` 汇总小时 session 明细到天级 session 信息。
- `ecom.dwd_flw_search_session_di` + `ecom.dwd_flw_search_tcs_query_audit_df` -> `ecom.dwm_flw_search_query_category_info_di`：task `304353744` 产出 query category 信息，补充 query 的电商类目标签。
- `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d` + `dw_ies_search.dim_mt_tiktok_search_session_info_di` + `dw_ies_search.dim_group_query_category_info` + `dw_ies_search.dim_ct_article_advantage_category_df` -> `dw_ies_search.dwm_log_cons_query_intents_di`：task `304480955` 产出 query intent / local service intent 相关标签。
- `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d` + `dw_ies_search.dim_mt_tiktok_search_session_info_di` + `ecom.dwm_flw_search_query_category_info_di` + `dw_ies_search.dwm_log_cons_query_intents_di` -> `ad_dim.dim_search_session_info_di_utc0`：task `304571239` 以 `search_id` / `query` 拼接 session、ecom intent、local-service intent、query category 等字段。
- `ad_dwd.dwd_overseas_search_stats_hourly` + `ad_dim.dim_search_session_info_di_utc0` + [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md) -> [ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)：task `304619927` 只取 `label='show'`，按 `search_id` 关联 intent 字段；US/EU 场景再用 ad 维表补 `detection_uv` 并过滤 `detection_uv > 1000`，ROW 用 `1001` 兜底。
- `ad_dwa.dwa_search_traffic_adgap_di_utc0` -> [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md)：Aeolus dataset `1292403` 以 `p_date=${date}` 为 required row filter 消费 DWA 表，并在消费层暴露 `adgap = coalesce(adgap-1, -2)`、`Adgap Or Start Position(必选)`、`avgstartpos` 等字段。
- SQL caveat：ad log 主事实链路已到 core ETL ODS / DWD；session intent、query category 和 ad 维表分支未全部追到日志表 / ETL 链路，因此本页保持 `partial`。图中 US / EU 表放入同一个机房同步框，是为了表达资产层血缘；同步任务链接、DECC job id 和 local mapping 仍以 [ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md) 的表页面为准，不在 pipeline 页重复维护。

## 调度与基线

- 调度入口：[dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156)，Oceanus Global node `zkWTwT3r`；local mapping：SG `304619927`、US-TTP `102340121`、EU-TTP2 `100016846`。
- 基线链接：未获取到。`dorado task alarms` 返回 `baseline=null`、`baselines=[]`；`dorado baseline get/list/instances` 走 sg `baseline_global` + `region_value=107` 均返回 404，因此本页暂不写真实 baseline relate 页面链接。
- 监控规则：`Default_Monitor_Every_Failure`、`Default_Monitor_Running_24_Hours`、`Default_Monitor_Every_Third_Failure`。
- 简版基线口径：平台未返回 `avgConsumeTime`，下表的“观察耗时”采用 `2026-07-25` 业务分区的成功实例；“理想产出时间”暂按该成功实例 endTime 取整近似，不代表平台正式 SLA。`2026-07-26` 业务分区在查询时主任务 `304619927` 和 session 目标任务 `304571239` 仍为 pending，见 caveat。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 简版理想产出时间 | 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | `ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly` / task `304672122` | hourly | 每小时 `:00` | `01:45` | `1h 12m 44s` | `2026-07-25 23:00` 实例成功，读取 SG BTS ODS 后写 Amazon ODS。 |
| 0 | `ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly` / task `304252754` | hourly | 每小时 `:10` | `02:35` | `30m 18s` | `2026-07-25 23:00` 实例成功，写 DWD ad log 主明细。 |
| 1 | `ad_dwd.dwd_adengine_ad_log_hi_utc0_view` / task `303988756` | hourly | 每小时 `:00` | `02:40` | `3m 26s` | `2026-07-25 23:00` 实例成功，统一 DWD / Amazon hourly ad log view。 |
| 2 | `ad_dwd.dwd_overseas_search_stats_hourly` / task `303015816` | hourly | 每小时 `:00` | `03:10` | `31m 50s` | `2026-07-25 23:00` 实例成功；主任务依赖该任务 `[-23,0]` 小时窗口。 |
| 1 | `dw_ies_search.dim_mt_tiktok_search_session_info_di` / task `304372201` | daily | `00:00` | `02:25` | `1h 26m 56s` | `2026-07-25` 实例成功，汇总小时 session 到天级 session。 |
| 1 | `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d` / task `304481004` | daily | `00:00` | `05:10` | `12m 9s` | `2026-07-25` 实例成功，产出搜索 core session merge。 |
| 1 | `ecom.dwm_flw_search_query_category_info_di` / task `304353744` | daily | `00:00` | `06:25` | `22m 55s` | `2026-07-25` 实例成功，产出 ecom query category。 |
| 2 | `dw_ies_search.dwm_log_cons_query_intents_di` / task `304480955` | daily | `00:00` | `05:20` | `13m 4s` | `2026-07-25` 实例成功，依赖 session day 和 merge session。 |
| 3 | `ad_dim.dim_search_session_info_di_utc0` / task `304571239` | daily | `00:00` | `07:15` | `47m 23s` | `2026-07-25` 实例成功；`2026-07-26` 查询时仍等待上游依赖完成。 |
| 4 | `ad_dwa.dwa_search_traffic_adgap_di_utc0` / task `304619927` | daily | `00:00` | `08:10` | `57m 24s` | `2026-07-25` 实例成功；`2026-07-26` 查询时仍等待上游依赖完成。 |
| 5 | `TTSA Adgap&Start Position` / Aeolus dataset `1292403` | daily | `00:00` sync | DWA 完成后刷新 | 未获取到 | dataset model 只核到 daily `00:00` sync 配置，未获取到 dataset 刷新实例耗时。 |

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)
- Datasets：[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md)
- Metrics：[search_pv](/wiki/search/metrics/core/search-pv.md)、[show_count](/wiki/search/metrics/core/show-count.md)、[dollar_cost](/wiki/search/metrics/core/dollar-cost.md)、[detection_uv](/wiki/search/metrics/core/detection-uv.md)、[avgstartpos](/wiki/search/metrics/other/avgstartpos.md)
- Dimensions：[adgap](/wiki/search/dimensions/core/adgap.md)、[start_position](/wiki/search/dimensions/core/start-position.md)、[ecom_intent_cate](/wiki/search/dimensions/core/ecom-intent-cate.md)、[is_ecom_intent](/wiki/search/dimensions/core/is-ecom-intent.md)、[is_local_service_poi_strong_intent](/wiki/search/dimensions/core/is-local-service-poi-strong-intent.md)、[g_pos](/wiki/search/dimensions/core/g-pos.md)、[search_tab](/wiki/search/dimensions/core/search-tab.md)、[country_code](/wiki/search/dimensions/core/country-code.md)、[zone](/wiki/search/dimensions/other/zone.md)、[p_date](/wiki/search/dimensions/other/p-date.md)

## 证据

- [search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md)：支撑表 metadata、producer SQL、Oceanus Global 开发任务、Dorado monitoring / baseline 查询结果、relation-nodes 摘要、上游 SQL 血缘、dataset backing 和同步任务摘要；按新规则仍需保留 session / 维表分支未全量追到日志表 / ETL 的缺口。
- [aeolus-dataset-1292403-field-check-2026-07-24.md](/raw/references/aeolus-dataset-1292403-field-check-2026-07-24.md)：支撑 dataset 字段、表达式、字段角色和热度。
- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)：支撑业务需求、看板消费和核心分析场景。
- [pasted_file1_search_gap.sql](/raw/code/pasted_file1_search_gap.sql)、[pasted_file2_search_gap.sql](/raw/code/pasted_file2_search_gap.sql)：支撑 adgap / PV min gap / intent join 的历史查询证据。
