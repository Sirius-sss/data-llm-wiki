---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0"
created: "2026-07-26"
updated: "2026-07-29"
description: "Search Ads Traffic Metrics 的电商流量 DWA 日表，按 p_date / zone 分区沉淀内外流电商内容展示、GMV、卡片体裁与本地生活 intent 相关 PV 聚合口径。"
owner: "xiangfeng.2025"
region: "sg, us-ttp, eu-ttp2, va"
data_layer: "DWA"
dorado_task_id: "Nfni1jGPf"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nfni1jGPf?project=global_1156"
status: "verified"
tags:
  - table
  - dwa
  - traffic
  - ecom
---

## Table: `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`

## 表描述

`ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` 是搜索流量电商内容聚合表，主要服务 [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) 的 ecom source node。它从 `ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0` 聚合内流 / 外流 search id 粒度电商内容展示、GMV、订单、商品卡 / 店铺卡 / 直播卡 / 视频卡等指标，并补充 session 画像与广告 show 关联信息。

需要特别注意：本表的 `ecom_content_show_pv` 是“至少有一次电商内容 show 的 search id 计数”，不是普通页面 PV；`is_local_service_poi_strong_intent_ecom_content_show_pv` 是当前 producer SQL 中基于 `dim_search_session_info_di_utc0.is_local_service_poi_strong_intent` 过滤后计算出来的本地生活强 intent ecom show PV。

## 表粒度

- 粒度：`p_date / zone / search_tab / search_new_source / country_code / app_id / is_standalone_toko` 下的日聚合电商流量指标。Catalog primary key 只写到 `search_tab, search_new_source, country_code`，但 producer SQL 最终 `GROUP BY` 还包含 `app_id` 和 `is_standalone_toko`，使用时不要只按 Catalog primary key 理解唯一性。
- 时间粒度：daily / UTC0。
- 粒度证据：Hive metadata、producer SQL `INSERT OVERWRITE ... PARTITION (p_date='${date}', zone='{{zone}}')`、内流 / 外流两段 SQL 以及最终 `GROUP BY search_tab, search_new_source, country_code, app_id, is_standalone_toko`。

## 主键

- 主键 / 去重键：Catalog primary key 为 `search_tab, search_new_source, country_code`；生产查询建议按 `p_date, zone, search_tab, search_new_source, country_code, app_id, is_standalone_toko` 理解唯一粒度。
- 常用 join key：`p_date`、`zone`、`search_tab`、`search_new_source`、`country_code`、`app_id`、`is_standalone_toko`。
- 唯一性 caveat：Aeolus dataset 与主 traffic source join 时会对 Toko app id 做 `search_tab='toko_mall'` 映射；跨 source join 不能只按原始 `search_tab` 做等值连接。

## 分区

- 分区字段：`p_date`、`zone`。
- 必带过滤：查询时必须至少带 `p_date`；生产任务主 SG 分支写 `zone=row`，cross-region 任务写动态 `zone`，消费 dataset 侧 join / required filter 还会带 `zone`。
- 分区 caveat：当前 Hive metadata latest partition 为 `p_date=20260727/zone=row`；cross-region task 会把 EU / US 来源写入 SG 表动态 `zone` 分区，replica_sync 会把 primary partition 同步到 VA。

## 开发任务链接

- 优先入口：[dwa_search_traffic_ecom_metrics_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nfni1jGPf?project=global_1156)（Oceanus Global node `Nfni1jGPf`）。
- Regional local task ids：main hsql `Nfni1jGPf` -> Singapore `304585842`、US-TTP `102627243`、EU-TTP2 `100030247`；cross-region Global node `Naeu8LtLo` -> Singapore `304585900`；replica_sync local task `305126866` 未返回 Global mapping。
- 任务 caveat：Oceanus Global node `Nfni1jGPf` 当前平台状态为 `modified`，最近更新时间 `2026-07-29 07:51:05`，update user `lizhuorui.7716`；cross-region node `Naeu8LtLo` 当前状态为 `unmodified`，最近更新时间 `2026-07-16 03:08:04`。SG local Dorado project id 是 `150000021`，Global URL project 是 `global_1156`，两者不要混用。

## 表机房同步信息

