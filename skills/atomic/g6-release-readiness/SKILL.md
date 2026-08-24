---
name: g6-release-readiness
description: "G6 CR Ready / 用户 Check 阶段 Skill：用于 workflow-development-agent 按动态计划在 G3 后、G4 后或发布后找用户 check，核对 CR/MR、Work Item、CI、Schema 动作、发布资源身份、发布包闭包、监控和回滚，产出或更新 release-readiness.md；默认不执行发布，用户当前明确确认后才可执行受控 MR merge / merge queue / Codebase pipeline run。"
packageType: data-dev
---

# G6 Release Readiness

`g6-release-readiness` 是 `workflow-development-agent` 的 G6 用户确认 / CR Ready atomic skill。它按 `plan.steps[].phase` 运行：可以在 G3 后确认实现范围和残余风险，也可以在必要 G4 发布前测试完成后判断当前需求是否达到 `CR_READY`，还可以在发布后需要人工确认时更新交接结论。发布 check 的目标是确认代码、测试、Schema、资源身份、发布包、监控、回滚和人工残余风险都已闭环，可以交给用户进入 CR review、人工发布或受控平台发布动作。

`CR_READY` 不等于已经生产发布。本 skill 默认不执行生产发布、不 merge、不上线、不触发生产回溯、不做破坏性 DDL、不修改权限。真实发布、MR merge 或发布 pipeline 必须由用户或受控平台动作显式授权；只有当用户在当前消息明确说出“确认发布 / 确认执行 pipeline / 确认 merge”，且本 skill 已重新核验线上 diff、CI、reviewer、发布对象、回滚和监控后，才允许执行受控 MR merge / merge queue / Codebase pipeline run。发布发生后，由 `workflow-development-agent` 再根据风险调度 G4 发布后测试和必要的 G5 回溯审计。

## 触发条件

- 用户明确调用 `g6-release-readiness`。
- `workflow-development-agent` 根据动态计划进入 G6，例如 `after_g3_scope_check`、`release_check` 或 `post_release_check`。
- G5 Dorado 回溯审计不再是 G6 的固定前置步骤；如果回溯 / 补数 / 发布后验证需要 G5，workflow 可在 G6 用户确认后继续调度 G4 发布后测试或 G5 审计。

## 输入要求

- `requirement/<需求名>/state.json` 中前置 Gate 已为 `PASS` 或可接受 `WARN`。
- 已有 `demand-analysis-checklist.md`、G2 Tech Design 工作文档、`code-diff.md`、`test-report.md`。
- 如果需求在发布前就必须确认回溯可行，已有 `g5-dorado-backfill-audit` 结论或明确的 `NOT_APPLICABLE` 证据；否则把 G5 作为 G6 后的后续动作写入风险和下一步。
- 如存在 CR/MR、CI、Work Item、Dorado / NexDE / Oceanus 任务、table/task yml、Schema 工单、发布包 dry-run、监控或回滚链接，必须作为证据读取。
- 如果 G3 `code-diff.md` 中存在 `PENDING_G6_CONFIRMATION` 的发布候选动作，必须重新读取当前状态后再判断是否可执行。

## 输出文件

固定输出：

```text
requirement/<需求名>/release-readiness.md
```

如果文件不存在，使用 workflow 模板 `skills/workflows/workflow-development-agent/templates/release-readiness.md` 初始化。G6 完成前必须记录：

- 前置 Gate 摘要：G1/G2/G3/G4/G5 是否已完成，WARN 是否可接受。
- CR / MR 当前状态、source commit、target branch commit 和目标分支。
- Work Item / Meego 是否为仓库强制项，若不适用必须有证据。
- 强制 CI 状态、失败项、重跑计划或阻塞结论。
- Schema / DECC / 外部手工动作是否完成并回读验证。
- Task/Table/Package 资源身份：kind、tenant、namespace、region、labels、预期资源数量。
- 发布包闭包或 dry-run 结果：每个应发布资源是否被解析。
- 发布交接计划：动作类型、目标 branch / MR / pipeline、参数、执行 owner、人工确认状态和禁止自动执行声明。
- 发布后测试、回溯、监控、回滚触发条件和执行 owner。
- 残余风险和人工确认。
- 如果用户已在 G6 后通过外部方式完成发布，记录用户提供或平台可读的发布时间、操作者、结果、回读状态和后续观察项；仍不由 G6 执行发布。

`release-readiness.md` frontmatter 中 `artifact_status` 只能在 `CR_READY` 条件闭合后改为 `READY`。

## 检查清单

| 检查项 | PASS / NOT_APPLICABLE 条件 |
|---|---|
| `cr_state` | 已重新读取当前 CR / MR 状态，不使用旧截图或聊天记忆。 |
| `work_item` | 已绑定仓库强制 Work Item / Meego；若仓库不强制，记录证据。 |
| `mandatory_ci` | 强制 CI 已通过；失败或 pending 必须阻塞或写成用户接受的 WARN。 |
| `schema_actions` | 所有 repo-managed、first-registration、external-manual Schema 动作都有完成状态和回读证据。 |
| `resource_identity` | Task / Table / Package 的 kind、tenant、namespace、region、labels 可解释；不强行假设 task/table 共用同一 namespace。 |
| `release_package_closure` | 发布包或 dry-run 能解析所有预期资源，数量和名称与 Tech Design / code diff 一致。 |
| `mr_commit_state` | source commit、target branch commit 和当前 MR 状态已在 push / 合入前重新读取。 |
| `release_authorization` | 已明确需要用户 check 的发布窗口、owner、残余风险和禁止自动发布边界。 |
| `release_execution` | 默认停在用户 check；若用户当前明确确认执行，G6 只运行已核验的受控 MR merge / merge queue / Codebase pipeline run，并记录回读状态和后续 G4/G5 触发条件。 |
| `monitoring_and_rollback` | 监控指标、回滚触发条件、回滚步骤和 owner 明确。 |
| `backfill_status` | 若发布前必须回溯审计，G5 结论已纳入；若可发布后处理，说明后续 G5 触发条件、owner 和风险。 |

