# Dataset Field Check: Search Ecom Intent Traffic Dataset(Global,UTC0)

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1292417`
- Dataset Name: `Search Ecom Intent Traffic Dataset(Global,UTC0)`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 928
- 角色分布: dimension: 45, metric: 883

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 2884 | p_date |
| `Search Channel` | dimension | string | 1471 | 区分搜索综搜和垂搜
综搜｜general search：'musically_general', 'tiktok_general', 'inner_flow_video'
垂搜｜Vertical Search：'tiktok_product_detail', 'tiktok_mall', 'tiktok_ecom'
其他｜others：非商业化的search tab |
| `Search PV` | metric | int | 537 | 商业化tab的search pv |
| `Has Ecom Intent` | dimension | int | 412 | 搜索内容可以激发用户购买，意图相关内容详见https://bytedance.larkoffice.com/docs/doccnWiV8ozEMk51w2uIvjUR8xz |
| `Region` | dimension | string | 263 |  |
| `Search CPM1 (Excluding Pseudo Ads)` | metric | float | 263 |  |
| `Shop Card Ads Revenue` | metric | float | 192 |  |
| `Ecom Intent Category` | dimension | string | 159 | 搜索电商意图类型：addr_intent、strong_intent、week_intent |
| `Shop Ads Dollar Revenue` | metric | float | 138 |  |
| `Search Tag` | dimension | string | 129 | 搜索类别：
General Search
 Others
 Mall Search
 Ecom Search
 PDP Search |
| `Data Center` | dimension | string | 126 |  |
| `Non-Shop Ads Revenue` | metric | float | 117 |  |
| `Non-Shop Ads Show` | metric | int | 117 |  |
| `Shop Ads Show` | metric | int | 117 |  |
| `Ad Region` | dimension | string | 103 |  |
| `Shop PVR (Excluding Pseudo Ads)` | metric | float | 100 |  |
| `Shop Card PVR` | metric | float | 95 |  |
| `Shop Card TR` | metric | float | 95 | TR 会高估一些，原因是电商GMV(normal_loose_gmv)是流量口径，存在部分gmv 没法拼接到搜索query。 具体原因背景：https://bytedance.larkoffice.com/wiki/HcoiwoOWOinXj4k1fcqc4fBBnkd |
| `Shop Ads Dollar Revenue (Excluding Pseudo Ads)` | metric | float | 80 |  |
| `First Position Shop PVR(Exclude Pseudo Ads)` | metric | float | 76 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
