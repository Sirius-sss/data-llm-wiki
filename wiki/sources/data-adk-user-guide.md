---
type: source
title: Data ADK 用户指南
source: https://bytedance.sg.larkoffice.com/docx/WrsedSTw1ozIvoxQij9lVRFjg6f
author: unknown
published:
created: 2026-07-10
description: Data ADK 的定位、安装方式、典型 skill 来源，以及它和 bytedcli / engine_build_skills 的关系。
tags:
  - requirements
  - tooling
  - data-adk
  - bytedcli
  - clippings
---

# Source: Data ADK 用户指南

## 为什么值得收进当前 wiki

这份文档直接回答了当前数仓开发工作流里最容易混淆的两个问题：

1. `data-adk` 到底是什么
2. `data-adk`、`bytedcli`、`engine_build_skills` 分别负责什么

它不是单个数据平台 skill 的说明书，而是**工具链装配说明书**。

## 核心结论

- `data-adk` 是装配平台，不是单一 agent，也不是单一 skill
- 它的职责是把 `skills`、`MCP`、`hooks`、模型和知识库统一注入到 `Codex / Claude / Trae / Coco`
- 它支持三类 skill 来源：Git 仓库、Skills 市场、本地目录
- 文档中的很多数仓 skill 例子来自 `code.byted.org/dp/engine_build_skills`
- `/bytedance-aeolus` 这一类则更接近 bytedcli 平台 skill

## 对当前本地 kdb-wiki 的意义

当前本地 wiki 不是拿来替代 `data-adk` 或 `bytedcli` 的，而是承担另一层职责：

- `data-adk` 负责把能力装到 agent 身上
- `bytedcli` 负责连接内部平台能力
- `kdb-wiki` 负责把你工作里逐步确认过的数仓知识沉淀下来

三者关系不是互斥，而是分层协作。

## 当前环境下已确认的事实

- 本机 `data-adk --version` 为 `0.8.17`
- 本机 `data-adk auth status` 当前显示未登录
- 本机已通过 `bytedcli` 安装的 skill 包括：`bytedcli`、`bytedance-aeolus`、`bytedance-dorado`、`bytedance-hive`、`bytedance-tea`
- 文档中提到的 `dw-hive-sql-review`、`hive-column-lineage-tracer`、`flinksql-dorado-prd-builder`、`hive-add-column-propagation` 不在当前已装集合中

## 下一步操作建议

### 最短路径

如果目标是尽快开始查表、查任务、查数：

- 先用已安装的 `bytedance-hive`
- 再用已安装的 `bytedance-dorado`
- 查图表或数据集时用 `bytedance-aeolus`
- 查 TEA 时用 `bytedance-tea`

### 补齐 Data ADK 风格专用 skill

如果目标是获得文档中演示的 slash 风格数仓专用 skill：

- 需要打通 `data-adk auth login`
- 然后从 `code.byted.org/dp/engine_build_skills` 安装对应 skill

## 相关页面

- [AGENTS.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/AGENTS.md)
- [raw/requirements/data-adk-user-guide-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/requirements/data-adk-user-guide-2026-07-10.md)
