---
business: "search"
type: playbook
title: "Terminal 字段开发入口"
created: "2026-08-07"
updated: "2026-08-11"
description: "记录 Terminal 平台表清单、字段新增入口信息和开发审查规则。"
owner: "wangyuhan.linfin"
status: "partial"
tags:
  - playbook
  - development
  - terminal
---

# Playbook: `Terminal 字段开发入口`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| DataTerminal New Update (26Q3) | [Lark wiki](https://bytedance.larkoffice.com/wiki/PwjywidjiiMCCOkdlSocJsyCnfh) | 需要通过 AIME 新增字段、做 DataPi 字段透传、表达式字段、DECC channel access/update 时优先看。 | 已读取，revision `2376`。 |
| [One-Page] Data Terminal Platform | [Lark docx](https://bytedance.sg.larkoffice.com/docx/OTScdazuLoFh92xXzpBlsvdxgzf) | 需要理解 Terminal 平台定位、View / Column / Template 模型和 pipeline/base/extend 字段规则时优先看。 | 已读取，revision `3360`。 |
| AIME 字段新增入口 | [AIME](https://aime.tiktok-row.net/chat?source=3&order=3&listType=Template&spaceId=f8ec9fda-caae-4f4e-9dc3-4df44a96aa4b) | 命中 Terminal 表后，字段开发和 DECC 工单注册 / 更新的主入口。 | 已导入 raw 清单。 |

## 排障手册

- 适用问题：开发或评审字段、维度、指标新增时，目标表可能属于 Terminal 平台管理，不能直接按普通 Dorado 表处理。
- 定位路径：先用完整 `db.table` 对照 [terminal raw 清单](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)；命中后在开发方案或审查结论中明确该表开发应走 Terminal / AIME 流程。
- 判断标准：清单中 `库.表名` 与目标表完整名精确一致，即视为 Terminal 表；外部视图、合规视图、物理聚合和物理合并都按 Terminal 表处理。
- 修复 / 升级：Terminal / AIME 信息无法确认字段承载、owner 或上下游影响时，升级给清单 owner；只读核 lineage / producer / 同步证据时再补 Dorado、Oceanus、Coral，不把它们作为字段开发入口。

## 开发套路

- 适用开发：Terminal 清单表上的字段新增、维度新增、指标新增、字段描述变更、消费层字段暴露和字段口径补充。
- 标准步骤：先查目标表页 tags 是否已有 `terminal`；没有则用 raw 清单复核并补 tag；字段开发路径以 [Terminal 老入口](https://mis.tiktok-row.net/group/t6mfcyxoq/defaultGroup/view) 或 [AIME 字段新增入口](https://aime.tiktok-row.net/chat?source=3&order=3&listType=Template&spaceId=f8ec9fda-caae-4f4e-9dc3-4df44a96aa4b) 为准。
- 执行边界：Terminal / AIME 链接是字段开发入口信息，用于约束方案和提醒开发路径；agent 默认不主动打开平台、不提交字段变更、不执行线上写操作。
- 必查资产：[terminal raw 清单](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)、[table template](/template/table-template.md)；如目标表已有 wiki 表页，再复核表页 tags 和证据。
- 常见 caveat：Terminal 表多为更上游的表或外部视图；后续如果是这里清单里的表开发，走 Terminal 平替，不直接通过 Dorado 链接改任务；Dorado / Oceanus 只用于只读核证 producer、同步、lineage 或历史任务信息。

Terminal 是公共层数据资产的托管、运维、开放开发平台，不是普通 Dorado 编辑器。它在用户和 Dorado / Coral / DECC 之间承担缓存、协调与审核作用，适合多 region 代码一致、稳定、可复用的公共层任务；不稳定、复杂或强 app-layer 的任务不适合直接按 Terminal 入口开发。

平台把生产代码拆成私有框架模板和开放字段 / 属性。View entity 组合物理表和任务，可包含基础元数据、data columns、code template；Column 变更先形成 draft，提交后需要 owner review。Template 支持 `{{}}`、`range`、`if/else`，默认参数包含 `fields` 和 `view`。因此审查时必须看生成 SQL / diff，而不是只看字段清单。

### AIME 字段新增 / DataPi 透传

AIME 字段新增入口：[aime.tiktok-row.net](https://aime.tiktok-row.net/chat?source=3&order=3&listType=Template&spaceId=f8ec9fda-caae-4f4e-9dc3-4df44a96aa4b)。

新增 Datapi 字段并透传时，可向 AIME 表达 `我需要新增字段 xxx 到表 ttt`。AIME 会从目标表向上搜索字段，优先搜索左表；若字段已存在则向下透传。若搜索到 Core-ETL view `ad_dwd.dwd_adengine_ad_log_hi_utc0_view`，AIME 会结合 DataPi 信息从 `dimension_data`、`metric_data_int`、`metric_data_double` 中选择取数路径，并制定下游聚合策略。默认下游聚合为维度 group by、指标 sum。

表达式新增字段时，AIME 会向上搜索表达式依赖字段，在最早公共节点部署表达式并继续透传。若下游存在聚合节点，必须明确 aggregate function；未提供聚合函数时不能默认套用维度 group by 或指标 sum。

### Pipeline / Base / Extend 规则

Pipeline 可通过更新 `ad_dwd.dwd_adengine_ad_log_hi_utc0_view` 批量添加字段，并选择 `CasadeUpdate` 级联更新；当前教程描述只支持 passthrough。字段类型属性包括 `DIM` 和 `METRIC`。

Delivery / Base 典型表是 `ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` 和 `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`，默认 `DIM` group by、`METRIC` sum，DWA 侧还需要合规 channel。

Traffic / Base 典型表是 `ad_dwa.dwa_traffic_ads_detail_agg_stats_hi`，粒度固定，默认 `DIM` max、`METRIC` sum。Traffic / Extend 可能包含 brief stats 和 extend agg，brief stats 默认 `DIM` group by、`METRIC` sum，extend agg 可能涉及 passthrough 或 extra dim concat。

### DECC / AutoDeploy

Terminal / AIME 已具备 DECC 工单申请注册功能。命中 Terminal 清单的表如果涉及 DECC channel access/update、字段新增后同步、合规视图或跨区表结构变更，必须走 Terminal 表开发，并通过 AIME 进行 DECC 工单注册；不要绕到 Dorado / Oceanus 单独注册或修改 DECC 工单。

这样做的原因是 Terminal 平台需要和线上开发平台保持同步。若不通过 AIME / Terminal 注册 DECC 工单，线上链路可能已经有 DECC 变更，但 Terminal 侧缺少同步后的合规信息，后续字段开发、review、AutoDeploy 和表结构 diff 审查都会失真。

平台不支持一张表同时绑定开发任务和合规 channel。EU / US 字段描述和 tag 已规范化，tag 优先使用 US。AutoDeploy 可能在 review 之外修改表结构，审查时要额外核表结构 diff、DECC 字段描述、tag、DECC data 名称和 Terminal / AIME 侧注册记录。

### Search case caveat

Search case 中，`dwd_overseas_search_stats_hourly` 新增 `user_side_g_pos` 后，`user_side_g_pos_4_plus_ad_show_count` 曾异常下跌；复盘根因为 `union all` 内外流列位置不一致导致字段错位，重测修复后外流数据恢复。Search Terminal 表字段新增时必须检查 `union all` 两侧列顺序，不能只看字段名是否出现。

全量 Terminal 用户面向表清单：

| BP | view_id | 类型 | 表名 | Owner | 描述 |
|---|---:|---|---|---|---|
| Traffic（19 张表） | 25 | 物理聚合 | `ad_dim.dim_analytics_creative_tag_df_utc0` | wangyuhan.linfin | 广告创意标签维度表，包含广告创意的标签信息，用于广告分析和运营。 |
| Traffic（19 张表） | 158 | 物理聚合 | `ad_dim.dim_traffic_user_latest_req_profile_did_df_utc0` | wangyuhan.linfin | 未填写 |
| Traffic（19 张表） | 41 | 物理聚合 | `ad_dim.dim_traffic_user_latest_req_profile_uid_df_utc0` | wangyuhan.linfin | 未填写 |
| Traffic（19 张表） | 39 | 物理聚合 | `ad_dim.dim_traffic_user_latest_req_profile_uid_did_app_di_utc0` | wangyuhan.linfin | UID+DID+APP粒度用户最新广告画像 |
| Traffic（19 张表） | 69 | 物理聚合 | `ad_dm.dm_traffic_ads_engage_stats_di_utc0` | wangyuhan.linfin | 未填写 |
| Traffic（19 张表） | 70 | 物理聚合 | `ad_dm.dm_traffic_ads_metrics_stats_hi_utc0` | wangyuhan.linfin | 广告类指标，从core_etl小时级产出 |
| Traffic（19 张表） | 72 | 物理聚合 | `ad_dm.dm_traffic_ads_performance_window_stats_di_utc0` | wangyuhan.linfin | 该表主要存储了不同应用代码、国家代码下的流量广告在特定时间窗口内的相关性能数据，包括点击数、展示数、不喜欢数、跳过数等各种统计指标，以及成本和用户相关的信息。 |
| Traffic（19 张表） | 275 | 物理聚合 | `ad_dm.dm_traffic_video_metrics_di_utc0` | wangyuhan.linfin | 广告数据集市中用于存储每日视频广告流量相关指标的天级增量表，包含播放量、点击率、转化率等核心指标 |
| Traffic（19 张表） | 18 | 其它 | `ad_dwa.dwa_traffic_user_ads_metrics_uid_did_app_di_utc0` | wangyuhan.linfin | ???????????????????????????????? ID??? ID??????????????????????????????????????? |
| Traffic（19 张表） | 67 | 物理聚合 | `ad_dwa.dwa_overseas_did_app_user_profile_daily_utc0` | wangyuhan.linfin | 未填写 |
| Traffic（19 张表） | 74 | 物理聚合 | `ad_dwa.dwa_overseas_uid_app_user_profile_daily_utc0` | wangyuhan.linfin | This table describes the users's profile data of non-China advertisement. |
| Traffic（19 张表） | 78 | 物理聚合 | `ad_dwa.dwa_traffic_ads_billing_split_extend_stats_di_utc0` | wangyuhan.linfin | 该表用于存储 DWA 流量广告相关的计费拆分扩展统计信息，包括广告类型、用户 ID、设备 ID、应用代码、创意 ID、广告 ID、广告系列 ID、广告主 ID、 |
| Traffic（19 张表） | 15 | 物理聚合 | `ad_dwa.dwa_traffic_ads_brief_stats_hi_utc0` | wangyuhan.linfin | ???????????????????????? ID??? ID???? ID?RIT???????????????????????????????????? |
| Traffic（19 张表） | 16 | 物理聚合 | `ad_dwa.dwa_traffic_ads_detail_agg_stats_hi` | wangyuhan.linfin | [Hourly] Ads Detailed Aggregation ｜The ads detailed aggregation table in Traffic Ads Pipeline, as th |
| Traffic（19 张表） | 17 | 物理聚合 | `ad_dwa.dwa_traffic_ads_extend_agg_stats_di_utc0` | wangyuhan.linfin | ???????????????????????????? ID??? ID??? ID??? ID???? ID ??????????????????????? |
| Traffic（19 张表） | 33 | 物理聚合 | `ad_dwa.dwa_traffic_ads_impression_uid_did_app_stats_di_utc0` | wangyuhan.linfin | 广告展示事件中用户（uid）和设备（did）维度的应用统计天级表，记录广告展示次数、曝光量等核心指标，支持广告投放效果分析与用户行为追踪，需合规审批及管理决策相 |
| Traffic（19 张表） | 154 | 物理聚合 | `ad_dwa.dwa_traffic_tiktok_engagement_extend_stats_di_utc0` | wangyuhan.linfin | 该表主要存储了与原生流量参与相关的各种统计数据，包括用户 ID、设备 ID、应用代码、进入来源、用户登录状态、国家代码、操作系统名称、操作系统版本、设备类型、是 |
| Traffic（19 张表） | 11 | 物理聚合 | `ad_dwd.dwd_adengine_delivery_behavior_server_dislike_event_log_hi_utc0` | wangyuhan.linfin | ???dislike????? |
| Traffic（19 张表） | 37 | 物理聚合 | `ad_dwd.dwd_traffic_ads_impresseion_log_hi_utc0` | wangyuhan.linfin | 该表记录了广告展示相关的信息，包括请求标识、会话标识、用户标识、设备标识、创意标识、广告标识等，还包含了一些与广告展示顺序、位置、时间戳相关的字段，以及广告间隙 |
| AdsCore（16 张表） | 171 | 物理聚合 | `ad_dwa.dwa_adengine_ad_di_advertiser_timezone` | wangyuhan.linfin | 未填写 |
| AdsCore（16 张表） | 178 | 物理聚合 | `ad_dwa.dwa_adengine_ad_ot3_di_advertiser_timezone` | wangyuhan.linfin | ad_id 粒度广告主时区ot3兑回统计表 |
| AdsCore（16 张表） | 180 | 物理聚合 | `ad_dwa.dwa_adengine_ad_ot7_di_advertiser_timezone` | wangyuhan.linfin | 未填写 |
| AdsCore（16 张表） | 168 | 物理聚合 | `ad_dwa.dwa_adengine_ad_rit_zone_di_advertiser_timezone` | wangyuhan.linfin | ad_id*rit*zone 粒度广告主时区统计表 |
| AdsCore（16 张表） | 174 | 物理聚合 | `ad_dwa.dwa_adengine_ad_rit_zone_ot3_di_advertiser_timezone` | wangyuhan.linfin | ad_id*rit*zone 粒度广告主时区ot3兑回统计表 |
| AdsCore（16 张表） | 176 | 物理聚合 | `ad_dwa.dwa_adengine_ad_rit_zone_ot7_di_advertiser_timezone` | wangyuhan.linfin | ad_id*rit*zone 粒度广告主时区ot7兑回统计表 |
| AdsCore（16 张表） | 172 | 物理聚合 | `ad_dwa.dwa_adengine_campaign_di_advertiser_timezone` | wangyuhan.linfin | campaign粒度广告主时区统计表 |
| AdsCore（16 张表） | 182 | 物理聚合 | `ad_dwa.dwa_adengine_campaign_ot3_di_advertiser_timezone` | wangyuhan.linfin | 未填写 |
| AdsCore（16 张表） | 183 | 物理聚合 | `ad_dwa.dwa_adengine_campaign_ot7_di_advertiser_timezone` | wangyuhan.linfin | campaign 粒度广告主时区ot7兑回统计表 |
| AdsCore（16 张表） | 170 | 物理聚合 | `ad_dwa.dwa_adengine_reporting_ad_di_advertiser_timezone` | wangyuhan.linfin | 模版计划广告主时区统计表 |
| AdsCore（16 张表） | 179 | 物理聚合 | `ad_dwa.dwa_adengine_reporting_ad_ot3_di_advertiser_timezone` | wangyuhan.linfin | 模版计划广告主时区ot3兑回统计表 |
| AdsCore（16 张表） | 181 | 物理聚合 | `ad_dwa.dwa_adengine_reporting_ad_ot7_di_advertiser_timezone` | wangyuhan.linfin | 模版计划广告主时区ot7兑回统计表 |
| AdsCore（16 张表） | 238 | 物理聚合 | `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1d_di_utc0` | wangyuhan.linfin | 垂直业务-汇总事实表-天级utc0时区细粒度汇总表 |
| AdsCore（16 张表） | 22 | 物理聚合 | `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` | wangyuhan.linfin | 未填写 |
| AdsCore（16 张表） | 19 | 物理合并 | `ad_dwd.dwd_adengine_ad_log_hi_utc0_view` | wangyuhan.linfin | the view of core-etl |
| AdsCore（16 张表） | 20 | 物理聚合 | `ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` | wangyuhan.linfin | temporary table for local aggregation｜temporary table for local aggregation (delivery pipeline) |
| App&Gaming（2 张表） | 224 | 物理聚合 | `ad_dm.dm_app_post_delivery_adengine_metric_di_utc0` | wangyuhan.linfin | 海外广告app投后指标汇总宽表 |
| App&Gaming（2 张表） | 196 | 物理聚合 | `ad_dwa.dwa_tt_performance_post_delivery_adengine_analysis_1d_di_utc0` | wangyuhan.linfin | 海外广告tiktok-performance投后指标 |
| Search（2 张表） | 24 | 物理聚合 | `ad_dwa.dwa_search_delivery_adengine_stats_di_utc0` | wangyuhan.linfin | 未填写 |
| Search（2 张表） | 23 | 物理聚合 | `ad_dwd.dwd_overseas_search_stats_hourly` | wangyuhan.linfin | --｜ |
| Shop（1 张表） | 118 | 物理聚合 | `ad_dwa.dwa_shop_m10n_delivery_creative_stats_global_di_utc0` | wuzhen.dora | [UTC0 time zone, global] Shop Ads advertising post-investment data, including TikTok (TTAM & Promote |
| T（1 张表） | 13 | 其它 | `addrd_test.test_dm_analytics_mac_report_di_utc0` | wangyuhan.linfin | 未填写 |
| Test（4 张表） | 14 | 其它 | `addrd_test.dm_analytics_mac_deepconv_uid_df_utc0_new` | wangyuhan.linfin | 未填写 |
| Test（4 张表） | 2 | 其它 | `addrd_test.dm_traffic_lt28_bucket_stats_di_utc0_test` | wangyuhan.linfin | A Test Table｜test updated description test |
| Test（4 张表） | 12 | 其它 | `addrd_test.ods_overseas_log_ad_stats_etl_pb_hourly_20220517_08_test` | wangyuhan.linfin | 未填写 |
| Test（4 张表） | 9 | 其它 | `addrd_test.row_purpose_test` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 194 | 外部视图 | `ad_dim.dim_ad_analytics_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 167 | 外部视图 | `ad_dim.dim_adengine_ad_analytics_df_advertiser_timezone` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 198 | 外部视图 | `ad_dim.dim_adengine_creative_analytics_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 202 | 外部视图 | `ad_dim.dim_app_ad_basic_info_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 211 | 外部视图 | `ad_dim.dim_app_ad_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 207 | 外部视图 | `ad_dim.dim_app_analytics_app_advertiser_dict_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 204 | 外部视图 | `ad_dim.dim_app_creative_shortdrama_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 221 | 外部视图 | `ad_dim.dim_app_monetization_label_result_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 217 | 外部视图 | `ad_dim.dim_app_ttop_minis_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 200 | 外部视图 | `ad_dim.dim_creative_material_ref_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 144 | 外部视图 | `ad_dim.dim_crm_cdl_account_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 219 | 外部视图 | `ad_dim.dim_crm_cdl_advertiser_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 209 | 外部视图 | `ad_dim.dim_measurement_arbitrage_advertiser_df_utc0_view` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 142 | 外部视图 | `ad_dim.dim_overseas_account_vertical_tag_alignment_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 129 | 外部视图 | `ad_dim.dim_overseas_ad` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 213 | 外部视图 | `ad_dim.dim_overseas_ad_latest_unpack_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 99 | 外部视图 | `ad_dim.dim_overseas_advertiser` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 135 | 外部视图 | `ad_dim.dim_overseas_creative` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 140 | 外部视图 | `ad_dim.dim_overseas_creative_product_relation_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 152 | 外部视图 | `ad_dim.dim_overseas_geb_test_user_df_utc0_view` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 188 | 外部视图 | `ad_dim.dim_overseas_inventory_type` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 192 | 外部视图 | `ad_dim.dim_overseas_overture_creative_product_relation_brief_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 137 | 外部视图 | `ad_dim.dim_overseas_overture_creative_product_tag_brief_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 109 | 外部视图 | `ad_dim.dim_overseas_pub_app` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 97 | 外部视图 | `ad_dim.dim_overseas_pub_country_code_relation_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 103 | 外部视图 | `ad_dim.dim_overseas_pub_exchange_rate` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 147 | 外部视图 | `ad_dim.dim_overseas_ttcdm_tiktok_item_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 85 | 外部视图 | `ad_dim.dim_shop_m10n_ad_global_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 101 | 外部视图 | `ad_dim.dim_shop_m10n_campaign_global_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 83 | 外部视图 | `ad_dim.dim_shop_m10n_creative_global_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 113 | 外部视图 | `ad_dim.dim_shop_m10n_shop_operation_region_mapping_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 122 | 外部视图 | `ad_dim.dim_traffic_user_active_did_app_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 150 | 外部视图 | `ad_dim.dim_traffic_user_active_did_app_di_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 38 | 外部视图 | `ad_dim.dim_traffic_user_latest_req_profile_uid_did_app_hi_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 225 | 合规视图 | `ad_dm.dm_traffic_ads_stats_des_adapt` | wangyuhan.linfin | This data contains ads delivery performance for traffic analysis which is needed |
| (未标注 bp)（53 张表） | 132 | 合规视图 | `ad_dm.dm_traffic_test_stats_des_adapt_di_utc0` | wangyuhan.linfin | This data contains the advertising traffic which is needed to sync to ROW for da |
| (未标注 bp)（53 张表） | 276 | 合规视图 | `ad_dm.dm_traffic_user_stats_des_adapt` | wangyuhan.linfin | This data contains user experience performance for traffic analysis which is nee |
| (未标注 bp)（53 张表） | 165 | 外部视图 | `ad_dwa.dwa_overseas_overture_adengine_stats_view_di_advertiser_timezone` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 81 | 外部视图 | `ad_dwa.dwa_overseas_overture_stats_creative_daily_split` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 116 | 外部视图 | `ad_dwa.dwa_shop_m10n_pseudo_ads_uplift_stats_di_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 75 | 外部视图 | `ad_dwa.dwa_traffic_ads_billing_split_stats_di_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 146 | 外部视图 | `ad_dwa.dwa_traffic_tiktok_detail_agg_stats_hi_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 124 | 外部视图 | `ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 32 | 外部视图 | `ad_dwd.dwd_traffic_ads_impression_first_impr_detail_temp_di_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 229 | 外部视图 | `ad_dwi.dwi_adengine_creative_dimension_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 93 | 外部视图 | `ad_dwi.dwi_shop_m10n_find_author_bind_shop_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 90 | 外部视图 | `ad_dwi.dwi_shop_m10n_find_bind_product_shop_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 88 | 外部视图 | `ad_dwi.dwi_shop_m10n_find_spu_shop_df_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 126 | 外部视图 | `ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 107 | 外部视图 | `ad_ods.ods_overseas_promote_data_ies_user_adv` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 49 | 外部视图 | `ad_ods.ods_rocketmq_eventbus_tiktok_commerce_ad_dislike_event_hi_utc0` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 111 | 外部视图 | `ecom.dim_slr_shop_base_hf_global` | wangyuhan.linfin | 未填写 |
| (未标注 bp)（53 张表） | 105 | 外部视图 | `ecom.dwd_prm_advertiser_agent_fee_df` | wangyuhan.linfin | 未填写 |

## 审查清单

- [ ] 已用完整 `db.table` 精确匹配 Terminal raw 清单。
- [ ] 命中 Terminal 表时，table page frontmatter `tags` 已包含 `terminal`。
- [ ] 字段新增 / 维度指标新增按 Terminal / AIME 开发路径处理，未把 Dorado 作为直接开发链接。
- [ ] 已看 AIME / Terminal 生成 SQL 或 diff，确认字段来源、类型、聚合规则和下游透传路径。
- [ ] 如果从 `ad_dwd.dwd_adengine_ad_log_hi_utc0_view` 或 DataPi map 取数，已确认 `dimension_data` / `metric_data_int` / `metric_data_double` 选择正确，并处理 map 字段类型和 cast。
- [ ] 如果是表达式字段，已明确下游聚合节点的 aggregate function。
- [ ] 如果涉及 `union all`，已检查所有分支列顺序、列数、类型和 alias 一致。
- [ ] 如果涉及 DECC channel / AutoDeploy，已通过 Terminal / AIME 注册或更新 DECC 工单，未绕到 Dorado / Oceanus 单独注册；已检查字段描述、tag、表结构 diff、DECC data 名称和是否一表双绑。
- [ ] Terminal / AIME 入口只作为开发信息和流程约束记录；agent 未主动提交字段变更或执行线上写操作。
- [ ] 需要只读核 producer、同步、lineage 时，相关命令和证据先落 `raw/`，再编译进 wiki。
- [ ] 如果本次修改了 `wiki/`，已同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：Terminal 表能不能直接去 Dorado 改？
  A：命中 Terminal 清单后，字段新增、维度指标新增和消费层字段暴露应走 Terminal / AIME 流程。Dorado / Oceanus / Coral 只用于只读核 producer、lineage、同步或历史任务。

- Q：AIME 说字段可从 DataPi 透传，就等于最终表可用了吗？
  A：不等于。仍需看 AIME 生成 SQL / diff、字段从 `dimension_data` / `metric_data_int` / `metric_data_double` 取数是否正确、下游聚合规则、DECC channel 和目标表字段暴露。

- Q：Search 表加字段最容易漏什么？
  A：`union all` 两侧列顺序。已有 case 证明字段名存在但列位置错位会导致指标异常下跌。

## 历史复盘

- 历史案例：`dwd_overseas_search_stats_hourly` 通过 Terminal 新增 `user_side_g_pos` 后，`user_side_g_pos_4_plus_ad_show_count` 出现异常下跌。
- 根因：内流 / 外流 `union all` 列位置不一致，新增字段造成列错位。
- 修正动作：修复外流列顺序并重测；本页将 `union all` 列顺序检查加入 Terminal 审查清单。
- 遗留风险：case 文档是二级证据；后续仍以官方 Terminal 教程和 AIME 实际生成 diff 为准。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| Terminal 最新教程整合 | [playbook-terminal-latest-tutorials-2026-08-07.md](/raw/references/playbook-terminal-latest-tutorials-2026-08-07.md) | [DataTerminal New Update (26Q3)](https://bytedance.larkoffice.com/wiki/PwjywidjiiMCCOkdlSocJsyCnfh)<br>[[One-Page] Data Terminal Platform](https://bytedance.sg.larkoffice.com/docx/OTScdazuLoFh92xXzpBlsvdxgzf)<br>[Search 字段新增 case](https://bytedance.larkoffice.com/wiki/NOVFwUaJHi2tHQkvraec5kBSnCe) | Terminal / AIME 字段新增、DataPi 透传、表达式字段、DECC channel access/update 和 Search 字段新增复盘。 | 已读取；Search case 作为二级复盘证据。 |
| Terminal 表清单 | [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md) | [Terminal 老入口](https://mis.tiktok-row.net/group/t6mfcyxoq/defaultGroup/view)<br>[AIME 字段新增入口](https://aime.tiktok-row.net/chat?source=3&order=3&listType=Template&spaceId=f8ec9fda-caae-4f4e-9dc3-4df44a96aa4b) | Terminal 表命中规则和全量用户面向表清单。 | 已导入 raw 清单。 |
| DECC 教程整合 | [playbook-decc-source-integration-2026-08-11.md](/raw/references/playbook-decc-source-integration-2026-08-11.md) | [DECC Quick Start 2026](https://bytedance.larkoffice.com/wiki/M7kkwL1tOipLBzkXA0ucK6Jlnz0)<br>[DECC / DES-HDFS 网关用户手册 V3](https://bytedance.larkoffice.com/wiki/Fcv2wCDS7iug01kQSTQchGETnpc) | DECC / DES-HDFS 基本流程、DECC data 与表结构链接区分、Terminal / AIME 必须注册 DECC 工单的流程约束。 | 已读取核心页面；部分一级链接待补证见 raw。 |
