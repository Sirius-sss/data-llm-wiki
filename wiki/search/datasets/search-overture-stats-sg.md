---
business: "search"
type: dataset
title: "Search Overture Stats / TTSA Overture ads stats (Including Feeds)"
created: "2026-08-05"
updated: "2026-08-21"
description: "TTSA Overture cost/show 消费数据集，基于 dm_search_overture_ads_stats_di_utc0 和广告主/account/AIGC 维表，为 DataHub Overture 分预算行业分析提供日级查询。"
owner: "gezhipeng"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1244805"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1244805?appId=801258&belong=1"
time_grain: "hourly"
sla: "T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 09:08）"
status: "partial"
tags:
  - dataset
  - aeolus
  - overture
---

# Dataset: `Search Overture Stats / TTSA Overture ads stats (Including Feeds)`

## 数据集信息

- Dataset ID：`1244805`
- App ID：`801258`
- Region：`sg`
- Owner：`gezhipeng` / `Search Ads DE`
- 风神数据集链接：[TTSA Overture ads stats (Including Feeds)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1244805?appId=801258&belong=1)
- 数据集状态 / 权限：已通过 `aeolus list-authorized` 核到 view/write/read roles；本页只记录只读平台元数据，不代表已执行线上写入。
- 时间粒度：hourly
- SLA：T-1（最新成功业务时间 2026-08-20 00:00:00，完成于 2026-08-21 09:08:43；查询时间 2026-08-21 17:42:42 CST；较当前日期差 1 天，完成距当前约 8.6h；存在 4 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：advertiser_id, p_date, gcrm_account_id, creative_id
- 粒度说明：基于现有模型关系中的关联键归纳；完整粒度仍以 Aeolus model info / raw 证据为准。
- 粒度 caveat：如 join 后粒度放大或字段表达式变化，需要回到模型关系和 raw 证据复核。

## 模型关系

- 模型类型：joined sources / hybrid model。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dm.dm_search_overture_ads_stats_di_utc0"]
    source_2["Hive | FACT<br/>ad_dm.dm_creative_aigc_adlevel_delivery_stats_di_utc0"] -->|"join / model"| source_1
    source_3["Hive | FACT<br/>creative_media_tag"] -->|"join / model"| source_1
    source_4["Hive | DIM<br/>ad_dim.dim_overseas_smb_label_advertiser_utc0"] -.->|"join / model"| source_1
    source_5["Hive | DIM<br/>ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_..."] -.->|"join / model"| source_1
    source_6["Hive | DIM<br/>ad_dim.dim_search_advertiser_profile_di_utc0"] -.->|"join / model"| source_1
    source_1 --> dataset["Dataset<br/>Search Overture Stats / TTSA Overture ads stats (Including Feeds)"]
