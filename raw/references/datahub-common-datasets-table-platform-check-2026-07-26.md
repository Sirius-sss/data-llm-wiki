# DataHub Common Dataset Tables Platform Check

- Source dataset evidence: [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)
- Check date: 2026-07-26
- Business: search
- Scope: all real backing tables from the 11 DataHub Common dataset models, including dimension tables.
- Platform calls: Coral Hive table metadata and Coral table Dorado task lookup in SG. No online state was modified.

## Commands

```bash
bytedcli --json coral hive table get --region sg --db-name <db> --table-name <table>
bytedcli --json coral hive table dorado-tasks --region sg --db-name <db> --table-name <table>
```

## Table Inventory

| Table | Layer | Fields | Partitions | Latest partition | Producer task | Consuming datasets |
|---|---|---:|---|---|---|---|
| [ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md) | DWS | 23 | `date`, `hour` | date=20260726/hour=12 | `dws_search_addebug_id_funnel_stats_hourly` / `304494823` | [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) |
| [ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md) | DIM | 8 | `p_date` | p_date=20260724 | `dim_brand_bsh_query_brand_mapping_df_utc0` / `305165690` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) |
| [ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md) | DIM | 124 | `p_date` | p_date=20260725 | `dim_crm_cdl_advertiser_df_utc0` / `303992076` | [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) |
| [ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md) | DIM | 79 | `p_date`, `ad_version` | p_date=20260725 | `dim_overseas_ad` / `150868330` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) |
| [ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md) | DIM | 26 | `p_date`, `ad_version` | p_date=20260725 | `dim_overseas_campaign` / `150867988` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) |
| [ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md) | DIM | 39 | `p_date`, `ad_version` | p_date=20260725/ad_version=1 | `[1_VA]dim_overseas_creative` / `150870878` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md), [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md), [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) |
| [ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md) | DIM | 81 | `p_date` | p_date=20260725 | `dim_overseas_creative_product_relation_utc0` / `304585484` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) |
| [ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md) | DIM | 24 | `p_date` | p_date=20260725 | `dim_overseas_ecom_dpa_product_catalog_utc0` / `300011635` | [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) |
| [ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md) | DIM | 12 | `p_date` | p_date=20260725 | `dim_overseas_inventory_type` / `250014123` | [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) |
| [ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md) | DIM | 11 | `p_date` | p_date=20260725 | `dim_overseas_pub_app` / `250013894` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md), [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) |
| [ad_dim.dim_overseas_pub_country_code_relation_utc0](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md) | DIM | 13 | `p_date` | p_date=20260725 | `dim_overseas_pub_country_code_relation_utc0` / `303009327` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) |
| [ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md) | DIM | 5 | `p_date` | p_date=20260725 | `dim_overseas_vertical_advertiser_utc0` / `302974402` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) |
| [ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md) | DIM | 131 | `p_date` | p_date=20260725 | `dim_search_ad_info_df_utc0` / `304979930` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md), [TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) |
| [ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md) | DM | 40 | `p_date`, `date` | p_date=20260725 | `dm_metric_overseas_search_pv_daily_utc0` / `303014941` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) |
| [ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md) | DM | 180 | `p_date` | p_date=20260725 | `dm_overseas_advertiser_department_salesman_utc0` / `304585058` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) |
| [ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md) | DM | 348 | `p_date` | p_date=20260725 | `dm_overseas_search_adengine_stats_utc0_daily` / `304585453` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) |
| [ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md) | DM | 450 | `p_date`, `zone` | p_date=20260725 | `dm_search_delivery_model_diff_dataset_di_utc0` / `304619509` | [TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) |
| [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md) | DM | 533 | `p_date`, `zone` | p_date=20260724/zone=us | `dm_search_traffic_ecom_intent_metrics_di_utc0` / `304618666` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) |
| [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md) | DM | 587 | `p_date`, `zone` | p_date=20260724/zone=row | `dm_search_traffic_intent_metrics_di_utc0` / `304619354` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) |
| [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md) | DM | 280 | `p_date`, `zone` | p_date=20260725/zone=eu | `HPSensor_ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0_#1` / `307012356` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) |
| [ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md) | DWA | 75 | `p_date` | p_date=20260725 | `dwa_search_delivery_query_ad_stats_di_utc0` / `304538442` | [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) |
| [ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md) | DWA | 113 | `p_date` | p_date=20260725 | `dwa_search_shop_ads_roi2_health_tag_di_utc0` / `305314126` | [TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) |
| [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md) | DWA | 34 | `zone`, `p_date` | 未核到 | `dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view` / `307055095` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) |
| [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md) | DWA | 35 | `zone`, `p_date` | 未核到 | `dwa_search_traffic_ad_intent_stats_di_utc0_view` / `307058252` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) |
| [ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md) | DWA | 61 | `p_date`, `zone` | p_date=20260725/zone=us | `dwa_search_traffic_ad_stats_di_utc0_cross_region` / `304618522` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) |
| [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md) | DWA | 48 | `zone`, `p_date` | 未核到 | `dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view` / `307052059` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) |
| [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md) | DWA | 56 | `p_date`, `zone` | p_date=20260725/zone=us | `dwa_search_traffic_ecom_metrics_di_utc0_cross_region` / `304585900` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) |
| [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md) | DWA | 285 | `p_date`, `zone` | p_date=20260725/zone=us | `dwa_search_traffic_metrics_di_utc0` / `304620016` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) |
| [ad_dwa.dwa_search_traffic_query_accumulate_df_utc0](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md) | DWA | 23 | `p_date` | p_date=20260724 | `dwa_search_traffic_query_accumulate_df_utc0` / `304610132` | [TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) |
| [ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md) | DWA | 192 | `p_date`, `zone` | p_date=20260724/zone=us | `dwa_search_traffic_query_daily_stats_global_di_utc0` / `304651960` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) |
| [brand_ads.ttsa_query_category_industry_cls_result](/wiki/search/tables/ttsa-query-category-industry-cls-result.md) | other | 6 | `date` | date=20260724 | `HPSensor_brand_ads.ttsa_query_category_industry_cls_result_#1` / `306667560` | [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) |

