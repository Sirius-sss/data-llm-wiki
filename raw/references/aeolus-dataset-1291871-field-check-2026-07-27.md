# Dataset Field Check: Search Core Metrics(by country)

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1291871`
- Dataset Name: `Search Core Metrics(by country)`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 67
- 角色分布: dimension: 25, metric: 42

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 1888 | p_date |
| `search_cpm1` | metric | float | 411 |  单位搜索pv下的平均广告消耗, 衡量搜索大盘的整体变现能力 |
| `Region` | dimension | string | 388 |  |
| `dollar_revenue` | metric | float | 342 | 本地自有广告的现金收入，只含售卖中授信、预付、返点部分的真实收益，不含赠款。 \| Inhouse ads revenue,purchase revenue including prepay, credit, rebate. |
| `Search PV` | metric | int | 275 |  |
| `if_active_search` | dimension | string | 159 | 搜索入口被认为是手动搜索的入口 
if ([search_new_source] in ('normal_search','search_sug','search_history','voice_input','interest_point_module'),'Active Search','Non Active Search'). 
-2025/05/19 新增interest_point_module ，相关背景https://bytedance.sg.larkoffice.com/docx/F09MdisyjofE2nxA2dglGsUUgte?source_type=message&from=message |
| `Search Channel` | dimension | string | 147 | 区分搜索综搜和垂搜
综搜｜general search：'musically_general', 'tiktok_general', 'inner_flow_video'
垂搜｜Vertical Search：'tiktok_product_detail', 'tiktok_mall', 'tiktok_ecom'
其他｜others：非商业化的search tab |
| `Realizable PV` | metric | int | 135 |  |
| `search_new_source` | dimension | string | 124 | 搜索入口 |
| `pvr` | metric | float | 104 | 有广告展示的PV/总PV\|The PV with Ad shown/The total query PV |
| `asn` | metric | float | 95 | 广告展示平均次数，广告show次数/用户PV次数\|the average show times per request |
| `search_pv` | metric | int | 93 | 商业化tab的search pv |
| `dollar_cost` | metric | float | 91 | 广告实扣美元消耗，通过计费服务获得｜The actual USD spending of ads |
| `PVR` | metric | float | 89 |  |
| `cpm2` | metric | float | 46 | 每千次展示费用 \| CPM is cost per 1000 impressions (based on show) |
| `App Name` | dimension | string | 41 |  |
| `cpm1` | metric | float | 32 | 每千次展示费用CPM1 \| CPM is cost per 1000 impressions (based on send) |
| `send` | metric | int | 28 | 广告分发数\|send_count |
| `country_code` | dimension | string | 25 | Ads Delivery Country, the country of ad events |
| `app_code( String)` | dimension | string | 23 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
