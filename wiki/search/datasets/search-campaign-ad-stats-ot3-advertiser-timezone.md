---
business: "search"
type: dataset
title: "Search Campaign Ad Stats OT3 (Advertiser Timezone)"
created: "2026-08-18"
updated: "2026-08-21"
description: "DataHub Open Loop 节点 Search Campaign Ad Stats 对应的 advertiser timezone 口径 campaign / ad stats dataset，整合 search campaign、overture、billing ratio、广告主画像和 account 维表。"
owner: "liuhaotian.leeyx"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1279755"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1279755?appId=801258&belong=1"
time_grain: "daily"
sla: "T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 07:55）"
status: "partial"
tags:
  - dataset
  - aeolus
  - open-loop
---

# Dataset: `Search Campaign Ad Stats OT3 (Advertiser Timezone)`

## 数据集信息

- Dataset ID：`1279755`
- App ID：`801258`
- Region：`sg`
- Owner：`liuhaotian.leeyx`
- 风神数据集链接：[Search Campaign Ad Stats OT3 (Advertiser Timezone)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1279755?appId=801258&belong=1)
- 数据集状态 / 权限：authorized；本页记录只读平台元数据。
- 时间粒度：daily
- SLA：T-1（最新成功业务时间 2026-08-20 00:00:00，完成于 2026-08-21 07:55:09；查询时间 2026-08-21 17:42:42 CST；较当前日期差 1 天，完成距当前约 9.8h；存在 5 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：未获取到
- 粒度说明：未获取到
- 粒度 caveat：未重新查询平台。

## 模型关系

- 模型类型：SQL node + joined sources。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dm.dm_search_overture_ads_stats_di_utc0"]
    source_2["Hive | FACT<br/>ad_dm.dm_search_delivery_search_campaign_adv_stats_df_adverti..."] -->|"model relation 未展开"| source_1
    source_3["Hive | FACT<br/>ad_dm.dm_search_delivery_search_campaign_ad_stats_di_advertis..."] -->|"model relation 未展开"| source_1
    source_4["Hive | FACT<br/>ad_dm.dm_analytic_overseas_overture_ad_adengine_stats_adverti..."] -->|"model relation 未展开"| source_1
    source_5["Hive | FACT<br/>ad_dm.dm_search_overture_delivery_ad_stats_di_advertiser_time..."] -->|"model relation 未展开"| source_1
    source_6["Hive | FACT<br/>ad_dm.dm_search_delivery_search_campaign_ad_cumulative_metric..."] -->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>Search Campaign Ad Stats OT3 (Advertiser Timezone)"]
```

- Source nodes：SQL node 读取 search campaign stats、overture、billing ratio、advertiser profile 等多张表；另有 direct table nodes `ad_search.ad_dim_adid_exp_vid`、`ad_dm.dm_adgroup_billing_ratio_ot3d_di_advertiser_timezone`、`ad_dim.dim_search_campaign_adv_df_advertiser_timezone`、`ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0`。
- 关联方式与关联键：未展开；本次只核到 source table set。
- Computed fields：字段清单中维度 259 个、指标 161 个；示例维度 `p_date_1`、`ad_id`、`campaign_id`、`advertiser_id`、`advertiser_name`；示例指标 `send_count`、`show_count`、`click_count`、`Conversions`、`Dollar Cost`。

## 底表以及相关依赖项

- Backing tables：`ad_dm.dm_search_delivery_search_campaign_adv_stats_df_advertiser_timezone`、[ad_dim.dim_search_advertiser_profile_di_utc0](/wiki/search/tables/dim-search-advertiser-profile-di-utc0.md)、[ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md)、`ad_dm.dm_search_delivery_search_campaign_ad_stats_di_advertiser_timezone`、`ad_dim.dim_overseas_account_vertical_tag_alignment_df_utc0`、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、`ad_dm.dm_analytic_overseas_overture_ad_adengine_stats_advertiser_timezone`、`ad_dm.dm_search_overture_delivery_ad_stats_di_advertiser_timezone`、`ad_dm.dm_search_delivery_search_campaign_ad_cumulative_metrics_df_advertiser_timezone`、`ad_dm.dm_adgroup_billing_ratio_ot3d_di_advertiser_timezone`、`ad_search.ad_dim_adid_exp_vid`、`ad_dim.dim_search_campaign_adv_df_advertiser_timezone`、[ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md)。
- Backing datasets：未获取到。
- Physical table fallback：未核到 Aeolus 物理表 fallback。
- Required row filters：模型信息显示 advertiser timezone stats 的日级分区过滤；完整过滤以 raw 证据和 Aeolus model info 为准。
- 分区 / region / zone：Aeolus SG；advertiser timezone 口径。
- Sync / refresh dependency：Aeolus sync mode 为 full；上游生产链路见 [ad core ETL / adengine stats -> Search Campaign Ad Stats OT3](/wiki/search/pipelines/pipeline-ad-core-etl-to-search-campaign-ad-stats-ot3-advertiser-timezone.md)。
- Caveat：DataHub 截图展示名是 `Search Campaign Ad Stats`，Aeolus canonical name 带 `OT3 (Advertiser Timezone)`。

## 业务场景以及举例

- 适合回答：Open Loop campaign / ad 粒度下 advertiser timezone 口径的 send、show、click、conversion、cost 查询。
- 不适合回答：非 advertiser timezone 的实时投放监控，或 campaign 表生产链路排障。
- 典型用户：PM / DS / dashboard consumer。
- 查询 / 看板举例：按 `p_date_1`、`campaign_id`、`advertiser_id`、行业维度拆分 `show_count`、`click_count`、`Conversions`、`Dollar Cost`。

## 白皮书

- 白皮书 / 飞书文档：[Search Campaign Ad Stats OT3 白皮书](https://bytedance.larkoffice.com/wiki/PiMRwwtj9io9ufkyyEjctSminZd)
- 白皮书说明：链接来自 Aeolus `baseConf.demoUrl`。

## 相关看板链接

- [DataHub Open Loop / Search Campaign Ad Stats](https://ttads-datahub-lark.tiktok-row.net/native/portal/19)：来自用户截图；本次未核到节点级 `id`。
- 看板过滤 / 默认口径：未获取到。

## 相关页面

- Tables：[ad_dim.dim_search_advertiser_profile_di_utc0](/wiki/search/tables/dim-search-advertiser-profile-di-utc0.md)、[ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md)
- Metrics：本次未为该 dataset 生成字段页。
- Dimensions：本次未为该 dataset 生成字段页。
- Pipelines：[ad core ETL / adengine stats -> Search Campaign Ad Stats OT3](/wiki/search/pipelines/pipeline-ad-core-etl-to-search-campaign-ad-stats-ot3-advertiser-timezone.md)。

## 证据

- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 DataHub 截图映射、Aeolus dataset id、字段统计、source tables、sync mode 和白皮书链接。
- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本 dataset 上游 pipeline、producer task、SQL direct reads 和 ETL boundary caveat。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
