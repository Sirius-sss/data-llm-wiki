---
business: "search"
type: dataset
title: "Search Shop Ads Placement Perspective Dataset"
created: "2026-08-18"
updated: "2026-08-21"
description: "DataHub Closed Loop 节点 Search Shop Ads Placement Perspective Dataset 对应的 placement 视角 dataset，SQL 模型读取 shop order、M10n overture、ecom metrics 和 shop scenario 依赖。"
owner: "gongchengkai.gck"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1274147"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274147?appId=801258&belong=1"
time_grain: "daily"
sla: "T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 22:01）"
status: "partial"
tags:
  - dataset
  - aeolus
  - closed-loop
  - shop-ads
---

# Dataset: `Search Shop Ads Placement Perspective Dataset`

## 数据集信息

- Dataset ID：`1274147`
- App ID：`801258`
- Region：`sg`
- Owner：`gongchengkai.gck`
- 风神数据集链接：[Search Shop Ads Placement Perspective Dataset](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274147?appId=801258&belong=1)
- 数据集状态 / 权限：authorized；本页记录只读平台元数据。
- 时间粒度：daily
- SLA：T-2（最新成功业务时间 2026-08-19 00:00:00，完成于 2026-08-20 22:01:06；查询时间 2026-08-21 17:42:42 CST；较当前日期差 2 天，完成距当前约 19.7h；存在 2 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date + dataset 暴露维度
- 粒度说明：当前页面只明确核到分区过滤；更细业务粒度未展开。
- 粒度 caveat：未重新查询平台，未获取到的业务主键保持待验证。

## 模型关系

- 模型类型：SQL node。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0"]
    source_2["Hive | FACT<br/>ad_dwd.dwd_search_toko_order_info_di_utc0"] -->|"model relation 未展开"| source_1
    source_3["Hive | FACT<br/>ad_dm.dm_overseas_shop_m10n_overture_dataset_di_utc0"] -->|"model relation 未展开"| source_1
    source_4["Hive | FACT<br/>ttmp_ecom.app_shop_scenario_order_stats_di_global_view"] -->|"model relation 未展开"| source_1
    source_5["Hive | DIM<br/>ttmp_ecom.dim_overseas_shop_m10n_shop_utc0"] -.->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>Search Shop Ads Placement Perspective Dataset"]
```

- Source nodes：SQL node 读取 `ad_dwd.dwd_search_toko_order_info_di_utc0`、`ad_dm.dm_overseas_shop_m10n_overture_dataset_di_utc0`、`ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`、`ttmp_ecom.app_shop_scenario_order_stats_di_global_view`、`ttmp_ecom.dim_overseas_shop_m10n_shop_utc0`。
- 关联方式与关联键：未展开；本次只核到 SQL lineage source tables。
- Computed fields：字段清单中维度 59 个、指标 207 个；示例维度 `p_date`、`is_delivery_psa_1d`、`operation_region`、`operation_country`；示例指标 `direct_GPM(Total show)`、`direct GPM Ratio(Total Show)`、`show_count(exclude no_lift)`、`ecom adload(exclude no_lift)`、`revenue/cost`。

## 底表以及相关依赖项

- Backing tables：`ad_dwd.dwd_search_toko_order_info_di_utc0`、`ad_dm.dm_overseas_shop_m10n_overture_dataset_di_utc0`、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)、`ttmp_ecom.app_shop_scenario_order_stats_di_global_view`、`ttmp_ecom.dim_overseas_shop_m10n_shop_utc0`。
- Backing datasets：未获取到。
- Physical table fallback：未核到 Aeolus 物理表 fallback。
- Required row filters：模型信息显示 `p_date=${date}` 类分区过滤；完整过滤以 raw 证据和 Aeolus model info 为准。
- 分区 / region / zone：Aeolus SG；UTC0 / Global。
- Sync / refresh dependency：Aeolus sync mode 为 increment；上游生产链路见 [shop ads delivery / order ETL -> Search Shop Placement datasets](/wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md)。
- Caveat：pipeline overview 已沉淀到 ETL / ODS / ttmp_ecom 权限边界；具体表页和无权限 view SQL 待后续补齐。

## 业务场景以及举例

- 适合回答：Closed Loop placement 视角的 direct GPM、ecom adload、show count、pseudo/no-lift 相关消费查询。
- 不适合回答：M10n overture 底表生产排障、shop scenario 订单明细重算。
- 典型用户：PM / DS / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、operation region / country、scenario / placement 相关维度查看 `direct_GPM(Total show)`、`ecom adload(exclude no_lift)`。

## 白皮书

- 白皮书 / 飞书文档：未获取到。
- 白皮书说明：Aeolus model info 未返回 demoUrl。

## 相关看板链接

- [DataHub Closed Loop / Search Shop Ads Placement Perspective Dataset](https://ttads-datahub-lark.tiktok-row.net/native/portal/19)：来自用户截图；本次未核到节点级 `id`。
- 看板过滤 / 默认口径：未获取到。

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md)
- Metrics：本次未为该 dataset 生成字段页。
- Dimensions：本次未为该 dataset 生成字段页。
- Pipelines：[shop ads delivery / order ETL -> Search Shop Placement datasets](/wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md)。

## 证据

- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 DataHub 截图映射、Aeolus dataset id、字段统计、source tables 和 sync mode。
- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本 dataset 上游 pipeline、producer task、SQL direct reads 和 ETL boundary caveat。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
