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

## 7. 回溯、监控与回滚

## 8. 残余风险与人工确认

## 9. G6 结论

生产发布不由 workflow-development-agent 自动执行；`CR_READY` 只表示 CR / 发布包准备就绪。
