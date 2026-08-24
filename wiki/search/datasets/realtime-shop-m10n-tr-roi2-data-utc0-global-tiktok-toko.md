---
business: "search"
type: dataset
title: "【Realtime】Shop M10n TR/ROI2 data（UTC0,Global）（TikTok & Toko）"
created: "2026-08-18"
updated: "2026-08-21"
description: "DataHub Real time 节点 Shop TR 对应的 Shop M10n TR/ROI2 mirror dataset；当前账号无源 dataset read_role，本页仅沉淀 dataset identity、mirror 关系和权限 caveat。"
owner: "wuzhen.dora"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1271615"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1271615?appId=801258&belong=1"
time_grain: "realtime"
sla: "未获取到（用户无权限）"
status: "partial"
tags:
  - dataset
  - aeolus
  - realtime
  - shop-m10n
---

# Dataset: `【Realtime】Shop M10n TR/ROI2 data（UTC0,Global）（TikTok & Toko）`

## 数据集信息

- Dataset ID：`1271615`
- App ID：`801258`
- Region：`sg`
- Owner：`wuzhen.dora`
- 风神数据集链接：[【Realtime】Shop M10n TR/ROI2 data（UTC0,Global）（TikTok & Toko）](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1271615?appId=801258&belong=1)
- 数据集状态 / 权限：need access；`dataset-model-info` / `dataset-fields` 返回 403，源 dataset `1270728` 需要 `read_role`。
- 时间粒度：realtime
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
    source_1["Dataset | DATASET<br/>1270728"]
    source_2["Dataset | DATASET<br/>555138"] -->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>【Realtime】Shop M10n TR/ROI2 data（UTC0,Global）（TikTok & Toko）"]
```

- Source nodes：未获取到；无源 dataset read_role。
- 关联方式与关联键：未获取到。
- Computed fields：未获取到。

## 底表以及相关依赖项

- Backing tables：未获取到。
- Backing datasets：source dataset `1270728` / app `555138`。
- Physical table fallback：未获取到。
- Required row filters：未获取到。
- 分区 / region / zone：Aeolus SG mirror；源 dataset 属于 `Non-China Monetization Data (555138)`。
- Sync / refresh dependency：source dataset / mirror 关系见 [Aeolus source dataset mirrors -> DataHub ecom mirror datasets](/wiki/search/pipelines/pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md)；realtime serving overview 见 [ClickHouse realtime serving -> TTSA Delivery / Shop TR datasets](/wiki/search/pipelines/pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md)。
- Caveat：当前账号无源 dataset read 权限；本页不可用于字段口径或模型链路判断。

## 业务场景以及举例

- 适合回答：识别 DataHub Real time 中 Shop TR / ROI2 dataset 的 Search Ads mirror 入口，以及后续申请权限的对象。
- 不适合回答：字段含义、source table、TR/ROI2 实时口径、同步链路。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：待申请 read_role 后补充。

## 白皮书

- 白皮书 / 飞书文档：未获取到。
- 白皮书说明：当前权限不足，平台未返回 demoUrl。

## 相关看板链接

- [DataHub Real time / Shop TR](https://ttads-datahub-lark.tiktok-row.net/native/portal/19)：来自用户截图；本次未核到节点级 `id`。
- 看板过滤 / 默认口径：未获取到。

## 相关页面

- Tables：未获取到。
- Metrics：本次未为该 dataset 生成字段页。
- Dimensions：本次未为该 dataset 生成字段页。
- Pipelines：[Aeolus source dataset mirrors -> DataHub ecom mirror datasets](/wiki/search/pipelines/pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md)、[ClickHouse realtime serving -> TTSA Delivery / Shop TR datasets](/wiki/search/pipelines/pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md)。

## 证据

- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 DataHub 截图映射、Aeolus mirror dataset id、source dataset id 和 403 权限 caveat。
- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本 mirror dataset 的 source dataset 权限边界和 realtime serving overview pipeline。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
