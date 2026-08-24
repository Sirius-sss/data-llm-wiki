---
business: search
type: dataset
title: "Search Intent Dataset New SG"
created: "2026-07-26"
updated: "2026-08-21"
description: "DataHub Common 节点「Search Intent Analysis」对应的 Aeolus dataset，字段覆盖 52 个维度和 876 个指标。"
owner: "gezhipeng"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1284482"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1284482?appId=801258&belong=1"
time_grain: "daily"
sla: "T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 22:01）"
status: "verified"
tags:
  - dataset
  - common
  - aeolus
---

# Dataset: `Search Intent Dataset New SG`

## 数据集信息

- Dataset ID：`1284482`
- App ID：`801258`
- Region：`sg`
- Owner：`gezhipeng` / `Search Ads DE`
- 风神数据集链接：[Search Intent Dataset New SG](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1284482?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中，DataHub 节点安全等级为 `L3`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-2（最新成功业务时间 2026-08-19 00:00:00，完成于 2026-08-20 22:01:34；查询时间 2026-08-21 17:42:42 CST；较当前日期差 2 天，完成距当前约 19.7h；存在 4 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date, country_code, search_tab, label_level1, app_code, label_level2, label_level3, ecom_intent_cate
- 粒度说明：基于现有模型关系中的关联键归纳；完整粒度仍以 Aeolus model info / raw 证据为准。
- 粒度 caveat：如 join 后粒度放大或字段表达式变化，需要回到模型关系和 raw 证据复核。

## 模型关系

- 模型类型：joined sources / hybrid model。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dm.dm_search_traffic_intent_metrics_di_utc0"]
    source_2["Hive | FACT<br/>ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view"] -->|"join / model"| source_1
    source_1 --> dataset["Dataset<br/>Search Intent Dataset New SG"]
```

- Source nodes：node1(sql): `ad_dm.dm_search_traffic_intent_metrics_di_utc0`；node2(table): `ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view`。
- 关联方式与关联键：`p_date = p_date`、`country_code = country_code`、`search_tab = search_tab`、`label_level1 = label_level1`、`app_code = app_code`、`label_level2 = label_level2`、`label_level3 = label_level3`、`ecom_intent_cate = ecom_intent_cate`、`has_brand_intent = has_brand_intent`、`lvl1_cate_name = lvl1_cate_name`、`is_local_service_poi_strong_intent = is_local_service_poi_strong_intent`、`is_active_search = is_active_search`。
- Computed fields：字段清单中维度 52 个、指标 876 个；示例维度 `p_date`、`Data Center`、`search_tab[stats]`、`country_code[stats]`、`app_code[stats]`、`label_level1[stats]`、`has_brand_intent[stats]`、`lvl1_cate_name[stats]`、`lvl2_cate_name[stats]`、`lvl3_cate_name[stats]`；示例指标 `shop_ads_show_valid_pv`、`2_2_double_goods_collect_show_pv`、`2_2_double_goods_collect_ad_show_num_without_pseudo_ads`、`2.2-Row PAC Ad Show PV`、`2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads`、`2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads`、`2_2_double_goods_collect_show_num`、`2_and_2_2_double_goods_collect_show_pv`、`2_and_2_2_double_goods_collect_show_num`、`2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads`。全量字段以 raw 证据和 Aeolus dataset fields 为准。

## 底表以及相关依赖项

- Backing tables：[ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList` 为空或未返回有效依赖。
- Physical table fallback：`ad_dm.dm_search_traffic_intent_metrics_di_utc0`、`ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view`。
- Required row filters：未核到。
- 分区 / region / zone：分区字段 `p_date`；region 为 Aeolus SG / DataHub Search Ads。
- Sync / refresh dependency：本次仅核到 dataset model info 中的 source nodes 和 partition filters；未展开 Dorado / Hive 生产任务。
- Caveat：DataHub 展示名为 `Search Intent Analysis`，canonical dataset 名称以 Aeolus 返回的 `Search Intent Dataset New SG` 为准。

## 业务场景以及举例

- 适合回答：围绕 DataHub Common 节点 `Search Intent Analysis` 的消费分析问题，尤其是已有维度 / 指标字段能覆盖的 dashboard 查询。
- 不适合回答：底层生产 SQL 改造、字段口径重算、或没有在 dataset fields 暴露的临时口径。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：按 `p_date`、`Data Center`、`search_tab[stats]`、`country_code[stats]`、`app_code[stats]`、`label_level1[stats]`、`has_brand_intent[stats]`、`lvl1_cate_name[stats]`、`lvl2_cate_name[stats]`、`lvl3_cate_name[stats]` 拆分 `shop_ads_show_valid_pv`、`2_2_double_goods_collect_show_pv`、`2_2_double_goods_collect_ad_show_num_without_pseudo_ads`、`2.2-Row PAC Ad Show PV`、`2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads`、`2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads`、`2_2_double_goods_collect_show_num`、`2_and_2_2_double_goods_collect_show_pv`、`2_and_2_2_double_goods_collect_show_num`、`2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads`，或从 DataHub Common 节点打开对应内嵌 Aeolus 查询。

## 白皮书

- 白皮书 / 飞书文档：[Search Intent Dataset New SG 白皮书 / demo](https://bytedance.larkoffice.com/wiki/Wuf7wuXorivwzwksitNcx2GrnMd)
- 白皮书说明：该链接来自 Aeolus dataset model info 的 `baseConf.demoUrl`。

## 相关看板链接

- [DataHub Common / Search Intent Analysis](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2441)：用户本次明确给出的 DataHub portal 下 Common 节点。

## 相关页面

- Tables：[ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md)
- Metrics：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Dimensions：本次未为该 dataset 全量生成字段页；字段清单见 raw 证据。
- Pipelines：[pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg](/wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md)
- Playbooks：[traffic-dataset-fabric-model](/wiki/search/playbooks/traffic-dataset-fabric-model.md)：说明本 dataset 中 intent ad-side view 的广告指标打平、流量指标保留原链路和 diff 验数规则。

## 证据

- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑本 dataset model 中所有底表 / 维表的 wiki 页面链接和表级摘要。
- [traffic-dataset-fabric-model-tech-design-2026-08-21.md](/raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md)：支撑本 dataset 的 Fabric ad-side view、`Dollar cost` / `show count` 约 `0.3%` diff，以及 `search_tab` / `is_active` 加工不完全对齐的 caveat。
- [traffic-dataset-fabric-ad-metric-guide-2026-08-21.md](/raw/references/traffic-dataset-fabric-ad-metric-guide-2026-08-21.md)：支撑本 dataset 属于四个已改造流量数据集之一，可新增纯广告打平指标。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、字段统计、模型摘要、底表和白皮书入口。
- [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json)：结构化保存 11 个 Common dataset 的只读平台检查摘要。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
