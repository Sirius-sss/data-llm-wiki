# Dataset Field Check: TTSA Daily Query Dataset(Global,UTC0)

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1252739`
- Dataset Name: `TTSA Daily Query Dataset(Global,UTC0)`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 223
- 角色分布: dimension: 50, metric: 173

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `query` | dimension | string | 29257 | lower of query,  search query which user input |
| `p_date` | dimension | date | 19703 | p_date |
| `search_pv` | metric | int | 17170 | search volume |
| `country_code` | dimension | string | 14560 | 流量国家 |
| `query_lang` | dimension | string | 3648 |  |
| `search_tab` | dimension | string | 3627 | search entrance ，genernal search ，mall search |
| `bpm_dollar_cost` | metric | float | 3381 | dollar cost  |
| `PVR` | metric | float | 3240 |  |
| `query_category_list_level1_name` | dimension | string | 2725 |  |
| `ent_intent` | dimension | string | 2580 | if query has ent intent |
| `app_code` | dimension | string | 2240 |  |
| `Search Channel` | dimension | string | 1919 |  |
| `query_category_list_level2_name` | dimension | string | 1837 |  |
| `ecom_intent_cate_global` | dimension | string | 1792 | 电商意图（包含电商侧电商意图+ 广告侧ole 流量电商意图）  |
| `send_count` | metric | int | 1761 | Ad send count |
| `is_active_search` | dimension | string | 1617 | 1. user active search 0，not active search |
| `zone` | dimension | string | 1540 | idc region |
| `show_count` | metric | int | 1238 | Ad show count |
| `click_count` | metric | int | 962 | Ad click count |
| `is_commerce_enable_country` | dimension | int | 927 | 电商开国国家 |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
