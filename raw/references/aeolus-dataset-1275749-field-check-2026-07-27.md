# Dataset Field Check: TTSA Intent Ad Stats (Only Search)_SG

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1275749`
- Dataset Name: `TTSA Intent Ad Stats (Only Search)_SG`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 84
- 角色分布: dimension: 60, metric: 24

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 2229 | p_date |
| `reporting_tag_l3_historical` | dimension | string | 984 |  |
| `Ad Show` | metric | int | 741 |  |
| `Search Channel` | dimension | string | 716 |  |
| `product_level3` | dimension | string | 667 |  |
| `CTR` | metric | float | 635 | 点击率｜Click rate(Click count/Show count) |
| `search_format_type` | dimension | int | 617 |  |
| `CPM2` | metric | float | 532 | 每千次展示成本(基于show)\|CPM is cost per 1000 impressions (based on show) |
| `CVR` | metric | float | 524 | Conversion Rate(Convert count/Click count)｜广告转化率 |
| `Dollar Cost` | metric | float | 516 |  |
| `rit` | dimension | int | 511 |  |
| `zone` | dimension | string | 452 |  |
| `is_enable_catalog` | dimension | int | 398 |  |
| `Has Ecom Intent` | dimension | int | 373 |  |
| `search_delivery_type` | dimension | string | 352 |  |
| `Dollar Revenue` | metric | float | 342 |  |
| `g_pos_fold` | dimension | int | 315 | The position of search ads, values ​​greater than or equal to 20 are uniformly assigned a value of 20 |
| `product_level4` | dimension | string | 270 |  |
| `Ad Send` | metric | int | 250 |  |
| `dollar_cost` | metric | float | 226 | 广告实扣美元消耗，通过计费服务获得｜The actual USD spending of ads |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
