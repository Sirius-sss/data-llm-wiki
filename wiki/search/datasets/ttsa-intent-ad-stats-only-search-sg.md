---
business: search
type: dataset
title: "TTSA Intent Ad Stats (Only Search)_SG"
created: "2026-07-26"
updated: "2026-08-21"
description: "DataHub Common 节点「Search Intent  Ads Analysis」对应的 Aeolus dataset，字段覆盖 60 个维度和 24 个指标。"
owner: "liuhaotian.leeyx"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1275749"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1275749?appId=801258&belong=1"
time_grain: "daily"
sla: "T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 13:20）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `TTSA Intent Ad Stats (Only Search)_SG`

## 数据集信息

- Dataset ID：`1275749`
- App ID：`801258`
- Region：`sg`
- Owner：`liuhaotian.leeyx` / `Search Ads DE`
- 风神数据集链接：[TTSA Intent Ad Stats (Only Search)_SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1275749?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-2（最新成功业务时间 2026-08-19 00:00:00，完成于 2026-08-20 13:20:45；查询时间 2026-08-21 17:42:42 CST；较当前日期差 2 天，完成距当前约 28.4h；存在 2 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date + dataset 暴露维度
- 粒度说明：当前页面只明确核到分区过滤；更细业务粒度未展开。
- 粒度 caveat：未重新查询平台，未获取到的业务主键保持待验证。

## 模型关系

- 模型类型：single SQL / table node。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dwa.dwa_search_traffic_ad_stats_di_utc0"]
    source_2["Hive | DIM<br/>ad_dim.dim_overseas_creative"] -.->|"model relation 未展开"| source_1
    source_3["Hive | DIM<br/>ad_dim.dim_overseas_vertical_advertiser_utc0"] -.->|"model relation 未展开"| source_1
    source_4["Hive | DIM<br/>ad_dim.dim_overseas_pub_app"] -.->|"model relation 未展开"| source_1
    source_5["Hive | DIM<br/>ad_dim.dim_search_ad_info_df_utc0"] -.->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>TTSA Intent Ad Stats (Only Search)_SG"]
```

- Source nodes：node1(sql): `ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_vertical_advertiser_utc0`、`ad_dwa.dwa_search_traffic_ad_stats_di_utc0`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`。
- 关联方式与关联键：未核到。
- Computed fields：字段清单中维度 60 个、指标 24 个；示例维度 `p_date`、`Format Type`、`Search Channel`、`Region`、`Has Ecom Intent`、`Search Tab`、`search_new_source`、`creative_id`、`ad_id`、`campaign_id`；示例指标 `SSR`、`Dollar Cost`、`General Search Revenue`、`General Revenue Penetration`、`Dollar Revenue`、`CTR`、`CVR`、`CPM2`、`direct_GPM`、`dollar_cost`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_vertical_advertiser_utc0`、`ad_dwa.dwa_search_traffic_ad_stats_di_utc0`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_search_ad_info_df_utc0`。
- Required row filters：`ad_dim.dim_overseas_creative:p_date=${date}; ad_dim.dim_overseas_creative:ad_version=0,1; ad_dim.dim_overseas_pub_app:p_date=${date}; ad_dim.dim_overseas_vertical_advertiser_utc0:p_date=${date}; ad_dim.dim_search_ad_info_df_utc0:p_date=${date}; ad_dwa.dwa_search_traffic_ad_stats_di_utc0:p_date=${date}; ad_dwa.dwa_search_traffic_ad_stats_di_utc0:zone=${dynamic}`。
- 分区 / region / zone：分区字段 `p_date`；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `Search Intent  Ads Analysis`，canonical dataset 名称以 Aeolus 返回的 `TTSA Intent Ad Stats (Only Search)_SG` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `Search Intent  Ads Analysis` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`Format Type`、`Search Channel`、`Region`、`Has Ecom Intent`、`Search Tab`、`search_new_source`、`creative_id`、`ad_id`、`campaign_id` 拆分 `SSR`、`Dollar Cost`、`General Search Revenue`、`General Revenue Penetration`、`Dollar Revenue`、`CTR`、`CVR`、`CPM2`、`direct_GPM`、`dollar_cost`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：未核到
- 白皮书说明：Aeolus dataset model info 中未发现 `demoUrl`。

## 相关看板链接

- [DataHub Common / Search Intent  Ads Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2444)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md)、[ad_dwa.dwa_search_traffic_ad_stats_di_utc0](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md)、[ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md)、[ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg](/wiki/search/pipelines/pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md)

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
