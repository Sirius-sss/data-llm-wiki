---
business: "search"
type: table
title: "ad_dim.dim_overseas_creative_hourly"
created: "2026-08-05"
updated: "2026-08-06"
description: "归属ad_dim数据库的非中海外广告创意小时级维度表，采用UTC0时区，归属全球变现产品技术部-变现数据-数据解决方案-数仓与平台团队维护，业务线为非中商业化，表负责人为libin.27，存储全量海外广告创意的基础属性信息，包含创意ID、广告组ID、广告主ID、创意创建时间、最后修改时间、创意状态、手动操作状态、操作时间、删除标记、编辑版本、衍生创意的源创意"
owner: "libin.27"
region: "sg"
data_layer: "DIM"
dorado_task_id: "303033400/303033401"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/swXS437Q?project=global_1156"
status: "partial"
tags:
  - table
  - "dim"
  - overture
---

## Table: `ad_dim.dim_overseas_creative_hourly`

## 表描述

归属ad_dim数据库的非中海外广告创意小时级维度表，采用UTC0时区，归属全球变现产品技术部-变现数据-数据解决方案-数仓与平台团队维护，业务线为非中商业化，表负责人为libin.27，存储全量海外广告创意的基础属性信息，包含创意ID、广告组ID、广告主ID、创意创建时间、最后修改时间、创意状态、手动操作状态、操作时间、删除标记、编辑版本、衍生创意的源创意

## 表粒度

- 粒度：维表 / 源表粒度以主键或上游业务实体为准，未在本次逐字段核验。
- 时间粒度：hourly
- 粒度证据：Hive detail latest partition `p_date=20260805/hour=03/ad_version=0`；Dorado task `303033400/303033401` frequency `hourly`；SQL 直接读表见本页上下游。

## 主键

- 主键 / 去重键：未声明强主键；常按广告主 / ad / creative / campaign / p_date 等业务键使用
- 常用 join key：`advertiser_id`, `ad_id`, `creative_id`, `campaign_id`, `p_date` 中与本表字段相交的键。
- 唯一性 caveat：本次未对全字段唯一性跑数；如用于新维度回填，需按目标粒度做回卷校验。

## 分区

- 分区字段：p_date, hour, ad_version
- 必带过滤：查询时必须带分区过滤；dataset model 使用 `${date}` / `${hour}` 依赖上游任务时间。
- 分区 caveat：TTP / EU / US 汇聚表和 `zone` 分区容易混淆；跨机房字段新增必须同步核 schema。

## 开发任务链接

- 优先入口：[[0_VA]dim_overseas_creative_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/swXS437Q?project=global_1156) (`swXS437Q`), [[1_VA]dim_overseas_creative_hourly](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Q19g09Dn?project=global_1156) (`Q19g09Dn`)；Oceanus Global node（project `1156`），由 local task id + `--region Singapore` 反查。
- Regional local task ids：Singapore=`303033400`, Singapore=`303033401`
- 任务 caveat：已读取 Oceanus Global node metadata；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置，主生产任务与同步任务不混写。

## 表机房同步信息

- 平台展示机房：Singapore / Global table 信息以 Hive detail 为准。
- DC / Zone：sg；如表含 `zone` 分区，常见 `row/us` 等值需以实际分区为准。
- 副本 / 同步：Hive detail 显示 replicaType=PRIMARY，globalTables=1。 已读取主 Oceanus Global node metadata：`[0_VA]dim_overseas_creative_hourly` (`swXS437Q`), `[1_VA]dim_overseas_creative_hourly` (`Q19g09Dn`)；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置。
- 同步表 / 传输表：不适用；本页未核到表自身 DES-HDFS / distcp / replica_sync 传输节点。
- 同步 / 传输任务链接：不适用；主开发入口见上方开发任务链接。
- DECC 工单与链接：不适用；Global node metadata 不含 DES-HDFS Database / Hive Table / dataId。
- 同步 caveat：本结论只覆盖本表自身同步 / DECC；若下游消费跨区表，需在对应下游表页查看同步信息。

## 上下游（1级）

- SQL 直接读表：[ad_ods.ods_overseas_db_ad_galaxy_creative_hourly](/wiki/search/tables/ods-overseas-db-ad-galaxy-creative-hourly.md), [ad_ods.ods_overseas_db_ad_galaxy_ad_material_hourly](/wiki/search/tables/ods-overseas-db-ad-galaxy-ad-material-hourly.md), [ad_lego.material_ref_dict_hourly](/wiki/search/tables/material-ref-dict-hourly.md)
- 调度直接上游：未核到 / ODS 源头
- 直接下游：见 [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md) 中从本表向下的边。
- Lineage caveat：SQL 直接读表来自 Dorado producer SQL 粗解析；非持久化 CTE 不单独落页。

## 相近表差异

- 相比 [Search Adengine Stats 主链路](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)：本页属于 TTSA Overture / cost-show 链路，不等同于 Search Adengine 相关性数据集。

## 相关页面

- [Search Overture Stats](/wiki/search/datasets/search-overture-stats-sg.md)：本表属于该 dataset 的生产 / 模型链路。
- [Search Overture pipeline](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md)：本表在全链路血缘图中出现。

## 证据

- [search-overture-stats-sync-decc-followup-2026-08-06.md](/raw/references/search-overture-stats-sync-decc-followup-2026-08-06.md)：支撑本页 Oceanus Global 反查、sourceRegionInfos / DECC exact lookup、distcp 检查和 DECC 不适用 / 未核到结论。
- [search-overture-stats-lineage-ingest-2026-08-05.md](/raw/references/search-overture-stats-lineage-ingest-2026-08-05.md)：支撑本表的 Hive metadata、Dorado producer、SQL 直接读表和 lineage caveat。
