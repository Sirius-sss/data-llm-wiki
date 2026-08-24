---
business: search
type: dataset
title: "Search Core Metrics(by country)"
created: "2026-07-26"
updated: "2026-08-21"
description: "Search ads Core Metrics (pv ,pvr ,asn,revenue etc) split by country /search tab/search new source"
owner: "gezhipeng"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1291871"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1291871?appId=801258&belong=1"
time_grain: "daily"
sla: "T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 10:46）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `Search Core Metrics(by country)`

## 数据集信息

- Dataset ID：`1291871`
- App ID：`801258`
- Region：`sg`
- Owner：`gezhipeng` / `Search Ads DE`
- 风神数据集链接：[Search Core Metrics(by country)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1291871?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-2（最新成功业务时间 2026-08-19 00:00:00，完成于 2026-08-20 10:46:41；查询时间 2026-08-21 17:42:42 CST；较当前日期差 2 天，完成距当前约 30.9h；存在 2 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date + dataset 暴露维度
- 粒度说明：当前页面只明确核到分区过滤；更细业务粒度未展开。
- 粒度 caveat：未重新查询平台，未获取到的业务主键保持待验证。

## 模型关系

- 模型类型：single SQL / table node。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dm.dm_metric_overseas_search_pv_daily_utc0"]
    source_2["Hive | DIM<br/>ad_dim.dim_overseas_pub_country_code_relation_utc0"] -.->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>Search Core Metrics(by country)"]
```

- Source nodes：node1(sql): `ad_dim.dim_overseas_pub_country_code_relation_utc0`、`ad_dm.dm_metric_overseas_search_pv_daily_utc0`。
- 关联方式与关联键：未核到。
- Computed fields：字段清单中维度 25 个、指标 42 个；示例维度 `p_date`、`app_code( String)`、`Search Channel`、`Region`、`Search Tag`、`week`、`Monday`、`StartOfMonth`、`StartOfNext2Month`、`StartOfNextMonth`；示例指标 `Search PV`、`Ad Show PV`、`Realizable PV`、`PVR`、`Active Search Pen%`、`ssr`、`[废弃]is_realizable_search_pv`、`dollar_revenue`、`dollar_revenue_daily`、`[废弃]adv_value`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dim.dim_overseas_pub_country_code_relation_utc0](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md)、[ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dim.dim_overseas_pub_country_code_relation_utc0`、`ad_dm.dm_metric_overseas_search_pv_daily_utc0`。
- Required row filters：`ad_dim.dim_overseas_pub_country_code_relation_utc0:p_date=${date}; ad_dm.dm_metric_overseas_search_pv_daily_utc0:p_date=${date}`。
- 分区 / region / zone：分区字段 `p_date`；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `Search Core Metrics(by country)`，canonical dataset 名称以 Aeolus 返回的 `Search Core Metrics(by country)` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `Search Core Metrics(by country)` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`app_code( String)`、`Search Channel`、`Region`、`Search Tag`、`week`、`Monday`、`StartOfMonth`、`StartOfNext2Month`、`StartOfNextMonth` 拆分 `Search PV`、`Ad Show PV`、`Realizable PV`、`PVR`、`Active Search Pen%`、`ssr`、`[废弃]is_realizable_search_pv`、`dollar_revenue`、`dollar_revenue_daily`、`[废弃]adv_value`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：未核到
- 白皮书说明：Aeolus dataset model info 中未发现 `demoUrl`。

## 相关看板链接

- [DataHub Common / Search Core Metrics(by country)](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2439)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dim.dim_overseas_pub_country_code_relation_utc0](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md)、[ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country](/wiki/search/pipelines/pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md)

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
