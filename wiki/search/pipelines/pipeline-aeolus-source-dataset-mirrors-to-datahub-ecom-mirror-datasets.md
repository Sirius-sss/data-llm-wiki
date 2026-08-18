---
business: "search"
type: pipeline
title: "Aeolus source dataset mirrors -> DataHub ecom mirror datasets"
created: "2026-08-18"
updated: "2026-08-18"
description: "记录本轮 DataHub 电商侧 mirror dataset 与其源 Aeolus dataset 的同步 / 权限边界；源 dataset read_role 未开通，具体生产 ETL 待补。"
status: "partial"
tags:
  - pipeline
  - lineage
  - mirror
---

# Pipeline: `Aeolus source dataset mirrors -> DataHub ecom mirror datasets`

## 血缘图

```mermaid
flowchart TD
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef caveat fill:#FFF4E5,stroke:#EF6C00,stroke-width:1.2px,color:#111

    ground_src["Ground Control Revenue Dataset\nsource 1259901 / app 800414\nread_role pending"]
    ground_mirror["Ground Control Revenue Dataset_1\nmirror 1363606 / app 801258"]
    placement_src["Shop M10n Shop Placement Perspective\nsource 1279178 / app 555138\nread_role pending"]
    placement_mirror["Shop M10n Shop Placement Perspective_1\nmirror 1279185 / app 801258"]
    overture_src["Shop M10n Overture\nsource 1234311 / app 555138\nread_role pending"]
    overture_mirror["Shop M10n Overture_1\nmirror 1271638 / app 801258"]
    realtime_src["Realtime Shop M10n TR / ROI2\nsource 1270728 / app 555138\nread_role pending"]
    realtime_mirror["Realtime Shop M10n TR / ROI2 mirror\n1271615 / app 801258"]

    ground_src --> ground_mirror
    placement_src --> placement_mirror
    overture_src --> overture_mirror
    realtime_src --> realtime_mirror

    class ground_src,placement_src,overture_src,realtime_src caveat
    class ground_mirror,placement_mirror,overture_mirror,realtime_mirror dataset

    click ground_mirror "/wiki/search/datasets/ground-control-revenue-dataset-1.md" "打开页面"
    click placement_mirror "/wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md" "打开页面"
    click overture_mirror "/wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md" "打开页面"
    click realtime_mirror "/wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md" "打开页面"
```

## SQL 血缘

- `Ground Control Revenue Dataset_1` is a Search Ads mirror over source dataset `1259901` / app `800414`; source model-info returns HTTP 403 read_role.
- `Shop M10n Shop Placement Perspective_1` is a Search Ads mirror over source dataset `1279178` / app `555138`; source model-info returns HTTP 403 read_role.
- `Shop M10n Overture_1` is a Search Ads mirror over source dataset `1234311` / app `555138`; source model-info returns HTTP 403 read_role.
- `Realtime Shop M10n TR / ROI2` mirror is over source dataset `1270728` / app `555138`; source model-info returns HTTP 403 read_role.
- SQL caveat：本页只表达 Aeolus mirror -> source dataset 的已核实关系，不推断源 dataset 内部 source tables；获得 read_role 后应把源 dataset 接入对应 domain pipeline。

## 调度与基线

- 调度入口：Aeolus mirror / source dataset sync; source model details unavailable without read_role.
- 基线链接：未获取到。
- 监控规则：未获取到。
- 简版基线口径：来自 2026-08-18 Aeolus model-info 403 applyInfo and dataset pages。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | source datasets `1259901`, `1279178`, `1234311`, `1270728` | source dataset 定义 | unknown | unknown | 未拉实例样本 | read_role pending |
| 1 | Search Ads mirror datasets | mirror sync | Aeolus 定义 | Aeolus 定义 | 未拉实例样本 | identity verified |

## 相关页面

- Datasets：[Ground Control Revenue Dataset_1](/wiki/search/datasets/ground-control-revenue-dataset-1.md)、[Shop M10n Shop Placement Perspective_1](/wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md)、[Shop M10n Overture_1](/wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md)、[Realtime Shop M10n TR / ROI2](/wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md)
- Related domain pipelines：[Search Shop Placement datasets](/wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md)、[Realtime serving datasets](/wiki/search/pipelines/pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md)

## 证据

- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑 mirror/source dataset IDs and 403 read_role caveats。
- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 initial mirror identity and source dataset ids。
