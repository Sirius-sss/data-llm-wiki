---
artifact_status: DRAFT
artifact_type: code_diff
requirement_id: ""
---

# G3 开发实现记录

## 1. 输入范围

## 2. 开发模式、仓库 / 分支与提交

| 项目 / 仓库项 | 值 | 证据 |
|---|---|---|
| G3 开发实现方式 |  | `non_dexde_development` / `nexde_development`；进入 G3 前必须由用户或 workflow 证据明确 |
| NexDE project id / name |  |  |
| Codebase repo / repo id |  |  |
| 默认分支 |  |  |
| 开发分支 |  |  |
| 分支命名依据 |  | `<english_requirement_slug>-<attempt_number>`；同需求小改复用分支追加 commit，重做 / 并行才递增数字 |
| 当前用户权限 |  |  |
| MR / CR |  |  |
| Source / target / base commit |  |  |
| Pipeline 入口 |  |  |
| 发布平台模式 |  | `non_dexde_development` / `nexde_development` / `codebase_only_pending_nexde_binding` / `not_applicable` |
| non-dexde / 平台证据链接 |  | `non_dexde_development` 路径填写开发产物路径、外部平台证据链接或人工操作入口 |
| diff-show 状态 |  | `required_for_non_dexde_development` / `ready` / `pending_input` / `not_applicable_for_nexde_development` |

## 3. 变更文件

| 文件 | 变更类型 | 对应 Tech Design 章节 | 说明 |
|---|---|---|---|

## 4. NexDE 项目映射（仅 nexde_development 必填）

| Region | Project id | Project name | Tenant | Namespace | 说明 |
|---|---|---|---|---|---|

## 5. 逐资产实现闭包

| 资产 | 变更内容 | SQL / DDL / Task 一致性 | Schema / 同步动作 | 状态 | 证据 |
|---|---|---|---|---|---|

## 6. 线上 Diff 检视

| 检查项 | 状态 | 证据 |
|---|---|---|
| non_dexde_development 已生成 diff-show 线上审查链接，或 nexde_development 已读取 MR diff | IN_PROGRESS | |
| nexde_development 已提供线上 MR diff / Codebase diff | IN_PROGRESS | |
| 已处理 TooLarge / Truncated 文件 | IN_PROGRESS | |
| 已核对 MR status / checks | IN_PROGRESS | |

## 7. 范围检查

## 8. Helper 审查

## 9. 发布交接

| 动作类型 | 候选命令 / 入口 | 前置条件 | 状态 |
|---|---|---|---|
| MR_MERGE / MERGE_QUEUE |  | G4 发布前测试通过；用户已打开 MR diff 链接 check；用户当前明确确认 merge | PENDING_USER_MERGE_CONFIRMATION |
| NEXDE_RELEASE_CENTER | https://dataleap-nexde.tiktok-row.net/release?project=9 | MR 已合入 main；用户点击“新发布” | HUMAN_MANUAL_ACTION |
| NEXDE_PUBLISH_COMPARE | https://dataleap-nexde.tiktok-row.net/publish?project=9 | 用户拿到版本号后搜索、对比、发布 | HUMAN_MANUAL_ACTION |

| NexDE 发布信息 | 值 |
|---|---|
| 发布版本号 | `version_pending_after_merge` |
| 用户发布步骤 | 点击新发布入口 -> 复制 / 搜索版本号 -> 打开 publish compare -> 对比无误后由用户手动发布 |

## 10. 阻塞项与非阻塞风险

## 11. G3 结论
