# Aeolus Field Usage Log Snapshot - 2026-07-26

## 来源

- Source sheet：[https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951)
- Snapshot `p_date`：`2026-07-26`
- Log window：`2026-01-28` 至 `2026-07-26`，滚动 180 天。
- `dataset_field_uv`：使用该字段的 Aeolus 查询用户数，不是业务用户 UV。
- `dataset_field_pv`：字段在 Aeolus 查询日志中的查询 / 使用次数，不是业务流量 PV。

## 覆盖范围

| Dataset ID | Dataset | Rows | Dimensions | Metrics |
| --- | --- | ---: | ---: | ---: |
| `1276137` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | 635 | 26 | 609 |
| `1284482` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | 925 | 50 | 875 |
| `1292417` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | 916 | 41 | 875 |
| `1274164` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | 449 | 87 | 362 |

## 元数据补充

字段角色、表达式、数据类型来自只读 `bytedcli aeolus dataset-fields` 输出；日志 PV/UV 仍以本 snapshot 为准。

| Dataset | Missing / Alias metadata rows | 说明 |
| --- | ---: | --- |
| [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | 2 | missing=0；alias=2 |
| [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | 0 | missing=0；alias=0 |
| [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | 0 | missing=0；alias=0 |
| [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | 1 | missing=1；alias=0 |

## Top Fields by UV

### Search Ads Traffic Metrics / dimension

| Field | PV | UV | Rank | 分类 | 维护类型 |
| --- | ---: | ---: | --- | --- | --- |
| `search_tab` | 43642 | 270 | 1/26 | core | shared_core |
| `country_code` | 24313 | 252 | 2/26 | core | shared_core |
| `Search Channel` | 25519 | 240 | 3/26 | core | shared_core |
| `is_inner(必选)` | 16818 | 205 | 4/26 | other | public_large |
| `Region` | 9700 | 166 | 5/26 | core | shared_core |
| `Country Code` | 4733 | 105 | 6/26 | core | shared_core |
| `p_date_traffic` | 3004 | 96 | 7/26 | other | public_large |
| `Search Tab` | 7936 | 95 | 8/26 | core | shared_core |
| `Country Region` | 6644 | 89 | 9/26 | core | shared_core |
| `search_new_source` | 2241 | 70 | 10/26 | core | shared_core |
| `COUNTRY_CODE` | 2986 | 59 | 11/26 | core | shared_core |
| `app_id[dwa_search_traffic_metrics_di_utc0]` | 1299 | 44 | 12/26 | core | shared_core |
| `zone` | 2838 | 39 | 13/26 | other | public_large |
| `is_active_search` | 1728 | 39 | 14/26 | core | shared_core |
| `app_id` | 2931 | 35 | 15/26 | core | shared_core |
| `App Name` | 434 | 20 | 16/26 | core | shared_core |
| `operation_region` | 1104 | 19 | 17/26 | core | shared_core |
| `is_standalone_toko` | 278 | 5 | 18/26 | core | shared_core |
| `search_new_source[dwa_search_traffic_ecom_metrics_di_utc0]` | 24 | 5 | 19/26 | core | shared_core |
| `If Monetize` | 48 | 4 | 20/26 | core | shared_core |

### Search Ads Traffic Metrics / metric

| Field | PV | UV | Rank | 分类 | 维护类型 |
| --- | ---: | ---: | --- | --- | --- |
| `search_pv` | 33142 | 249 | 1/609 | core | foundation |
| `ecom_content_show_pv` | 32910 | 247 | 2/609 | core | local |
| `inner_search_pv` | 20029 | 225 | 3/609 | core | foundation |
| `show_count` | 20875 | 182 | 4/609 | core | foundation |
| `search_result_show_cnt` | 11019 | 179 | 5/609 | core | foundation |
| `ad_show_pv` | 17385 | 176 | 6/609 | core | foundation |
| `PVR` | 7171 | 170 | 7/609 | core | foundation |
| `Inner Ad Show PV` | 7171 | 170 | 8/609 | core | foundation |
| `dollar_cost` | 11972 | 150 | 9/609 | core | foundation |
| `g_pos_0_ad_show_pv` | 4668 | 150 | 10/609 | core | local |
| `首位PVR` | 4172 | 117 | 11/609 | core | local |
| `pseudo_ads_show_count` | 4632 | 111 | 12/609 | core | local |
| `Adload` | 5873 | 97 | 13/609 | core | foundation |
| `Search PV` | 1741 | 96 | 14/609 | core | foundation |
| `search_result_show_num` | 10725 | 93 | 15/609 | core | local |
| `Outer Ad Show PV` | 5089 | 92 | 16/609 | core | foundation |
| `ASN(未去重)` | 5158 | 90 | 17/609 | core | local |
| `首位PVR(去除promote)` | 1486 | 86 | 18/609 | core | local |
| `g_pos_0_ad_show_pv_without_promote` | 1486 | 86 | 19/609 | core | local |
| `g_pos_0_ad_show_pv_without_pseudo_ads` | 3102 | 83 | 20/609 | core | local |

### Search Intent Dataset New SG / dimension

| Field | PV | UV | Rank | 分类 | 维护类型 |
| --- | ---: | ---: | --- | --- | --- |
| `search_tab` | 15974 | 115 | 1/50 | core | shared_core |
| `Search Channel` | 22025 | 111 | 2/50 | core | shared_core |
| `country_code` | 10570 | 105 | 3/50 | core | shared_core |
| `ecom_intent_cate` | 3348 | 72 | 4/50 | core | shared_core |
| `Region` | 2877 | 58 | 5/50 | core | shared_core |
| `Is Active Search` | 5628 | 36 | 6/50 | core | shared_core |
| `Has Ecom Intent` | 5358 | 36 | 7/50 | core | shared_core |
| `Country Code` | 729 | 27 | 8/50 | core | shared_core |
| `Search Tag` | 256 | 25 | 9/50 | core | shared_core |
| `Ecom Intent Category` | 313 | 18 | 10/50 | core | shared_core |
| `is_local_service_poi_strong_intent` | 263 | 11 | 11/50 | core | shared_core |
| `app_code` | 282 | 10 | 12/50 | core | shared_core |
| `label_level1` | 97 | 10 | 13/50 | core | shared_core |
| `Data Center` | 178 | 8 | 14/50 | other | public_large |
| `lvl1_cate_name` | 233 | 7 | 15/50 | core | shared_core |
| `reporting_tag_l3` | 121 | 6 | 16/50 | core | shared_core |
| `label_level2` | 10 | 6 | 17/50 | core | shared_core |
| `label_level3` | 12 | 5 | 18/50 | core | shared_core |
| `is_experience_intent` | 30 | 3 | 19/50 | core | shared_core |
| `Has Brand Intent` | 29 | 3 | 20/50 | core | shared_core |

### Search Intent Dataset New SG / metric

| Field | PV | UV | Rank | 分类 | 维护类型 |
| --- | ---: | ---: | --- | --- | --- |
| `Search CPM1` | 15458 | 85 | 1/875 | core | foundation |
| `Search PV` | 14080 | 85 | 2/875 | core | foundation |
| `Dollar Revenue` | 1651 | 63 | 3/875 | core | foundation |
| `Outer Flow Search CPM1` | 1467 | 62 | 4/875 | core | local |
| `Inner Flow Search CPM1` | 1465 | 61 | 5/875 | core | local |
| `Shop Ads CPM1` | 489 | 32 | 6/875 | core | foundation |
| `ole_show_valid_pv_without_promote` | 395 | 30 | 7/875 | core | local |
| `Ole PVR(without Promote)` | 257 | 29 | 8/875 | core | local |
| `travel_ent_show_valid_pv_without_promote` | 168 | 27 | 9/875 | core | local |
| `Travel &Ent PVR(without Promote)` | 168 | 27 | 10/875 | core | local |
| `lead_services_show_valid_pv_without_promote` | 168 | 27 | 11/875 | core | local |
| `Lead & Service PVR(without promote)` | 168 | 27 | 12/875 | core | local |
| `app_gaming_show_valid_pv_without_promote` | 168 | 27 | 13/875 | core | local |
| `App Gaming PVR(without promote)` | 168 | 27 | 14/875 | core | local |
| `g_pos_0_shop_ads_show_valid_pv_without_pseudo_ads` | 502 | 25 | 15/875 | core | local |
| `First Position Shop PVR(Exclude Pseudo Ads)` | 502 | 25 | 16/875 | core | local |
| `Shop PVR (Excluding Pseudo Ads)` | 484 | 21 | 17/875 | core | local |
| `all_goods_collect_show_pv` | 210 | 21 | 18/875 | core | local |
| `PAC Ad PVR` | 206 | 21 | 19/875 | core | local |
| `Top6 Positions Shop PVR (Excluding Pseudo Ads)` | 397 | 20 | 20/875 | core | local |

### Search Ecom Intent Traffic Dataset(Global,UTC0) / dimension

| Field | PV | UV | Rank | 分类 | 维护类型 |
| --- | ---: | ---: | --- | --- | --- |
| `search_tab` | 4829 | 37 | 1/41 | core | shared_core |
| `Search Channel` | 7093 | 36 | 2/41 | core | shared_core |
| `country_code` | 2472 | 28 | 3/41 | core | shared_core |
| `ecom_intent_cate` | 1222 | 27 | 4/41 | core | shared_core |
| `Has Ecom Intent` | 858 | 24 | 5/41 | core | shared_core |
| `Region` | 1318 | 23 | 6/41 | core | shared_core |
| `Country Code` | 453 | 15 | 7/41 | core | shared_core |
| `Ecom Intent Category` | 628 | 14 | 8/41 | core | shared_core |
| `Data Center` | 364 | 13 | 9/41 | other | public_large |
| `Is Active Search` | 201 | 10 | 10/41 | core | shared_core |
| `Ad Region` | 181 | 10 | 11/41 | core | shared_core |
| `Search Tag` | 308 | 8 | 12/41 | core | shared_core |
| `if_commerce_country` | 146 | 6 | 13/41 | core | shared_core |
| `search_new_source` | 36 | 5 | 14/41 | core | shared_core |
| `app_code` | 29 | 4 | 15/41 | core | shared_core |
| `reporting_tag_l3` | 17 | 4 | 16/41 | core | shared_core |
| `g_pos_fold` | 26 | 2 | 17/41 | core | shared_core |
| `Has Brand Intent` | 15 | 2 | 18/41 | core | shared_core |
| `lvl1_cate_name[stats]` | 5 | 2 | 19/41 | core | shared_core |
| `shop_monetization_ads_format` | 11 | 1 | 20/41 | core | shared_core |

### Search Ecom Intent Traffic Dataset(Global,UTC0) / metric

| Field | PV | UV | Rank | 分类 | 维护类型 |
| --- | ---: | ---: | --- | --- | --- |
| `Search PV` | 1876 | 35 | 1/875 | core | foundation |
| `bpm_dollar_cost` | 968 | 27 | 2/875 | core | foundation |
| `Shop Ads CTR(Excluding Pseudo Ads)` | 638 | 21 | 3/875 | core | local |
| `Shop Ads Click` | 638 | 21 | 4/875 | core | local |
| `Pseudo Ads Click` | 638 | 21 | 5/875 | core | local |
| `Shop Ads CVR(Excluding Pseudo Ads)` | 637 | 21 | 6/875 | core | local |
| `Shop Ads Conversion` | 637 | 21 | 7/875 | core | local |
| `Pseudo Ads Conversions` | 637 | 21 | 8/875 | core | local |
| `Shop Ads Dollar Revenue (Excluding Pseudo Ads)` | 641 | 20 | 9/875 | core | local |
| `Pseudo Ads Dollar Revenue` | 641 | 20 | 10/875 | core | local |
| `Shop Ads CPM1 (Excluding Pseudo Ads)` | 595 | 20 | 11/875 | core | local |
| `Shop PVR (Excluding Pseudo Ads)` | 668 | 18 | 12/875 | core | local |
| `Shop ASN (Excluding Pseudo Ads)` | 600 | 18 | 13/875 | core | local |
| `Shop Ads CPA(Excluding Pseudo Ads)` | 555 | 17 | 14/875 | core | local |
| `Shop Ads CPM2 (Excluding Pseudo Ads)` | 213 | 15 | 15/875 | core | local |
| `shop_card_ads_dollar_grant_cost` | 979 | 13 | 16/875 | core | local |
| `shop_card_ads_dollar_cost` | 979 | 13 | 17/875 | core | local |
| `Shop Card Ads Revenue` | 618 | 13 | 18/875 | core | local |
| `shop_card_show_pv` | 366 | 13 | 19/875 | core | local |
| `shop_card_normal_loose_gmv` | 366 | 13 | 20/875 | core | local |

### TTSA Vertical Traffic Dataset( Global ,UTC0) / dimension

| Field | PV | UV | Rank | 分类 | 维护类型 |
| --- | ---: | ---: | --- | --- | --- |
| `search_tab` | 51424 | 110 | 1/87 | core | shared_core |
| `travel_intent` | 17520 | 108 | 2/87 | core | shared_core |
| `zone` | 15169 | 108 | 3/87 | other | public_large |
| `auto_intent` | 15941 | 103 | 4/87 | core | shared_core |
| `auto_tag` | 5798 | 94 | 5/87 | core | shared_core |
| `travel_tag` | 6590 | 93 | 6/87 | core | shared_core |
| `is_active_search` | 45844 | 87 | 7/87 | core | shared_core |
| `gaming_intent` | 15078 | 87 | 8/87 | core | shared_core |
| `ent_intent` | 15089 | 82 | 9/87 | core | shared_core |
| `ent_tag` | 4280 | 70 | 10/87 | core | shared_core |
| `gaming_tag` | 4278 | 68 | 11/87 | core | shared_core |
| `travel_intent_fix` | 9183 | 62 | 12/87 | core | shared_core |
| `finserv_intent` | 8632 | 52 | 13/87 | core | shared_core |
| `fintech_intent` | 8490 | 52 | 14/87 | core | shared_core |
| `edu_intent` | 8426 | 46 | 15/87 | core | shared_core |
| `auto_intent_fix` | 6661 | 43 | 16/87 | core | shared_core |
| `ecom_intent_cate` | 4482 | 42 | 17/87 | core | shared_core |
| `Ind_Cate (With Ecom)` | 8286 | 41 | 18/87 | core | shared_core |
| `ent_intent_fix` | 7848 | 36 | 19/87 | core | shared_core |
| `gaming_intent_fix` | 5413 | 36 | 20/87 | core | shared_core |

### TTSA Vertical Traffic Dataset( Global ,UTC0) / metric

| Field | PV | UV | Rank | 分类 | 维护类型 |
| --- | ---: | ---: | --- | --- | --- |
| `search_pv` | 192482 | 122 | 1/362 | core | foundation |
| `bpm_dollar_cost` | 31030 | 68 | 2/362 | core | foundation |
| `Vertical流量标签覆盖PV` | 2146 | 63 | 3/362 | core | local |
| `Vertical流量标签覆盖率` | 2138 | 63 | 4/362 | core | local |
| `lead_auto_bpm_dollar_cost_without_promote` | 12433 | 52 | 5/362 | core | local |
| `Travel_without_promote_CPM1` | 5863 | 52 | 6/362 | core | local |
| `travel_show_without_promote` | 15739 | 51 | 7/362 | core | local |
| `travel_show_valid_pv_without_promote` | 16746 | 50 | 8/362 | core | local |
| `Lead_auto_without_promote_CPM1` | 4252 | 49 | 9/362 | core | local |
| `Travel_without_promote_PVR` | 5686 | 48 | 10/362 | core | local |
| `ent_show_valid_pv_without_promote` | 13409 | 47 | 11/362 | core | local |
| `bpm_dollar_grant_cost` | 7901 | 47 | 12/362 | core | foundation |
| `Ent_without_promote_PVR` | 4485 | 47 | 13/362 | core | local |
| `lead_auto_show_without_promote` | 11206 | 46 | 14/362 | core | local |
| `Search CPM1` | 7201 | 46 | 15/362 | core | foundation |
| `app_gaming_show_valid_pv_without_promote` | 12584 | 45 | 16/362 | core | local |
| `Gaming_without_promote_PVR` | 4224 | 45 | 17/362 | core | local |
| `lead_auto_show_valid_pv_without_promote` | 12895 | 43 | 18/362 | core | local |
| `Lead_auto_without_promote_PVR` | 4409 | 43 | 19/362 | core | local |
| `show_valid_pv` | 15594 | 42 | 20/362 | core | local |
