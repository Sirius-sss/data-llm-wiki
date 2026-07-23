---
source_url: "https://bytedance.larkoffice.com/wiki/NVVOwCZCxiMwrUkQeslcEdTjnSb"
source_platform: "lark-wiki"
source_type: "prd"
document_id: "SOvDdbQi8oeBrRxlXHfms2NQyqf"
revision_id: 267
imported_at: "2026-07-23 10:51:54 +0800"
import_reason: "User requested importing this PRD into raw/prds as original evidence; fetched latest readable Lark wiki document revision 267."
---

<title>NCMD TTSA DataRequest PRD - traffic看板新增生服意图adload和pvr指标</title>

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

- 现状

  - traffic 看板可 by 内外流查看生服意图 adload、生服意图 adload(TOP1)、生服意图 adload(TOP4)，但无法查看 adload(Excluding Pseudo Ads)、去重adload、去重adload(Excluding Pseudo Ads)，也无法查看非生服意图下的 adload 与 PVR
  - intent 看板可查看 adload 与 PVR，但存在数据截断问题
- 业务需求：在traffic看板（[Search Ads Traffic Metrics](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2443&dataset-query-id=667828714)）新增以下指标，并支持区分内外流、区分整体/首位/top4分位次查看

  | **指标** | **生服意图** | **非生服意图** |
  |-|-|-|
  | adload | 已有 | 新增 |
  | adload (Excluding Pseudo Ads) | 新增 | 新增 |
  | 去重 adload | 新增 | 新增 |
  | 去重 adload(Excluding Pseudo Ads) | 新增 | 新增 |
  | PVR | 新增 | 新增 |
  | PVR (Excluding Pseudo Ads) | 新增 | 新增 |
  | TOP1 PVR | 新增 | 新增 |
  | TOP1 PVR (Excluding Pseudo Ads) | 新增 | 新增 |
  | TOP4 PVR | 新增 | 新增 |
  | TOP4 PVR (Excluding Pseudo Ads) | 新增 | 新增 |



## 预期收益【Required】

- **保障日常体验监控与异常归因：**补齐生服意图下广告因素的监控与归因分析能力，明确生服 LT loss 的劣化原因。



# **Request Detail | 需求详情**

## 前置依赖【Recommended】

> 备注：是否存在前置依赖，若存在，需补充
> 
> 示例：前置依赖为ad_log上线，预计就绪时间为 1994-01-26

不涉及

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

无新增

| **Type \| 类型***（新增/沿用）* | **Name \| 名称** | **Description \| 描述** | **Remark \| 备注** |
|-|-|-|-|
| 沿用 | is_inner(必选) | [Search Ads Traffic Metrics](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2443&dataset-query-id=667828714)已有维度，是否内流：0=外流，1=内流 | 用于区分内外流查看指标  <br/>CASE WHEN [search_tab] = 'inner_flow_video' THEN 'inner_flow' else 'outer_flow' END |



### Metrics | 指标【Required】

> 备注：Required | 必须填写

