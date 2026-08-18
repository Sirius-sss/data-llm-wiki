---
business: "search"
type: pipeline
title: "ad core ETL / shop order ETL -> TTSA Shop Spu Metrics"
created: "2026-08-18"
updated: "2026-08-18"
description: "从 ad core ETL、ad_stats_etl、closed-loop Kafka dump、order_event ODS、Toko MySQL ODS 和 LarkSheet 上推到 TTSA Shop Spu Metrics dataset 的 shop SPU metrics 生产链路；ttmp_ecom 与实时数仓 producer SQL 权限待补。"
status: "partial"
tags:
  - pipeline
  - lineage
  - shop-ads
---

# Pipeline: `ad core ETL / shop order ETL -> TTSA Shop Spu Metrics`

## 血缘图

```mermaid
flowchart TD
    classDef etl fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dm fill:#FFF3E0,stroke:#EF6C00,stroke-width:1.5px,color:#111
    classDef caveat fill:#FFF4E5,stroke:#EF6C00,stroke-width:1.2px,color:#111

    core_ods["ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0\nad core ETL ODS"]
    core_dwd["ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly"]
    shop_log["ad_dwd.dwd_shop_m10n_log_etl_hi_utc0\nshop ads delivery log"]
    m10n_order_spu["ad_dwd.dwd_overseas_m10n_sub_order_x_spu_di_utc0\n304586673"]

    ad_stats_ods["ad_ods.ods_bmq_overseas_log_ad_stats_etl_paimon_hi_utc0\nad_stats_etl dump"]
    overture_event["ad_dwd.dwd_overseas_overture_event_log_hourly\n250018388"]
    bid_event_cost["ad_dwd.dwd_overseas_overture_bid_event_cost_hourly\n250019595"]

    product_delivery["ad_dwa.dwa_shop_m10n_product_delivery_stats_di_utc0\n304667235"]
    roi2_order["ad_dwd.dwd_search_roi2_order_di_utc0\n304585682"]
    roi2_gmv["ad_dwa.dwa_search_roi2_gmv_di_utc0\n304586510"]
    organic_hdfs["ad_ods.ods_overseas_ad_organic_etl_sg_hourly\nhdfs->hive"]
    order_event["ecom order_event topic ODS view\n304290880"]

    toko_mysql["toko_de ods_mysql product map\nmysql->hive"]
    toko_order["ad_toko.dwd_toko_order_info_di_utc0\n305313701"]
    ttmp_views["ttmp_ecom scenario / product views\nproducer SQL permission pending"]

    product_scenarios["ad_dm.dm_overseas_shop_m10n_product_scenarios_stats_extra_di_utc0\n304622922"]
    closed_loop_kafka["ad_closed_loop.ods_closed_loop_delivery_spu_hf\nstream_channel_kafka_hive"]
    closed_loop_spu["ad_closed_loop.dwd_closed_loop_delivery_spu_hf\n303926382"]
    product_stats["ecom.dm_prd_product_stats_day_global\n304355421"]
    product_profile["ad_dm.dm_overseas_shop_m10n_product_profile_df_utc0\n304619347"]

    larksheet["Shop M10n allowlist / hitlist LarkSheet ODS"]
    shop_tag["ad_dm.dm_vertical_shop_tag_df_utc0\n304622854"]
    shop_ad_tag["ad_dm.dm_vertical_shop_ad_tag_di_utc0\n304622551"]
    shop_perspective["ad_dm.dm_overseas_shop_m10n_shop_perspective_dataset_df_utc0\n304622604"]

    target_dm["ad_dm.dm_search_shop_spu_metrics_di_utc0\n304619430"]
    dataset["TTSA Shop Spu Metrics\nAeolus dataset 1274157"]

    core_ods --> core_dwd --> shop_log --> m10n_order_spu --> product_delivery
    ad_stats_ods --> overture_event --> bid_event_cost --> product_delivery
    organic_hdfs --> roi2_order --> roi2_gmv --> product_scenarios
    order_event --> roi2_order
    toko_mysql --> toko_order --> product_scenarios
    product_delivery --> product_scenarios
    ttmp_views --> product_scenarios
    closed_loop_kafka --> closed_loop_spu --> product_profile
    product_stats --> product_profile
    ttmp_views --> product_profile
    larksheet --> shop_perspective
    shop_ad_tag --> shop_tag --> shop_perspective
    larksheet --> shop_ad_tag
    product_scenarios --> target_dm
    product_profile --> target_dm
    shop_perspective --> target_dm
    product_stats --> dataset
    target_dm --> dataset

    class core_ods,ad_stats_ods,organic_hdfs,order_event,toko_mysql,closed_loop_kafka,larksheet etl
    class product_scenarios,product_profile,shop_perspective,target_dm,product_delivery,roi2_gmv,roi2_order,toko_order,shop_tag,shop_ad_tag dm
    class ttmp_views caveat
    class dataset dataset

    click core_ods "/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md" "打开页面"
    click core_dwd "/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md" "打开页面"
    click ad_stats_ods "/wiki/search/tables/ods-bmq-overseas-log-ad-stats-etl-paimon-hi-utc0.md" "打开页面"
    click overture_event "/wiki/search/tables/dwd-overseas-overture-event-log-hourly.md" "打开页面"
    click bid_event_cost "/wiki/search/tables/dwd-overseas-overture-bid-event-cost-hourly.md" "打开页面"
    click dataset "/wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md" "打开页面"
```

