# Dataset Field Check: TTSA Adgap&Start Position

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1292403`
- Dataset Name: `TTSA Adgap&Start Position`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/HQgDwPNAIim8iPkziCNclhsWnxc
- 字段总数: 27
- 角色分布: dimension: 22, metric: 5
- 写入方式: 追加到已有 Feishu 表格 `A452:U478`
- 写入后表格范围: `A1:U478`

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 1056 | p_date |
| `Search Tab` | dimension | string | 925 |  |
| `g_pos` | dimension | int | 884 | Advertising position in a brush |
| `adgap` | dimension | int | 852 | The position gap between two shown ads (-2 : only one ad showed in a search session \| -1 : ad repeated show) |
| `search_pv` | metric | int | 763 | Search PV |
| `is_contain_pseudo[可必选tag]` | dimension | int | 652 | Is  as contain pseudo ads |
| `start_position` | dimension | int | 595 | First showed position of ads |
| `country_code` | dimension | string | 202 | Creation time of Ad Group ,the format is yyyy-MM-dd |
| `tag(必选)` | dimension | string | 171 | Data Range (1: total data,2: excluding pseudo ads, 3: excluding soft ads,4: excluding both pseudo ads and soft ads) |
| `show_count` | metric | int | 143 | The number of times your ads were on screen. |
| `is_local_service_poi_strong_intent` | dimension | int | 130 | 是否生服意图，0表示非生服意图，1表示生服意图 |
| `rit` | dimension | int | 56 | The actual promotion position of the advertisement, enumerated with inventory_type. |
| `search_tab` | dimension | string | 37 | Search tab |
| `zone` | dimension | string | 34 |  |
| `search_new_source` | dimension | string | 32 | New search source field, search entrance |
| `ecom_intent_cate` | dimension | string | 26 | Ecom Intent Cate:Strong/Weak/Addr/NULL |
| `Adgap Or Start Position(必选)` | dimension | string | 19 |  |
| `Region` | dimension | string | 15 |  |
| `is_ecom_intent` | dimension | int | 12 | 是否电商意图，0表示非电商意图，1表示电商意图 |
| `dollar_cost` | metric | float | 12 | The calculated deduction is calculated based on the cost of the statisticsand billing table according to last_ecpm. |

## 全量字段清单

| 字段 | 角色 | 类型 | 热度 | 表达式 | 说明 |
|---|---|---|---:|---|---|
| `p_date` | dimension | date | 1056 | `p_date` | p_date |
| `Search Tab` | dimension | string | 925 | `if([If Monetize] = 1, [search_tab], 'Other')` |  |
| `g_pos` | dimension | int | 884 | `g_pos` | Advertising position in a brush |
| `adgap` | dimension | int | 852 | `coalesce(adgap-1 , -2)` | The position gap between two shown ads (-2 : only one ad showed in a search session \| -1 : ad repeated show) |
| `search_pv` | metric | int | 763 | `search_pv` | Search PV |
| `is_contain_pseudo[可必选tag]` | dimension | int | 652 | `is_contain_pseudo` | Is  as contain pseudo ads |
| `start_position` | dimension | int | 595 | `start_position` | First showed position of ads |
| `country_code` | dimension | string | 202 | `country_code` | Creation time of Ad Group ,the format is yyyy-MM-dd |
| `tag(必选)` | dimension | string | 171 | `tag` | Data Range (1: total data,2: excluding pseudo ads, 3: excluding soft ads,4: excluding both pseudo ads and soft ads) |
| `show_count` | metric | int | 143 | `show_count` | The number of times your ads were on screen. |
| `is_local_service_poi_strong_intent` | dimension | int | 130 | `is_local_service_poi_strong_intent` | 是否生服意图，0表示非生服意图，1表示生服意图 |
| `rit` | dimension | int | 56 | `rit` | The actual promotion position of the advertisement, enumerated with inventory_type. |
| `search_tab` | dimension | string | 37 | `search_tab` | Search tab |
| `zone` | dimension | string | 34 | `zone` |  |
| `search_new_source` | dimension | string | 32 | `search_new_source` | New search source field, search entrance |
| `ecom_intent_cate` | dimension | string | 26 | `ecom_intent_cate` | Ecom Intent Cate:Strong/Weak/Addr/NULL |
| `Adgap Or Start Position(必选)` | dimension | string | 19 | `case <br>when [g_pos] is not null <br>then 'Adgap'<br>when [g_pos] is null <br>then 'Start Position'<br>else 'Others'<br>end` |  |
| `Region` | dimension | string | 15 | `if(country_code = 'US', 'US', 'ROW')` |  |
| `is_ecom_intent` | dimension | int | 12 | `is_ecom_intent` | 是否电商意图，0表示非电商意图，1表示电商意图 |
| `dollar_cost` | metric | float | 12 | `dollar_cost / 1e5` | The calculated deduction is calculated based on the cost of the statisticsand billing table according to last_ecpm. |
| `If Monetize` | dimension | int | 1 | `if(search_tab in ( 'tiktok_general', 'musically_general', 'tiktok_video', 'musically_video', 'tiktok_mall', 'tiktok_ecom', 'musically_live', 'tiktok_live', 'tiktok_product_detail', 'tiktok_product', 'tiktok_store', 'tiktok_store_tab', 'tiktok_mall_photo_search', 'tiktok_mall_live_tab', 'tiktok_showcase', 'tiktok_fashion', 'tiktok_flash_sale', 'tiktok_brand_diskon' ,'inner_flow_video') or search_tab like 'tiktok_ecom_%', 1, 0)` |  |
| `product_card_start_position` | dimension | int | 0 | `product_card_start_position` |  |
| `live_start_position` | dimension | int | 0 | `live_start_position` |  |
| `video_start_position` | dimension | int | 0 | `video_start_position` |  |
| `shop_card_start_position` | dimension | int | 0 | `shop_card_start_position` |  |
| `detection_uv` | metric | int | 0 | `detection_uv` | Estimated number of unique users reached by search tab, adgap and start_position. (Filter users according to the ad group targeting conditions as the estimated audience of the ad group) |
| `avgstartpos` | metric | float | 0 | `sum((1+[start_position])*[search_pv])/sum([search_pv])` |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
- 2026-07-24 本次 ingest 前使用只读临时导出 `/tmp/aeolus-dataset-1292403-field-heat.csv` 复核全量 27 个字段；未修改 Aeolus / DataHub / Feishu 线上状态。
