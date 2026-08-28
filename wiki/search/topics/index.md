---
business: "search"
type: topic
title: "Search Topic 分类规则"
slug: "index"
created: "2026-08-28"
updated: "2026-08-28"
priority: "P1"
description: "Search 业务表和数据集 ingest 时使用的 topic 分类规则，用于统一主 topic 与辅助标签判断。"
status: "verified"
tags:
  - topic
  - topic-index
  - classification
---

# Topic: Search Topic 分类规则

## 分类说明

本页维护 `search` 业务方向的 topic 分类规则。表和数据集 ingest 时，必须优先读取本页，并结合 producer SQL、DDL、metadata、直接上游、字段语义、dataset model、required filters、白皮书、典型看板使用方式或 raw 证据判断主 topic 和辅助标签。

Topic 用于回答“这个资产主要属于哪类业务对象或分析场景”。每个资产最多写 1 个主 topic；同样成立但不是主对象的分类写入 `tags` 作为辅助标签。

## 使用边界

- 适用：`wiki/search/tables/` 和 `wiki/search/datasets/` 的 topic 打标；必要时也可作为 metric / dimension / pipeline 分类参考。
- 不适用：其他业务方向的资产分类；其他业务必须在自己的 `wiki/<business>/topics/index.md` 中维护分类规则。
- 易混淆 topic：`流量` 与 `Shop / 商品（闭环）` 互斥；`投放` 常作为辅助标签；`直投`、`Query`、`投中` 比泛投放更具体，命中时优先作为主 topic。

## 打标规则

| 标签 | 判定规则 | 常见辅助标签 / 排除规则 |
|---|---|---|
| 投中 | 核心逻辑或对象位于 `in_delivery`、`recall_in_delivery`、`rerank_in_delivery` 等投中链路。 | 可叠加 `投放` 或 `Shop / 商品（闭环）`。投中是主对象时优先作主标签。 |
| 画像表 | 输出的是用户、广告主、广告、Session 等实体的属性、标签、feature 或实体全量画像。 | 可叠加 `流量`。仅因表名带 `dim` 或存在聚合，不能标为画像表。 |
| 直投 | 核心对象是 `search_campaign`、campaign、keyword 或其转化表现。 | 通常叠加 `投放`。 |
| Query | 核心对象是搜索词、query、query intent、query quality 或 query 拦截 / 治理结果。 | 可按实际逻辑叠加 `流量` 或 `投放`。 |
| 流量 | 核心对象是 `traffic`、`session`、`pv`、`impression` 或搜索流量链路。 | 可叠加 `投放` 或 `画像表`；与 `Shop / 商品（闭环）` 互斥。即使出现 `ecom`、商品或广告意图，只要核心对象仍是流量，也不标闭环。 |
| 投放 | 核心对象是广告投放效果、素材、`overture`、`creative`、`adengine`、placement 或广告统计。 | 可与 `直投`、`Query`、`投中`、`Shop / 商品（闭环）` 并存。 |
| 目标 | 核心对象是 target、目标管理、目标收入、目标达成或目标约束。 | 可与 `Shop / 商品（闭环）` 并存。 |
| Shop / 商品（闭环） | 核心对象是 shop、商品、SPU、ROI2、商品收入或电商闭环结果。 | 不与 `流量` 并存；如果核心对象是流量，优先标 `流量`。 |

### 主标签冲突处理

按 SQL、dataset model 或核心输出对象判断，不按名称中的关键词数量机械排序。无法直接判断时，按以下顺序帮助确定主标签：

`投中` > `画像表` > `直投` > `Query` > `流量` > `投放` > `目标` > `Shop / 商品（闭环）`

其余同样成立的主题作为辅助标签；`流量` 与 `Shop / 商品（闭环）` 冲突时只保留 `流量`。

### 表资产打标

- 命中条件：优先使用线上 producer SQL、DDL、metadata、直接上游、字段语义和 raw 证据判断。
- 主 topic：表的核心输出对象或主要消费场景命中的标签，写入 frontmatter `topic`。
- 辅助标签：次级场景、下游消费语义或同样成立但不是主对象的标签，写入 `tags`。
- 排除规则：表名和任务名只能用于发现候选 topic，不能单独支撑分类。

### 数据集打标

- 命中条件：优先使用 dataset model、source nodes、backing tables、字段语义、required filters、白皮书、典型看板使用方式和 raw 证据判断。
- 主 topic：最能解释 dataset 核心消费目标、模型输出对象和主要观察粒度的标签，写入 frontmatter `topic`。
- 辅助标签：次级消费场景或 backing table 中成立但不是 dataset 主消费目标的标签，写入 `tags`。
- 排除规则：不能只照搬 backing table 的 topic；如果 dataset model 或典型看板使用方式改变了消费对象，应以 dataset 消费语义为准。