<table><colgroup><col/><col/><col/><col/><col/><col/><col/></colgroup><thead><tr><th vertical-align="top"><b>Type | 类型</b><em>（新增/修改/下线）</em><b>[Required]</b></th><th vertical-align="top"><b>Name | 名称[Required]</b></th><th vertical-align="top"><b>Description | 描述</b><em>(字段业务含义，枚举值)</em><b>[Required]</b></th><th vertical-align="top"><b>Data Source | 数据源</b><em>(来源表)</em><b>[Required] (必须提供明确的数据资产/Datapi链接)</b></th><th vertical-align="top"><b>Calculation Logic | 计算逻辑</b><em>(取数口径)</em><b>[Recommended]</b></th><th vertical-align="top"><b>dimension | (应用到哪个)维度[Recommended]</b></th><th vertical-align="top"><b>Remark | 备注[Optional]</b></th></tr></thead><tbody><tr><td vertical-align="top">新增</td><td vertical-align="top">local_service_adload (Excluding Pseudo Ads)</td><td vertical-align="top">生服意图排除伪广告后的adload</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a></li></ul></td><td vertical-align="top"><b>sum([show_count] - [pseudo_ads_show_count]) (is_local_service_poi_strong_intent = 1) / sum([search_result_show_cnt]) (is_local_service_poi_strong_intent = 1)</b></td><td vertical-align="top">is_inner</td><td vertical-align="top"></td></tr><tr><td>新增</td><td>local_service_adload(去重)</td><td>生服意图去重后的adload</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a></li></ul></td><td><b>sum([show_num]) (is_local_service_poi_strong_intent = 1)/ sum([search_result_show_num])((is_local_service_poi_strong_intent = 1))</b></td><td vertical-align="top">is_inner</td><td></td></tr><tr><td>新增</td><td>local_service_adload(去重excluding pseudo ads)</td><td>生服意图排除伪广告且去重后的adload</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a></li></ul></td><td><b>sum([show_num]-[pseudo_ads_show_num])(is_local_service_poi_strong_intent = 1)/sum([search_result_show_num])(is_local_service_poi_strong_intent = 1)</b></td><td vertical-align="top">is_inner</td><td></td></tr><tr><td>新增</td><td>local_service_PVR</td><td>生服意图PVR</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a>、<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_ecom_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0</a></li></ul></td><td><b>sum([show_valid_pv])(is_local_service_poi_strong_intent = 1) / sum([case when ( search_tab in ( 'tiktok_general', 'musically_general', 'tiktok_video', 'musically_video', 'tiktok_mall', 'tiktok_ecom', 'musically_live', 'tiktok_live', 'tiktok_product_detail', 'tiktok_product', 'tiktok_store', 'tiktok_store_tab', 'tiktok_mall_photo_search', 'tiktok_mall_live_tab', 'tiktok_showcase', 'tiktok_fashion', 'tiktok_flash_sale', 'tiktok_brand_diskon' ) or search_tab like 'tiktok_ecom_%' ) then [Search PV] else 0 end])(is_local_service_poi_strong_intent = 1)</b></td><td vertical-align="top">is_inner</td><td></td></tr><tr><td>新增</td><td>local_service_PVR (Excluding Pseudo Ads)</td><td>生服意图排除伪广告后的PVR</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a>、<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_ecom_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0</a></li></ul></td><td><b>sum(if([Search Tab]='inner_flow_video',[Inner Ad Show PV],[ad_show_pv_without_pseudo_ads]))(is_local_service_poi_strong_intent = 1) / sum(if([Search Tab]='inner_flow_video',[Inner Search PV],[Outer Search PV]))(is_local_service_poi_strong_intent = 1)</b></td><td vertical-align="top">is_inner</td><td></td></tr><tr><td>新增</td><td>local_service_top1_PVR</td><td>生服意图首位PVR</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a>、<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_ecom_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0</a></li></ul></td><td><b>sum([g_pos_0_ad_show_pv]) (is_local_service_poi_strong_intent = 1)/ sum([Outer Search PV])(is_local_service_poi_strong_intent = 1)</b></td><td vertical-align="top">is_inner</td><td></td></tr><tr><td>新增</td><td>local_service_top1_PVR(Excluding Pseudo Ads)</td><td>生服意图排除伪广告后的首位PVR</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a>、<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_ecom_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0</a></li></ul></td><td><b>sum([g_pos_0_ad_show_pv_without_pseudo_ads])(is_local_service_poi_strong_intent = 1) / sum([Outer Search PV])(is_local_service_poi_strong_intent = 1)</b></td><td vertical-align="top">is_inner</td><td></td></tr><tr><td>新增</td><td>local_service_top4_PVR</td><td>生服意图top4 PVR</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a>、<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_ecom_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0</a></li></ul></td><td><b>sum([g_pos_0_to_3_ad_show_pv]) (is_local_service_poi_strong_intent = 1)/ [Search PV](is_local_service_poi_strong_intent = 1)</b></td><td vertical-align="top">is_inner</td><td></td></tr><tr><td>新增</td><td>local_service_top4_PVR(Excluding Pseudo Ads)</td><td>生服意图排除伪广告后的top4 PVR</td><td vertical-align="top"><ul><li>is_local_service_poi_strong_intent字段（生服意图）：Hive-db-0.Hive-sql-0；</li><li>其他字段沿用traffic数据集现有数据源：<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_metrics_di_utc0</a>、<a href="https://dataleap-sg.tiktok-row.net/coral/datamap/detail?from=coral_copy_link&amp;groupName=alisg&amp;qualifiedName=HiveTable%3A%2F%2F%2Fad_dwa%2Fdwa_search_traffic_ecom_metrics_di_utc0%406#group=alisg">ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0</a></li></ul></td><td><b>sum([g_pos_0_to_3_ad_show_pv_without_pseudo_ads]) (is_local_service_poi_strong_intent = 1)/ [Search PV](is_local_service_poi_strong_intent = 1)</b></td><td vertical-align="top">is_inner</td><td></td></tr></tbody></table>



### 数据预研SQL【Recommended】

> 备注：建议提需前可以自行跑数，对数据结果有预期，避免口径不对导致的复工

不涉及
