---
business: "search"
type: dataset
title: "TTSA Delivery Realtime Dataset New"
created: "2026-08-18"
updated: "2026-08-21"
description: "DataHub Real time 节点 Search Ads Delivery Realtime 对应的小时级实时投放 dataset，基于 ClickHouse 表 ad_vertical_rtdw.dws_search_delivery_overture_creative_stats_hour_utc0。"
owner: "xiangfeng.2025"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1265222"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1265222?appId=801258&belong=1"
time_grain: "realtime"
sla: "未获取到（接口返回空同步实例结果）"
status: "partial"
tags:
  - dataset
  - aeolus
  - realtime
---

# Dataset: `TTSA Delivery Realtime Dataset New`

## 数据集信息

- Dataset ID：`1265222`
- App ID：`801258`
- Region：`sg`
- Owner：`xiangfeng.2025`
- 风神数据集链接：[TTSA Delivery Realtime Dataset New](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1265222?appId=801258&belong=1)
- 数据集状态 / 权限：authorized；本页记录只读平台元数据。
- 时间粒度：realtime
- SLA：未获取到（2026-08-21 17:42:42 CST 查询 Aeolus dataset-sync status：接口返回空同步实例结果）

## 核心粒度

- 核心粒度：未获取到
- 粒度说明：未获取到
- 粒度 caveat：未重新查询平台。

## 模型关系

- 模型类型：single ClickHouse table。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_vertical_rtdw.dws_search_delivery_overture_creative_stats_..."] --> dataset["Dataset<br/>TTSA Delivery Realtime Dataset New"]
```

- Source nodes：`ad_vertical_rtdw.dws_search_delivery_overture_creative_stats_hour_utc0`。
- 关联方式与关联键：不适用。
- Computed fields：字段清单中维度 95 个、指标 42 个；示例维度 `utc0_hour_time`、`data_center`、`user_tracking_status`、`unique_id`、`creative_id`、`ad_id`、`campaign_id`；示例指标 `send_cnt`、`show_cnt`、`click_cnt`、`convert_cnt`、`epvr`、`stats_convert_cnt`、`skan_convert_cnt`。

## 底表以及相关依赖项

- Backing tables：`ad_vertical_rtdw.dws_search_delivery_overture_creative_stats_hour_utc0`。
- Backing datasets：未获取到。
- Physical table fallback：未核到 Aeolus 物理表 fallback。
- Required row filters：ClickHouse dim table partition field 为 `toDate(utc0_hour_time)`，query condition 为 `LAST_DATA_ONE_DAY`。
- 分区 / region / zone：Aeolus SG；cluster `ad_vertical_solution_rtdw_ap`；小时级 UTC0 时间字段 `utc0_hour_time`。
- Sync / refresh dependency：Aeolus sync mode 为 full；实时 serving 链路见 [ClickHouse realtime serving -> TTSA Delivery / Shop TR datasets](/wiki/search/pipelines/pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md)。
- Caveat：DataHub 截图展示名为 `Search Ads Delivery Realtime(H...)`，Aeolus canonical name 为 `TTSA Delivery Realtime Dataset New`。

## 业务场景以及举例

- 适合回答：Real time 投放 creative/ad/campaign 粒度的 send、show、click、convert、ePVR 和 SKAN convert 观察。
- 不适合回答：日级离线 Overture / campaign stats 口径、实时表生产延迟排障。
- 典型用户：PM / DS / dashboard consumer / oncall reader。
- 查询 / 看板举例：按 `utc0_hour_time`、`data_center`、`ad_id`、`campaign_id` 查看 `send_cnt`、`show_cnt`、`click_cnt`、`convert_cnt`、`epvr`。

## 白皮书

- 白皮书 / 飞书文档：[TTSA Model Diff / realtime 相关白皮书](https://bytedance.larkoffice.com/wiki/ZbiCwCuOqiAGKLk6CN2ce3v6nsf)
- 白皮书说明：链接来自 Aeolus `baseConf.demoUrl`，需人工确认是否为该实时 dataset 的正式业务白皮书。

## 相关看板链接

- [DataHub Real time / Search Ads Delivery Realtime](https://ttads-datahub-lark.tiktok-row.net/native/portal/19)：来自用户截图；本次未核到节点级 `id`。
- 看板过滤 / 默认口径：未获取到。

## 相关页面

- Tables：本次未创建对应 table 页面。
- Metrics：本次未为该 dataset 生成字段页。
- Dimensions：本次未为该 dataset 生成字段页。
- Pipelines：[ClickHouse realtime serving -> TTSA Delivery / Shop TR datasets](/wiki/search/pipelines/pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md)。

## 证据

- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 DataHub 截图映射、Aeolus dataset id、字段统计、source table、partition field、sync mode 和白皮书链接。
- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑本 realtime dataset 的 ClickHouse source boundary 和 producer caveat。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
