# Search Ads Traffic Metrics upstream lineage ingest evidence - 2026-07-29

## 取证范围

- Dataset: `Search Ads Traffic Metrics`, Aeolus SG dataset `1276137`, app `801258`.
- 本次 ingest 业务方向：`search`。
- 本次血缘边界：dataset 当前 table source nodes + 这些 source producer SQL 的直接读表；对其中 `dwa_search_session_ad_profile_di_utc0` 和 `dm_search_delivery_adengine_stats_di_utc0` 两个中间表，补到其已核 producer SQL 直接读表。不继续展开更上游 ODS / DR / ByteLake 转储链路。

## 取证命令

```bash
bytedcli --site i18n-tt aeolus dataset-model-info -r sg --app-id 801258 --dataset-id 1276137 --json
bytedcli --site i18n-tt dorado task code --task-id 304620016 -r sg
bytedcli --site i18n-tt dorado task code --task-id 304585842 -r sg
bytedcli --site i18n-tt dorado task code --task-id 307052044 -r sg
bytedcli --site i18n-tt dorado task code --task-id 304619409 -r sg
bytedcli --site i18n-tt hive search --query <table> --type HiveTable --region sg --json
bytedcli --site i18n-tt --json hive get <guid> --region sg
```

## Dataset source nodes

| Source node | Role |
|---|---|
| `ad_dwa.dwa_search_traffic_metrics_di_utc0` | 主 traffic metrics source node |
| `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` | ecom metrics source node |
| `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view` | delivery ads / Fabric 聚合 view source node |

## Producer SQL direct-read lineage

| Producer / source | SQL 直接读表 |
|---|---|
| `ad_dwa.dwa_search_traffic_metrics_di_utc0` / task `304620016` | `ad_dwi.dwi_overseas_search_adengine_request_log_hourly`, `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`, `ad_dwa.dwa_search_session_ad_profile_di_utc0`, `ad_dim.dim_search_session_info_di_utc0`, `ad_dim.dim_overseas_ad` |
| `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` / task `304585842` | `ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0`, `ad_dim.dim_search_session_info_di_utc0`, `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0` |
| `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view` / task `307052044` | `ad_dm.dm_search_delivery_adengine_stats_di_utc0` |
| `ad_dwa.dwa_search_session_ad_profile_di_utc0` / task `305119683` | `ad_dwd.dwd_overseas_search_stats_hourly`（来自既有 pipeline expansion raw spot check） |
| `ad_dm.dm_search_delivery_adengine_stats_di_utc0` / task `304619409` | `ad_dwa.dwa_search_delivery_adengine_stats_di_utc0`, `ad_dim.dim_search_ad_info_df_utc0`, `ad_audit_data.traffic_arbitrage_adv_daily_raw`, `ad_dim.dim_overseas_inventory_type`, `ad_dim.dim_overseas_pub_app`, `ad_dim.dim_adengine_creative_analytics_df_utc0` |

## Metadata summary

