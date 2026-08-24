---
business: search
type: dataset
title: "Search Ecom Intent Traffic Dataset(Global,UTC0)"
created: "2026-07-26"
updated: "2026-08-21"
description: "DataHub Common 节点「Search Ecom Intent Analysis」对应的 Aeolus dataset，字段覆盖 45 个维度和 883 个指标。"
owner: "gezhipeng"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1292417"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292417?appId=801258&belong=1"
time_grain: "daily"
sla: "T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 23:13）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `Search Ecom Intent Traffic Dataset(Global,UTC0)`

## 数据集信息

- Dataset ID：`1292417`
- App ID：`801258`
- Region：`sg`
- Owner：`gezhipeng` / `Search Ads DE`
- 风神数据集链接：[Search Ecom Intent Traffic Dataset(Global,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292417?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-2（最新成功业务时间 2026-08-19 00:00:00，完成于 2026-08-20 23:13:48；查询时间 2026-08-21 17:42:42 CST；较当前日期差 2 天，完成距当前约 18.5h；存在 4 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：country_code, search_new_source, search_tab, zone, app_code, is_active_search, ecom_intent_cate, has_brand_intent
- 粒度说明：基于现有模型关系中的关联键归纳；完整粒度仍以 Aeolus model info / raw 证据为准。
- 粒度 caveat：如 join 后粒度放大或字段表达式变化，需要回到模型关系和 raw 证据复核。

## 模型关系

- 模型类型：joined sources / hybrid model。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0"]
    source_2["Hive | FACT<br/>ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view"] -->|"join / model"| source_1
    source_1 --> dataset["Dataset<br/>Search Ecom Intent Traffic Dataset(Global,UTC0)"]
```

- Source nodes：node1(sql): `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0`；node2(table): `ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view`。
- 关联方式与关联键：`country_code = country_code`、`search_new_source = search_new_source`、`search_tab = search_tab`、`zone = zone`、`app_code = app_code`、`is_active_search = is_active_search`、`ecom_intent_cate = ecom_intent_cate`、`has_brand_intent = has_brand_intent`、`p_date = p_date`。
- Computed fields：字段清单中维度 45 个、指标 883 个；示例维度 `p_date`、`Has Ecom Intent`、`Search Channel`、`Region`、`Search Tag`、`Country Code`、`search_tab`、`Is Active Search`、`app_code`、`Ecom Intent Category`；示例指标 `First Position PVR Outer Flow`、`First Position PVR Inner Flow`、`First Positino Non-Shop Ad Show PV Outer Flow`、`First Positino Non-Shop Ad Show PV Inner Flow`、`Top4 Positions Shop PVR Outer Flow`、`Top4 Positions Shop PVR Inner Flow`、`First Position Non-Shop PVR Outer Flow`、`First Position Non-Shop PVR Inner Flow`、`First Position PVR (Excluding Pseudo Ads) Outer Flow`、`First Position PVR (Excluding Pseudo Ads) Inner Flow`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0`、`ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view`。
- Required row filters：未核到。
- 分区 / region / zone：分区字段 `p_date`；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `Search Ecom Intent Analysis`，canonical dataset 名称以 Aeolus 返回的 `Search Ecom Intent Traffic Dataset(Global,UTC0)` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `Search Ecom Intent Analysis` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`Has Ecom Intent`、`Search Channel`、`Region`、`Search Tag`、`Country Code`、`search_tab`、`Is Active Search`、`app_code`、`Ecom Intent Category` 拆分 `First Position PVR Outer Flow`、`First Position PVR Inner Flow`、`First Positino Non-Shop Ad Show PV Outer Flow`、`First Positino Non-Shop Ad Show PV Inner Flow`、`Top4 Positions Shop PVR Outer Flow`、`Top4 Positions Shop PVR Inner Flow`、`First Position Non-Shop PVR Outer Flow`、`First Position Non-Shop PVR Inner Flow`、`First Position PVR (Excluding Pseudo Ads) Outer Flow`、`First Position PVR (Excluding Pseudo Ads) Inner Flow`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：未核到
- 白皮书说明：Aeolus dataset model info 中未发现 `demoUrl`。

## 相关看板链接

- [DataHub Common / Search Ecom Intent Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2442)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0](/wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md)
- Playbooks：[traffic-dataset-fabric-model](/wiki/search/playbooks/traffic-dataset-fabric-model.md)：说明本 dataset 中 ecom intent ad-side view 的纯广告指标新增、表达式打平和新旧指标对比流程。

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [traffic-dataset-fabric-model-tech-design-2026-08-21.md](/raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md)：支撑本 dataset 的 Fabric ad-side view 任务和同 Intent New 的建模方式。
- [traffic-dataset-fabric-ad-metric-guide-2026-08-21.md](/raw/references/traffic-dataset-fabric-ad-metric-guide-2026-08-21.md)：支撑本 dataset 属于四个已改造流量数据集之一，并支撑 `First Position VSA Click new` 纯广告指标新增示例。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