- 平台展示机房：Singapore / US-TTP / EU-TTP2；VA 为 replica_sync 输出区域。
- DC / Zone：表分区包含 `zone`；主 SG producer 写 `zone=row`，cross-region loader 从 `eu2` / `us` 区域表读取后写入动态 `zone=eu/us`，replica_sync 输出到 VA 的动态 `zone` 分区。
- 副本 / 同步：
  - 主 producer：SG local task `304585842` 写 `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0[p_date=${date}, zone=row]`。
  - Cross-region loader：[dwa_search_traffic_ecom_metrics_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naeu8LtLo?project=global_1156) 读取 `eu2.ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0 where zone='eu'` 和 `us.ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0 where zone='us'`，写 SG 动态分区 `p_date, zone`。
  - Replica sync：local task `305126866` 执行 `copy overwrite ... from primary partition (p_date='${date}') to (VA)`，data output storageRegion 为 `va`。
- 同步表 / 传输表：`eu2/us/ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` -> `sg/ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0(p_date=${dynamic}, zone=${dynamic})`；`primary/ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0(p_date=${date})` -> `VA/ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0(p_date=${date}, zone=${dynamic})`。
- 同步 / 传输任务链接：[dwa_search_traffic_ecom_metrics_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naeu8LtLo?project=global_1156)；replica_sync `305126866` 未返回 Global node，正文不构造 local URL。
- DECC 工单与链接：唯一取证入口是 cross-region Global node `Naeu8LtLo` 的「源机房设置」/ `sourceRegionInfos`。源机房设置核到真正 DES-HDFS 同步表为 `dwa_search_traffic_overall_metrics_di_utc0`：US-TTP `DES-HDFS Database=7008798765637370159`、[DECC data 7569191967385534732](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569191967385534732)；EU-TTP2 `DES-HDFS Database=7224003337207841030`、[DECC data 7569204888463245580](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569204888463245580)。源机房设置中 `deccTransferJobId` 为空。
- 同步 caveat：`dorado decc datas` 只用于验证源机房设置里的 endpoint / Hive Table；不能用 task code、outputs 或目标表名搜索反推 DECC 结论。cross-region 与 replica_sync 角色不同，前者把 EU / US 侧分区汇入 SG 表，后者把 primary 分区复制到 VA。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md)、[ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)、[ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)。
- 调度直接上游：`304585672` / `dwd_search_traffic_ecom_metrics_di_utc0`、`304571239` / `dim_search_session_info_di_utc0`、`304585200` / `dwd_search_traffic_user_metrics_detail_di_utc0`。
- 直接下游：`304850106` / `TTMPSearchAds_SearchAdsTrafficMetrics_dwa_search_traffic_ecom_metrics_di_utc0_1785209733557_PROD`（[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) 托管任务）；`304835932` / `TTMPSearchAds_SearchShopAdsPlacementPerspectiveDataset_1761114525_PROD`；`306683304` / `Search Ads Traffic Metrics 迭代 Fabric 测试`；`305126866` / replica_sync to VA。
- Lineage caveat：这里的上下游是 SG local task `304585842` 的 Dorado scheduler depth=1 与 producer SQL direct-read 结果；更上游 ODS / DR / ByteLake 转储链路不在本页递归展开。

## 相近表差异

- 相比 [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：对方是 Search Ads Traffic Metrics 的主 traffic source，承载 search PV、inner / outer flow traffic、搜索结果 show/click 等通用流量指标；本表是 ecom source，聚合电商内容 show PV / show cnt、GMV、订单、卡片体裁和 Toko / local service intent 相关字段。
- 相比 [ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md)：对方是上游明细层，粒度到 `search_id / inner_search_id / is_ecom_content / nest_doc`；本表是 DWA 聚合层，面向 dataset / 看板消费，不适合反查单个 search id 明细。

## 相关页面

- [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)：消费本表作为 ecom table source node。
- [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md)：沉淀本表所在的 traffic / ecom / delivery ads 三分支 dataset pipeline。
- [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)：同一 dataset 的主 traffic source。
- [ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md)：本表 producer SQL 的核心 ecom 明细来源。
- [ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)：补充 authority 与 `is_local_service_poi_strong_intent` session 画像字段。
- [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)：用于判断 search id 是否有 shop ads show。

## 证据

- [dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md](/raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md)：本次重新取证，支撑最新 metadata、Global / local mapping、main / cross-region / replica task code 与 outputs、一跳上下游，以及 cross-region 源机房设置中的 DECC / DES-HDFS 结论。
- [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](/raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md)：支撑本表在本地生活 PVR 需求链路中的 producer / cross-region / replica_sync 补证。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑本表作为 Search Ads Traffic Metrics ecom source node，以及 producer SQL 直接上游表集合。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑早期 DataHub Common dataset model 下的表级 metadata、字段样例和 Common dataset 关系。
- [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md)：支撑早期 Oceanus Global 主开发节点和 cross-region 节点发现。
