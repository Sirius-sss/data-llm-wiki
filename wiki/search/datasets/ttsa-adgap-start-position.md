---
business: search
type: dataset
title: "TTSA Adgap&Start Position"
created: "2026-07-22"
updated: "2026-08-21"
description: "Aeolus dataset 1292403，用于消费 search adgap 和 start position DWA 日粒度汇总表，默认按 p_date 过滤并暴露 adgap、意图维度、search_pv 等消费层字段。"
owner: "liuhaotian.leeyx"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1292403"
aeolus_dataset_url: "https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292403?appId=801258&belong=1"
time_grain: "daily"
sla: "T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 08:50）"
status: "verified"
tags:
  - dataset
  - adgap
  - aeolus
---

# Dataset: `TTSA Adgap&Start Position`

## 数据集信息

- Dataset ID：`1292403`
- App ID：`801258`
- Region：`sg`
- Owner：`liuhaotian.leeyx`
- 风神数据集链接：[TTSA Adgap&Start Position](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1292403?appId=801258&belong=1)
- 数据集状态 / 权限：当前只读核验中 `list-authorized` 返回 `view_only_role`、`write_role`、`read_role`；本页只记录读取到的消费层元数据，不代表授权执行写入。
- 时间粒度：daily
- SLA：T-2（最新成功业务时间 2026-08-19 00:00:00，完成于 2026-08-20 08:50:57；查询时间 2026-08-21 17:42:42 CST；较当前日期差 2 天，完成距当前约 32.9h；存在 2 个更新业务时间实例未成功）

## 核心粒度

- 核心粒度：p_date + dataset 暴露维度
- 粒度说明：当前页面只明确核到分区过滤；更细业务粒度未展开。
- 粒度 caveat：未重新查询平台，未获取到的业务主键保持待验证。

## 模型关系

- 模型类型：single table / Aeolus table node。
- 模型图：

```mermaid
flowchart LR
    source_1["Hive | FACT<br/>ad_dwa.dwa_search_traffic_adgap_di_utc0"]
    source_2["Hive | FACT<br/>maliva//ad_dwa//dwa_search_traffic_adgap_di_utc0"] -->|"model relation 未展开"| source_1
    source_1 --> dataset["Dataset<br/>TTSA Adgap&Start Position"]
```

- Source nodes：`maliva//ad_dwa//dwa_search_traffic_adgap_di_utc0`。
- 关联方式与关联键：未使用 join；model info 中 `joinType=0`，`linkConf=[]`。
- Computed fields：`Region = if(country_code = 'US', 'US', 'ROW')`、`Search Tab = if([If Monetize] = 1, [search_tab], 'Other')`、`adgap = coalesce(adgap-1 , -2)`、`Adgap Or Start Position(必选)` 根据 `g_pos` 是否为空区分 `Adgap` / `Start Position`、`avgstartpos = sum((1+[start_position])*[search_pv])/sum([search_pv])`。

## 底表以及相关依赖项

- Backing tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)。
- Backing datasets：未使用；`usedPublicTableDataSetInfoList=[]`。
- Physical table fallback：`maliva//ad_dwa//dwa_search_traffic_adgap_di_utc0`。
- Required row filters：`p_date = ${date}`。
- 分区 / region / zone：底表分区为 `p_date`、`zone`；dataset 暴露 `zone`，并派生 `Region = if(country_code = 'US', 'US', 'ROW')`。
- Sync / refresh dependency：dataset sync frequency 为 `daily`，schedule time `00:00`，upstream partition pattern 为 `p_date=${date}`；底表刷新和跨区同步细节见 pipeline 页。
- Caveat：`dataset-fields` 暴露的是消费层字段和表达式，例如 `adgap = coalesce(adgap-1 , -2)`；底表字段和生产 SQL 口径以 table / pipeline 页面为准。

## 业务场景以及举例

