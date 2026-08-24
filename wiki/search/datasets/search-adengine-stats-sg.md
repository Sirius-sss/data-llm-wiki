---
business: search
type: dataset
title: "search_adengine_stats_sg"
created: "2026-07-26"
updated: "2026-08-21"
description: "搜索投放分析数据集"
owner: "gezhipeng"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1281437"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1281437?appId=801258&belong=1"
time_grain: "daily"
sla: "T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-21 01:08）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `search_adengine_stats_sg`

## 数据集信息

- Dataset ID：`1281437`
- App ID：`801258`
- Region：`sg`
- Owner：`gezhipeng` / `Search Ads DE`
- 风神数据集链接：[search_adengine_stats_sg](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1281437?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-2（最新成功业务时间 2026-08-19 00:00:00，完成于 2026-08-21 01:08:33；查询时间 2026-08-21 17:42:42 CST；较当前日期差 2 天，完成距当前约 16.6h；存在 2 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date + dataset 暴露维度
- 粒度说明：当前页面只明确核到分区过滤；更细业务粒度未展开。
- 粒度 caveat：未重新查询平台，未获取到的业务主键保持待验证。

## 模型关系

- 模型类型：single SQL / table node。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dm.dm_overseas_search_adengine_stats_utc0_daily"]
    source_2["Hive | FACT<br/>ad_dm.dm_overseas_advertiser_department_salesman_utc0"] -->|"model relation 未展开"| source_1
    source_3["Hive | DIM<br/>ad_dim.dim_overseas_ad"] -.->|"model relation 未展开"| source_1
    source_4["Hive | DIM<br/>ad_dim.dim_overseas_campaign"] -.->|"model relation 未展开"| source_1
    source_5["Hive | DIM<br/>ad_dim.dim_overseas_creative"] -.->|"model relation 未展开"| source_1
    source_6["Hive | DIM<br/>ad_dim.dim_overseas_creative_product_relation_utc0"] -.->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>search_adengine_stats_sg"]
```

- Source nodes：node1(sql): `ad_dm.dm_overseas_search_adengine_stats_utc0_daily`、`ad_dim.dim_overseas_ad`、`ad_dim.dim_overseas_campaign`、`ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_creative_product_relation_utc0`、`ad_dm.dm_overseas_advertiser_department_salesman_utc0`。
- 关联方式与关联键：未核到。
- Computed fields：字段清单中维度 209 个、指标 193 个；示例维度 `p_date`、`is_toggle`、`vertical_group`、`vertical_name`、`sub_vertical_name`、`advertiser_timezone_stat_time`、`creative_id`、`ad_id`、`ad_name`、`ad_create_time`；示例指标 `【废弃】advertiser_value`、`convert_bid`、`convert_rank_bid`、`roas_bid`、`1h_delay_convert_count`、`4h_delay_convert_count`、`24h_delay_convert_count`、`72h_delay_convert_count`、`send_count`、`show_count`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dm.dm_overseas_search_adengine_stats_utc0_daily`、`ad_dim.dim_overseas_ad`、`ad_dim.dim_overseas_campaign`、`ad_dim.dim_overseas_creative`、`ad_dim.dim_overseas_creative_product_relation_utc0`、`ad_dm.dm_overseas_advertiser_department_salesman_utc0`。
- Required row filters：`ad_dim.dim_overseas_ad:p_date=${date}; ad_dim.dim_overseas_campaign:p_date=${date}; ad_dim.dim_overseas_creative:p_date=${date}; ad_dim.dim_overseas_creative:ad_version=0,1; ad_dim.dim_overseas_creative_product_relation_utc0:p_date=${date}; ad_dm.dm_overseas_advertiser_department_salesman_utc0:p_date=${date}; ad_dm.dm_overseas_search_adengine_stats_utc0_daily:p_date=${date}`。
- 分区 / region / zone：分区字段 `p_date`；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `Search Adengine Stats`，canonical dataset 名称以 Aeolus 返回的 `search_adengine_stats_sg` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `Search Adengine Stats` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`is_toggle`、`vertical_group`、`vertical_name`、`sub_vertical_name`、`advertiser_timezone_stat_time`、`creative_id`、`ad_id`、`ad_name`、`ad_create_time` 拆分 `【废弃】advertiser_value`、`convert_bid`、`convert_rank_bid`、`roas_bid`、`1h_delay_convert_count`、`4h_delay_convert_count`、`24h_delay_convert_count`、`72h_delay_convert_count`、`send_count`、`show_count`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：未核到
- 白皮书说明：Aeolus dataset model info 中未发现 `demoUrl`。

## 相关看板链接

- [DataHub Common / Search Adengine Stats](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2440)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)、[ad_dim.dim_overseas_campaign](/wiki/search/tables/dim-overseas-campaign.md)、[ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md)、[ad_dim.dim_overseas_creative_product_relation_utc0](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md)、[ad_dm.dm_overseas_advertiser_department_salesman_utc0](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
