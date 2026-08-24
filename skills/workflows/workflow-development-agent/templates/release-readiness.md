---
artifact_status: DRAFT
artifact_type: release_readiness
requirement_id: ""
---

# G6 CR Ready 检查

## 1. Gate 摘要

## 2. CR / MR 状态

| 检查项 | 状态 | 证据 |
|---|---|---|
| 已重新读取 CR / MR 当前状态 | IN_PROGRESS | |
| 已核对 source commit 与 target branch commit | IN_PROGRESS | |
| 已确认目标分支和发布对象 | IN_PROGRESS | |

## 3. Work Item 与 CI

| 检查项 | 状态 | 证据 |
|---|---|---|
| 已绑定仓库强制 Work Item / Meego | IN_PROGRESS | |
| 强制 CI 已通过或有明确阻塞结论 | IN_PROGRESS | |

## 4. Schema 与外部动作

| Table / Region | 模式 | 责任人 | 状态 | 回读证据 |
|---|---|---|---|---|

## 5. 发布资源身份

| 资源 | Kind | Tenant | Namespace | Region | Labels | 预期数量 | 解析 / Dry-run 结果 |
|---|---|---|---|---|---|---|---|

## 6. 发布包闭包

## 7. 发布交接计划

| 动作类型 | 入口 | 目标 | 前置条件 | 用户 Check 状态 |
|---|---|---|---|---|
| MR_MERGE / MERGE_QUEUE / PIPELINE_RUN |  |  |  | PENDING_USER_CONFIRMATION |

## 8. 发布状态回读

| 发布时间 | 操作者 | 入口 | 结果 | 回读证据 |
|---|---|---|---|---|

## 9. 回溯、监控与回滚

## 10. 残余风险与人工确认

## 11. G6 结论

G6 默认只记录发布准备检查、用户 check 和发布交接计划；在用户当前明确确认前，不执行生产发布、MR merge、merge queue 或 Codebase pipeline run。用户明确确认后，只能执行已记录且重新核验通过的受控动作，并必须回读结果。真实发布发生后，由 workflow 回到 G4 做发布后测试，并在需要时进入 G5 做 Dorado 回溯审计。
