# Dataset Field Check: Search Intent Dataset New SG

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1284482`
- Dataset Name: `Search Intent Dataset New SG`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 928
- 角色分布: dimension: 52, metric: 876

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 4695 | p_date |
| `Search Channel` | dimension | string | 3495 | 区分搜索综搜和垂搜
综搜｜general search：'musically_general', 'tiktok_general', 'inner_flow_video'
垂搜｜Vertical Search：'tiktok_product_detail', 'tiktok_mall', 'tiktok_ecom'
其他｜others：非商业化的search tab |
| `Search CPM1` | metric | float | 2123 |  单位搜索pv下的平均广告消耗, 衡量搜索大盘的整体变现能力 |
| `Search PV` | metric | int | 1858 | 商业化tab的search pv |
| `Is Active Search` | dimension | int | 1103 | 搜索入口被认为是主动搜索的入口 
if ([search_new_source] in ('normal_search','search_sug','search_history','voice_input','interest_point_module'),'Active Search','Non Active Search') |
| `Has Ecom Intent` | dimension | int | 1006 | 搜索内容可以激发用户购买，意图相关内容详见https://bytedance.larkoffice.com/docs/doccnWiV8ozEMk51w2uIvjUR8xz |
| `Dollar Revenue` | metric | float | 268 | 本地自有广告的现金收入，只含售卖中授信、预付、返点部分的真实收益，不含赠款。 \| Inhouse ads revenue,purchase revenue including prepay, credit, rebate. |
| `Country Code` | dimension | string | 252 |  |
| `lvl1_cate_name` | dimension | string | 250 | query内容-电商匹配一级类目：在query内容中被识别到包含电商内容的一级类目。如query：...iphone 15 plus case...——lvl1_cate_name:Phones & Electronics |
| `Ecom Intent Category` | dimension | string | 239 | 搜索电商意图类型：addr_intent、strong_intent、week_intent |
| `Realizable PV` | metric | int | 210 |  |
| `PVR` | metric | float | 203 | 有广告展示的PV/总PV\|The PV with Ad shown/The total query PV |
| `Inner Flow Search CPM1` | metric | float | 197 |  |
| `Outer Flow Search CPM1` | metric | float | 197 |  |
| `app_code` | dimension | int | 160 | App of Bytedance |
| `Region` | dimension | string | 154 |  |
| `is_local_service_poi_strong_intent` | dimension | int | 143 |  |
| `Ad Show PV` | metric | int | 142 | valid show pv |
| `Dollar Revenue[Stats]` | metric | float | 140 |  |
| `Data Center` | dimension | string | 131 |  |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
