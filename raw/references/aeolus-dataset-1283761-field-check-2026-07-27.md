# Dataset Field Check: TTSA Delivery Debug by Ad Group

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1283761`
- Dataset Name: `TTSA Delivery Debug by Ad Group`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 67
- 角色分布: dimension: 45, metric: 22

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 1073 | p_date |
| `reporting_tag_l3` | dimension | string | 543 |  |
| `external_type` | dimension | int | 319 |  |
| `product_level5` | dimension | string | 221 |  |
| `after_cypher_count` | metric | int | 189 |  |
| `after_flow_control_count` | metric | int | 187 |  |
| `before_cypher_count` | metric | int | 185 |  |
| `after_targeting_count` | metric | int | 179 |  |
| `rit` | dimension | int | 151 |  |
| `search_delivery_type` | dimension | int | 138 |  |
| `after_relevance_threshold_count` | metric | int | 136 |  |
| `after_ecpm_threshold_count` | metric | int | 135 |  |
| `after_topn_count` | metric | int | 133 |  |
| `after_sati_count` | metric | int | 132 |  |
| `country_code` | dimension | string | 117 |  |
| `after_risk_control_count` | metric | int | 107 |  |
| `dc` | dimension | int | 106 |  |
| `after_freq_control_count` | metric | int | 106 |  |
| `after_creative_count` | metric | int | 105 |  |
| `after_prime_count` | metric | int | 91 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
