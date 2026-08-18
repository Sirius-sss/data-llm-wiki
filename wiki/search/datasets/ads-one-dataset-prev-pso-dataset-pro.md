---
business: "search"
type: dataset
title: "Ads One Dataset (prev PSO Dataset Pro)"
created: "2026-08-18"
updated: "2026-08-18"
description: "DataHub Open Loop 节点 PSO Dataset Pro 对应的 Aeolus dataset，面向 Ads One / PSO 收入、成本、曝光点击等经营分析，模型读取 Overture creative analytics、account、salesman 和汇率依赖。"
owner: "mafangyuan.rd"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1277239"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1277239?appId=801258&belong=1"
status: "partial"
tags:
  - dataset
  - aeolus
  - open-loop
---

# Dataset: `Ads One Dataset (prev PSO Dataset Pro)`

## 数据集信息

- Dataset ID：`1277239`
- App ID：`801258`
- Region：`sg`
- Owner：`mafangyuan.rd`
- 风神数据集链接：[Ads One Dataset (prev PSO Dataset Pro)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1277239?appId=801258&belong=1)
- 数据集状态 / 权限：authorized；本页记录只读平台元数据。

## 模型关系

- 模型类型：joined sources / hybrid model。
- Source nodes：`ad_dm.dm_overseas_overture_creative_analytics_xdataset_di_utc0`、`ad_dm.dm_overseas_advertiser_department_salesman_non_promote_v2_df_utc0`、`ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0`、`ad_dm.dm_overseas_ref_app_dim_table_for_aeolus_non_partition_df_utc0`，以及读取 `ad_ods.ods_exchange_rate_exchange_rate_df_uct0` 的 SQL node。
- Join keys：未展开；本次只核到 dataset model source nodes。
- Computed fields：字段清单中维度 543 个、指标 263 个；示例维度 `p_date`、`Data Date`、`Advertiser Creation Time`、`Campaign Creation Time`、`Ad Group Creation Date`；示例指标 `Standard Ads Revenue`、`Brand Auction Ads Revenue`、`Cost (USD)`、`Impressions`、`Clicks (Destination)`。

## 底表以及相关依赖项

- Backing tables：`ad_dm.dm_overseas_overture_creative_analytics_xdataset_di_utc0`、`ad_dm.dm_overseas_advertiser_department_salesman_non_promote_v2_df_utc0`、[ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md)、`ad_dm.dm_overseas_ref_app_dim_table_for_aeolus_non_partition_df_utc0`、`ad_ods.ods_exchange_rate_exchange_rate_df_uct0`。
- Backing datasets：未获取到。
- Physical table fallback：未核到 Aeolus 物理表 fallback。
- Required row filters：模型信息显示 `p_date=${date}` 类分区过滤；完整过滤以 raw 证据和 Aeolus model info 为准。
- 分区 / region / zone：Aeolus SG；主要 source table 为日级分区。
- Sync / refresh dependency：Aeolus sync mode 为 increment；上游生产链路见 [ad core ETL / overture creative stats -> Ads One Dataset](/wiki/search/pipelines/pipeline-ad-core-etl-to-ads-one-dataset-prev-pso-dataset-pro.md)。
- Caveat：DataHub 截图展示名是 `PSO Dataset Pro`，Aeolus canonical name 为 `Ads One Dataset (prev PSO Dataset Pro)`。

## 业务场景以及举例

- 适合回答：Open Loop / Ads One / PSO 侧围绕收入、成本、曝光、点击、广告主和 account 维度的消费查询。
- 不适合回答：底表生产 SQL 改造、汇率链路追溯、字段级热度治理。
- 典型用户：PM / DS / dashboard consumer。
- 查询 / 看板举例：按日期、广告主、campaign、account 维度查看 `Cost (USD)`、`Impressions`、`Clicks (Destination)` 和各类 Ads Revenue。

## 白皮书

- 白皮书 / 飞书文档：[Ads One Dataset 白皮书](https://bytedance.feishu.cn/docs/doccnEN5DqLB3ZyvvOj5x9sTeZd)
- 白皮书说明：链接来自 Aeolus `baseConf.demoUrl`。

## 相关看板链接

- [DataHub Open Loop / PSO Dataset Pro](https://ttads-datahub-lark.tiktok-row.net/native/portal/19)：来自用户截图；本次未核到节点级 `id`。
- 看板过滤 / 默认口径：未获取到。

## 相关页面

- Tables：[ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md)
- Metrics：本次未为该 dataset 生成字段页。
- Dimensions：本次未为该 dataset 生成字段页。
- Pipelines：[ad core ETL / overture creative stats -> Ads One Dataset](/wiki/search/pipelines/pipeline-ad-core-etl-to-ads-one-dataset-prev-pso-dataset-pro.md)。

## 证据

- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 DataHub 截图映射、Aeolus dataset id、字段统计、source nodes、sync mode 和白皮书链接。
- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本 dataset 上游 pipeline、producer task、SQL direct reads 和 ETL boundary caveat。
