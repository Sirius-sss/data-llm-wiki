---
name: common-dimension-definition
description: "查询 Datapi 的通用维度候选，区分单候选与多候选结果，并按业务方向和表类型做保守筛选，输出可直接用于 wiki ingest 的维度语义证据。"
packageType: data-dev
---

# Common Dimension Definition

用于回答这类问题：

1. 某个字段在 Datapi/通用维表里到底命中了哪几张表。
2. 这是单义字段还是多义字段，能不能直接沉淀成 canonical dimension。
3. 如果 Datapi 返回多条候选，能不能结合业务方向先做保守筛选。

本 Skill 默认只读。它不修改 wiki、不写飞书、不改任务、不改 SQL，只负责给出结构化的通用维度候选和筛选建议。

## 适用场景

- “查通用维度定义。”
- “这个字段值不值得建独立 dimension 页。”
- “Datapi 返回多条候选，帮我按业务方向筛一下。”
- “给 wiki dimension 页补 table_name / column_comment / simply_code / downstream_cnt。”
- “判断这个维度是单义字段还是多义字段。”

## 依赖能力

- Datapi workflow：提供上游通用维表候选和简化口径。
- 本 Skill 自带脚本：解析 `dict / list / stringified list` 等返回结构。
- 可选上下文：`baseline_bp`、`table_type`。

## 核心判定原则

### 1. Datapi 是上游语义源，不是下游 SQL 真相源

Datapi 更适合回答：

- 命中了哪张通用维表。
- 字段注释和业务方向是什么。
- 有没有简化逻辑和更上游定义。
- 下游被多少地方引用。

Datapi 不适合单独回答：

- 最终下游表粒度。
- 最终任务 SQL 真实实现。
- Dorado task id / 调度信息。
- DM / dataset 的最终过滤条件与 join 逻辑。

### 2. 多候选不能直接拍板

如果 Datapi 返回多条候选：

1. 先按 `baseline_bp` 过滤。
2. 再按 `table_type` 过滤。
3. 若仍然多条，只能输出 `ambiguous`。
4. 可以给出 `recommended_candidate`，但不能伪装成 canonical 真相。

### 3. 推荐候选不等于最终选中

`recommended_candidate` 只是排序后最值得进一步核验的候选，不能直接替代：

- repo SQL / DDL
- Hive / Coral 元数据
- Dorado 任务逻辑
- dataset / table 页已有证据

## 输出契约

最少返回：

- `query`
- `result_kind`
- `candidate_count`
- `selection_status`
- `selection_reason`
- `selected_candidate`
- `recommended_candidate`
- `top_candidates`
- `candidates`

## 边界

- 不自动写 wiki。
- 不自动把多候选字段升级成 canonical dimension。
- 不把 API 错误或权限失败写成“无数据”。
