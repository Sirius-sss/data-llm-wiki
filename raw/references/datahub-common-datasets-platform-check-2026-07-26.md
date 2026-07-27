# DataHub Common Datasets Platform Check

- Source portal: https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2449&dataset-query-id=719833878
- Pillar: Search Ads / Common
- Check date: 2026-07-26
- Region: Aeolus SG
- App: TTMP Search Ads (801258)
- Scope: only read DataHub page state and Aeolus dataset metadata. No online state was modified.

## Commands / Evidence

```bash
bytedcli --json aeolus list-authorized -r sg --type data_set --limit 1000
bytedcli --json aeolus dataset-fields -r sg <dataset_id>
bytedcli --json aeolus dataset-model-info -r sg --app-id 801258 --dataset-id <dataset_id>
```

## Common Node Mapping

| DataHub node | DataHub display | Aeolus dataset | Owner | Fields | Real backing tables | Whitepaper |
|---:|---|---|---|---:|---|---|
| 2439 | [Search Core Metrics(by country)](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2439) | [Search Core Metrics(by country)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1291871?appId=801258&belong=1) / `1291871` | `gezhipeng` | 25 dimensions / 42 metrics | `ad_dim.dim_overseas_pub_country_code_relation_utc0`, `ad_dm.dm_metric_overseas_search_pv_daily_utc0` | 未核到 |
| 2440 | [Search Adengine Stats](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2440) | [search_adengine_stats_sg](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1281437?appId=801258&belong=1) / `1281437` | `gezhipeng` | 209 dimensions / 193 metrics | `ad_dm.dm_overseas_search_adengine_stats_utc0_daily`, `ad_dim.dim_overseas_ad`, `ad_dim.dim_overseas_campaign`, `ad_dim.dim_overseas_creative`, `ad_dim.dim_overseas_creative_product_relation_utc0`, `ad_dm.dm_overseas_advertiser_department_salesman_utc0` | 未核到 |
| 2441 | [Search Intent Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2441) | [Search Intent Dataset New SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1284482?appId=801258&belong=1) / `1284482` | `gezhipeng` | 52 dimensions / 876 metrics | `ad_dm.dm_search_traffic_intent_metrics_di_utc0`, `ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view` | [link](https://bytedance.larkoffice.com/wiki/Wuf7wuXorivwzwksitNcx2GrnMd) |
| 2442 | [Search Ecom Intent Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2442) | [Search Ecom Intent Traffic Dataset(Global,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292417?appId=801258&belong=1) / `1292417` | `gezhipeng` | 45 dimensions / 883 metrics | `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0`, `ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view` | 未核到 |
| 2443 | [Search Traffic Metrics(Inner &Out Flow)](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2443) | [Search Ads Traffic Metrics](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1276137?appId=801258&belong=1) / `1276137` | `liuhaotian.leeyx` | 27 dimensions / 607 metrics | `ad_dwa.dwa_search_traffic_metrics_di_utc0`, `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` | 未核到 |
| 2444 | [Search Intent  Ads Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2444) | [TTSA Intent Ad Stats (Only Search)_SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1275749?appId=801258&belong=1) / `1275749` | `liuhaotian.leeyx` | 60 dimensions / 24 metrics | `ad_dim.dim_overseas_creative`, `ad_dim.dim_overseas_vertical_advertiser_utc0`, `ad_dwa.dwa_search_traffic_ad_stats_di_utc0`, `ad_dim.dim_overseas_pub_app`, `ad_dim.dim_search_ad_info_df_utc0` | 未核到 |
| 2445 | [Search Model DIff](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2445) | [TTSA Model Diff V3_SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1280608?appId=801258&belong=1) / `1280608` | `gezhipeng` | 324 dimensions / 252 metrics | `ad_dm.dm_search_delivery_model_diff_dataset_di_utc0`, `ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0` | [link](https://bytedance.larkoffice.com/wiki/ZbiCwCuOqiAGKLk6CN2ce3v6nsf) |
| 2446 | [Search Ads&Organic Query](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2446) | [TTSA Daily Query Dataset(Global,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1252739?appId=801258&belong=1) / `1252739` | `gezhipeng` | 50 dimensions / 173 metrics | `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`, `ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0`, `brand_ads.ttsa_query_category_industry_cls_result` | [link](https://bytedance.larkoffice.com/wiki/D1EVwSmqSi7v5NkNGfLcYK0Dn6d) |
| 2447 | [Search Delivery Funnel](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2447) | [TTSA Delivery Debug by Ad Group](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1283761?appId=801258&belong=1) / `1283761` | `liuhaotian.leeyx` | 45 dimensions / 22 metrics | `ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0`, `ad_aio.dws_search_addebug_id_funnel_stats_hourly`, `ad_dim.dim_overseas_pub_app`, `ad_dim.dim_search_ad_info_df_utc0`, `ad_dim.dim_overseas_creative`, `ad_dim.dim_overseas_inventory_type` | 未核到 |
| 2448 | [TTSA Ads Query  Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2448) | [TTSA Ads Query Analysis Dataset(Global ,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1227772?appId=801258&belong=1) / `1227772` | `gezhipeng` | 106 dimensions / 14 metrics | `ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0`, `ad_dwa.dwa_search_traffic_query_accumulate_df_utc0`, `ad_dim.dim_crm_cdl_advertiser_df_utc0` | [link](https://bytedance.larkoffice.com/wiki/KdO4wRliyigCrVkUT2hcVJNtnND) |
| 2449 | [TTSA Vertical Traffic Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2449) | [TTSA Vertical Traffic Dataset( Global ,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1) / `1274164` | `gezhipeng` | 88 dimensions / 362 metrics | `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0`, `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view` | 未核到 |

## Dataset Summaries

### Search Core Metrics(by country)

- DataHub display: Search Core Metrics(by country)
- Dataset ID: `1291871`; App ID: `801258`; Owner: `gezhipeng`
- Description: Search ads Core Metrics (pv ,pvr ,asn,revenue etc) split by country /search tab/search new source
- Model type: single SQL / table node
- Source nodes: node1(sql): `ad_dim.dim_overseas_pub_country_code_relation_utc0`、`ad_dm.dm_metric_overseas_search_pv_daily_utc0`
- Join keys: 未核到
- Required filters / partitions: `ad_dim.dim_overseas_pub_country_code_relation_utc0:p_date=${date}; ad_dm.dm_metric_overseas_search_pv_daily_utc0:p_date=${date}`
- Top dimensions: `p_date`、`app_code( String)`、`Search Channel`、`Region`、`Search Tag`、`week`、`Monday`、`StartOfMonth`、`StartOfNext2Month`、`StartOfNextMonth`、`days_of_bimonth`、`search_available_country`
- Top metrics: `Search PV`、`Ad Show PV`、`Realizable PV`、`PVR`、`Active Search Pen%`、`ssr`、`[废弃]is_realizable_search_pv`、`dollar_revenue`、`dollar_revenue_daily`、`[废弃]adv_value`、`pvr`、`ctr2`

### search_adengine_stats_sg

- DataHub display: Search Adengine Stats
- Dataset ID: `1281437`; App ID: `801258`; Owner: `gezhipeng`
- Description: 搜索投放分析数据集
- Model type: single SQL / table node
- Source nodes: node1(sql): `ad_dm.dm_overseas_search_adengine_stats_utc0_daily`、`ad_dim.dim_overseas_ad`、`ad_dim.dim_overseas_campaign`、`ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_creative_product_relation_utc0`、`ad_dm.dm_overseas_advertiser_department_salesman_utc0`
- Join keys: 未核到
- Required filters / partitions: `ad_dim.dim_overseas_ad:p_date=${date}; ad_dim.dim_overseas_campaign:p_date=${date}; ad_dim.dim_overseas_creative:p_date=${date}; ad_dim.dim_overseas_creative:ad_version=0,1; ad_dim.dim_overseas_creative_product_relation_utc0:p_date=${date}; ad_dm.dm_overseas_advertiser_department_salesman_utc0:p_date=${date}; ad_dm.dm_overseas_search_adengine_stats_utc0_daily:p_date=${date}`
- Top dimensions: `p_date`、`is_toggle`、`vertical_group`、`vertical_name`、`sub_vertical_name`、`advertiser_timezone_stat_time`、`creative_id`、`ad_id`、`ad_name`、`ad_create_time`、`advertiser_id`、`advertiser_name`
- Top metrics: `【废弃】advertiser_value`、`convert_bid`、`convert_rank_bid`、`roas_bid`、`1h_delay_convert_count`、`4h_delay_convert_count`、`24h_delay_convert_count`、`72h_delay_convert_count`、`send_count`、`show_count`、`click_count`、`convert_count`

### Search Intent Dataset New SG

- DataHub display: Search Intent Analysis
- Dataset ID: `1284482`; App ID: `801258`; Owner: `gezhipeng`
- Description: DataHub Common 节点「Search Intent Analysis」对应的 Aeolus dataset，字段覆盖 52 个维度和 876 个指标。
- Model type: joined sources / hybrid model
- Source nodes: node1(sql): `ad_dm.dm_search_traffic_intent_metrics_di_utc0`；node2(table): `ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view`
- Join keys: `p_date = p_date`、`country_code = country_code`、`search_tab = search_tab`、`label_level1 = label_level1`、`app_code = app_code`、`label_level2 = label_level2`、`label_level3 = label_level3`、`ecom_intent_cate = ecom_intent_cate`、`has_brand_intent = has_brand_intent`、`lvl1_cate_name = lvl1_cate_name`、`is_local_service_poi_strong_intent = is_local_service_poi_strong_intent`、`is_active_search = is_active_search`；另有 4 个见 raw JSON
- Required filters / partitions: 未核到
- Top dimensions: `p_date`、`Data Center`、`search_tab[stats]`、`country_code[stats]`、`app_code[stats]`、`label_level1[stats]`、`has_brand_intent[stats]`、`lvl1_cate_name[stats]`、`lvl2_cate_name[stats]`、`lvl3_cate_name[stats]`、`is_local_service_poi_strong_intent[stats]`、`ecom_intent_cate[stats]`
- Top metrics: `shop_ads_show_valid_pv`、`2_2_double_goods_collect_show_pv`、`2_2_double_goods_collect_ad_show_num_without_pseudo_ads`、`2.2-Row PAC Ad Show PV`、`2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads`、`2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads`、`2_2_double_goods_collect_show_num`、`2_and_2_2_double_goods_collect_show_pv`、`2_and_2_2_double_goods_collect_show_num`、`2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads`、`2_and_2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads`、`2_and_2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads`

### Search Ecom Intent Traffic Dataset(Global,UTC0)

- DataHub display: Search Ecom Intent Analysis
- Dataset ID: `1292417`; App ID: `801258`; Owner: `gezhipeng`
- Description: DataHub Common 节点「Search Ecom Intent Analysis」对应的 Aeolus dataset，字段覆盖 45 个维度和 883 个指标。
- Model type: joined sources / hybrid model
- Source nodes: node1(sql): `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0`；node2(table): `ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view`
- Join keys: `country_code = country_code`、`search_new_source = search_new_source`、`search_tab = search_tab`、`zone = zone`、`app_code = app_code`、`is_active_search = is_active_search`、`ecom_intent_cate = ecom_intent_cate`、`has_brand_intent = has_brand_intent`、`p_date = p_date`
- Required filters / partitions: 未核到
- Top dimensions: `p_date`、`Has Ecom Intent`、`Search Channel`、`Region`、`Search Tag`、`Country Code`、`search_tab`、`Is Active Search`、`app_code`、`Ecom Intent Category`、`Has Brand Intent`、`lvl1_cate_name`
- Top metrics: `First Position PVR Outer Flow`、`First Position PVR Inner Flow`、`First Positino Non-Shop Ad Show PV Outer Flow`、`First Positino Non-Shop Ad Show PV Inner Flow`、`Top4 Positions Shop PVR Outer Flow`、`Top4 Positions Shop PVR Inner Flow`、`First Position Non-Shop PVR Outer Flow`、`First Position Non-Shop PVR Inner Flow`、`First Position PVR (Excluding Pseudo Ads) Outer Flow`、`First Position PVR (Excluding Pseudo Ads) Inner Flow`、`Top4 Positions PVR Outer Flow`、`Top4 Positions PVR Inner Flow`

### Search Ads Traffic Metrics

- DataHub display: Search Traffic Metrics(Inner &Out Flow)
- Dataset ID: `1276137`; App ID: `801258`; Owner: `liuhaotian.leeyx`
- Description: DataHub Common 节点「Search Traffic Metrics(Inner &Out Flow)」对应的 Aeolus dataset，字段覆盖 27 个维度和 607 个指标。
- Model type: joined sources / hybrid model
- Source nodes: node1(table): `ad_dwa.dwa_search_traffic_metrics_di_utc0`；node2(table): `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`
- Join keys: `p_date = p_date`、`search_new_source = case when app_id[dwa_search_traffic_ecom_metrics_di_utc0] in(573733,921108) then coalesce(search_new_source[dwa_search_traffic_ecom_metrics_di_utc0],'') else search_new_source[dwa_search_traffic_ecom_metrics_di_utc0] end`、`zone = zone`、`country_code = country_code`、`case when app_idin (573733,921108) then'toko_mall' else search_tab end = case when app_id[dwa_search_traffic_ecom_metrics_di_utc0]in (573733,921108) then'toko_mall' else search_tab[dwa_search_traffic_ecom_metrics_di_utc0] end`、`app_id = app_id`、`is_standalone_toko = is_standalone_toko`
- Required filters / partitions: `sg//ad_dwa//dwa_search_traffic_metrics_di_utc0.p_date = ${date}`、`sg//ad_dwa//dwa_search_traffic_ecom_metrics_di_utc0.p_date = ${date}`
- Top dimensions: `p_date`、`COUNTRY_CODE`、`is_active_search`、`Region`、`is_inner(必选)`、`If Monetize`、`Search Tab`、`Search Channel`、`Country Code`、`p_date_traffic`、`zone`、`search_tab`
- Top metrics: `Outer Search PV`、`Inner Search PV`、`Dollar Cost`、`Outer Ad Show PV`、`Adload(去重)`、`PVR`、`inner_cost_penetration`、`Search CPM1`、`CPM2`、`ASN(未去重)`、`IPPV(去重)`、`Inner PVR`

### TTSA Intent Ad Stats (Only Search)_SG

- DataHub display: Search Intent  Ads Analysis
- Dataset ID: `1275749`; App ID: `801258`; Owner: `liuhaotian.leeyx`
- Description: DataHub Common 节点「Search Intent  Ads Analysis」对应的 Aeolus dataset，字段覆盖 60 个维度和 24 个指标。
- Model type: single SQL / table node
- Source nodes: node1(sql): `ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_vertical_advertiser_utc0`、`ad_dwa.dwa_search_traffic_ad_stats_di_utc0`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`
- Join keys: 未核到
- Required filters / partitions: `ad_dim.dim_overseas_creative:p_date=${date}; ad_dim.dim_overseas_creative:ad_version=0,1; ad_dim.dim_overseas_pub_app:p_date=${date}; ad_dim.dim_overseas_vertical_advertiser_utc0:p_date=${date}; ad_dim.dim_search_ad_info_df_utc0:p_date=${date}; ad_dwa.dwa_search_traffic_ad_stats_di_utc0:p_date=${date}; ad_dwa.dwa_search_traffic_ad_stats_di_utc0:zone=${dynamic}`
- Top dimensions: `p_date`、`Format Type`、`Search Channel`、`Region`、`Has Ecom Intent`、`Search Tab`、`search_new_source`、`creative_id`、`ad_id`、`campaign_id`、`advertiser_id`、`Country Code`
- Top metrics: `SSR`、`Dollar Cost`、`General Search Revenue`、`General Revenue Penetration`、`Dollar Revenue`、`CTR`、`CVR`、`CPM2`、`direct_GPM`、`dollar_cost`、`bpm_dollar_cost`、`bpm_dollar_grant_cost`

### TTSA Model Diff V3_SG

- DataHub display: Search Model DIff
- Dataset ID: `1280608`; App ID: `801258`; Owner: `gezhipeng`
- Description: DataHub Common 节点「Search Model DIff」对应的 Aeolus dataset，字段覆盖 324 个维度和 252 个指标。
- Model type: joined sources / hybrid model
- Source nodes: node1(table): `ad_dm.dm_search_delivery_model_diff_dataset_di_utc0`；node2(table): `ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0`
- Join keys: `campaign_id = campaign_id`、`p_date = p_date`
- Required filters / partitions: `sg//ad_dm//dm_search_delivery_model_diff_dataset_di_utc0.p_date = ${date}`、`sg//ad_dwa//dwa_search_shop_ads_roi2_health_tag_di_utc0.p_date = ${date}`
- Top dimensions: `p_date`、`5s6h_vta_convert_count_1d_adid`、`5s6h_vta_convert_count_7d_adid`、`5s6h_vta_convert_count_1d_advid`、`5s6h_vta_convert_count_7d_advid`、`5s6h_vta_convert_count_1d_accid`、`5s6h_vta_convert_count_7d_accid`、`l1_vertical_tag`、`l2_vertical_tag`、`l3_vertical_tag`、`l4_vertical_tag`、`l1_product_tag`
- Top metrics: `5s6h_vta_convert_count_1d`、`click_count`、`5s6h_vta_convert_count_7d`、`search_prime_ecpm_1d`、`reporting_convert_count_1d`、`show_search_prime_ecpm_1d`、`app_code`、`Shop Ads GMV`、`total_onsite_shopping_value_usd`、`Shop Direct Ads GMV`、`direct_onsite_shopping_value_usd`、`total_shopping_value_usd`

### TTSA Daily Query Dataset(Global,UTC0)

- DataHub display: Search Ads&Organic Query
- Dataset ID: `1252739`; App ID: `801258`; Owner: `gezhipeng`
- Description: Including orgaic search query and ads query
- Model type: joined sources / hybrid model
- Source nodes: node1(sql): `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`；node2(sql): `ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0`；node3(sql): `brand_ads.ttsa_query_category_industry_cls_result`
- Join keys: `query = brand_query`、`country_code = query_country`、`query = category_term_query`、`p_date = p_date`
- Required filters / partitions: 未核到
- Top dimensions: `p_date`、`query`、`search_tab`、`is_active_search`、`country_code`、`zone`、`brand_query`、`query_country`、`is_brand`、`is_offensive`、`brand_name`、`parent_brand_name`
- Top metrics: `Shop ads PVR`、`Shop ads PVR(ex pseudo)`、`First Position Shop ads PVR(ex pseudo)`、`Top4 Shop ads PVR`、`Top4 Shop ads PVR(ex pseudo)`、`search_pv`、`ad_request_pv`、`show_valid_pv`、`bpm_dollar_cost`、`bpm_dollar_grant_cost`、`send_count`、`show_count`

### TTSA Delivery Debug by Ad Group

- DataHub display: Search Delivery Funnel
- Dataset ID: `1283761`; App ID: `801258`; Owner: `liuhaotian.leeyx`
- Description: DataHub Common 节点「Search Delivery Funnel」对应的 Aeolus dataset，字段覆盖 45 个维度和 22 个指标。
- Model type: single SQL / table node
- Source nodes: node1(sql): `ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0`、`ad_aio.dws_search_addebug_id_funnel_stats_hourly`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_inventory_type`
- Join keys: 未核到
- Required filters / partitions: `ad_aio.dws_search_addebug_id_funnel_stats_hourly:date=${date}; ad_aio.dws_search_addebug_id_funnel_stats_hourly:hour=${hour}; ad_dim.dim_overseas_creative:p_date=${date}; ad_dim.dim_overseas_creative:ad_version=0,1; ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0:p_date=${date}; ad_dim.dim_overseas_inventory_type:p_date=${date}; ad_dim.dim_overseas_pub_app:p_date=${date}; ad_dim.dim_search_ad_info_df_utc0:p_date=${date}`
- Top dimensions: `p_date`、`advertiser_id`、`ad_id`、`country_code`、`rit`、`campaign_objective_type`、`external_type`、`system_origin`、`optimize_goal`、`first_industry_name_zh`、`second_industry_name_zh`、`search_delivery_type`
- Top metrics: `target_ad_request_count`、`after_target_ad_request_count`、`after_sati_count`、`after_risk_control_count`、`after_freq_control_count`、`after_creative_count`、`after_flow_control_count`、`after_targeting_count`、`before_cypher_count`、`after_cypher_count`、`after_relevance_threshold_count`、`after_ecpm_threshold_count`

### TTSA Ads Query Analysis Dataset(Global ,UTC0)

- DataHub display: TTSA Ads Query  Analysis
- Dataset ID: `1227772`; App ID: `801258`; Owner: `gezhipeng`
- Description: DataHub Common 节点「TTSA Ads Query  Analysis」对应的 Aeolus dataset，字段覆盖 106 个维度和 14 个指标。
- Model type: joined sources / hybrid model
- Source nodes: node1(sql): `ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0`；node2(sql): `ad_dwa.dwa_search_traffic_query_accumulate_df_utc0`；node3(table): `ad_dim.dim_crm_cdl_advertiser_df_utc0`
- Join keys: `lower_query = dim_query`、`advertiser_id = advertiser_id`
- Required filters / partitions: `sg//ad_dim//dim_crm_cdl_advertiser_df_utc0.p_date = ${date}`
- Top dimensions: `p_date[dim_crm_cdl_advertiser_df_utc0]`、`ad_id`、`campaign_id`、`advertiser_id`、`query`、`country_code`、`app_code`、`rit`、`search_tab`、`search_new_source`、`search_keyword`、`search_keyword_match_type`
- Top metrics: `send_count`、`show_count`、`click_count`、`convert_count`、`bpm_dollar_cost`、`bpm_dollar_grant_cost`、`Bpm Dollar Cost`、`Bpm Dollar Grant Cost`、`Dollar Revenue`、`gcrm_account_id[dim_crm_cdl_advertiser_df_utc0]`、`advertiser_id[dim_crm_cdl_advertiser_df_utc0]`、`CPM2`

### TTSA Vertical Traffic Dataset( Global ,UTC0)

- DataHub display: TTSA Vertical Traffic Analysis
- Dataset ID: `1274164`; App ID: `801258`; Owner: `gezhipeng`
- Description: DataHub Common 节点「TTSA Vertical Traffic Analysis」对应的 Aeolus dataset，字段覆盖 88 个维度和 362 个指标。
- Model type: joined sources / hybrid model
- Source nodes: node1(sql): `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0`；node2(table): `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view`
- Join keys: `country_code = country_code`、`search_tab = search_tab`、`is_active_search = is_active_search`、`label_level1 = label_level1`、`label_level2 = label_level2`、`label_level3 = label_level3`、`ecom_intent_cate = ecom_intent_cate`、`has_brand_intent = has_brand_intent`、`lvl1_cate_name = lvl1_cate_name`、`zone = zone`、`is_high_monetization_value = is_high_monetization_value`、`travel_intent = travel_intent`；另有 14 个见 raw JSON
- Required filters / partitions: 未核到
- Top dimensions: `p_date`、`Region`、`country_code`、`search_tab`、`is_active_search`、`app_code`、`label_level1`、`label_level2`、`label_level3`、`ecom_intent_cate`、`has_brand_intent`、`lvl1_cate_name`
- Top metrics: `dollar_cost`、`bpm_dollar_cost`、`bpm_dollar_credit_cost`、`bpm_dollar_grant_cost`、`bpm_dollar_prepay_cost`、`bpm_dollar_rebate_cost`、`send_count`、`show_count`、`click_count`、`convert_count`、`ads_direct_gmv`、`ads_gmv`