## SQL 血缘

- `TTSA Shop Spu Metrics` dataset model reads `ad_dm.dm_search_shop_spu_metrics_di_utc0`, `ecom.dim_slr_shop_key_strategic_df_global`, `ecom.dm_prd_product_stats_day_global`.
- `304619430` writes `ad_dm.dm_search_shop_spu_metrics_di_utc0` and directly reads `ad_dm.dm_overseas_shop_m10n_product_scenarios_stats_extra_di_utc0`, `ad_dm.dm_overseas_shop_m10n_product_profile_df_utc0`, `ad_dm.dm_overseas_shop_m10n_shop_perspective_dataset_df_utc0`.
- Product scenarios branch: `304622922` writes `ad_dm.dm_overseas_shop_m10n_product_scenarios_stats_extra_di_utc0`; its fact inputs include `ad_dwa.dwa_shop_m10n_product_delivery_stats_di_utc0`, `ad_dwa.dwa_search_roi2_gmv_di_utc0`, `ad_toko.dwd_toko_order_info_di_utc0`, and `ttmp_ecom` scenario views.
- Shop delivery branch: `304667235` writes `ad_dwa.dwa_shop_m10n_product_delivery_stats_di_utc0`; it reads `ad_dwd.dwd_overseas_m10n_sub_order_x_spu_di_utc0` and `ad_dwd.dwd_overseas_overture_bid_event_cost_hourly`. The SPU order branch reads `ad_dwd.dwd_shop_m10n_log_etl_hi_utc0`, which reads `ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly` and connects to the existing ad core ETL ODS boundary. The overture cost branch reads `ad_dwd.dwd_overseas_overture_event_log_hourly`, which reads `ad_ods.ods_bmq_overseas_log_ad_stats_etl_paimon_hi_utc0`.
- ROI2 / order branch: `304586510` writes `ad_dwa.dwa_search_roi2_gmv_di_utc0` from `ad_dwd.dwd_search_roi2_order_di_utc0`; `304585682` reads organic ETL, ecom order flow entrance tables, Toko order, and order_event topic ODS view.
- Toko branch: `305313701` writes `ad_toko.dwd_toko_order_info_di_utc0` from `toko_de.dm_trd_ord_info_df`, `toko_de.dwd_trd_ord_recom_hf`, `ecom.dwd_trd_sub_ord_acc_multapp_hf`, `toko_de.dim_prd_map_tts_scd1_base_hf`, and shop base dimensions. Product map continues to `toko_de.ods_mysql_tkp_product_product_map_tts_hf` / `toko_de.ods_mysql_tkp_product_ws_product_tree_hf`, whose producers are `mysql->hive`.
- Product profile branch: `304619347` writes `ad_dm.dm_overseas_shop_m10n_product_profile_df_utc0` from `ttmp_ecom` product views, `ecom.dm_prd_product_stats_day_global`, and `ad_closed_loop.dwd_closed_loop_delivery_spu_hf`; closed-loop SPU continues to `ad_closed_loop.ods_closed_loop_delivery_spu_hf`, producer `303922315` / `stream_channel_kafka_hive`.
- Shop perspective branch: `304622604` writes `ad_dm.dm_overseas_shop_m10n_shop_perspective_dataset_df_utc0` from `ad_dm.dm_vertical_shop_tag_df_utc0`, `ad_dm.dm_vertical_shop_ad_tag_di_utc0`, M10n shop dimensions, ops / industry labels, and LarkSheet allowlist. `dm_vertical_shop_tag_df_utc0` has canonical producer `304622854`; `dm_vertical_shop_ad_tag_di_utc0` has producer `304622551`; LarkSheet inputs include `ods_larksheet_shop_m10n_roi1_allowlist_adv_df_utc0`, `ods_shop_m10n_larksheet_ent_hitlist_df_utc0`, and `ods_shop_m10n_larksheet_smb_hitlist_df_utc0`.
- SQL caveat：`ttmp_ecom` scenario / product views and realtime `ad_stats_etl` dump producer SQL are permission-limited in this environment. The graph therefore draws them as ETL / ODS / view boundary nodes, and does not assert hidden SQL internals.

