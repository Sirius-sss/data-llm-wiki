---
business: "search"
type: dataset
title: "Search Shop Ads Shop X Placement(Global,UTC0) SG"
created: "2026-08-18"
updated: "2026-08-21"
description: "DataHub Closed Loop 节点 Search Shop Ads Shop X Placement 对应的店铺 x placement 视角 dataset，整合 shop placement、shop tag、Toko shop、M10n shop stats 和 key strategic shop 维表。"
owner: "gongchengkai.gck"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1283139"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1283139?appId=801258&belong=1"
time_grain: "daily"
sla: "T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 04:26）"
status: "partial"
tags:
  - dataset
  - aeolus
  - closed-loop
  - shop-ads
---

# Dataset: `Search Shop Ads Shop X Placement(Global,UTC0) SG`

## 数据集信息

- Dataset ID：`1283139`
- App ID：`801258`
- Region：`sg`
- Owner：`gongchengkai.gck`
- 风神数据集链接：[Search Shop Ads Shop X Placement(Global,UTC0) SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1283139?appId=801258&belong=1)
- 数据集状态 / 权限：authorized；本页记录只读平台元数据。
- 时间粒度：daily
- SLA：T-1（最新成功业务时间 2026-08-20 00:00:00，完成于 2026-08-21 04:26:25；查询时间 2026-08-21 17:42:42 CST；较当前日期差 1 天，完成距当前约 13.3h；存在 6 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date + dataset 暴露维度
- 粒度说明：当前页面只明确核到分区过滤；更细业务粒度未展开。
- 粒度 caveat：未重新查询平台，未获取到的业务主键保持待验证。

## 模型关系

- 模型类型：logical table + SQL/table nodes。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dm.dm_search_shop_placement_perspective_simple_di_utc0"]
    source_2["Hive | FACT<br/>ad_dm.dm_search_shop_tag_df_utc0"] -->|"model relation 未展开"| source_1
    source_3["Hive | FACT<br/>ad_dm.dm_shop_m10n_shop_stats_label_global_df_utc0"] -->|"model relation 未展开"| source_1
    source_4["Hive | DIM<br/>ad_toko.dim_toko_shop_base_df_utc0"] -.->|"model relation 未展开"| source_1
    source_5["Hive | DIM<br/>ecom.dim_slr_shop_key_strategic_df_global"] -.->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>Search Shop Ads Shop X Placement(Global,UTC0) SG"]
```

- Source nodes：logical table；SQL node 读取 `ad_dm.dm_search_shop_placement_perspective_simple_di_utc0`；table nodes `ad_dm.dm_search_shop_tag_df_utc0`、`ad_dm.dm_shop_m10n_shop_stats_label_global_df_utc0`、`ecom.dim_slr_shop_key_strategic_df_global`；另有 SQL node 读取 `ad_toko.dim_toko_shop_base_df_utc0`。
- 关联方式与关联键：未展开；模型含 shop / Toko shop / strategic shop 相关节点。
- Computed fields：字段清单中维度 300 个、指标 242 个；示例维度 `p_date`、`shop_payment_30d`、`revenue`、`shop_search_tts_gmv_1d`；示例指标 `roi2_dollar_cost`、`pseudo_ads_direct_gmv`、`monetization_rate`。

## 底表以及相关依赖项

- Backing tables：`ad_dm.dm_search_shop_placement_perspective_simple_di_utc0`、`ad_dm.dm_search_shop_tag_df_utc0`、`ad_toko.dim_toko_shop_base_df_utc0`、`ad_dm.dm_shop_m10n_shop_stats_label_global_df_utc0`、`ecom.dim_slr_shop_key_strategic_df_global`。
- Backing datasets：未获取到。
- Physical table fallback：未核到 Aeolus 物理表 fallback。
- Required row filters：模型信息显示 `p_date=${date}` 类分区过滤；完整过滤以 raw 证据和 Aeolus model info 为准。
- 分区 / region / zone：Aeolus SG；UTC0 / Global。
- Sync / refresh dependency：Aeolus sync mode 为 full；上游生产链路见 [shop ads delivery / order ETL -> Search Shop Placement datasets](/wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md)。
- Caveat：pipeline overview 已沉淀到 ETL / ODS / ttmp_ecom 权限边界；具体表页和无权限 view SQL 待后续补齐。

## 业务场景以及举例

- 适合回答：Closed Loop 店铺 x placement 粒度的 ROI2、pseudo ads GMV、shop revenue、monetization rate 等消费查询。
- 不适合回答：shop tag 生产口径变更、Toko shop 映射排障、跨端 shop id 归因重算。
- 典型用户：PM / DS / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、shop、placement / entrance 相关维度查看 `roi2_dollar_cost`、`pseudo_ads_direct_gmv`、`monetization_rate`。

## 白皮书

- 白皮书 / 飞书文档：[Search Shop Ads Shop X Placement 白皮书](https://bytedance.larkoffice.com/wiki/YAMOwDBP8iJT5aka4dhcAxqOnUr?from=space_search)
- 白皮书说明：链接来自 Aeolus `baseConf.demoUrl`。

## 相关看板链接

- [DataHub Closed Loop / Search Shop Ads Shop X Placement](https://ttads-datahub-lark.tiktok-row.net/native/portal/19)：来自用户截图；本次未核到节点级 `id`。
- 看板过滤 / 默认口径：未获取到。

## 相关页面

- Tables：本次未创建对应 table 页面。
- Metrics：本次未为该 dataset 生成字段页。
- Dimensions：本次未为该 dataset 生成字段页。
- Pipelines：[shop ads delivery / order ETL -> Search Shop Placement datasets](/wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md)。

## 证据

- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 DataHub 截图映射、Aeolus dataset id、字段统计、source tables、sync mode 和白皮书链接。
- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本 dataset 上游 pipeline、producer task、SQL direct reads 和 ETL boundary caveat。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
