---
business: search
type: dataset
title: "TTSA Adgap&Start Position"
created: "2026-07-22"
updated: "2026-07-22"
description: "Aeolus dataset 1292403，用于消费 search adgap 和 start position DWA 表，默认按 p_date 过滤并暴露 adgap、意图维度、search_pv 等看板字段。"
owner: "liuhaotian.leeyx"
aeolus_region: "sg"
aeolus_app_id: "801258"
aeolus_dataset_id: "1292403"
aeolus_report_url: "https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419"
status: "verified"
tags:
  - dataset
  - adgap
  - aeolus
---

# Dataset: `TTSA Adgap&Start Position`

## 数据集 ID

- Dataset ID：`1292403`
- App ID：`801258`
- Region：`sg`
- Owner：`liuhaotian.leeyx`

## 模型关系

- 模型类型：single table / Aeolus table node。
- Source nodes：`maliva//ad_dwa//dwa_search_traffic_adgap_di_utc0`。
- Join keys：未使用 join；model info 中 `joinType=0`，`linkConf=[]`。
- Computed fields：`Region = if(country_code = 'US', 'US', 'ROW')`、`Search Tab = if([If Monetize] = 1, [search_tab], 'Other')`、`adgap = coalesce(adgap-1 , -2)`、`avgstartpos = sum((1+[start_position])*[search_pv])/sum([search_pv])`。

## 默认过滤

- Required row filters：`p_date = ${date}`。
- Report filters：PRD 只给出 DataHub portal URL，本次未解析出具体 saved report filter。
- Dashboard filters：未核到；需在后续真实看板排查中补充。
- 分区 / region / zone：dataset model 以 `p_date` 作为 required filter，字段中暴露 `zone` 和派生 `Region`。

## 底表

- Backing tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)。
- Backing datasets：未使用。
- Physical table fallback：`maliva//ad_dwa//dwa_search_traffic_adgap_di_utc0`。
- Caveat：PRD 中的 URL 是 DataHub portal host，`aeolus resolve-report --url` 无法直接解析；本次通过 `aeolus list-authorized --keyword gap` 找到 dataset，再用 dataset fields / model info 核字段和 backing table。

## 业务场景

- 适合回答：adgap / start position 看板消费问题，例如按搜索入口、国家、`adgap`、`tag`、电商意图、生服意图拆分 `search_pv`、`show_count`、`detection_uv`。
- 不适合回答：底层 show 事件过滤、pseudo / soft 排除逻辑重算、Dorado producer SQL 改造和跨区同步排障。
- 典型用户：PM / DS / DE / dashboard consumer。
- 需要回退时：指标口径回到 [search_pv](/wiki/search/metrics/search-pv.md)，底表和字段回到 [ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)，链路回到 [search-adgap-intent-demo-lineage](/wiki/search/pipelines/search-adgap-intent-demo-lineage.md)。

## 链接

- Dataset URL：未核到直接 URL。
- Report / dataQuery URL：`https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419`
- Dashboard URL：`https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419`
- DataHub / 白皮书 URL：PRD 中同上；dataset model demo URL 为 Lark wiki `CvBvwEdxgiLsjKkmxilcAbrznKh`。
