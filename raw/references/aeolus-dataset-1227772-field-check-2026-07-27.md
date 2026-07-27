# Dataset Field Check: TTSA Ads Query Analysis Dataset(Global ,UTC0)

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1227772`
- Dataset Name: `TTSA Ads Query Analysis Dataset(Global ,UTC0)`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 120
- 角色分布: dimension: 106, metric: 14

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `query` | dimension | string | 3516 |  |
| `show_count` | metric | int | 3365 |  |
| `search_tab` | dimension | string | 2595 |  |
| `Bpm Dollar Cost` | metric | float | 2318 | 广告投放实扣 |
| `send_count` | metric | int | 2200 |  |
| `country_code` | dimension | string | 2191 |  |
| `search_delivery_type` | dimension | int | 2127 |  |
| `click_count` | metric | int | 1870 |  |
| `objective_type` | dimension | int | 1790 |  |
| `CPM2` | metric | float | 1688 |  |
| `ad_id` | dimension | int | 1581 |  |
| `convert_count` | metric | int | 1526 |  |
| `Dollar Revenue` | metric | float | 1513 | 本地自有广告的现金收入，只含售卖中授信、预付、返点部分的真实收益，不含赠款。其中,预付、授信都是现金支付，返点由于可以提现也可以视作现金，赠款仅限在平台内部使用，相当于折扣、优惠券，不算做收入 |
| `advertiser_id` | dimension | int | 1316 |  |
| `campaign_id` | dimension | int | 1114 |  |
| `search_keyword` | dimension | string | 890 |  |
| `search_format_type` | dimension | int | 823 |  |
| `reporting_tag_l3` | dimension | string | 461 |  |
| `g_pos_fold` | dimension | int | 449 |  |
| `reporting_tag_l2` | dimension | string | 273 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