| 表 | Catalog 结果 |
|---|---|
| `ad_dim.dim_search_session_info_di_utc0` | owner `liuhaotian.leeyx`; latest `p_date=20260727/zone=row`; pk `search_id`; producer `未核到`; fields `search_id`(string)、`search_tab`(string)、`is_active_search`(bigint)、`search_new_source`(string)、`ip_subdivision_name`(string)、`label_level1`(string)、`label_level2`(string)、`ecom_intent_cate`(string) |
| `ad_dwa.dwa_search_session_ad_profile_di_utc0` | owner `xiangfeng.2025`; latest `p_date=20260728/zone=row`; pk `search_id`; producer ``dwa_search_session_ad_profile_di_utc0`=`305119683``; fields `search_id`(string)、`if_duplicate_spu_id`(int)、`if_g_pos_0_to_11_duplicate_spu_id`(int)、`if_g_pos_0_to_35_duplicate_spu_id`(int)、`if_duplicate_ad_id`(int)、`if_g_pos_0_to_11_duplicate_ad_id`(int)、`if_g_pos_0_to_35_duplicate_ad_id`(int)、`if_duplicate_creative_id`(int) |
| `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0` | owner `liuhaotian.leeyx`; latest `p_date=20260727/zone=row`; pk `search_id,search_tab,search_new_source,inner_search_id`; producer ``DR-delete-commerical-auto-hive-20260419_ad_dwd__dwd_search_traffic_user_metrics_detail_di_utc0_convert2ByteLake`=`306410346`；`DR-delete-hive-summary-commercial_ad_dwd__dwd_search_traffic_user_metrics_detail_di_utc0_convert2ByteLake`=`306341423`；`dwd_search_traffic_user_metrics_detail_di_utc0`=`304585200``; fields `search_id`(string)、`user_id`(bigint)、`search_tab`(string)、`search_new_source`(string)、`query`(string)、`country_code`(string)、`search_result_show_cnt`(bigint)、`search_result_click_cnt`(bigint) |
| `ad_dwi.dwi_overseas_search_adengine_request_log_hourly` | owner `gezhipeng`; latest `p_date=20260729/hour=02`; pk `search_id`; producer ``Clover-delete-hive-batch-1-20180701-20231031-supplement-id_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_DR`=`304001895`；`DR-delete-hive-init_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_convert2ByteLake`=`303558138`；`DR-agegate-hive-partition-commerial_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_convert2ByteLake`=`303968576`；`DR-delete-hive-summary-broadcast_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_convert2ByteLake`=`303573052`；`Clover-delete-hive-batch-5-20180701-20231031_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_DR`=`303979112`；`DR-delete-hive-summary-commerical_ad_dwi__dwi_overseas_search_adengine_request_log_hourly_convert2ByteLake`=`303944454``; fields `search_id`(string)、`query`(string)、`search_tab`(string)、`search_new_source`(string)、`app_id`(bigint)、`rit`(bigint)、`os_version`(string)、`ac`(bigint) |
| `ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0` | owner `xiangfeng.2025`; latest `p_date=20260727`; pk `search_id,nest_doc,inner_search_id,is_ecom_content`; producer ``DR-delete-hive-summary-commercial_ad_dwd__dwd_search_traffic_ecom_metrics_di_utc0_convert2ByteLake`=`307084691`；`dwd_search_traffic_ecom_metrics_di_utc0`=`304585672`；`DR-delete-commerical-auto-hive-20260524_ad_dwd__dwd_search_traffic_ecom_metrics_di_utc0_convert2ByteLake`=`306812145``; fields `search_id`(string)、`nest_doc`(bigint)、`inner_search_id`(string)、`is_ecom_content`(int)、`search_tab`(string)、`source`(string)、`new_source`(string)、`app_name`(string) |
| `ad_dm.dm_search_delivery_adengine_stats_di_utc0` | owner `gezhipeng`; latest `p_date=20260727`; pk `ad_id,advertiser_id,account_id,creative_id,search_tab,search_new_source,data_center,country_code,rit`; producer ``DR-delete-commerical-auto-hive-20260524_ad_dm__dm_search_delivery_adengine_stats_di_utc0_convert2ByteLake`=`306808216`；`dm_search_delivery_adengine_stats_di_utc0`=`304619409`；`DR-delete-hive-summary-commercial_ad_dm__dm_search_delivery_adengine_stats_di_utc0_convert2ByteLake`=`307118221``; fields `ad_id`(bigint)、`advertiser_id`(bigint)、`account_id`(bigint)、`creative_id`(bigint)、`search_tab`(string)、`search_new_source`(string)、`data_center`(string)、`country_code`(string) |
| `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view` | owner `lizhuorui.7716`; latest `未核到`; pk `待验证`; producer `未核到`; fields `search_tab`(string)、`search_new_source`(string)、`shop_monetization_ads_format`(string)、`direct_onsite_shopping_value_usd`(double)、`country_code`(string)、`zone`(string)、`app_code`(bigint)、`g_pos_fold`(bigint) |
| `ad_dwd.dwd_overseas_search_stats_hourly` | owner `gezhipeng`; latest `p_date=20260729/hour=00/zone=row`; pk `req_id,creative_id`; producer ``DR-delete-batch29_ad_dwd__dwd_overseas_search_stats_hourly_convert2ByteLake`=`303542942`；`DR-delete-hive-summary-commerical_ad_dwd__dwd_overseas_search_stats_hourly_convert2ByteLake`=`303947197`；`DR-delete-hive-age-gate-batch2_ad_dwd__dwd_overseas_search_stats_hourly_convert2ByteLake`=`303894000`；`DR-delete-hive-age-gate_ad_dwd__dwd_overseas_search_stats_hourly_DR`=`303849840`；`dwd_overseas_search_stats_hourly`=`303015816`；`DR-bytelake-batch1_ad_dwd__dwd_overseas_search_stats_hourly_convert2ByteLake`=`303762730``; fields `req_id`(string)、`user_id`(string)、`uid`(string)、`vid`(string)、`search_id`(string)、`query`(string)、`search_tab`(string)、`search_new_source`(string) |
| `ad_dwa.dwa_search_delivery_adengine_stats_di_utc0` | owner `liuhaotian.leeyx`; latest `p_date=20260728/zone=row`; pk `待验证`; producer ``dwa_search_delivery_adengine_stats_di_utc0`=`304619961``; fields `ad_id`(bigint)、`advertiser_id`(bigint)、`creative_id`(bigint)、`search_tab`(string)、`search_new_source`(string)、`data_center`(string)、`country_code`(string)、`external_action`(string) |
| `ad_audit_data.traffic_arbitrage_adv_daily_raw` | owner `未获取到`; latest `未核到`; pk `待验证`; producer `未核到`; fields 未核到字段样例 |
| `ad_dim.dim_adengine_creative_analytics_df_utc0` | owner `未获取到`; latest `未核到`; pk `待验证`; producer `未核到`; fields 未核到字段样例 |
| `ad_dim.dim_search_ad_info_df_utc0` | owner `xiangfeng.2025`; latest `p_date=20260728`; pk `ad_id`; producer ``dim_search_ad_info_df_utc0`=`304979930``; fields `ad_id`(bigint)、`create_channel`(bigint)、`search_delivery_type`(bigint)、`is_toggle`(bigint)、`shop_id`(bigint)、`inventory_flow_type`(string)、`ad_create_time`(string)、`audience_country`(array<string>) |
| `ad_dim.dim_overseas_inventory_type` | owner `未获取到`; latest `未核到`; pk `待验证`; producer `未核到`; fields 未核到字段样例 |
| `ad_dim.dim_overseas_pub_app` | owner `xuerui.jpg`; latest `p_date=20260728`; pk `app_code`; producer ``dim_overseas_pub_app`=`250013894`；`[latest]dim_overseas_pub_app`=`250014118``; fields `app_code`(bigint)、`app_name`(string)、`app_code_name`(string)、`product_name`(string)、`interior_media_id`(bigint)、`product_level1`(string)、`product_level1_id`(bigint)、`l1_traffic_placement`(string) |
| `ad_dim.dim_overseas_ad` | owner `未获取到`; latest `未核到`; pk `待验证`; producer `未核到`; fields 未核到字段样例 |

