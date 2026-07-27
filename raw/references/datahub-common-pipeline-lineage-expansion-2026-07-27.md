# DataHub Common Pipeline Lineage Expansion Evidence

- 来源：DataHub Common datasets pipeline 补链路取证
- 导入时间：2026-07-27
- 导入原因：用户要求把此前只到 dataset model backing tables 的 pipeline 页面，按最新 pipeline 模板补到可核实的 DWD / ODS / DIM 层。
- 操作边界：只读查询平台元数据、producer task SQL 和 task alarm / baseline 摘要；未执行、重跑、回填、上线或修改平台草稿。

## 已复用证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：Aeolus / DataHub Common dataset model、source nodes、required filters、dataset id。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：Common model 底表 inventory、producer task、direct SQL 粗解析、alarm / baseline 摘要。
- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：已核到的 Oceanus Global 开发入口和同步 / 传输入口。

## 本次只读 spot check 命令

```bash
bytedcli --json coral hive table dorado-tasks --table <db.table>
```

## 关键结论

| 中间表 | Producer task | SQL 直接读表摘要 | 用途 |
|---|---:|---|---|
| `ad_aio.dws_search_addebug_id_funnel_stats_minute` | `304489743` | `GLOBAL.ad_aio.dws_search_addebug_funnel_stats_minute_oci`、`ad_aio.dws_search_addebug_funnel_stats_minute`、`ad_aio.dim_addebug_ad_id_mapping_hourly`、`ad_dim.dim_overseas_ad_hourly`、`ad_aio.dim_addebug_advertiser_hourly` | Delivery Debug 小时表上游 |
| `ad_dwa.dwa_overseas_search_pv_daily_utc0` | `303008735` | `ad_dwa.dwa_overseas_search_all_pv_daily_utc0`、`ad_dwa.dwa_overseas_search_pv_ttp_daily_utc0`、`ad_dwa.dwa_overseas_search_ad_pv_ttp_daily_utc0` | Search Core Metrics 主事实上游 |
| `ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily` | `304443943` | `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`、`ad_dwi.dwi_adengine_stats_utc0_creative_info`、`ad_dim.dim_overseas_inventory_type`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_overseas_inventory_type_placement_relation_utc0` | Search Adengine 主事实上游 |
| `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` | `304620065` | `ad_dwd.dwd_search_traffic_ad_stats_di_utc0`，另有 US / EU 同步任务 | Search Intent ad metrics 分支 |
| `ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0` | `304620061` | `ad_dim.dim_search_session_info_di_utc0`、`dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`、`ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0`，另有 US / EU 同步任务 | Search Intent user metrics 分支 |
| `ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0` | `304618331` / `304618594` | `ad_dwd.dwd_search_traffic_ad_stats_di_utc0`；cross-region 任务读 `EU2/US` 同名表 | Search Ecom Intent ad metrics 分支 |
| `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0` | `304585845` / `304585913` | `ad_dim.dim_search_session_info_di_utc0`、`dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`、`ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0`；cross-region 任务读 `EU2/US` 同名表 | Search Ecom Intent user metrics 分支 |
| `ad_dwa.dwa_search_traffic_query_info_di_utc0` | `304609852` | `ad_search.dwa_query_intent_tag_lang`、`ad_dim.dim_search_session_info_di_utc0`，另有 cross-region 同步任务 | Daily Query / Intent Ad Stats query info 分支 |
| `ad_dwa.dwa_search_session_ad_profile_di_utc0` | `305119683` | `ad_dwd.dwd_overseas_search_stats_hourly` | Search Ads Traffic Metrics ad profile 分支 |
| `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` | `304648550` | 仅核到 cross-region 任务读 `EU2/US` 同名表，未继续核到 local producer | Daily Query long-window query 累计分支缺口 |
| `ad_dm.dm_search_delivery_adengine_stats_di_utc0` | `304619409` | `ad_dwa.dwa_search_delivery_adengine_stats_di_utc0`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_audit_data.traffic_arbitrage_adv_daily_raw`、`ad_dim.dim_overseas_inventory_type`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_adengine_creative_analytics_df_utc0` | Model Diff 主模型分支 |
| `ad_dm.dm_search_shop_roi2_stats_di_utc0` | `304609851` | `ad_dm.dm_overseas_shop_m10n_ad_delivery_1d`、`ad_ods.ods_overseas_shop_m10n_rit_scenario_mapping_df_utc0`、`ad_dwa.dwa_search_roi2_gmv_di_utc0`、`ttmp_ecom.dim_overseas_shop_m10n_shop_utc0`、`ad_dim.dim_overseas_ad` | Model Diff / ROI2 health 分支 |

## 仍需保留的缺口

- `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` 本次只在 Common table evidence 中核到 HPSensor / producer 摘要，未核到可展开的 producer SQL 直接读表。
- `brand_ads.ttsa_query_category_industry_cls_result` 本次未核到 producer task SQL。
- `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` 只核到 cross-region 汇总任务，local DWD / ODS producer 未核到。
- 多数 Common pipeline 的调度 / baseline 未取到真实 baseline relate URL；页面使用简版基线口径，不写长期平均耗时。
