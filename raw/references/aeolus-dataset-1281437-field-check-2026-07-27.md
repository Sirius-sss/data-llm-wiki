# Dataset Field Check: search_adengine_stats_sg

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1281437`
- Dataset Name: `search_adengine_stats_sg`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 402
- 角色分布: dimension: 209, metric: 193

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 1692 | p_date |
| `Dollar Cost` | metric | float | 810 | 广告实扣美元消耗，通过计费服务获得｜The actual USD spending of ads |
| `send_count` | metric | int | 796 | 广告发送量 \| Ads send count |
| `predict_relevance` | metric | float | 516 |  |
| `is_inner` | dimension | int | 503 |  |
| `Region` | dimension | string | 469 |  |
| `predict_relevance_num` | metric | int | 461 |  |
| `show_count` | metric | int | 328 | 广告曝光次数 \| Number of ad impressions to users. |
| `Search Channel` | dimension | string | 290 |  |
| `rit` | dimension | int | 269 |  |
| `Country Code` | dimension | string | 256 | Ads Delivery Country, the country of ad events |
| `convert_count` | metric | int | 208 | 广告转化数 ｜Times of user convert on ads |
| `product_level3` | dimension | string | 174 |  |
| `roi2_ad_type` | dimension | int | 173 |  |
| `g_pos` | dimension | int | 155 |  |
| `advertiser_id` | dimension | int | 151 | Advertiser on TTAM |
| `CTR` | metric | float | 148 | 点击率｜Click rate(Click count/Show count) |
| `CVR` | metric | float | 138 | Conversion Rate(Convert count/Click count)｜广告转化率 |
| `SSR` | metric | float | 134 |  |
| `search_new_source` | dimension | string | 127 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