## Pipeline Task Evidence 补充

补充时间：`2026-07-27 11:55:00 +0800`。本次仅做只读查询，用于为 11 个 Common dataset pipeline 页面补主事实任务调度 / 监控 / baseline 摘要。

Command:

```bash
bytedcli --json dorado task get <main_task_id> --region sg
bytedcli --json dorado task alarms --task-id <main_task_id> --region sg
```

Key evidence:

| Dataset | 主事实表 | 主任务 | 频率 | 定时时间 | Alarm rules | Baseline |
|---|---|---|---|---|---|---|
| `Search Core Metrics(by country)` | `ad_dm.dm_metric_overseas_search_pv_daily_utc0` | `303014941` | `daily` | `00:00` | Default_Monitor_Every_Third_Failure_new, Default_Monitor_Every_Failure, Default_Monitor_Running_24_Hours, QA风险监控_D4D5任务超7天未成功完成 | `baseline=null`, `baselines=[]` |
| `search_adengine_stats_sg` | `ad_dm.dm_overseas_search_adengine_stats_utc0_daily` | `304585453` | `daily` | `00:00` | Default_Monitor_Running_24_Hours, Default_Monitor_Every_Third_Failure | `baseline=null`, `baselines=[]` |
| `Search Intent Dataset New SG` | `ad_dm.dm_search_traffic_intent_metrics_di_utc0` | `304619354` | `daily` | `00:00` | Default_Monitor_Every_Third_Failure_new, Default_Monitor_Every_Failure, Default_Monitor_Running_24_Hours | `baseline=null`, `baselines=[]` |
| `Search Ecom Intent Traffic Dataset(Global,UTC0)` | `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0` | `304618666` | `daily` | `00:00` | Default_Monitor_Every_Failure, Default_Monitor_Running_24_Hours, Default_Monitor_Every_Third_Failure_new | `baseline=null`, `baselines=[]` |
| `Search Ads Traffic Metrics` | `ad_dwa.dwa_search_traffic_metrics_di_utc0` | `304620016` | `daily` | `00:00` | Default_Monitor_Every_Third_Failure_new, Default_Monitor_Every_Failure, Default_Monitor_Running_24_Hours | `baseline=null`, `baselines=[]` |
| `TTSA Intent Ad Stats (Only Search)_SG` | `ad_dwa.dwa_search_traffic_ad_stats_di_utc0` | `304618522` | `daily` | `00:00` | Default_Monitor_Running_24_Hours, Default_Monitor_Every_Failure, Default_Monitor_Every_Third_Failure | `baseline=null`, `baselines=[]` |
| `TTSA Model Diff V3_SG` | `ad_dm.dm_search_delivery_model_diff_dataset_di_utc0` | `304619509` | `daily` | `00:00` | Default_Monitor_Every_Third_Failure_new, Default_Monitor_Every_Failure, Default_Monitor_Running_24_Hours | `baseline=null`, `baselines=[]` |
| `TTSA Daily Query Dataset(Global,UTC0)` | `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | `304651960` | `daily` | `00:00` | TTSA_Core_离线任务_运行监控_直投_1天 | `baseline=null`, `baselines=[]` |
| `TTSA Delivery Debug by Ad Group` | `ad_aio.dws_search_addebug_id_funnel_stats_hourly` | `304494823` | `hourly` | `每小时 :00` | 未配置或未返回 | `baseline=null`, `baselines=[]` |
| `TTSA Ads Query Analysis Dataset(Global ,UTC0)` | `ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0` | `304538442` | `daily` | `00:00` | Default_Monitor_Every_Third_Failure_new, Default_Monitor_Every_Failure, Default_Monitor_Running_24_Hours | `baseline=null`, `baselines=[]` |
| `TTSA Vertical Traffic Dataset( Global ,UTC0)` | `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` | `307012356` | `daily` | `00:00` | 未配置或未返回 | `baseline=null`, `baselines=[]` |

Caveat：本批仅补主事实任务的调度与 baseline 摘要；未逐个底表补长期实例均值，也未获取 Aeolus dataset 刷新实例耗时。因此 pipeline 页的简版基线只用于说明层级和调度入口，不代表正式 SLA。

## Relationship Notes

### ad_aio.dws_search_addebug_id_funnel_stats_hourly

- 描述：非中AdDebug Search Ads漏斗数据(分钟)
- 分区：`date`、`hour`；latest=`date=20260726/hour=12`。
- Common dataset 下游：[TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)。
- 同模型关联表：[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_aio.dws_search_addebug_id_funnel_stats_minute`。

### ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0

- 描述：Brand Search Hub词与品牌映射关系天级全量表
- 分区：`p_date`；latest=`p_date=20260724`。
- Common dataset 下游：[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)。
- 同模型关联表：[ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)、[brand_ads.ttsa_query_category_industry_cls_result](/wiki/search/tables/ttsa-query-category-industry-cls-result.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_search.dwd_search_query_brand_di`。

### ad_dim.dim_crm_cdl_advertiser_df_utc0

- 描述：CRM广告主公共维度层表，包含广告主基础信息、业务单元关系、销售团队信息、业绩分配、代理层级结构和团队标签等维度数据。基于ad_dim.dim_crm_advertiser_extend_utc0表扩展，整合了权限团队、业绩分配、代理层级、员工扩展等多维数据，形成广告主级的完整维度视图。表粒度为广告主级别，按天分区存储。
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)。
- 同模型关联表：[ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_accumulate_df_utc0](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_crm_advertiser_auth_team_utc0`、`ad_dim.dim_crm_advertiser_extend_utc0`、`ad_dim.dim_crm_advertiser_next_quarter_pod_df_utc0`、`ad_dim.dim_crm_advertiser_perf_distribution_df_utc0`、`ad_dim.dim_crm_advertiser_pod_df_utc0`、`ad_dim.dim_crm_cdl_sales_df_utc0`、`ad_dim.dim_sudi_cdm_advertiser_profile_hf_utc0`、`ad_dwi.dwi_crm_advertiser_agency_hierarchy_df_utc0`、`ad_dwi.dwi_crm_advertiser_cst_owner_df_utc0`、`ad_dwi.dwi_crm_inbound_advertiser_customer_agent_sales_ref_df_utc0`、`ad_ods.ods_sudi_cdm_advertiser_profile_df_utc0`、`dm_crm_va.dim_crm_employee_extend_utc0`。

### ad_dim.dim_overseas_ad

- 描述：归属ad_dim数据库，属于火山引擎业务线，由全球变现产品技术-变现数据-数据解决方案-数仓与基础-核心数据团队维护，是基础维度层的海外广告组维度表，按日期分区存储，分区键p_date为字符串类型，格式yyyyMMdd，用于按日期划分数据，最新分区为20260712。表数据清洗整合自上游4张表，分别为ad_ods库的ods_db_ad_galaxy_ad_u
- 分区：`p_date`、`ad_version`；latest=`p_date=20260725`。
- Common dataset 下游：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)。
- 同模型关联表：[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)、[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dwi.dwi_overseas_ad_product_position_mapping_utc0`、`ad_dwi.dwi_overseas_inventory_type_ad_product_position_mapping_utc0`、`ad_ods.ods_db_ad_data_adv_convert_utc0`、`ad_ods.ods_db_ad_galaxy_ad_utc0`。

### ad_dim.dim_overseas_campaign

- 描述：海外广告活动维度表，存储广告活动的静态属性信息，包括活动ID、广告主ID、活动名称、创建修改时间、运营状态、预算信息、平台版本、推广类型、操作类型、定价类别、系统来源、创建渠道、推广目标、业务分类等维度字段，数据来源于ad_ods.ods_db_ad_galaxy_campaign_utc0表的清洗和转换加工
- 分区：`p_date`、`ad_version`；latest=`p_date=20260725`。
- Common dataset 下游：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)。
- 同模型关联表：[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)、[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_ods.ods_db_ad_galaxy_campaign_utc0`。

### ad_dim.dim_overseas_creative

- 描述：海外广告创意维度表，基于ods_ad_galaxy_creative_utc0等上游表加工生成，包含创意基础属性（创意ID、标题、素材类型、视频时长）、状态信息（创意状态、操作状态）、关联信息（广告计划ID、广告主ID、模板ID）、素材信息（图片信息、视频ID、视频URL）和扩展数据（购买类型、SPC模式、创作者模式）等维度数据。数据按创意ID、日期分区和广
- 分区：`p_date`、`ad_version`；latest=`p_date=20260725/ad_version=1`。
- Common dataset 下游：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)、[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)、[TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)。
- 同模型关联表：[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)、[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_oversear_material_ref`、`ad_dim.dim_overseas_ttcdm_tiktok_item_utc0`、`ad_ods.ods_ad_galaxy_ad_material_utc0`、`ad_ods.ods_ad_galaxy_creative_utc0`、`ad_ods.ods_db_ad_galaxy_ad_utc0`。

### ad_dim.dim_overseas_creative_product_relation_utc0

- 描述： 此版本为Product Level版本，已停止维护，新版本产品定义（Product Tag）参考https://bytedance.sg.larkoffice.com/docx/Kjk4dwrKEoZ8SWxjJk9llrrbgHf
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)。
- 同模型关联表：[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)、[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_inventory_type_placement_relation_utc0`、`ad_dim.dim_overseas_overture_creative_product_relation_utc0`。

### ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0

- 描述：海外电商DPA商品库维度表，存储商品库的基础属性信息，包括商品库ID、名称、所属组织或广告主、目标国家、货币、状态、行业类型、创建修改时间、Mars发布状态、冷热库等级、0VV标识、支持国家列表、黑盒类型和可见性状态等维度数据。通过关联组织维度表、广告主维度表、商品库-广告主关系表等多张上游表，整合商品库的完整属性信息，并过滤掉测试账户建立的商品库数据。
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)。
- 同模型关联表：[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_advertiser`、`ad_dim.dim_overseas_ecom_catalog_advertiser_realtion_df_utc0`、`ad_dim.dim_overseas_ecom_dpa_invalid_advertiser_static`、`ad_dim.dim_overseas_organization_utc0`、`ad_dim.dim_overseas_pub_country_code_relation_utc0`、`ad_ods.ods_overseas_catalog_feature_utc0`、`ad_ods.ods_overseas_db_bm_data_org_asset_relationship_utc0`、`ad_ods.ods_overseas_dpa_product_library_dict_utc0`。

### ad_dim.dim_overseas_inventory_type

- 描述：ad_dim.dim_overseas_inventory_type 是 DIM 层表，作为 TTSA Delivery Debug by Ad Group 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)。
- 同模型关联表：[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_ods.ods_file_overseas_inventory_type_ad_product_position_mapping`、`ad_ods.ods_overseas_db_adstyle_api_app_info_utc0`、`ad_ods.ods_overseas_db_adstyle_api_inventory_type_group_utc0`、`ad_ods.ods_overseas_db_adstyle_api_rit_utc0`。

### ad_dim.dim_overseas_pub_app

- 描述：ad_dim.dim_overseas_pub_app 是 DIM 层表，作为 TTSA Intent Ad Stats (Only Search)_SG、TTSA Delivery Debug by Ad Group 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)、[TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)。
- 同模型关联表：[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_ods.ods_file_overseas_pub_app_interior_media_mapping`、`ad_ods.ods_overseas_db_adstyle_api_app_info_utc0`。

### ad_dim.dim_overseas_pub_country_code_relation_utc0

- 描述：海外投放国家和投放大区映射关系维度表，基于ISO 3166标准的国家代码与广告投放区域、子区域的映射关系，包含国家代码、国家名称（中英文）、广告区域ID和名称（中英文）、广告子区域ID和名称（中英文）等字段
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)。
- 同模型关联表：[ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_ods.ods_larksheet_overseas_country_timezone_relation_df_utc0`、`ad_ods.ods_larksheet_overseas_pub_country_code_relation_utc0`。

### ad_dim.dim_overseas_vertical_advertiser_utc0

- 描述：ad_dim.dim_overseas_vertical_advertiser_utc0 是 DIM 层表，作为 TTSA Intent Ad Stats (Only Search)_SG 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)。
- 同模型关联表：[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_advertiser`、`ad_ods.ods_overseas_vertical_segment_utc0`。

### ad_dim.dim_search_ad_info_df_utc0

- 描述：搜索广告Ad维度表
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)、[TTSA Delivery Debug by Ad Group](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md)。
- 同模型关联表：[ad_aio.dws_search_addebug_id_funnel_stats_hourly](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)、[ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_adengine_ad_analytics_brief_df_utc0`、`ad_dim.dim_adengine_advertiser_analytics_brief_df_utc0`、`ad_dim.dim_adengine_campaign_analytics_brief_df_utc0`、`ad_dim.dim_crm_cdl_account_df_utc0`、`ad_dim.dim_crm_cdl_advertiser_df_utc0`、`ad_dim.dim_overseas_account_vertical_tag_alignment_df_utc0`、`ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0`、`ad_dim.dim_overseas_overture_creative_product_relation_brief_df_utc0`、`ad_dim.dim_overseas_overture_creative_product_tag_brief_df_utc0`、`ad_dim.dim_overseas_pub_exchange_rate`、`ad_dim.dim_pub_enumeration_value_df_utc0`、`ad_dim.dim_se_focused_account_df_utc0`、`dm_crm_va.dim_crm_gcrm_account_utc0`。

### ad_dm.dm_metric_overseas_search_pv_daily_utc0

- 描述：ad_dm.dm_metric_overseas_search_pv_daily_utc0 是 DM 层表，作为 Search Core Metrics(by country) 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`p_date`、`date`；latest=`p_date=20260725`。
- Common dataset 下游：[Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)。
- 同模型关联表：[ad_dim.dim_overseas_pub_country_code_relation_utc0](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dwa.dwa_overseas_search_pv_daily_utc0`。

### ad_dm.dm_overseas_advertiser_department_salesman_utc0

- 描述：ad_dm.dm_overseas_advertiser_department_salesman_utc0 是 DM 层表，作为 search_adengine_stats_sg 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)。
- 同模型关联表：[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_audit_data.traffic_arbitrage_adv_daily_raw`、`ad_dim.dim_crm_advertiser_extend_utc0`、`ad_dim.dim_crm_cdl_advertiser_df_utc0`、`ad_dim.dim_crm_gcrm_advertiser_account_sales_ext_utc0`、`ad_dim.dim_overseas_advertiser`、`ad_dim.dim_overseas_advertiser_salesman_relation_utc0`、`ad_dim.dim_overseas_advertiser_salesteam_relation_utc0`、`ad_dim.dim_overseas_brand_advertiser_extend_utc0`、`ad_dim.dim_overseas_crm_customer`、`ad_dim.dim_overseas_pub_exchange_rate`、`ad_dim.dim_overseas_self_serve_advertiser_utc0`、`ad_dim.dim_overseas_shopify_advertiser_utc0`、`ad_dim.dim_overseas_vertical_advertiser_utc0`、`ad_dim.dim_se_focused_account_df_utc0`、`ad_dwa.dwa_overseas_overture_advertiser_full_utc0`、`dm_crm_va.dim_crm_gcrm_account_utc0`、`ttms.dim_account_advertiser_relation_utc0`、`ttms.dim_cockpit_account_brand_utc0`。

### ad_dm.dm_overseas_search_adengine_stats_utc0_daily

- 描述：ad_dm.dm_overseas_search_adengine_stats_utc0_daily 是 DM 层表，作为 search_adengine_stats_sg 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)。
- 同模型关联表：[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_overseas_search_placement_rit_df_utc0`、`ad_dim.dim_overseas_vertical_advertiser_utc0`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily`。

### ad_dm.dm_search_delivery_model_diff_dataset_di_utc0

- 描述：model diff数据
- 分区：`p_date`、`zone`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md)。
- 同模型关联表：[ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dm.dm_search_delivery_adengine_stats_di_utc0`。

### ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0

- 描述：搜索电商意图流量表
- 分区：`p_date`、`zone`；latest=`p_date=20260724/zone=us`。
- Common dataset 下游：[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)。
- 同模型关联表：[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0`、`ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0`。

### ad_dm.dm_search_traffic_intent_metrics_di_utc0

- 描述：Intent 意图流量数据
- 分区：`p_date`、`zone`；latest=`p_date=20260724/zone=row`。
- Common dataset 下游：[Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md)。
- 同模型关联表：[ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dwa.dwa_search_traffic_ad_metrics_di_utc0`、`ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0`。

### ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0

- 描述：流量行业意图指标数据
- 分区：`p_date`、`zone`；latest=`p_date=20260725/zone=eu`。
- Common dataset 下游：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)。
- 同模型关联表：[ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：未核到。

### ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0

- 描述：搜索广告查询投放数据日级统计表，包含搜索query维度的广告投放效果指标，涵盖创意、广告、广告系列、广告主、查询内容、国家、应用等多维度信息，聚合展示发送、展示、点击、转化等核心指标数据，并关联广告属性、创意信息和应用流量投放等维度数据
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)。
- 同模型关联表：[ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)、[ad_dwa.dwa_search_traffic_query_accumulate_df_utc0](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dwd.dwd_search_delivery_query_ad_stats_hi_utc0`。

### ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0

- 描述：该表为广告组级别的搜索闭环广告ROI2健康度标签天级表，基于ad_dm.dm_overseas_shop_m10n_overture_1d表筛选shop_automation_type=2的ROI2广告组数据，聚合计算TikTok和Toko平台的广告消耗、转化、GMV等核心指标，包含1天和3天窗口期的搜索、Feed、Normal等多种流量类型和广告类型的细分
- 分区：`p_date`；latest=`p_date=20260725`。
- Common dataset 下游：[TTSA Model Diff V3_SG](/wiki/search/datasets/ttsa-model-diff-v3-sg.md)。
- 同模型关联表：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_inventory_type`、`ad_dm.dm_overseas_shop_m10n_overture_1d`、`ad_dm.dm_search_shop_roi2_stats_di_utc0`、`ad_search.roi2_price_discount_cost_hourly`。

### ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view

- 描述：ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view 是 DWA 层表，作为 Search Ecom Intent Traffic Dataset(Global,UTC0) 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`zone`、`p_date`；latest=`unknown`。
- Common dataset 下游：[Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md)。
- 同模型关联表：[ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dwa.dwa_search_traffic_ad_stats_di_utc0`。

### ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view

- 描述：ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view 是 DWA 层表，作为 Search Intent Dataset New SG 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`zone`、`p_date`；latest=`unknown`。
- Common dataset 下游：[Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md)。
- 同模型关联表：[ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dwa.dwa_search_traffic_ad_stats_di_utc0`。

### ad_dwa.dwa_search_traffic_ad_stats_di_utc0

- 描述：搜索广告流量统计天级表，包含广告维度（如广告ID、广告组ID、广告活动ID、广告主ID、国家代码、应用代码等）、广告位置（如实际推广位置、广告组内位置等）、广告类型（如投放类型、定价类型、广告形式等）、搜索意图（如品牌意图、体验意图、搜索类别等）、统计指标（如请求次数、展示次数、点击次数、转化次数、GMV等）以及区域（按非美、美、全球分区）和日期维度的数据
- 分区：`p_date`、`zone`；latest=`p_date=20260725/zone=us`。
- Common dataset 下游：[TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md)。
- 同模型关联表：[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dwa.dwa_search_traffic_query_info_di_utc0`、`ad_dwd.dwd_search_traffic_ad_stats_di_utc0`。

### ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view

- 描述：该表为ad_dwa库下的视图dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view，归属Global Monetization产品技术部-变现数据-数据解决方案数仓与实验团队，表负责人为xiangfeng.2025；为UTC0时区的日级分区视图，分区字段为p_date，格式为yyyyMMdd的字符串类
- 分区：`zone`、`p_date`；latest=`unknown`。
- Common dataset 下游：[TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md)。
- 同模型关联表：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dwa.dwa_search_traffic_ad_stats_di_utc0`。

### ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0

- 描述：电商侧流量聚合数据
- 分区：`p_date`、`zone`；latest=`p_date=20260725/zone=us`。
- Common dataset 下游：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)。
- 同模型关联表：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_search_session_info_di_utc0`、`ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0`、`ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`。

### ad_dwa.dwa_search_traffic_metrics_di_utc0

- 描述：非中商业化搜索广告流量与指标统计天级表，包含搜索标签、新来源、国家、广告位置、nlp意图标签等维度的PV、展示、点击、转化、成本等核心指标，按日期和区域分区存储
- 分区：`p_date`、`zone`；latest=`p_date=20260725/zone=us`。
- Common dataset 下游：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)。
- 同模型关联表：[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dim.dim_overseas_ad`、`ad_dim.dim_search_session_info_di_utc0`、`ad_dwa.dwa_search_session_ad_profile_di_utc0`、`ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`、`ad_dwi.dwi_overseas_search_adengine_request_log_hourly`。

### ad_dwa.dwa_search_traffic_query_accumulate_df_utc0

- 描述：搜索query维度的分类标签累积表，存储query的多级分类标签、行业意图识别和变现价值评估信息，包括电商、旅游、娱乐、游戏、汽车等行业的意图分类和标签，以及变现价值和高价值标识，通过FULL OUTER JOIN方式将历史累积数据与当日新增数据进行合并更新，仅保留有标签信息的query数据以保证数据量级可控
- 分区：`p_date`；latest=`p_date=20260724`。
- Common dataset 下游：[TTSA Ads Query Analysis Dataset(Global ,UTC0)](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md)。
- 同模型关联表：[ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)、[ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`。

### ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0

- 描述：该表为ad_dwa库下的数仓应用层表，归属非中商业化业务线，表负责人为gezhipeng，别名是搜索每天增量query数据（Global，UTC0），存储全球范围UTC0时区的搜索查询日度增量统计数据。表采用双分区键存储，p_date为日期分区，格式为yyyyMMdd，从任务参数获取当日值写入；zone为区域分区，枚举值为row（非美国）、eu（欧洲）、us
- 分区：`p_date`、`zone`；latest=`p_date=20260724/zone=us`。
- Common dataset 下游：[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)。
- 同模型关联表：[ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)、[brand_ads.ttsa_query_category_industry_cls_result](/wiki/search/tables/ttsa-query-category-industry-cls-result.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：`ad_dwa.dwa_search_traffic_query_info_di_utc0`、`ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0`、`ad_dwd.dwd_overseas_search_pv_detail_daily_utc0`、`dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`。

### brand_ads.ttsa_query_category_industry_cls_result

- 描述：brand_ads.ttsa_query_category_industry_cls_result 是 other 层表，作为 TTSA Daily Query Dataset(Global,UTC0) 的模型来源表；本页仅沉淀平台 metadata、分区和 dataset 消费关系。
- 分区：`date`；latest=`date=20260724`。
- Common dataset 下游：[TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)。
- 同模型关联表：[ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md)、[ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)。
- SQL 直接读表（从 Dorado task query 粗解析）：未核到。
