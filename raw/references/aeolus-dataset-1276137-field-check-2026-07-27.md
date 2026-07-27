# Dataset Field Check: Search Ads Traffic Metrics

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1276137`
- Dataset Name: `Search Ads Traffic Metrics`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 634
- 角色分布: dimension: 27, metric: 607

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 9198 | p_date |
| `Search Channel` | dimension | string | 3686 | 区分搜索综搜和垂搜
综搜｜general search：'musically_general', 'tiktok_general', 'inner_flow_video'
垂搜｜Vertical Search：'tiktok_product_detail', 'tiktok_mall', 'tiktok_ecom'
其他｜others：非商业化的search tab |
| `is_inner(必选)` | dimension | string | 2327 |  |
| `Country Region` | dimension | string | 1250 |  |
| `app_id` | dimension | int | 1068 | App ID |
| `Adload` | metric | float | 1054 | 衡量广告填充率，总曝光次数/搜索结果曝光次数｜Measure ad fill rate, total impressions/search result impressions |
| `Search Tab` | dimension | string | 909 | Search tab, non-monetize search tab will be identified as 'other' |
| `Country Code` | dimension | string | 712 |  |
| `首位PVR` | metric | float | 615 |  |
| `Region` | dimension | string | 613 |  |
| `Adload(Excluding Pseudo Ads)` | metric | float | 546 |  |
| `PVR` | metric | float | 522 | 有广告展示的PV/总PV\|The PV with Ad shown/The total query PV |
| `First Position PVR(Excluding Pseudo Ads)` | metric | float | 488 |  |
| `Shop Ecom Adload(Exclude Pseudo)` | metric | float | 452 |  |
| `Shop Ecom Adload` | metric | float | 387 | 该指标兼容Toko |
| `首位Penetration` | metric | float | 367 |  |
| `COUNTRY_CODE` | dimension | string | 353 | Ads Delivery Country, the country of ad events |
| `Adload(去重 excluding pseudo ads)` | metric | float | 343 |  |
| `country_code` | dimension | string | 342 | Country code |
| `app_id[dwa_search_traffic_metrics_di_utc0]` | dimension | int | 306 | App id |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
