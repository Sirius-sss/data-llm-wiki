---
artifact_status: DRAFT
artifact_type: demand_analysis_checklist
requirement_id: ""
requirement_name: ""
requirement_type: ""
business_direction: ""
g1_decision: ""
---

# Demand Analysis Checklist

## 用户确认 Checklist

先给用户看这一小段即可。只保留会影响是否继续、开发范围、Tech Design 方向的确认项；已经确定的内容写结论，不要让用户重复确认。

| 确认项 | 当前结论 | 需要用户确认 / 动作 |
|---|---|---|
| 需求名称 |  |  |
| 需求类型 |  |  |
| 目标开发资产 |  |  |
| 关键字段 / 指标 / 维度 |  |  |
| 数据链路与 wiki 覆盖 |  |  |
| 数据来源 / 冲突 |  |  |
| 是否进入 Tech Design |  |  |

## 简要结论

- requirement_id:
- requirement_name:
- requirement_type:
- business_direction:
- G1 decision: `PASS / WARN / NEEDS_HUMAN / BLOCK`

## 推荐方案草图

- 推荐开发载体：
- source of truth：
- 主要验证方式：
- Backfill / rollout caveat：
- Tech Design 模板：`simple`（默认模板，不需要用户确认）

## 详细分析

### 目标开发资产

| 资产 | 类型 | 新增 / 存量 | wiki / 平台路径 | 证据 | 状态 |
|---|---|---|---|---|---|

### 指标、维度以及正确路径

| 名称 | 类型 | 正确路径 | 口径 / 枚举 / 字段来源 | 证据 | 状态 |
|---|---|---|---|---|---|

### 涉及的数据链路

| 链路 | wiki 是否覆盖 | 相关页面 | 缺失证据 | 是否建议先 ingest |
|---|---|---|---|---|

### 数据来源

| 来源 | 类型 | 支撑结论 | 冲突 / caveat |
|---|---|---|---|

### 业务方向

- business：
- 已读页面：
- 缺失页面：
- 不应纳入范围：

## 过程确认项

这部分放在文档末尾，供 workflow / grilling 使用；不要把它放到用户第一眼需要确认的位置。

| 确认域 | 当前结论 | 证据 | 状态 | 是否需要用户确认 |
|---|---|---|---|---|

## Grilling 合同清单

仅当「过程确认项」存在 `missing` 或 `conflict` 时填写。`workflow-development` 会把这些行作为一轮批量问题交给 `grilling`，并停下来等待用户确认。

| Slot | 问题 | 推荐答案 | 为什么阻塞 | 状态 |
|---|---|---|---|---|

## Open Questions

| 问题 | 为什么阻塞 | 推荐答案 | 等待谁确认 |
|---|---|---|---|

## Evidence

- 
