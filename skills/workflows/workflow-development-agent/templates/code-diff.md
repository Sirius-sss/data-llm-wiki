---
artifact_status: DRAFT
artifact_type: code_diff
requirement_id: ""
---

# G3 开发实现记录

## 1. 输入范围

## 2. 仓库、分支与提交

| 项目 / 仓库项 | 值 | 证据 |
|---|---|---|
| NexDE project id / name |  |  |
| Codebase repo / repo id |  |  |
| 默认分支 |  |  |
| 开发分支 |  |  |
| 分支命名依据 |  | `<english_requirement_slug>-<attempt_number>`；同需求小改复用分支追加 commit，重做 / 并行才递增数字 |
| 当前用户权限 |  |  |
| MR / CR |  |  |
| Source / target / base commit |  |  |
| Pipeline 入口 |  |  |
| 发布平台模式 |  | `nexde_gitops` / `codebase_only_pending_nexde_binding` / `local_only` / `not_applicable` |

## 3. 变更文件

| 文件 | 变更类型 | 对应 Tech Design 章节 | 说明 |
|---|---|---|---|

## 4. NexDE 项目映射

| Region | Project id | Project name | Tenant | Namespace | 说明 |
|---|---|---|---|---|---|

## 5. 逐资产实现闭包

| 资产 | 变更内容 | SQL / DDL / Task 一致性 | Schema / 同步动作 | 状态 | 证据 |
|---|---|---|---|---|---|

## 6. 线上 Diff 检视

| 检查项 | 状态 | 证据 |
|---|---|---|
| 已读取本地 diff 或 MR diff | IN_PROGRESS | |
| 有发布平台时已提供线上 MR diff / Codebase diff | IN_PROGRESS | |
| 已处理 TooLarge / Truncated 文件 | IN_PROGRESS | |
| 已核对 MR status / checks | IN_PROGRESS | |

## 7. 范围检查

## 8. Helper 审查

## 9. 发布交接

| 动作类型 | 候选命令 / 入口 | 前置条件 | 状态 |
|---|---|---|---|
| MR_MERGE / MERGE_QUEUE / PIPELINE_RUN |  | G4/G6 通过且用户当前明确确认 | PENDING_G6_CONFIRMATION |

## 10. 阻塞项与非阻塞风险

## 11. G3 结论