## 执行步骤

1. 读取 `state.json` 和所有前置产物，确认 Gate 顺序没有跳跃。
2. 读取当前 CR/MR 和 CI 证据；不要使用过期状态。
3. 核对 Schema / DECC / 外部动作，区分 `REPO_MANAGED`、`FIRST_REGISTRATION`、`EXTERNAL_MANUAL`。
4. 核对 Task/Table/Package 资源身份和发布包闭包；若只能静态检查，明确写出 dry-run 或平台验证缺口。
5. 汇总已完成的 G5 回溯审计结果，或记录发布后触发 G5 的条件、owner 和风险。
6. 生成发布交接计划，停在 `PENDING_USER_CONFIRMATION`，等待用户 check。
7. 用户未在当前消息明确确认时，只记录确认结论、残余风险接受情况和后续 G4/G5 触发条件，不执行发布动作。
8. 用户在当前消息明确确认后，重新读取 MR / pipeline / branch / commit / CI 状态；若仍闭合，执行已记录的受控 MR merge / merge queue / Codebase pipeline run，并写入执行命令、入口、操作者、时间和回读结果。
9. 更新 `release-readiness.md`，给出 G6 状态建议。

## 发布交接

允许记录的发布交接对象必须来自 G3/G6 已记录并重新核验的真实 Codebase / NexDE 入口：

```bash
bytedcli codebase mr status -R <namespace>/<repo> --mr-id <mr_id>
bytedcli codebase checks mr -R <namespace>/<repo> --mr-id <mr_id>
bytedcli codebase pipeline list -R <namespace>/<repo> --branch <branch>
```

Search / NCMD 默认 NexDE 项目发布规则：

```yaml
codebase_repo: ad/nexde_dw
repo_id: 932970
nexde_project_id: 9
tenant: Bytedance
namespace: NCMD - Data Warehouse Global
project_mappings:
  - region: Global
    project_id: 1156
    project_name: NCMD - Data Warehouse Global
allowed_release_branches:
  - main
```

对 `ad/nexde_dw`，G6 必须先核验：

- 当前 MR 已指向 `main`，source branch 是全小写，且仓库 `canPush` / reviewer / Work Item / 必需 CI 满足要求。
- `oceanus-drift-gate`、`path-allowlist`、`agent-provenance` 等必需检查没有失败；任何 drift gate 失败都不得发布。
- 因 NexDE 配置只允许 `main` 发布，默认不得直接发布未合入的开发分支。只有平台对当前 MR 明确返回可发布时才允许 `nexde deploy -r 932970 --mr-id <mr_id>`；否则发布候选应是 MR 合入 main 后基于 main 合入结果发布。
- 执行 `nexde deploy` 前必须确认 `NEXDE_TOKEN` 或等价发布凭证可用；缺失时输出需要用户补凭证，不要反复重试。

交接规则：

- 必须复述：仓库、MR id 或 branch、pipeline 名称、目标环境 / region、预期影响、回滚入口。
- 必须确认 CI / review / Work Item / schema / 回滚条件，不能只凭 `code-diff.md` 的旧状态。
- 用户确认只代表 G6 check 通过，不代表 G6 可以执行 merge / pipeline。
- 如果发布动作会触发生产表变更、跨 region 同步或回溯，必须把具体资源名和 region 写清楚；缺一项即 `NEEDS_HUMAN`。
- 发布发生后，workflow 应回到 G4 做发布后测试，并在需要时进入 G5 做 Dorado 回溯审计。

## 输出口径

被 workflow 调用时，返回阶段状态建议：

- `PASS`：用户已确认 CR / 发布包准备可以进入人工发布或 CR review，生产发布仍需人工或受控平台动作执行。
- `WARN`：可以进入人工 CR review，但存在已记录且用户接受的非阻塞残余风险。
- `NEEDS_HUMAN`：Work Item、CR owner、残余风险接受、Schema 手工动作或发布窗口需要用户确认。
- `BLOCK`：CI 未过、资源身份不闭合、Schema 动作未完成、发布包缺资源、前置 Gate 未闭合或继续会导致错误发布。

## 边界

- 不在用户确认前执行生产发布、merge、上线、生产回溯、破坏性 DDL 或权限变更；G6 默认只负责准备检查、用户 check 和发布交接记录。
- 不执行未在 `code-diff.md` / `release-readiness.md` 中记录且未重新核验的发布动作；不把“继续”“下一步”“看起来可以”解释为发布授权。
- 不把 Draft CR 当作 `CR_READY`。
- 不把“用户说继续”当作残余风险接受；需要具体风险、影响和确认。
- 不把 G6 当作发布后验证完成；发布后测试和回溯审计仍由 workflow 继续调度 G4/G5。
