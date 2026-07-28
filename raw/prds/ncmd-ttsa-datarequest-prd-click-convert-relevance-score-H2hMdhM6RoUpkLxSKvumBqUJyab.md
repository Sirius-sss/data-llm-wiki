---
source_url: "https://bytedance.larkoffice.com/wiki/DFrWwi0n1iAuu7kwCIrcpMc5nhd"
source_platform: "lark-wiki-doc"
source_type: "prd"
document_id: "H2hMdhM6RoUpkLxSKvumBqUJyab"
wiki_node_token: "DFrWwi0n1iAuu7kwCIrcpMc5nhd"
revision_id: 118
imported_at: "2026-07-27 16:12:57 +0800"
import_reason: "User requested importing the requirement document into raw/prds."
embedded_sheets:
  - spreadsheet_token: "GNq9sAoUCh2e1btOtAPmAFWlyQh"
    sheet_id: "0YooIl"
    revision: 7
    range: "A1:D7"
---

<title>NCMD TTSA DataRequest PRD - click/convert相关性得分落表</title>

<callout emoji="💡">
**审核结论-ver 1**：您的需求文档已通过审核，符合提需规范，可以创建 Meego 工单跟进后续进展啦～
</callout>

# Background | 需求背景

## 基础信息【Required】

- **相关方：**

  - **提需人**：<cite type="user" user-id="ou_f49671c3988be2929df7607f5a0bb229" user-name="杨粤昀"></cite><cite type="user" user-id="ou_e31dabc4735e67309396711d89d1a780" user-name="李静雅"></cite>
  - **业务方**：Global Monetization - Search Ads
  - **DS**：<cite type="user" user-id="ou_f708edd56e8f1313f5e73c915ef3373d" user-name="吕文婧"></cite>
  - **RD**：不涉及
- **需求优先级：** P1
- **数据使用方式及频率：**hive表以及数据集，不定期取数
- **预期交付时间：** 2026-08-31
- **若无法预期交付，会导致的看数影响是：**0/1/2/3各档预估分没有覆盖到click和convert事件，只能查看精排相关性模型的send和show预估分；ds手动取相关性分位数据需重复从上游表格拆解，效率低下。
- **OKR关联（如有）**

## 项目介绍【Required】

