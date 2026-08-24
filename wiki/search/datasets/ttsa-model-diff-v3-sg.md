---
business: search
type: dataset
title: "TTSA Model Diff V3_SG"
created: "2026-07-26"
updated: "2026-08-21"
description: "DataHub Common 节点「Search Model DIff」对应的 Aeolus dataset，字段覆盖 324 个维度和 252 个指标。"
owner: "gezhipeng"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1280608"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1280608?appId=801258&belong=1"
time_grain: "daily"
sla: "T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 08:19）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `TTSA Model Diff V3_SG`

## 数据集信息

- Dataset ID：`1280608`
- App ID：`801258`
- Region：`sg`
- Owner：`gezhipeng` / `Search Ads DE`
- 风神数据集链接：[TTSA Model Diff V3_SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1280608?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-1（最新成功业务时间 2026-08-20 00:00:00，完成于 2026-08-21 08:19:44；查询时间 2026-08-21 17:42:42 CST；较当前日期差 1 天，完成距当前约 9.4h；存在 3 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：campaign_id, p_date
- 粒度说明：基于现有模型关系中的关联键归纳；完整粒度仍以 Aeolus model info / raw 证据为准。
- 粒度 caveat：如 join 后粒度放大或字段表达式变化，需要回到模型关系和 raw 证据复核。

## 模型关系

- 模型类型：joined sources / hybrid model。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dm.dm_search_delivery_model_diff_dataset_di_utc0"]
    source_2["Hive | FACT<br/>ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0"] -->|"join / model"| source_1
    source_1 --> dataset["Dataset<br/>TTSA Model Diff V3_SG"]
```

- Source nodes：node1(table): `ad_dm.dm_search_delivery_model_diff_dataset_di_utc0`；node2(table): `ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0`。
- 关联方式与关联键：`campaign_id = campaign_id`、`p_date = p_date`。
- Computed fields：字段清单中维度 324 个、指标 252 个；示例维度 `p_date`、`5s6h_vta_convert_count_1d_adid`、`5s6h_vta_convert_count_7d_adid`、`5s6h_vta_convert_count_1d_advid`、`5s6h_vta_convert_count_7d_advid`、`5s6h_vta_convert_count_1d_accid`、`5s6h_vta_convert_count_7d_accid`、`l1_vertical_tag`、`l2_vertical_tag`、`l3_vertical_tag`；示例指标 `5s6h_vta_convert_count_1d`、`click_count`、`5s6h_vta_convert_count_7d`、`search_prime_ecpm_1d`、`reporting_convert_count_1d`、`show_search_prime_ecpm_1d`、`app_code`、`Shop Ads GMV`、`total_onsite_shopping_value_usd`、`Shop Direct Ads GMV`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)、[ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dm.dm_search_delivery_model_diff_dataset_di_utc0`、`ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0`。
- Required row filters：`sg//ad_dm//dm_search_delivery_model_diff_dataset_di_utc0.p_date = ${date}`、`sg//ad_dwa//dwa_search_shop_ads_roi2_health_tag_di_utc0.p_date = ${date}`。
- 分区 / region / zone：分区字段 `p_date`；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `Search Model DIff`，canonical dataset 名称以 Aeolus 返回的 `TTSA Model Diff V3_SG` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `Search Model DIff` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`5s6h_vta_convert_count_1d_adid`、`5s6h_vta_convert_count_7d_adid`、`5s6h_vta_convert_count_1d_advid`、`5s6h_vta_convert_count_7d_advid`、`5s6h_vta_convert_count_1d_accid`、`5s6h_vta_convert_count_7d_accid`、`l1_vertical_tag`、`l2_vertical_tag`、`l3_vertical_tag` 拆分 `5s6h_vta_convert_count_1d`、`click_count`、`5s6h_vta_convert_count_7d`、`search_prime_ecpm_1d`、`reporting_convert_count_1d`、`show_search_prime_ecpm_1d`、`app_code`、`Shop Ads GMV`、`total_onsite_shopping_value_usd`、`Shop Direct Ads GMV`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：[TTSA Model Diff V3_SG 白皮书 / demo](https://bytedance.larkoffice.com/wiki/ZbiCwCuOqiAGKLk6CN2ce3v6nsf)
- 白皮书说明：该链接来自 Aeolus dataset model info 的 `baseConf.demoUrl`。

## 相关看板链接

- [DataHub Common / Search Model DIff](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2445)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dm.dm_search_delivery_model_diff_dataset_di_utc0](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md)、[ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg](/wiki/search/pipelines/pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md)

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
