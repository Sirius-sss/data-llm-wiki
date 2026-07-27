---
business: search
type: dataset
title: "TTSA Vertical Traffic Dataset( Global ,UTC0)"
created: "2026-07-24"
updated: "2026-07-26"
description: "Aeolus dataset 1274164，用于消费 TTSA vertical traffic / search ads 垂直意图流量与广告指标，模型由 SQL node 与 DWA view join 组成，默认按 UTC0 p_date 过滤。"
owner: "gezhipeng"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1274164"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1"
status: "verified"
tags:
  - dataset
  - vertical-intent
  - aeolus
---

# Dataset: `TTSA Vertical Traffic Dataset( Global ,UTC0)`

## 数据集信息

- Dataset ID：`1274164`
- App ID：`801258`
- Region：`sg`
- Owner：`gezhipeng` / `Search Ads DE`
- 风神数据集链接：[TTSA Vertical Traffic Dataset( Global ,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中 roleList 包含 `view_only_role`、`write_role`、`read_role`；本页只记录读取到的消费层元数据，不代表授权执行写入。

## 模型关系

- 模型类型：hybrid / joined sources；Aeolus `modelType=1`，`linkConf` 存在。
- Source nodes：SQL node `Hive-sql-0` 读取 `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0`；table node 读取 `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view`。
- Join keys：共 26 个字段，核心包括 `country_code`、`search_tab`、`is_active_search`、`label_level1/2/3`、`ecom_intent_cate`、`zone`、各 vertical intent/tag、`p_date`、`app_code`；全量 join 字段见 raw 平台检查。
- Computed fields：消费层存在 ratio、折叠分类、意图修正字段与行业 without promote 系列派生指标；字段级表达式以全量字段热度 CSV 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList=[]`。
- Physical table fallback：SQL node 物理来源 `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0`，view node 逻辑来源 `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view`。
- Required row filters：SQL node 使用 `p_date = ${date}`；view node row filter 为 `p_date = ${date}`。
- 分区 / region / zone：UTC0 日粒度；`ad_dm` 物理表分区为 `p_date`、`zone`，view 暴露 `p_date` 字段与 `zone` 维度。
- Sync / refresh dependency：dataset sync frequency 为 daily，schedule time `00:00`，queue `root.virtual_ad_dw`，monitor user `gezhipeng`。
- Caveat：字段页沉淀的是 Aeolus 消费层字段与表达式；底表 view SQL 与物理表字段口径以 table 页面和 raw SQL 为准。

## 业务场景以及举例

- 适合回答：TTSA vertical traffic 的 search PV、广告展现、点击、转化、消耗、PVR / CTR / CVR / CPA / CPPV，以及 Travel / Auto / Gaming / Ent / Fintech / Finserv / Edu 等垂直意图拆分。
- 不适合回答：底层广告事件逐条重算、非当前 dataset 暴露字段的临时口径、或需要变更上游生产 SQL 的任务。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `search_tab`、`country_code`、`zone` 和 `travel_intent_fix` 看 search PV 与 PVR；按 `Ind_Cate` / `Ind_Cate (With Ecom)` 看行业折叠；按 without promote 系列衡量去促销口径下的消耗与转化。

## 白皮书

- 白皮书 / 飞书文档：未核到；Aeolus `demoUrl` 为空。
- 白皮书说明：当前只从 Aeolus dataset model info、dataset fields 与 Coral / Hive metadata 编译，未发现独立白皮书入口。

## 相关看板链接

- [DataHub Common / TTSA Vertical Traffic Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2449)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面
- Pipelines：[pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0](/wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md)

- Tables：[ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md)
- Metrics：热门 core 指标 90 个，示例：[search_pv](/wiki/search/metrics/core/search-pv.md), [Search CPM1](/wiki/search/metrics/core/search-cpm1.md), [PVR](/wiki/search/metrics/core/pvr.md), [Dollar Cost](/wiki/search/metrics/core/dollar-cost-display.md), [CTR](/wiki/search/metrics/core/ctr.md), [CVR](/wiki/search/metrics/core/cvr.md), [CPPV](/wiki/search/metrics/core/cppv.md), [CPA](/wiki/search/metrics/core/cpa.md), [Travel_without_promote_CPM1](/wiki/search/metrics/core/travel-without-promote-cpm1.md), [Lead_auto_without_promote_CPM1](/wiki/search/metrics/core/lead-auto-without-promote-cpm1.md), [Dollar Revenue](/wiki/search/metrics/core/dollar-revenue.md), [Travel_without_promote_PVR](/wiki/search/metrics/core/travel-without-promote-pvr.md), [travel_show_valid_pv_without_promote](/wiki/search/metrics/core/travel-show-valid-pv-without-promote.md), [Lead_auto_without_promote_PVR](/wiki/search/metrics/core/lead-auto-without-promote-pvr.md), [app_gaming_show_valid_pv_without_promote](/wiki/search/metrics/core/app-gaming-show-valid-pv-without-promote.md), [Gaming_without_promote_PVR](/wiki/search/metrics/core/gaming-without-promote-pvr.md), [lead_auto_show_valid_pv_without_promote](/wiki/search/metrics/core/lead-auto-show-valid-pv-without-promote.md), [ent_show_valid_pv_without_promote](/wiki/search/metrics/core/ent-show-valid-pv-without-promote.md), [Ent_without_promote_PVR](/wiki/search/metrics/core/ent-without-promote-pvr.md), [travel_show_without_promote](/wiki/search/metrics/core/travel-show-without-promote.md), [travel_convert_count_without_promote](/wiki/search/metrics/core/travel-convert-count-without-promote.md), [Travel_without_promote_Dollar_Cost](/wiki/search/metrics/core/travel-without-promote-dollar-cost.md), [Travel_without_promote_CTCVR](/wiki/search/metrics/core/travel-without-promote-ctcvr.md), [Travel_without_promote_CPPV](/wiki/search/metrics/core/travel-without-promote-cppv.md), [Travel_without_promote_CPA](/wiki/search/metrics/core/travel-without-promote-cpa.md)；另有 65 个字段见对应 core/other 目录。
- Dimensions：热门 core 维度 36 个，示例：[p_date](/wiki/search/dimensions/core/p-date.md), [search_tab](/wiki/search/dimensions/core/search-tab.md), [is_active_search](/wiki/search/dimensions/core/is-active-search.md), [zone](/wiki/search/dimensions/core/zone.md), [travel_tag](/wiki/search/dimensions/core/travel-tag.md), [travel_intent_fix](/wiki/search/dimensions/core/travel-intent-fix.md), [auto_tag](/wiki/search/dimensions/core/auto-tag.md), [auto_intent_fix](/wiki/search/dimensions/core/auto-intent-fix.md), [ent_intent_fix](/wiki/search/dimensions/core/ent-intent-fix.md), [fintech_intent](/wiki/search/dimensions/core/fintech-intent.md), [edu_intent](/wiki/search/dimensions/core/edu-intent.md), [finserv_intent](/wiki/search/dimensions/core/finserv-intent.md), [Ind_Cate (With Ecom)](/wiki/search/dimensions/core/ind-cate-with-ecom.md), [gaming_intent_fix](/wiki/search/dimensions/core/gaming-intent-fix.md), [ent_tag](/wiki/search/dimensions/core/ent-tag.md), [Ind_Cate](/wiki/search/dimensions/core/ind-cate.md), [gaming_tag](/wiki/search/dimensions/core/gaming-tag.md), [travel_intent](/wiki/search/dimensions/core/travel-intent.md), [auto_intent](/wiki/search/dimensions/core/auto-intent.md), [Region](/wiki/search/dimensions/core/region.md), [country_code](/wiki/search/dimensions/core/country-code.md), [gaming_intent](/wiki/search/dimensions/core/gaming-intent.md), [Country Code](/wiki/search/dimensions/core/country-code-display.md), [app_code](/wiki/search/dimensions/core/app-code.md), [label_level1](/wiki/search/dimensions/core/label-level1.md)；另有 11 个字段见对应 core/other 目录。
- Other fields：非热门指标 272 个落在 `/wiki/search/metrics/other/`；非热门维度 52 个落在 `/wiki/search/dimensions/other/`。

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点 `TTSA Vertical Traffic Analysis` 到 Aeolus dataset `1274164` 的映射。
- [aeolus-dataset-1274164-field-check-2026-07-24.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-24.md)：支撑 dataset id、字段总数、角色分布和 Top 20 字段摘要。
- [aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)：支撑全量 450 个字段的 role、type、表达式、说明、heat 与 core / other 分类。
- [ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md](/raw/references/ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md)：支撑 owner、model info、source nodes、join fields、required filters、sync、底表和视图信息。
- [ttsa-vertical-traffic-dataset-sql-node-2026-07-24.sql](/raw/code/ttsa-vertical-traffic-dataset-sql-node-2026-07-24.sql)：支撑 Aeolus SQL node 从 `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` 取数的事实。
- [dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view-producer-307052059-sg-2026-07-24.sql](/raw/code/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view-producer-307052059-sg-2026-07-24.sql)：支撑 DWA view 的上游、分组和聚合逻辑。