## Caveat

- `ad_dim.dim_search_session_info_di_utc0` 和 `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view` 的 `hive get` 在本次环境返回 JWT 403；页面使用 `hive search` exact match、dataset model info 和 Dorado producer code 作为支撑。
- `ad_audit_data.traffic_arbitrage_adv_daily_raw`、`ad_dim.dim_adengine_creative_analytics_df_utc0` 在 SG Catalog exact search 未命中；页面只写 producer SQL 引用关系和 partial caveat。
- 本次未深挖同步 / DECC / Global node；已有表页中的同步信息保持原结论。

## Dorado / Oceanus link correction - 2026-07-29

上一版表页只沉淀了 Catalog producer task id，未继续解析 Global node。补充只读取证命令：

```bash
bytedcli --site i18n-tt dorado task get <local_task_id> -r sg --json
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node global-node-uid get --local-task-id <local_task_id> --region Singapore
```

| 表 | 选用 producer task | local projectId | Oceanus Global node |
|---|---:|---:|---|
| `ad_dwa.dwa_search_session_ad_profile_di_utc0` | `305119683` | `150000021` | `NG6d5teaa` / https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NG6d5teaa?project=global_1156 |
| `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0` | `304585200` | `150000021` | `o5wUX95M` / https://dataleap-oceanus.tiktok-row.net/dorado/development/node/o5wUX95M?project=global_1156 |
| `ad_dwi.dwi_overseas_search_adengine_request_log_hourly` | `303014018` | `150000021` | `N9AAoCmm` / https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N9AAoCmm?project=global_1156 |
| `ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0` | `304585672` | `150000021` | `N2e87onBk` / https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N2e87onBk?project=global_1156 |
| `ad_dm.dm_search_delivery_adengine_stats_di_utc0` | `304619409` | `150000021` | `Nwifkmke9` / https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nwifkmke9?project=global_1156 |
| `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view` | `307052044` | `150000021` | `NtLv1kxdk` / https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NtLv1kxdk?project=global_1156 |
| `ad_dwd.dwd_overseas_search_stats_hourly` | `303015816` | `150000021` | `fFzxGbNJ` / https://dataleap-oceanus.tiktok-row.net/dorado/development/node/fFzxGbNJ?project=global_1156 |
| `ad_dwa.dwa_search_delivery_adengine_stats_di_utc0` | `304619961` | `150000021` | `iqZvOT7f` / https://dataleap-oceanus.tiktok-row.net/dorado/development/node/iqZvOT7f?project=global_1156 |


修正原则：Catalog `producerDoradoTasks` 中若同时存在 DR / ByteLake 转储任务和表名同名 producer task，优先选取任务名与表名精确一致的 producer task；Global URL 使用 Oceanus Global node uid 和 project `global_1156`。
