# Dataset Field Check: TTSA Vertical Traffic Dataset( Global ,UTC0)

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1274164`
- Dataset Name: `TTSA Vertical Traffic Dataset( Global ,UTC0)`

## 字段表

- 表格链接: https://bytedance.sg.larkoffice.com/sheets/MxmBsZNYbhwj8DtMesWlBRvNgKf
- 字段总数: 450
- 角色分布: dimension: 88, metric: 362

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 5344 | p_date |
| `search_pv` | metric | int | 4367 |  |
| `search_tab` | dimension | string | 3967 |  |
| `is_active_search` | dimension | string | 3421 |  |
| `zone` | dimension | string | 1211 |  |
| `Search CPM1` | metric | float | 1211 |  |
| `travel_tag` | dimension | string | 999 |  |
| `travel_intent_fix` | dimension | string | 795 |  |
| `auto_tag` | dimension | string | 742 |  |
| `PVR` | metric | float | 709 | PVR(ad_show_pv/search_pv) |
| `auto_intent_fix` | dimension | string | 638 |  |
| `Dollar Cost` | metric | float | 614 | [bpm_dollar_cost]/100000 |
| `ent_intent_fix` | dimension | string | 556 |  |
| `CTR` | metric | float | 441 |  |
| `CPA` | metric | float | 440 |  |
| `CVR` | metric | float | 440 |  |
| `CPPV` | metric | float | 440 |  |
| `fintech_intent` | dimension | string | 437 |  |
| `edu_intent` | dimension | string | 437 |  |
| `finserv_intent` | dimension | string | 435 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。


## 全量字段热度导出

- 全量 CSV: [aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)
- 热门规则: `heat > 0` 视为热门字段；`heat = 0` 视为不热门字段。
- 热门字段: dimension=36, metric=90
- 非热门字段: dimension=52, metric=272
- 本次字段 ingest 使用 CSV 中每一行的 `fieldName`、`role`、`dataType`、`expr/fullExpr`、`descr` 和 `heat`，不是只参考本文 Top 20 摘要。
