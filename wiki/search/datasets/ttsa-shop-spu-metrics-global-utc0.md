---
business: "search"
type: dataset
title: "TTSA Shop Spu Metrics (Global,UTC0)"
created: "2026-08-18"
updated: "2026-08-18"
description: "DataHub Closed Loop 节点 Search SPU Metrics 对应的 SPU 粒度 dataset，模型读取 search shop SPU metrics、strategic shop 维表和商品日统计。"
owner: "gongchengkai.gck"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1274157"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274157?appId=801258&belong=1"
status: "partial"
tags:
  - dataset
  - aeolus
  - closed-loop
  - shop-ads
---

# Dataset: `TTSA Shop Spu Metrics (Global,UTC0)`

## 数据集信息

- Dataset ID：`1274157`
- App ID：`801258`
- Region：`sg`
- Owner：`gongchengkai.gck`
- 风神数据集链接：[TTSA Shop Spu Metrics (Global,UTC0)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274157?appId=801258&belong=1)
- 数据集状态 / 权限：authorized；本页记录只读平台元数据。

## 模型关系

- 模型类型：SQL node。
- Source nodes：SQL node 读取 `ad_dm.dm_search_shop_spu_metrics_di_utc0`、`ecom.dim_slr_shop_key_strategic_df_global`、`ecom.dm_prd_product_stats_day_global`。
- Join keys：未展开；本次只核到 SQL lineage source tables。
- Computed fields：字段清单中维度 103 个、指标 98 个；示例维度 `p_date`、`surface_scenarios_for_entrance`、`search_tab`、`content_type`、`spu_id`、`scenario_classify`；示例指标 `ads_send_count`、`ads_show_count`、`ads_click_count`、`ads_convert_count`、`dollar_cost`。

## 底表以及相关依赖项

- Backing tables：`ad_dm.dm_search_shop_spu_metrics_di_utc0`、`ecom.dim_slr_shop_key_strategic_df_global`、`ecom.dm_prd_product_stats_day_global`。
- Backing datasets：未获取到。
- Physical table fallback：未核到 Aeolus 物理表 fallback。
- Required row filters：模型信息显示 `p_date=${date}` 类分区过滤；完整过滤以 raw 证据和 Aeolus model info 为准。
- 分区 / region / zone：Aeolus SG；UTC0 / Global。
- Sync / refresh dependency：Aeolus sync mode 为 increment；上游生产链路见 [ad core ETL / shop order ETL -> TTSA Shop Spu Metrics](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-shop-spu-metrics-global-utc0.md)。
- Caveat：DataHub 截图展示名是 `Search SPU Metrics`，Aeolus canonical name 为 `TTSA Shop Spu Metrics (Global,UTC0)`。

## 业务场景以及举例

- 适合回答：SPU / content type / search tab 粒度的 shop ads send、show、click、convert、cost 查询。
- 不适合回答：商品主数据治理、SPU 粒度生产链路排障、商品日统计底表重算。
- 典型用户：PM / DS / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`search_tab`、`content_type`、`spu_id` 查看 `ads_show_count`、`ads_click_count`、`ads_convert_count`、`dollar_cost`。

## 白皮书

- 白皮书 / 飞书文档：未获取到。
- 白皮书说明：Aeolus model info 未返回 demoUrl。

## 相关看板链接

- [DataHub Closed Loop / Search SPU Metrics](https://ttads-datahub-lark.tiktok-row.net/native/portal/19)：来自用户截图；本次未核到节点级 `id`。
- 看板过滤 / 默认口径：未获取到。

## 相关页面

- Tables：本次未创建对应 table 页面。
- Metrics：本次未为该 dataset 生成字段页。
- Dimensions：本次未为该 dataset 生成字段页。
- Pipelines：[ad core ETL / shop order ETL -> TTSA Shop Spu Metrics](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-shop-spu-metrics-global-utc0.md)。

## 证据

- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 DataHub 截图映射、Aeolus dataset id、字段统计、source tables 和 sync mode。
- [datahub-ecom-datasets-pipeline-readiness-2026-08-18.md](/raw/references/datahub-ecom-datasets-pipeline-readiness-2026-08-18.md)：支撑本 dataset 上游 pipeline、producer task、SQL direct reads、ETL / ODS 边界和权限 caveat。
- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本轮全部 DataHub ecom datasets 的 pipeline 覆盖分组。
