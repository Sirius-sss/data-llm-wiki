---
business: "search"
type: table
title: "ad_dm.dm_search_overture_ads_stats_di_utc0"
created: "2026-08-05"
updated: "2026-08-06"
description: "搜索核心广告指标表（包含TT 整体）"
owner: "gezhipeng"
region: "sg"
data_layer: "DM"
dorado_task_id: "304586480"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/LMpTeaVe?project=global_1156"
status: "partial"
tags:
  - table
  - "dm"
  - overture
---

## Table: `ad_dm.dm_search_overture_ads_stats_di_utc0`

## 表描述

搜索核心广告指标表（包含TT 整体）

## 表粒度

- 粒度：维表 / 源表粒度以主键或上游业务实体为准，未在本次逐字段核验。
- 时间粒度：daily
- 粒度证据：Hive detail latest partition `p_date=20260803`；Dorado task `304586480` frequency `daily`；SQL 直接读表见本页上下游。

## 主键

- 主键 / 去重键：未声明强主键；常按广告主 / ad / creative / campaign / p_date 等业务键使用
- 常用 join key：`advertiser_id`, `ad_id`, `creative_id`, `campaign_id`, `p_date` 中与本表字段相交的键。
- 唯一性 caveat：本次未对全字段唯一性跑数；如用于新维度回填，需按目标粒度做回卷校验。

## 分区

- 分区字段：p_date
- 必带过滤：查询时必须带分区过滤；dataset model 使用 `${date}` / `${hour}` 依赖上游任务时间。
- 分区 caveat：TTP / EU / US 汇聚表和 `zone` 分区容易混淆；跨机房字段新增必须同步核 schema。

## 开发任务链接

- 优先入口：[dm_search_overture_ads_stats_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/LMpTeaVe?project=global_1156) (`LMpTeaVe`)；Oceanus Global node（project `1156`），由 local task id + `--region Singapore` 反查。
- Regional local task ids：Singapore=`304586480`
- 任务 caveat：已读取 Oceanus Global node metadata；未发现 `sourceRegionInfos` / DECC / DES-HDFS 配置，主生产任务与同步任务不混写。

## 表机房同步信息

- 平台展示机房：Singapore；Hive detail 显示该表为 SG primary/global table。
- DC / Zone：sg。
- 副本 / 同步：存在 Dorado shell/common-template distcp task `304295327`，reader/writer 均为 `ad_dm.dm_search_overture_ads_stats_di_utc0`，分区 `p_date=${date}`，输出 storageRegion=`sg`。
- 同步表 / 传输表：`ad_dm.dm_search_overture_ads_stats_di_utc0[p_date=${date}]` -> SG `ad_dm.dm_search_overture_ads_stats_di_utc0[p_date=${date}]`（distcp template params）。
- 同步 / 传输任务链接：[distcp_va_sg_dm_search_overture_ads_stats_di_utc0](https://dataleap-sg.tiktok-row.net/dorado/development/node/304295327)
- DECC 工单与链接：不适用；已读取 `304295327` 的 task get/code/data-outputs，shell template 参数中没有 DES-HDFS Database / Hive Table / sourceRegionInfos / dataId。
- 同步 caveat：该 distcp 仍是跨区/副本风险点；字段上线前需确认 reader/writer schema 一致，但不应按 DECC 工单处理。

## 上下游（1级）

- SQL 直接读表：[ad_dwa.dwa_overseas_overture_stats_creative_daily_split](/wiki/search/tables/dwa-overseas-overture-stats-creative-daily-split.md), [ad_dim.dim_overseas_advertiser](/wiki/search/tables/dim-overseas-advertiser.md), [ad_dim.dim_overseas_search_placement_rit_df_utc0](/wiki/search/tables/dim-overseas-search-placement-rit-df-utc0.md), [ad_dim.dim_search_ad_info_df_utc0](/wiki/search/tables/dim-search-ad-info-df-utc0.md), [ad_dim.dim_overseas_vertical_advertiser_utc0](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md), [ad_dim.dim_overseas_smb_label_advertiser_utc0](/wiki/search/tables/dim-overseas-smb-label-advertiser-utc0.md), [ad_dim.dim_search_fa_account_di_utc0](/wiki/search/tables/dim-search-fa-account-di-utc0.md), [ad_dwi.dwi_overseas_smb_new_agency_population_v2_df_utc0](/wiki/search/tables/dwi-overseas-smb-new-agency-population-v2-df-utc0.md), [ad_dim.dim_overseas_creative](/wiki/search/tables/dim-overseas-creative.md), [ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md), [ad_dim.dim_creative_aigc_creative_df_utc0](/wiki/search/tables/dim-creative-aigc-creative-df-utc0.md), [ad_dim.dim_measurement_app_utc0](/wiki/search/tables/dim-measurement-app-utc0.md), [ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md)
- 调度直接上游：`150973531`, `304572524`, `303046140`, `304571467`, `304569209`, `152055561`, `152055564`, `304417436`, `250013894`, `304979930`, `302974402`, `303061883`, `303839102`, `300011635`, `305006070`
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
