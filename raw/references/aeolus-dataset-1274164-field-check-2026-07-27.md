# Dataset Field Check: TTSA Vertical Traffic Dataset( Global ,UTC0)

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1274164`
- Dataset Name: `TTSA Vertical Traffic Dataset( Global ,UTC0)`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 450
- 角色分布: dimension: 88, metric: 362

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 5383 | p_date |
| `search_pv` | metric | int | 4387 |  |
| `search_tab` | dimension | string | 3911 |  |
| `is_active_search` | dimension | string | 3367 |  |
| `zone` | dimension | string | 1201 |  |
| `Search CPM1` | metric | float | 1098 |  |
| `travel_tag` | dimension | string | 998 |  |
| `travel_intent_fix` | dimension | string | 802 |  |
| `PVR` | metric | float | 775 | PVR(ad_show_pv/search_pv) |
| `auto_tag` | dimension | string | 752 |  |
| `auto_intent_fix` | dimension | string | 633 |  |
| `Dollar Cost` | metric | float | 577 | [bpm_dollar_cost]/100000 |
| `ent_intent_fix` | dimension | string | 557 |  |
| `fintech_intent` | dimension | string | 437 |  |
| `edu_intent` | dimension | string | 437 |  |
| `Ind_Cate (With Ecom)` | dimension | string | 435 | 含电商意图的行业折叠 |
| `finserv_intent` | dimension | string | 435 |  |
| `CTR` | metric | float | 411 |  |
| `CPA` | metric | float | 410 |  |
| `CVR` | metric | float | 410 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
