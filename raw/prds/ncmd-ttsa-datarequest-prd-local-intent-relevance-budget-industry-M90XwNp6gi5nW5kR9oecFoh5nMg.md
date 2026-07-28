# Raw Import - NCMD TTSA DataRequest PRD - 支持查看生服意图下的相关性分桶和分预算行业的cost/show

## Import Metadata

- Source: https://bytedance.larkoffice.com/wiki/M90XwNp6gi5nW5kR9oecFoh5nMg
- Imported at: 2026-07-27 16:03:08 CST
- Import reason: 用户要求将该需求文档 import 到 raw 中。
- Raw category: `raw/prds/`
- Lark document_id: `Tw4cdcWW3onlUjxkv6PmMgTayjc`
- Lark revision_id: `209`
- Evidence command: `lark-cli docs +fetch --api-version v2 --as user --doc 'https://bytedance.larkoffice.com/wiki/M90XwNp6gi5nW5kR9oecFoh5nMg' --doc-format markdown --format json`
- Import scope: import only; 未进行 ingest，未写入 `wiki/` 或 `WIKI-LOG.md`。

## Raw Content

<title>NCMD TTSA DataRequest PRD - 支持查看生服意图下的相关性分桶和分预算行业的cost/show</title>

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

- **需求1：支持查看生服意图下的相关性分数与相关性分桶**

  - 现状：当前看板 [Search Adengine Stats](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2440) 已有 `predict_relevance` 指标和 `predict_relevance_bucket` 指标，但缺少生服意图维度，无法查看生服意图下的相关性分数与分桶
  - 业务需求：在看板 [Search Adengine Stats](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2440)中新增生服意图维度，并支持查看相关性分数与相关性分桶
  - 口径：与看板[相关性分数和相关性分桶](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2440&dataset-query-id=704189853)保持一致



- **需求2：支持 by 是否生服意图查看分预算行业的 cost 与 show**

  - 现状：[TTSA Overture ads stats](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2450&dataset-query-id=709431185)看板已有 L3 Reporting Tag 字段，可支持查看cost和show
  - 业务需求：在已有[TTSA Overture ads stats](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2450&dataset-query-id=709431185)看板新增生服意图维度，支持 **by 是否生服意图**查看分预算行业的 cost 与 show
  - 口径：L3 Reporting Tag



## 预期收益【Required】

- **保障日常体验监控与异常归因：**补齐生服意图下广告因素的监控与归因分析能力，明确生服 LT loss 的劣化原因。



# **Request Detail | 需求详情**

## 前置依赖【Recommended】

> 备注：是否存在前置依赖，若存在，需补充
>
> 示例：前置依赖为ad_log上线，预计就绪时间为 1994-01-26

前置依赖为ad_log上线，预计就绪时间为2026-07-17  w/<cite type="user" user-id="ou_4dc645a730fc0a63f9289e28c96662b6" user-name="许多"></cite>



## 交付细节【Required】

> 备注：Required | 必须, 备注可补充交付物类型，数据范围、数据使用范围、是否需要SLA等

<table><colgroup><col/><col/><col/><col/></colgroup><thead><tr><th vertical-align="top"><b>Field</b></th><th vertical-align="top"><b>Options | 选项</b></th><th vertical-align="top"><b>Example | 示例</b></th><th vertical-align="top"><b>Remark | 备注</b></th></tr></thead><tbody><tr><td vertical-align="top">Deliverable Type｜交付物类型 [Required]</td><td vertical-align="top">风神数据集</td><td vertical-align="top">风神数据集 / Hive表 / 数据服务</td><td vertical-align="top"></td></tr><tr><td vertical-align="top">Is New ｜ 是否修改已有数据集或Hive表 [Required]</td><td vertical-align="top">修改</td><td vertical-align="top">修改 / 新增</td><td vertical-align="top"></td></tr><tr><td vertical-align="top">Deliverable Asset ｜ 数据资产链接 [Recommended]</td><td vertical-align="top"><ul><li>相关性分数/分桶： <a href="https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2440">Search Adengine Stats</a></li><li>分预算行业：<a href="https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2450&amp;dataset-query-id=709431185">TTSA Overture ads stats</a></li></ul></td><td vertical-align="top">如果是修改已有数据集或Hive表，需提供数据集链接或Hive表链接</td><td vertical-align="top"></td></tr><tr><td vertical-align="top">Data Center ｜ 数据覆盖哪些机房 [Required]</td><td vertical-align="top">SG / US-TTP / EU-TTP</td><td vertical-align="top">SG / US-TTP / EU-TTP</td><td vertical-align="top"></td></tr><tr><td vertical-align="top">Timeliness｜数据更新时效性 [Required]</td><td vertical-align="top">离线天</td><td vertical-align="top">离线天 / 小时 / 实时</td><td vertical-align="top">与原数据集一致</td></tr><tr><td vertical-align="top">Data Backfilling ｜ 数据回溯 [Required]</td><td vertical-align="top">从2025/01/01 至今</td><td vertical-align="top">从2026/01/01 至今 如果不需要回溯，填"否"</td><td vertical-align="top"></td></tr></tbody></table>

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

| **Type \| 类型**  <br/>*（新增/修改/下线）***[Required]** | **Name \| 名称**  <br/>**[Required]** | **Description \| 描述**  <br/>*(字段业务含义，枚举值)*  <br/>**[Required]** | **Data Source \| 数据源**  <br/>*(来源表)*  <br/>**[Required] (必须提供明确的数据资产/Datapi链接)** | **Calculation Logic \| 计算逻辑**  <br/>*(维度处理逻辑)*  <br/>**[Recommended]** | **数据粒度-非必填（示例：adid/cid/did/rit)**  <br/>**[Recommended]** | **Remark \| 备注[Optional]** |
|-|-|-|-|-|-|-|
| 新增 | is_local_intent | 是否生服强意图：  <br/>1-强生服意图  <br/>0-非强生服意图 | ad_stats_hourly | 上游透传，接这个表[ad_dm.ad_stats_hourly](https://dataleap-va.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&groupName=i18n&qualifiedName=HiveTable%3A%2F%2F%2Fad_dm%2Fad_stats_hourly%401#group=i18n)里的is_local_intent字段 |  |  |



### Metrics | 指标【Required】

> 备注：Required | 必须填写

不涉及



### 数据预研SQL【Recommended】

> 备注：建议提需前可以自行跑数，对数据结果有预期，避免口径不对导致的复工
