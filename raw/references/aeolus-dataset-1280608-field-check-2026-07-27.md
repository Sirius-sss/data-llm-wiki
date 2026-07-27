# Dataset Field Check: TTSA Model Diff V3_SG

## 数据集

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1280608`
- Dataset Name: `TTSA Model Diff V3_SG`

## 字段表

- 表格链接: https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc
- 字段总数: 576
- 角色分布: dimension: 324, metric: 252

## 热度最高字段 Top 20

| 字段 | 角色 | 类型 | 热度 | 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 10710 | p_date |
| `data_center_category` | dimension | string | 6963 | The category of the data center based on its location |
| `product_level3` | dimension | string | 4151 | Product level3  |
| `pricing_type` | dimension | int | 3906 | Pricing，1: CPM； 2: CPC； 3: CPT； 4: NOC； 5: FREE； 6: GD； 7: OCPC； 8: CPA； 9: OCPM； 10:CPV |
| `external_action` | dimension | string | 2936 | Conversion target, values can be found |
| `reporting_tag_l3` | dimension | string | 2896 | Reporting Tag historical caliber |
| `show_sati_ctr_diff` | metric | float | 1633 | The difference in show sati ctr, calculated as the relative difference between the average show sati ctr and the average click-through rate |
| `roi2_ad_type` | dimension | int | 1528 | 2:pseudo ad, 1:roi2 ads. |
| `system_origin` | dimension | int | 1379 | Ads system origin,enumeration can refer to AdSystemOrigin in ssad / common / constant.py， 0: tiktok platform ads 7: OpenAPI ads |
| `dollar_cost_1d` | metric | float | 1173 | The dollar cost in 1 day divided by 100000 |
| `zone` | dimension | string | 767 | The data center |
| `sati_pos_v2` | dimension | int | 749 | Mixed display position |
| `rit` | dimension | int | 739 | The actual promotion position of the advertisement, enumerated with inventory_type |
| `ecvr_diff_cta_o` | metric | float | 678 |  |
| `show_after_cali_epvr_diff` | metric | float | 672 |  |
| `external_type` | dimension | int | 659 | external type. 102：EXTERNAL 201: ANDROID_APP 202: IPHONE_APP 204: ANDROID_APK 501：DEEPLINK 12：DISPLAY |
| `opt_cta_ecvr_diff_once` | metric | float | 648 | The difference between the ratio of original CTA e-convert count in 1 day to first CTA convert count in 1 day and 1 |
| `pre_cali_epvr_diff` | metric | float | 614 |  |
| `vta_opt_pvr_show_diff` | metric | float | 605 |  |
| `opt_cta_ecvr_diff` | metric | float | 584 | 纠偏前-CTA模型ecvr diff
后验为 opt口径 && CTA && 未去重 |

## 说明

- 字段信息来自 Aeolus dataFactory 字段预览接口。
- 热度来自 `scripts/export_aeolus_field_heat.mjs` 调用的 `previewDimMetList` 返回值；按 Aeolus dataManage 前端文案语义理解为近 30 天字段查询次数。
- 注意：接口响应本身只返回数值型 `heat`，不返回窗口元信息；真实前端请求也未携带天数参数，当前未发现可配置 50/60/90 天窗口的可用接口参数。
- 本文档是字段检查说明，不代表已经 ingest 到 `wiki/`；需要沉淀核心指标或核心维度时，必须另走明确的 `ingest` 流程。
