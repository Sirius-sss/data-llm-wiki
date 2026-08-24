---
business: "search"
type: dataset
title: "Shop M10n Shop Placement Perspective(UTC0,Global,TT&Pangle&Toko)_1"
created: "2026-08-18"
updated: "2026-08-21"
description: "DataHub Closed Loop 节点 Shop M10n Shop Placement 的 TTMP Search Ads mirror dataset；当前账号无源 dataset read_role，本页仅沉淀 dataset identity、mirror 关系和权限 caveat。"
owner: "zhangyuxuan.bikoo"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1279185"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1279185?appId=801258&belong=1"
time_grain: "未获取到"
sla: "未获取到（用户无权限）"
status: "partial"
tags:
  - dataset
  - aeolus
  - closed-loop
  - shop-m10n
---

# Dataset: `Shop M10n Shop Placement Perspective(UTC0,Global,TT&Pangle&Toko)_1`

## 数据集信息

- Dataset ID：`1279185`
- App ID：`801258`
- Region：`sg`
- Owner：`zhangyuxuan.bikoo`
- 风神数据集链接：[Shop M10n Shop Placement Perspective(UTC0,Global,TT&Pangle&Toko)_1](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1279185?appId=801258&belong=1)
- 数据集状态 / 权限：need access；`dataset-model-info` / `dataset-fields` 返回 403，源 dataset `1279178` 需要 `read_role`。
- 时间粒度：未获取到
- SLA：未获取到（2026-08-21 17:42:42 CST 查询 Aeolus dataset-sync status：用户无权限）

## 核心粒度

- 核心粒度：未获取到
- 粒度说明：未获取到
- 粒度 caveat：未重新查询平台。

## 模型关系

- 模型类型：未获取到；当前只核到 mirror dataset identity。
- 模型图：

```mermaid
flowchart LR
    source_1["Dataset | DATASET<br/>1279178"]
    source_2["Dataset | DATASET<br/>555138"] -->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>Shop M10n Shop Placement Perspective(UTC0,Global,TT&Pangle&Toko)_1"]
```

- Source nodes：未获取到；无源 dataset read_role。
- 关联方式与关联键：未获取到。
- Computed fields：未获取到。

## 底表以及相关依赖项

- Backing tables：未获取到。
- Backing datasets：source dataset `1279178` / app `555138`。
- Physical table fallback：未获取到。
- Required row filters：未获取到。
- 分区 / region / zone：Aeolus SG mirror；源 dataset 属于 `Non-China Monetization Data (555138)`。
- Sync / refresh dependency：source dataset / mirror 关系见 [Aeolus source dataset mirrors -> DataHub ecom mirror datasets](/wiki/search/pipelines/pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md)；同域生产 overview 见 [shop ads delivery / order ETL -> Search Shop Placement datasets](/wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md)。
- Caveat：当前账号无源 dataset read 权限；本页不可用于字段口径或模型链路判断。

## 业务场景以及举例

- 适合回答：识别 DataHub Closed Loop 中 Shop M10n Shop Placement dataset 的 Search Ads mirror 入口，以及后续申请权限的对象。
- 不适合回答：字段含义、source table、M10n placement 口径、同步链路。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：待申请 read_role 后补充。

## 白皮书

- 白皮书 / 飞书文档：未获取到。
- 白皮书说明：当前权限不足，平台未返回 demoUrl。

## 相关看板链接

- [DataHub Closed Loop / Shop M10n Shop Placement](https://ttads-datahub-lark.tiktok-row.net/native/portal/19)：来自用户截图；本次未核到节点级 `id`。
- 看板过滤 / 默认口径：未获取到。

## 相关页面

- Tables：未获取到。
- Metrics：本次未为该 dataset 生成字段页。
- Dimensions：本次未为该 dataset 生成字段页。
- Pipelines：[Aeolus source dataset mirrors -> DataHub ecom mirror datasets](/wiki/search/pipelines/pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md)、[shop ads delivery / order ETL -> Search Shop Placement datasets](/wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md)。

## 证据

- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 DataHub 截图映射、Aeolus mirror dataset id、source dataset id 和 403 权限 caveat。
- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本 mirror dataset 的 source dataset 权限边界和同域 production overview pipeline。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