- 现状：0/1/2/3各档预估分只覆盖到精排相关性模型的send和show预估分，没有覆盖到click和convert事件；ds手动取相关性分位数据需重复从上游表格拆解，效率低下。
- 需求：

  - [**ad_dwd.dwd_overseas_search_stats_hourly**](https://dataleap-va.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&groupName=i18n&qualifiedName=HiveTable%3A%2F%2F%2Fad_dwd%2Fdwd_overseas_search_stats_hourly%401#group=i18n)**新增click和convert事件的0/1/2/3四档相关性预估分概率字段**：将上游表格的array分别拆出，作为四个独立度量字段落表，做减法对齐成0/1/2/3预估分概率标签。

## 预期收益【Required】

> 备注：业务收益如何，详细说明预期提升的收入 / 提升用户体验 / 提升人效等

- **提升数据完整性**： `ad_dwd.dwd_overseas_search_stats_hourly` 与相关性分布数据集补齐相关性模型对0/1/2/3全档在click和convert事件的预估概率，下游看板可直接取数
- **提升取数效率**：消除ds手动从上游表拆字段的过程，相关性分档取数效率提升



# **Request Detail | 需求详情**

## 前置依赖【Recommended】

> 备注：是否存在前置依赖，若存在，需补充

不涉及

## 交付细节【Required】

> 备注：Required | 必须, 备注可补充交付物类型，数据范围、数据使用范围、是否需要SLA等

<sheet sheet-id="0YooIl" token="GNq9sAoUCh2e1btOtAPmAFWlyQh"></sheet>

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

添加到hourly hive表：

| **Type \| 类型** *（新增/修改/下线）* **[Required]** | **Name \| 名称** **[Required]** | **Description \| 描述** *(字段业务含义，枚举值)* **[Required]** | **Data Source \| 数据源** *(来源表)* **[Required] (必须提供明确的数据资产/Datapi链接)** | **Calculation Logic \| 计算逻辑** *(取数口径)* **[Recommended]** | **dimension \| (应用到哪个)维度** **[Recommended]** | **Remark \| 备注** **[Optional]** |
|-|-|-|-|-|-|-|
| 新增 | click_relevance_score_0 | click_相关性预估分0档的概率 | [ad_dwd.dwd_overseas_search_ads_stats_adhoc_query_hi_utc0](https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&groupName=alisg&qualifiedName=HiveTable%3A%2F%2F%2Fad_dwd%2Fdwd_overseas_search_ads_stats_adhoc_query_hi_utc0%406#group=alisg)的 external_json | 从原 array 字段按位置展开：  <br/>array= 【非恶劣、3分、1分、2+3分】  <br/>0分=1-array(0) |  |  |
| 新增 | click_relevance_score_1 | click_相关性预估分1档的概率 | 同上 | 从原 array 字段按位置展开：  <br/>array= 【非恶劣、3分、1分、2+3分】  <br/>1分=array(2) |  |  |
| 新增 | click_relevance_score_2 | click_相关性预估分2档的概率 | 同上 | 从原 array 字段按位置展开：  <br/>array= 【非恶劣、3分、1分、2+3分】  <br/>2分=array(3)-array(1) |  |  |
| 新增 | click_relevance_score_3 | click_相关性预估分3档的概率 | 同上 | 从原 array 字段按位置展开：  <br/>array= 【非恶劣、3分、1分、2+3分】  <br/>3分=array(1) |  |  |
| 新增 | convert_relevance_score_0 | convert_相关性预估分0档的概率 | 同上 | 从原 array 字段按位置展开：  <br/>array= 【非恶劣、3分、1分、2+3分】  <br/>0分=1-array(0) |  |  |
| 新增 | convert_relevance_score_1 | convert_相关性预估分1档的概率 | 同上 | 从原 array 字段按位置展开：  <br/>array= 【非恶劣、3分、1分、2+3分】  <br/>1分=array(2) |  |  |
| 新增 | convert_relevance_score_2 | convert_相关性预估分2档的概率 | 同上 | 从原 array 字段按位置展开：  <br/>array= 【非恶劣、3分、1分、2+3分】  <br/>2分=array(3)-array(1) |  |  |
| 新增 | convert_relevance_score_3 | convert_相关性预估分3档的概率 | 同上 | 从原 array 字段按位置展开：  <br/>array= 【非恶劣、3分、1分、2+3分】  <br/>3分=array(1) |  |  |



### 数据预研SQL【Recommended】

> 备注：建议提需前可以自行跑数，对数据结果有预期，避免口径不对导致的复工

获取array的sql：

```SQL
split(
    replace(
        regexp_replace(
            get_json_object(external_json, '$.predict_text_relevances'),
            '\\[|\\]',
            ''
        ),
        ' ',
        ','
    ),
    ','
) [0]
/*[]里改对应0，1，2，3就是array的4项
array= 【非恶劣、3分、1分、2+3分】
0分=1-array（0）
1分=array（2）
2分=array（3）-array（1）
3分=array（1）
*/
```

## Embedded Sheet Evidence | 嵌入表格证据

Source block:

```xml
<sheet sheet-id="0YooIl" token="GNq9sAoUCh2e1btOtAPmAFWlyQh"></sheet>
```

Fetch metadata:

- spreadsheet_token: `GNq9sAoUCh2e1btOtAPmAFWlyQh`
- sheet_id: `0YooIl`
- sheet_name: `0YooIl`
- revision: `7`
- fetched_range: `A1:D7`
- current_region: `A1:D7`
- has_more: `false`

Annotated CSV:

```csv
[row=1] ,Options | 选项,Example | 示例,Remark | 备注
[row=2] Deliverable Type｜交付物类型 [Required],Hive表&风神数据集,风神数据集 / Hive表 / 数据服务,
[row=3] Is New | 是否修改已有数据集或Hive表 [Required],修改,修改 / 新增,
[row=4] "Deliverable Asset | 数据资产链接 [Recommended]
",hive表：ad_dwd.dwd_overseas_search_stats_hourly,"如果是修改已有数据集或Hive表，需提供数据集链接或Hive表链接
如 https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1315191?appId=555138&belong=1
or ad_dwa.dwa_overseas_union_antispam_req_creative_stats_di_utc0",
[row=5] Data Center | 数据覆盖哪些机房 [Required],SG / US-TTP / EU-TTP,SG / US-TTP / EU-TTP,
[row=6] Timeliness｜数据更新时效性 [Required],小时,离线天 / 小时 / 实时,
[row=7] Data Backfilling | 数据回溯 [Required],从2026/01/01 至今,从2026/01/01 至今 如果不需要回溯，填“否”,
```
