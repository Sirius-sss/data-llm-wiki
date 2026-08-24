---
business: search
type: dataset
title: "Search Ads Traffic Metrics"
created: "2026-07-26"
updated: "2026-08-21"
description: "DataHub Common 节点「Search Traffic Metrics(Inner &Out Flow)」对应的 Aeolus dataset，字段覆盖 27 个维度和 607 个指标。"
owner: "liuhaotian.leeyx"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1276137"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1276137?appId=801258&belong=1"
time_grain: "daily"
sla: "T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 21:58）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `Search Ads Traffic Metrics`

## 数据集信息

- Dataset ID：`1276137`
- App ID：`801258`
- Region：`sg`
- Owner：`liuhaotian.leeyx` / `Search Ads DE`
- 风神数据集链接：[Search Ads Traffic Metrics](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1276137?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-2（最新成功业务时间 2026-08-19 00:00:00，完成于 2026-08-20 21:58:00；查询时间 2026-08-21 17:42:42 CST；较当前日期差 2 天，完成距当前约 19.7h；存在 6 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date, search_new_source, zone, country_code, app_id, is_standalone_toko
- 粒度说明：基于现有模型关系中的关联键归纳；完整粒度仍以 Aeolus model info / raw 证据为准。
- 粒度 caveat：如 join 后粒度放大或字段表达式变化，需要回到模型关系和 raw 证据复核。

## 模型关系

- 模型类型：joined sources / hybrid model。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dwa.dwa_search_traffic_metrics_di_utc0"]
    source_2["Hive | FACT<br/>ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0"] -->|"join / model"| source_1
    source_3["Hive | FACT<br/>ad_dm.dm_search_delivery_ads_metrics_utc0_di_view"] -->|"join / model"| source_1
    source_1 --> dataset["Dataset<br/>Search Ads Traffic Metrics"]
```

- Source nodes：node1(table): [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)；node2(table): [ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)；node3(table): [ad_dm.dm_search_delivery_ads_metrics_utc0_di_view](/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md)。
- 关联方式与关联键：`p_date = p_date`、`search_new_source = case when app_id[dwa_search_traffic_ecom_metrics_di_utc0] in(573733,921108) then coalesce(search_new_source[dwa_search_traffic_ecom_metrics_di_utc0],'') else search_new_source[dwa_search_traffic_ecom_metrics_di_utc0] end`、`zone = zone`、`country_code = country_code`、`case when app_idin (573733,921108) then'toko_mall' else search_tab end = case when app_id[dwa_search_traffic_ecom_metrics_di_utc0]in (573733,921108) then'toko_mall' else search_tab[dwa_search_traffic_ecom_metrics_di_utc0] end`、`app_id = app_id`、`is_standalone_toko = is_standalone_toko`。
- Computed fields：字段清单中维度 27 个、指标 607 个；示例维度 `p_date`、`COUNTRY_CODE`、`is_active_search`、`Region`、`is_inner(必选)`、`If Monetize`、`Search Tab`、`Search Channel`、`Country Code`、`p_date_traffic`；示例指标 `Outer Search PV`、`Inner Search PV`、`Dollar Cost`、`Outer Ad Show PV`、`Adload(去重)`、`PVR`、`inner_cost_penetration`、`Search CPM1`、`CPM2`、`ASN(未去重)`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、[ad_dm.dm_search_delivery_ads_metrics_utc0_di_view](/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dwa.dwa_search_traffic_metrics_di_utc0`、`ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`、`ad_dm.dm_search_delivery_ads_metrics_utc0_di_view`。
- Required row filters：`sg//ad_dwa//dwa_search_traffic_metrics_di_utc0.p_date = ${date}`、`sg//ad_dwa//dwa_search_traffic_ecom_metrics_di_utc0.p_date = ${date}`、`sg//ad_dm//dm_search_delivery_ads_metrics_utc0_di_view.p_date = ${date}`。
- 分区 / region / zone：分区字段 `p_date`；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `Search Traffic Metrics(Inner &Out Flow)`，canonical dataset 名称以 Aeolus 返回的 `Search Ads Traffic Metrics` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `Search Traffic Metrics(Inner &Out Flow)` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`COUNTRY_CODE`、`is_active_search`、`Region`、`is_inner(必选)`、`If Monetize`、`Search Tab`、`Search Channel`、`Country Code`、`p_date_traffic` 拆分 `Outer Search PV`、`Inner Search PV`、`Dollar Cost`、`Outer Ad Show PV`、`Adload(去重)`、`PVR`、`inner_cost_penetration`、`Search CPM1`、`CPM2`、`ASN(未去重)`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：未核到
- 白皮书说明：Aeolus dataset model info 中未发现 `demoUrl`。

## 相关看板链接

- [DataHub Common / Search Traffic Metrics(Inner &Out Flow)](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2443)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、[ad_dm.dm_search_delivery_ads_metrics_utc0_di_view](/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)
- Playbooks：[traffic-dataset-fabric-model](/wiki/search/playbooks/traffic-dataset-fabric-model.md)：说明本 dataset 中纯广告指标、流量指标和混合派生指标的 Fabric 建模边界。

## 证据

- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑 2026-07-29 对当前 3 个 source node、Fabric view 分支和 upstream table 页的补充。
- [traffic-dataset-fabric-model-tech-design-2026-08-21.md](/raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md)：支撑本 dataset 的 Fabric 广告 view、纯广告指标从广告底表 / view 出、`Ad PV` / `Search PV` 保留原链路和 `0.04%` diff caveat。
- [traffic-dataset-fabric-ad-metric-guide-2026-08-21.md](/raw/references/traffic-dataset-fabric-ad-metric-guide-2026-08-21.md)：支撑本 dataset 属于四个已改造流量数据集之一，可新增纯广告打平指标。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
