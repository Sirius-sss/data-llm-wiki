# DataHub Common 模型底表 Oceanus Global 链接补查（2026-07-26）

## 取证目的

上一次 Common 模型底表 ingest 只沉淀了 Coral table metadata 与 local Dorado task 摘要，没有完整完成 Oceanus Global node 反查，导致最终 table 页面缺少抬头主开发链接，也没有把已能定位的跨机房同步 / 传输任务 Global 链接写入页面。

## 取证命令

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node global-node-uid get --local-task-id 304585058 --region sg
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node global-node-uid get --local-task-id 304585058 --region Singapore
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid m9zKpdyE
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword "dwa_search_traffic_metrics_di_utc0" --limit 20
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword "<table_name_or_task_name>" --limit 20
```

代表性复核：用户提供的 Global 链接 `m9zKpdyE` 对应 `dm_overseas_advertiser_department_salesman_utc0`。用 `oceanus node local-task-id get --global-node-uid m9zKpdyE` 可确认 local task id 为 `304585058`；用 `global-node-uid get --local-task-id 304585058 --region sg` 返回空，但把 region 改成平台展示值 `Singapore` 后可返回 `m9zKpdyE`。因此本次补查将开发链接获取规则修正为：local task 反查 Global 时优先传 Oceanus / Dorado 平台展示 region，而不是 Coral 短 region key。

## 筛选规则

- 主开发链接优先采用 Oceanus Global node；当已知 local Dorado task id 时，用 `oceanus node global-node-uid get --local-task-id <id> --region <平台展示 region>` 反查，SG 表优先传 `Singapore`。
- 如果 local task 反查为空，不能立即判定没有 Global；继续用表名 / 任务名 `tree-node search`，并在拿到候选 Global UID 后用 `local-task-id get --global-node-uid` 反向核 local mapping。
- 同步 / 传输链接只采用名称包含 `des_hdfs`、`outbound`、`cross_region`、`replica`、`distcp`、`dts`、`sync`、`transfer` 的 Global node。
- 只包含表名但明显是其他表、测试表或派生表的命中不写入最终 table 页面。
- 本次只补 Oceanus Global 入口；DECC Link、task code、data outputs 和完整同步方向仍需要按单表深挖。

## 补查摘要

- 表数量：31
- 核到主 Global node：30
- 未获取到主 Global node：1
- 核到同步 / 传输 Global node 的表：4
- 同步 / 传输 Global node 总数：6

## 表级结果

| 表 | 主 Global 开发链接 | 同步 / 传输 Global 链接 | Coral local producer |
|---|---|---|---|
| `ad_aio.dws_search_addebug_id_funnel_stats_hourly` | [dws_search_addebug_id_funnel_stats_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/gBZVHxWZ?project=global_1156) | 未核到 | `dws_search_addebug_id_funnel_stats_hourly` / `304494823` |
| `ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0` | [dim_brand_bsh_query_brand_mapping_df_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NiaodfkQc?project=global_1156) | 未核到 | `dim_brand_bsh_query_brand_mapping_df_utc0` / `305165690` |
| `ad_dim.dim_crm_cdl_advertiser_df_utc0` | [dim_crm_cdl_advertiser_df_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/wx3MQ7eZ?project=global_1156) | 未核到 | `dim_crm_cdl_advertiser_df_utc0` / `303992076` |
| `ad_dim.dim_overseas_ad` | [dim_overseas_ad](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/3jl5wdFN?project=global_1156) | 未核到 | `dim_overseas_ad` / `150868330` |
| `ad_dim.dim_overseas_campaign` | [dim_overseas_campaign](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/70qmD22v?project=global_1156) | 未核到 | `dim_overseas_campaign` / `150867988` |
| `ad_dim.dim_overseas_creative` | [[1_VA]dim_overseas_creative](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/iEuuiOeR?project=global_1156) | 未核到 | `[1_VA]dim_overseas_creative` / `150870878` |
| `ad_dim.dim_overseas_creative_product_relation_utc0` | [dim_overseas_creative_product_relation_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/qtr52CVJ?project=global_1156) | 未核到 | `dim_overseas_creative_product_relation_utc0` / `304585484` |
| `ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0` | [dim_overseas_ecom_dpa_product_catalog_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ygxZWXGK?project=global_1156) | 未核到 | `dim_overseas_ecom_dpa_product_catalog_utc0` / `300011635` |
| `ad_dim.dim_overseas_inventory_type` | [dim_overseas_inventory_type](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/7CU9fnGZ?project=global_1156) | 未核到 | `dim_overseas_inventory_type` / `250014123` |
| `ad_dim.dim_overseas_pub_app` | [dim_overseas_pub_app](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/8BWfsLJH?project=global_1156) | 未核到 | `dim_overseas_pub_app` / `250013894` |
| `ad_dim.dim_overseas_pub_country_code_relation_utc0` | [dim_overseas_pub_country_code_relation_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/PWpET6h9?project=global_1156) | 未核到 | `dim_overseas_pub_country_code_relation_utc0` / `303009327` |
| `ad_dim.dim_overseas_vertical_advertiser_utc0` | [dim_overseas_vertical_advertiser_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/CbKUo355?project=global_1156) | 未核到 | `dim_overseas_vertical_advertiser_utc0` / `302974402` |
| `ad_dim.dim_search_ad_info_df_utc0` | [dim_search_ad_info_df_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NtiH9n43B?project=global_1156) | [dim_search_ad_info_df_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N65w8G78Q?project=global_1156) | `dim_search_ad_info_df_utc0` / `304979930` |
| `ad_dm.dm_metric_overseas_search_pv_daily_utc0` | [dm_metric_overseas_search_pv_daily_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/wBnb9gxq?project=global_1156) | 未核到 | `dm_metric_overseas_search_pv_daily_utc0` / `303014941` |
| `ad_dm.dm_overseas_advertiser_department_salesman_utc0` | [dm_overseas_advertiser_department_salesman_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/m9zKpdyE?project=global_1156) | 未核到 | `dm_overseas_advertiser_department_salesman_utc0` / `304585058` |
| `ad_dm.dm_overseas_search_adengine_stats_utc0_daily` | [dm_overseas_search_adengine_stats_utc0_daily](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/6y7zwMr4?project=global_1156) | 未核到 | `dm_overseas_search_adengine_stats_utc0_daily` / `304585453` |
| `ad_dm.dm_search_delivery_model_diff_dataset_di_utc0` | [dm_search_delivery_model_diff_dataset_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Ncjieu7o5?project=global_1156) | 未核到 | `dm_search_delivery_model_diff_dataset_di_utc0` / `304619509` |
| `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0` | [dm_search_traffic_ecom_intent_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NxynvRc6k?project=global_1156) | 未核到 | `dm_search_traffic_ecom_intent_metrics_di_utc0` / `304618666` |
| `ad_dm.dm_search_traffic_intent_metrics_di_utc0` | [dm_search_traffic_intent_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/5k9xqRXk?project=global_1156) | 未核到 | `dm_search_traffic_intent_metrics_di_utc0` / `304619354` |
| `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` | [dm_search_traffic_vertical_intent_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NP0jeydkB?project=global_1156) | 未核到 | `HPSensor_ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0_#1` / `307012356` |
| `ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0` | [dwa_search_delivery_query_ad_stats_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nvx8i56mG?project=global_1156) | 未核到 | `dwa_search_delivery_query_ad_stats_di_utc0` / `304538442` |
| `ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0` | [dwa_search_shop_ads_roi2_health_tag_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NotQewHx9?project=global_1156) | 未核到 | `dwa_search_shop_ads_roi2_health_tag_di_utc0` / `305314126` |
| `ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view` | [dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nmd73d5wz?project=global_1156) | 未核到 | `dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view` / `307055095` |
| `ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view` | [dwa_search_traffic_ad_intent_stats_di_utc0_view](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NcQe29Rjt?project=global_1156) | 未核到 | `dwa_search_traffic_ad_intent_stats_di_utc0_view` / `307058252` |
| `ad_dwa.dwa_search_traffic_ad_stats_di_utc0` | [dwa_search_traffic_ad_stats_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/AiBuQODQ?project=global_1156) | [dwa_search_traffic_ad_stats_di_utc0_cross_region_Norway](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nuni63xjj?project=global_1156)<br>[dwa_search_traffic_ad_stats_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4dGfBi8d?project=global_1156) | `dwa_search_traffic_ad_stats_di_utc0_cross_region` / `304618522` |
| `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view` | [dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Njfekj09B?project=global_1156) | 未核到 | `dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view` / `307052059` |
| `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` | [dwa_search_traffic_ecom_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nfni1jGPf?project=global_1156) | [dwa_search_traffic_ecom_metrics_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naeu8LtLo?project=global_1156) | `dwa_search_traffic_ecom_metrics_di_utc0_cross_region` / `304585900` |
| `ad_dwa.dwa_search_traffic_metrics_di_utc0` | [dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/ch9djKZ1?project=global_1156) | [des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NvjmwtsRf?project=global_1156)<br>[des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N7y6k0oGk?project=global_1156) | `dwa_search_traffic_metrics_di_utc0` / `304620016` |
| `ad_dwa.dwa_search_traffic_query_accumulate_df_utc0` | [dwa_search_traffic_query_accumulate_df_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Ntwvia073?project=global_1156) | 未核到 | `dwa_search_traffic_query_accumulate_df_utc0` / `304610132` |
| `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | [dwa_search_traffic_query_daily_stats_global_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N08nd4zd9?project=global_1156) | 未核到 | `dwa_search_traffic_query_daily_stats_global_di_utc0` / `304651960` |
| `brand_ads.ttsa_query_category_industry_cls_result` | 未获取到 | 未核到 | `HPSensor_brand_ads.ttsa_query_category_industry_cls_result_#1` / `306667560` |

## Caveat

- `brand_ads.ttsa_query_category_industry_cls_result` 当前 Coral producer 是 `HPSensor_brand_ads.ttsa_query_category_industry_cls_result_#1`，属于 sensor 信号；用 sensor local task id 和表名搜索未核到主生产 Global node，因此最终页抬头写 `dorado_task_url: "未获取到"`。
- `ad_dim.dim_overseas_ad` 搜到过 `addrd_test_dim_overseas_advertiser_item_relation_utc0_VA`，但它不是表名精确匹配，也不是同步 / 传输任务，因此没有写成该表的主开发链接。
- 仍未获取到 Global node 的表，不代表一定没有 Global 入口，只代表本次用 local task、表名和 producer task name 没有稳定命中主生产 Global node。