## 调度与基线

- 调度入口：Dorado HSQL / stream_channel_kafka_hive / hdfs->hive / mysql->hive / larksheet->hive；dataset refresh comes from Aeolus `1274157`.
- 基线链接：未获取到统一 baseline relate URL；task alarms for checked Dorado tasks returned user-defined failure / running-too-long rules and no baseline binding.
- 监控规则：`304586673`, `250019595`, `304585682` have user-defined failure / long-running alarms; `303922315` has no alarm rule in the checked response.
- 简版基线口径：来自 2026-08-18 `hive detail/search/lineage`、`dorado task get/code/alarms` 只读取证；权限受限任务按 caveat 记录，不推断内部调度。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad core ETL ODS / ad_stats_etl dump / organic HDFS ETL / order_event topic ODS / Toko MySQL ODS / closed-loop Kafka dump / LarkSheet ODS | hourly / daily | producer 定义 | producer 定义 | 未拉实例样本 | 已追到 ETL / ODS 边界；部分 producer SQL 权限待补 |
| 1 | shop delivery / ROI2 order / Toko order / closed-loop SPU / product stats / shop tag | hourly / daily | Dorado producer 定义 | producer 定义 | 未拉实例样本 | 已核到 producer task 与 SQL direct reads，复杂支线拆入 SQL 血缘 |
| 2 | `ad_dm.dm_search_shop_spu_metrics_di_utc0` / `304619430` | daily | Dorado producer 定义 | producer 定义 | 未拉实例样本 | direct inputs verified from producer SQL |
| 3 | `TTSA Shop Spu Metrics` / Aeolus dataset `1274157` | increment refresh | Aeolus dataset refresh | dataset refresh | 未拉实例样本 | model source nodes verified |

## 相关页面

- Tables：[ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md)、[ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly](/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md)、[ad_ods.ods_bmq_overseas_log_ad_stats_etl_paimon_hi_utc0](/wiki/search/tables/ods-bmq-overseas-log-ad-stats-etl-paimon-hi-utc0.md)、[ad_dwd.dwd_overseas_overture_event_log_hourly](/wiki/search/tables/dwd-overseas-overture-event-log-hourly.md)、[ad_dwd.dwd_overseas_overture_bid_event_cost_hourly](/wiki/search/tables/dwd-overseas-overture-bid-event-cost-hourly.md)
- Datasets：[TTSA Shop Spu Metrics (Global,UTC0)](/wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md)
- Existing reusable pipelines：[ad core ETL / session intent -> TTSA Adgap&Start Position](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md)
- Metrics / Dimensions：本次未新增字段页；字段口径以 dataset 页和 raw evidence 为准。

## 证据

- [datahub-ecom-datasets-pipeline-readiness-2026-08-18.md](/raw/references/datahub-ecom-datasets-pipeline-readiness-2026-08-18.md)：支撑本页 `TTSA Shop Spu Metrics` 从 Aeolus dataset model、target DM、producer SQL direct reads 到 ETL / ODS / Kafka / MySQL / LarkSheet 边界的追溯，以及权限 caveat。
- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 dataset id、Aeolus source nodes、字段统计和 sync mode。
