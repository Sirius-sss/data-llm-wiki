---
business: search
type: dimension
title: "is_ecom_intent"
created: "2026-07-22"
updated: "2026-07-22"
description: "搜索广告 adgap 分析中的电商意图布尔维度，由 ecom_intent_cate 是否为空派生，用于区分电商意图与非电商意图搜索会话。"
owner: "liuhaotian.leeyx"
status: "verified"
tags:
  - dimension
  - intent
  - adgap
---

# Dimension: `is_ecom_intent`

## 维度定义

- 定义：标识当前搜索会话是否具有电商意图；`1` 表示电商意图，`0` 表示非电商意图。
- 业务对象：search session / adgap 聚合行。
- 默认口径：在 DWA producer SQL 中由 `ecom_intent_cate IS NOT NULL` 派生；Aeolus dataset 直接暴露同名字段。

## 拆分规则

- 拆分方式：按 `0/1` 二值拆分。
- 生成逻辑：`IF(ecom_intent_cate IS NOT NULL, 1, 0)`。
- 新增值处理：如果上游 `ecom_intent_cate` 新增枚举，只要非 NULL 就仍归为 `1`；新增枚举含义需要回写 `ecom_intent_cate` 相关页面或本页 caveat。

## 枚举含义

- `0`：非电商意图，`ecom_intent_cate` 为 NULL。
- `1`：电商意图，`ecom_intent_cate` 非 NULL。
- 默认值 / 兜底值：生产 SQL 没有额外兜底；NULL 类别会被布尔派生为 `0`。
- 枚举 caveat：源枚举字段 `ecom_intent_cate` 本身包含 `shop_intent / addr_intent / strong_intent / weak_intent` 等更细分类；`is_ecom_intent` 只是布尔折叠，不保留细分类差异。

## 取值口径

- 来源字段 / 表达式：`IF(ecom_intent_cate IS NOT NULL, 1, 0)`。
- 来源表：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)。
- 过滤条件：继承目标表的 `p_date`、`zone`、`tag` 等查询条件。
- 时间 / 分区要求：`p_date` 日分区，`zone` 区域分区。
- 生成任务：Dorado local task `304619927`。

## 适用范围

- 适用指标：[search_pv](/wiki/search/metrics/search-pv.md)、`show_count`、`dollar_cost`、`detection_uv`。
- 适用 datasets：[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md)。
- 适用 tables：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)。
- 不适用范围：不能用来区分强电商、弱电商、店铺意图、地址意图等细分意图；这些需要回到 `ecom_intent_cate`。
- 常见误解：`is_ecom_intent=1` 不等于某一个具体 ecom intent 枚举，只表示 `ecom_intent_cate` 非空。
