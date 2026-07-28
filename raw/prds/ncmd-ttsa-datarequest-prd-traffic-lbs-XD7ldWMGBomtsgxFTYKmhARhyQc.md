---
source_url: "https://bytedance.larkoffice.com/wiki/AwtJw3o6WinsPtk3FmCcSroInde"
source_platform: "lark-wiki"
source_type: "prd"
document_id: "XD7ldWMGBomtsgxFTYKmhARhyQc"
revision_id: 98
imported_at: "2026-07-27 15:36:26 +0800"
import_reason: "User requested importing this PRD into raw/prds as original evidence; fetched latest readable Lark wiki document revision 98."
---

<title>NCMD TTSA DataRequest PRD - traffic看板新增lbs指标</title>

# **Background | 需求背景**

## 基础信息【Required】

- **相关方：**

  - **提需人**：<cite type="user" user-id="ou_f49671c3988be2929df7607f5a0bb229" user-name="杨粤昀"></cite><cite type="user" user-id="ou_94ae9bcab51ce4db78d7a577d251ffd4" user-name="李璇"></cite>
  - **业务方**：Global Monetization - Search Ads
  - **DS**：<cite type="user" user-id="ou_21c1926dd8217b07c0b4819bb119761d" user-name="顾旖旎"></cite>
  - **RD**：不涉及
- **需求优先级：** P0
- **数据使用方式及频率：**看板查询+日常监控，频率：日度+不定期取数
- **预期交付时间：** 2026-07-31
- **若无法预期交付，会导致的看数影响是：**无法监控生服意图下的广告因素，进而影响生服意图下的体验监控与归因、策略决策与迭代。
- **OKR关联（如有）**

  - **O2广告体验：**LT loss及恶劣影响面在红线内，综搜advv+1%

    - **KR2：**生服LT loss在红线内，并加强归因和回捞手段建设：明确过去生服ltloss劣化原因，并储备和上线0.xpp回捞策略。



## 项目介绍【Required】

- 业务需求：在[traffic](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2443)看板新增 lbs 指标



## 预期收益【Required】

- **保障日常体验监控与异常归因：**补齐生服意图下广告因素的监控与归因分析能力，明确生服 LT loss 的劣化原因。



# **Request Detail | 需求详情**

## 前置依赖【Recommended】

> 备注：是否存在前置依赖，若存在，需补充
>
> 示例：前置依赖为ad_log上线，预计就绪时间为 1994-01-26

前置依赖开发，预计就绪时间为2026-07-17  w/<cite type="user" user-id="ou_c3fbb633a0875cc8411f8617d179886e" user-name="程大川"></cite>



## 交付细节【Required】

> 备注：Required | 必须, 备注可补充交付物类型，数据范围、数据使用范围、是否需要SLA等

| **Field** | **Options \| 选项** | **Example \| 示例** | **Remark \| 备注** |
|-|-|-|-|
| Deliverable Type｜交付物类型 [Required] | 风神数据集 | 风神数据集 / Hive表 / 数据服务 |  |
| Is New ｜ 是否修改已有数据集或Hive表 [Required] | 修改 | 修改 / 新增 |  |
| Deliverable Asset ｜ 数据资产链接 [Recommended] | [Search Ads Traffic Metrics](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2443&dataset-query-id=667828714) | 如果是修改已有数据集或Hive表，需提供数据集链接或Hive表链接 |  |
| Data Center ｜ 数据覆盖哪些机房 [Required] | SG / US-TTP / EU-TTP | SG / US-TTP / EU-TTP |  |
| Timeliness｜数据更新时效性 [Required] | 离线天 | 离线天 / 小时 / 实时 | 与原数据集一致 |
| Data Backfilling ｜ 数据回溯 [Required] | 从2025/01/01 至今 | 从2026/01/01 至今 如果不需要回溯，填"否" |  |

## 数据口径【Required】

> 备注：尽可能详细描述数据的口径，新建数据集时需要对数据粒度与范围有描述

### 数据范围 [Recommended]

> 示例：
>
> - 业务范围：web/appads/web/show/短剧/反作弊/流量侧等或者
> - **对于全局的数据范围也需要详细说明** eg: country_code in ('US') / IAA / IAP / ios / aos

- **业务范围**：流量/开环/闭环/toggle/直投
- **国家 / 端**：跟随既有口径，不额外限制



### Dimensions | 维度【Required】

> 备注：Required | 必须填写

不涉及



### Metrics | 指标【Required】

> 备注：Required | 必须填写

| **Type \| 类型**  <br/>*（新增/修改/下线）***[Required]** | **Name \| 名称**  <br/>**[Required]** | **Description \| 描述**  <br/>*(字段业务含义，枚举值)*  <br/>**[Required]** | **Data Source \| 数据源**  <br/>*(来源表)*  <br/>**[Required] (必须提供明确的数据资产/Datapi链接)** | **Calculation Logic \| 计算逻辑**  <br/>*(取数口径)*  <br/>**[Recommended]** | **dimension \| (应用到哪个)维度**  <br/>**[Recommended]** | **Remark \| 备注[Optional]** |
|-|-|-|-|-|-|-|
| 新增 | ad_L2_location | 广告L2位置 | ad_log |  |  |  |
| 新增 | user_location | 用户位置信息 | ad_log |  |  |  |



### 数据预研SQL【Recommended】

> 备注：建议提需前可以自行跑数，对数据结果有预期，避免口径不对导致的复工
