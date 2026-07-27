# Dataset Field Check: TTSA Adgap&Start Position

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1292403`
- Dataset Name: `TTSA Adgap&Start Position`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 27
- 角色分布: dimension: 22, metric: 5

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 976 | p_date |
| `Search Tab` | dimension | string | 856 |  |
| `g_pos` | dimension | int | 822 | Advertising position in a brush |
| `adgap` | dimension | int | 744 | The position gap between two shown ads (-2 : only one ad showed in a search session \| -1 : ad repeated show) |
| `search_pv` | metric | int | 739 | Search PV |
| `is_contain_pseudo[可必选tag]` | dimension | int | 634 | Is  as contain pseudo ads  |
| `start_position` | dimension | int | 583 | First showed position of ads |
| `country_code` | dimension | string | 202 | Creation time of Ad Group ,the format is yyyy-MM-dd |
| `tag(必选)` | dimension | string | 139 | Data Range (1: total data,2: excluding pseudo ads, 3: excluding soft ads,4: excluding both pseudo ads and soft ads) |
| `is_local_service_poi_strong_intent` | dimension | int | 130 | 是否生服意图，0表示非生服意图，1表示生服意图 |
| `show_count` | metric | int | 84 |  The number of times your ads were on screen. |
| `rit` | dimension | int | 42 | The actual promotion position of the advertisement, enumerated with inventory_type. |
| `search_tab` | dimension | string | 37 | Search tab |
| `search_new_source` | dimension | string | 32 | New search source field, search entrance |
| `ecom_intent_cate` | dimension | string | 26 | Ecom Intent Cate:Strong/Weak/Addr/NULL |
| `Adgap Or Start Position(必选)` | dimension | string | 17 |  |
| `is_ecom_intent` | dimension | int | 12 | 是否电商意图，0表示非电商意图，1表示电商意图 |
| `dollar_cost` | metric | float | 12 | The calculated deduction is calculated based on the cost of the statisticsand billing table according to last_ecpm. |
| `zone` | dimension | string | 7 |  |
| `Region` | dimension | string | 0 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
