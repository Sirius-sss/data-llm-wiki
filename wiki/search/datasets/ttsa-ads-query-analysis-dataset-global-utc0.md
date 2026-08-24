---
business: search
type: dataset
title: "TTSA Ads Query Analysis Dataset(Global ,UTC0)"
created: "2026-07-26"
updated: "2026-08-21"
description: "DataHub Common 节点「TTSA Ads Query  Analysis」对应的 Aeolus dataset，字段覆盖 106 个维度和 14 个指标。"
owner: "gezhipeng"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1227772"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1227772?appId=801258&belong=1"
time_grain: "daily"
sla: "T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 03:09）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `TTSA Ads Query Analysis Dataset(Global ,UTC0)`

## 数据集信息

- Dataset ID：`1227772`
- App ID：`801258`
- Region：`sg`
- Owner：`gezhipeng` / `Search Ads DE`
- 风神数据集链接：[TTSA Ads Query Analysis Dataset(Global ,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1227772?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-1（最新成功业务时间 2026-08-20 00:00:00，完成于 2026-08-21 03:09:28；查询时间 2026-08-21 17:42:42 CST；较当前日期差 1 天，完成距当前约 14.6h；存在 3 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：lower_query, advertiser_id
- 粒度说明：基于现有模型关系中的关联键归纳；完整粒度仍以 Aeolus model info / raw 证据为准。
- 粒度 caveat：如 join 后粒度放大或字段表达式变化，需要回到模型关系和 raw 证据复核。

## 模型关系

- 模型类型：joined sources / hybrid model。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0"]
    source_2["Hive | FACT<br/>ad_dwa.dwa_search_traffic_query_accumulate_df_utc0"] -->|"join / model"| source_1
    source_3["Hive | DIM<br/>ad_dim.dim_crm_cdl_advertiser_df_utc0"] -.->|"join / model"| source_1
    source_1 --> dataset["Dataset<br/>TTSA Ads Query Analysis Dataset(Global ,UTC0)"]
```

- Source nodes：node1(sql): `ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0`；node2(sql): `ad_dwa.dwa_search_traffic_query_accumulate_df_utc0`；node3(table): `ad_dim.dim_crm_cdl_advertiser_df_utc0`。
- 关联方式与关联键：`lower_query = dim_query`、`advertiser_id = advertiser_id`。
- Computed fields：字段清单中维度 106 个、指标 14 个；示例维度 `p_date[dim_crm_cdl_advertiser_df_utc0]`、`ad_id`、`campaign_id`、`advertiser_id`、`query`、`country_code`、`app_code`、`rit`、`search_tab`、`search_new_source`；示例指标 `send_count`、`show_count`、`click_count`、`convert_count`、`bpm_dollar_cost`、`bpm_dollar_grant_cost`、`Bpm Dollar Cost`、`Bpm Dollar Grant Cost`、`Dollar Revenue`、`gcrm_account_id[dim_crm_cdl_advertiser_df_utc0]`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_accumulate_df_utc0](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md)、[ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0`、`ad_dwa.dwa_search_traffic_query_accumulate_df_utc0`、`ad_dim.dim_crm_cdl_advertiser_df_utc0`。
- Required row filters：`sg//ad_dim//dim_crm_cdl_advertiser_df_utc0.p_date = ${date}`。
- 分区 / region / zone：分区字段 未核到；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `TTSA Ads Query  Analysis`，canonical dataset 名称以 Aeolus 返回的 `TTSA Ads Query Analysis Dataset(Global ,UTC0)` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `TTSA Ads Query  Analysis` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date[dim_crm_cdl_advertiser_df_utc0]`、`ad_id`、`campaign_id`、`advertiser_id`、`query`、`country_code`、`app_code`、`rit`、`search_tab`、`search_new_source` 拆分 `send_count`、`show_count`、`click_count`、`convert_count`、`bpm_dollar_cost`、`bpm_dollar_grant_cost`、`Bpm Dollar Cost`、`Bpm Dollar Grant Cost`、`Dollar Revenue`、`gcrm_account_id[dim_crm_cdl_advertiser_df_utc0]`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：[TTSA Ads Query Analysis Dataset(Global ,UTC0) 白皮书 / demo](https://bytedance.larkoffice.com/wiki/KdO4wRliyigCrVkUT2hcVJNtnND)
- 白皮书说明：该链接来自 Aeolus dataset model info 的 `baseConf.demoUrl`。

## 相关看板链接

- [DataHub Common / TTSA Ads Query  Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2448)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md)、[ad_dwa.dwa_search_traffic_query_accumulate_df_utc0](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md)、[ad_dim.dim_crm_cdl_advertiser_df_utc0](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0](/wiki/search/pipelines/pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md)

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