- 适合回答：adgap / start position 看板消费问题，例如按搜索入口、国家、`adgap`、`tag`、电商意图、生服意图拆分 `search_pv`、`show_count`、`detection_uv`。
- 不适合回答：底层 show 事件过滤、pseudo / soft 排除逻辑重算、Dorado producer SQL 改造和跨区同步排障。
- 典型用户：PM / DS / DE / dashboard consumer。
- 查询 / 看板举例：adgap 离线看板按 PV 粒度观察 mingap 分布；按 `is_ecom_intent` 和 `is_local_service_poi_strong_intent` 过滤不同意图下的 gap 分布差异；按 `Adgap Or Start Position(必选)` 区分 adgap 与首广告位置分析。

## 白皮书

- 白皮书 / 飞书文档：[TTSA Adgap&Start Position demo 入口](https://bytedance.larkoffice.com/wiki/CvBvwEdxgiLsjKkmxilcAbrznKh)。
- 白皮书说明：该链接来自 Aeolus dataset model info 的 `baseConf.demoUrl`，可作为数据集说明 / demo 入口；具体字段口径仍需结合 dataset fields、底表页面和 pipeline 页面核对。

## 相关看板链接

- [adgap 离线看板](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419)：DataHub portal URL，来自 PRD `看板链接`。

## 相关页面

- Tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- Metrics：[search_pv](/wiki/search/metrics/core/search-pv.md), [show_count](/wiki/search/metrics/core/show-count.md), [dollar_cost](/wiki/search/metrics/core/dollar-cost.md), [detection_uv](/wiki/search/metrics/core/detection-uv.md), [avgstartpos](/wiki/search/metrics/other/avgstartpos.md)
- Dimensions：[p_date](/wiki/search/dimensions/other/p-date.md), [g_pos](/wiki/search/dimensions/core/g-pos.md), [adgap](/wiki/search/dimensions/core/adgap.md), [start_position](/wiki/search/dimensions/core/start-position.md), [country_code](/wiki/search/dimensions/core/country-code.md), [is_local_service_poi_strong_intent](/wiki/search/dimensions/core/is-local-service-poi-strong-intent.md), [rit](/wiki/search/dimensions/core/rit.md), [search_tab](/wiki/search/dimensions/core/search-tab.md), [zone](/wiki/search/dimensions/other/zone.md), [search_new_source](/wiki/search/dimensions/core/search-new-source.md), [ecom_intent_cate](/wiki/search/dimensions/core/ecom-intent-cate.md), [Region](/wiki/search/dimensions/core/region.md), [is_ecom_intent](/wiki/search/dimensions/core/is-ecom-intent.md), [If Monetize](/wiki/search/dimensions/core/if-monetize.md), [product_card_start_position](/wiki/search/dimensions/other/product-card-start-position.md), [live_start_position](/wiki/search/dimensions/other/live-start-position.md), [video_start_position](/wiki/search/dimensions/other/video-start-position.md), [shop_card_start_position](/wiki/search/dimensions/other/shop-card-start-position.md)
- Pipelines：[pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md)

## 证据

- [aeolus-dataset-1292403-field-check-2026-07-24.md](/raw/references/aeolus-dataset-1292403-field-check-2026-07-24.md)：支撑全量 27 个字段的角色、表达式、说明和热度，并作为本次 metric / dimension core-other 分类依据。
- [search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md)：支撑 dataset id、app id、owner、fields、model info、backing table、required filter、sync 配置和白皮书 demo URL。
- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)：支撑业务场景、目标看板、PV 粒度 mingap 分析、是否电商意图和是否生服意图筛选诉求。
- [pasted_file1_search_gap.sql](/raw/code/pasted_file1_search_gap.sql)：支撑 intent join、adgap 聚合和意图字段来源。
- [pasted_file2_search_gap.sql](/raw/code/pasted_file2_search_gap.sql)：支撑 PV min gap 展示型查询和 `search_pv` / `detection_uv` 聚合使用方式。
- [search-dataset-sla-aeolus-sync-status-2026-08-21.md](/raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md)：支撑本页 SLA，取值来自 Aeolus dataset-sync status 最新成功同步实例与查询时间的差值。