```

- Source nodes：[ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md), [ad_dim.dim_overseas_smb_label_advertiser_utc0](/wiki/search/tables/dim-overseas-smb-label-advertiser-utc0.md), [ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md), [ad_dim.dim_search_advertiser_profile_di_utc0](/wiki/search/tables/dim-search-advertiser-profile-di-utc0.md), [ad_dm.dm_creative_aigc_adlevel_delivery_stats_di_utc0](/wiki/search/tables/dm-creative-aigc-adlevel-delivery-stats-di-utc0.md)，另有 Aeolus SQL node 从 `ad_dm.dm_creative_aigc_adlevel_delivery_stats_di_utc0` 取 `creative_media_tag`。
- 关联方式与关联键：主事实表与 `dim_overseas_smb_label_advertiser_utc0` 按 `advertiser_id,p_date` left join；logical group 与 account 维表按 `gcrm_account_id=account_id`；与 advertiser profile 按 `advertiser_id,p_date`；与 AIGC SQL node 按 `creative_id,p_date`。
- Computed fields：`L3 Reporting Tag(Latest)`、`Search Dollar Revenue`、`Search Campaign Revenue`、`show_count`、`bpm_dollar_cost` 等字段以 Aeolus dataset fields 为准；本页不展开全量 416 个字段。

## 底表以及相关依赖项

- Backing tables：[ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md), [ad_dim.dim_overseas_smb_label_advertiser_utc0](/wiki/search/tables/dim-overseas-smb-label-advertiser-utc0.md), [ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md), [ad_dim.dim_search_advertiser_profile_di_utc0](/wiki/search/tables/dim-search-advertiser-profile-di-utc0.md), [ad_dm.dm_creative_aigc_adlevel_delivery_stats_di_utc0](/wiki/search/tables/dm-creative-aigc-adlevel-delivery-stats-di-utc0.md)
- Backing datasets：未使用；本次未核到 dataset 依赖。
- Physical table fallback：主事实表为 [ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md)。
- Required row filters：`ad_dm.dm_search_overture_ads_stats_di_utc0:p_date=${date}`、`ad_dim.dim_overseas_smb_label_advertiser_utc0:p_date=${date}`、`ad_dim.dim_search_advertiser_profile_di_utc0:p_date=${date}`。
- 分区 / region / zone：Aeolus SG；主事实表按 `p_date` 日分区；部分上游 DWA/DWI 含 `hour` / `zone` 分区。
- Sync / refresh dependency：主事实表 producer 为 Dorado `304586480` / Oceanus Global `LMpTeaVe`；`distcp_va_sg_dm_search_overture_ads_stats_di_utc0` / `304295327` 已核为 shell/common-template distcp，不含 DES-HDFS sourceRegionInfos，DECC 不适用。Aeolus refresh 耗时和 baseline 未在本次核到。
- Caveat：用户称为 Search Overture Stats，平台 canonical dataset 名为 `TTSA Overture ads stats (Including Feeds)`；本地文件名沿用用户此前指定的 `search-overture-stats-sg.md`。

## 业务场景以及举例

- 适合回答：按 `L3 Reporting Tag(Latest)`、广告主、国家、产品类型、delivery type 等维度分析 Overture cost/show/revenue。
- 不适合回答：Search Adengine relevance bucket 的生产口径；该口径在相邻的 [Search Adengine Stats](/wiki/search/datasets/search-adengine-stats-sg.md) 中。
- 典型用户：PM / DS / DE / DataHub dashboard consumer。
- 查询 / 看板举例：DataHub Overture 看板按 `L3 Reporting Tag(Latest)` 查看 cost 与 show，新增生服意图需求需在本链路补 `is_local_intent` 后才能正确切分。

## 白皮书

- 白皮书 / 飞书文档：[dataset demoUrl / doc](https://bytedance.larkoffice.com/wiki/DF5EwUIzqip8uVkjrtZcPp8Infb?from=space_search)
- 白皮书说明：Aeolus model info 暴露的 `demoUrl`，与用户当前给出的 DataHub/Wiki 链接不完全一致，需人工确认哪个是正式业务白皮书。

## 相关看板链接

- [DataHub / TTSA Overture ads stats](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2450&dataset-query-id=709431185)：来自 PRD 的目标消费入口。
- 看板过滤 / 默认口径：PRD 要求按 `L3 Reporting Tag` 和新增 `is_local_intent` 查看 cost/show；现有看板过滤未在本次自动解析。

## 相关页面

- Tables：[ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md), [ad_dim.dim_overseas_smb_label_advertiser_utc0](/wiki/search/tables/dim-overseas-smb-label-advertiser-utc0.md), [ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md), [ad_dim.dim_search_advertiser_profile_di_utc0](/wiki/search/tables/dim-search-advertiser-profile-di-utc0.md), [ad_dm.dm_creative_aigc_adlevel_delivery_stats_di_utc0](/wiki/search/tables/dm-creative-aigc-adlevel-delivery-stats-di-utc0.md)
- Metrics：本次不单独落 metric 页面；cost/show 等沿用 dataset 既有指标。
- Dimensions：本次不单独落 dimension 页面；`is_local_intent` 仍在开发文档中待确认 source node。
- Pipelines：[Search Overture full lineage](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md)

## 证据

- [search-overture-stats-sync-decc-followup-2026-08-06.md](/raw/references/search-overture-stats-sync-decc-followup-2026-08-06.md)：补证 dataset 主事实表 Global node、distcp 同步和 DECC 不适用结论。
- [search-overture-stats-lineage-ingest-2026-08-05.md](/raw/references/search-overture-stats-lineage-ingest-2026-08-05.md)：支撑 dataset id、model source nodes、join keys、主事实表和上游链路。
- [local-intent-relevance-budget-industry-M90XwNp6gi5nW5kR9oecFoh5nMg.md](/raw/prds/local-intent-relevance-budget-industry-M90XwNp6gi5nW5kR9oecFoh5nMg.md)：支撑 DataHub Overture 看板入口和新增生服意图维度需求。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
