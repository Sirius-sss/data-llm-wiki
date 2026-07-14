---
business: search
type: topic
title: 数据开发工具链分层
source: https://bytedance.sg.larkoffice.com/docx/WrsedSTw1ozIvoxQij9lVRFjg6f
created: 2026-07-10
description: 本地 data-llm-wiki、data-adk、bytedcli 在数仓开发工作流中的分工，以及当前机器上的可用状态。
tags:
  - tooling
  - data-adk
  - bytedcli
  - wiki
---

# Topic: 数据开发工具链分层

## 这页回答什么问题

当你问“我到底该用 data-adk、bytedcli，还是直接用当前这个本地 llm-wiki”时，先看这页。

## 三层分工

### `data-llm-wiki`

职责：沉淀你已经确认过的知识。

- 存原材料到 `raw/`
- 把可复用结论编译到 `wiki/`
- 为下次开发减少重复解释和重复查证

它不负责连接 Dorado、Hive、Aeolus、TEA 这类平台。

### `bytedcli`

职责：连接内部研发和数据平台。

- 直接连平台
- 直接查任务、表、看板、数据集、日志、实验等
- 按平台维度提供 skill

它解决的是“怎么连上平台并执行能力”。

### `data-adk`

职责：把能力装配到 Agent。

- 安装和同步 skills
- 安装和同步 MCPs
- 注入 hooks、知识库和模型配置
- 对 Claude / Codex / Trae / Coco 做统一启动

它解决的是“怎么把一整套能力批量装进 Agent”。

## 当前机器上的已知状态

- `data-adk` 已安装，版本 `0.8.17`
- `data-adk auth status` 当前未登录
- `bytedcli` 已安装
- 已通过 `bytedcli` 安装的 global skills：`bytedcli`、`bytedance-aeolus`、`bytedance-dorado`、`bytedance-hive`、`bytedance-tea`
- `engine_build_skills` 风格的专用数仓 skill 还没装上，因为 `data-adk` 登录链路未完成

## 实际使用建议

### 现在就能做的

如果目标是立刻开始数仓开发：

- 查 Hive 表：走 `bytedance-hive`
- 查 Dorado 任务：走 `bytedance-dorado`
- 查 Aeolus 图表或数据集：走 `bytedance-aeolus`
- 查 TEA：走 `bytedance-tea`
- 把查出来、确认过的知识沉淀回 `data-llm-wiki`

### 需要补齐后更强的

如果目标是得到 `/dw-hive-sql-review`、`/hive-column-lineage-tracer`、`/flinksql-dorado-prd-builder` 这类更垂直的数仓专用 skill：

- 先完成 `data-adk auth login`
- 再从 `code.byted.org/dp/engine_build_skills` 安装

## 结论

三者不是替代关系，而是分工关系：

- `data-adk` 负责装
- `bytedcli` 负责连
- `data-llm-wiki` 负责记
