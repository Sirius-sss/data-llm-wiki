---
name: g3-simple-development
description: "G3 开发实现阶段 Skill：用于 workflow-development-agent 在 G2 Tech Design 通过后承接开发改动，支持 NexDE GitOps 项目的代码/配置落地、线上 MR diff 检视和发布输入整理，并产出 code-diff.md 作为进入 G4/G6 的依据。"
packageType: data-dev
---

# G3 Simple Development

`g3-simple-development` 是 `workflow-development-agent` 的 G3 开发实现阶段 atomic skill。它负责把已经通过人工审计的 G1/G2 方案落到可审查的开发变更记录中，并确认实现没有偏离 Tech Design。对 NexDE GitOps 项目，G3 还负责把用户给出的 NexDE 项目链接 / Codebase 仓库 / MR 映射成可操作的开发位置、线上 diff 和后续 G6 发布输入。

G3 可以协助用户整理、检查、修改本地候选代码或 SQL，并可在用户明确授权后创建分支、提交、推送或创建 MR。G3 默认不 merge、不触发生产发布 pipeline、不执行生产回溯、破坏性 DDL、权限变更或线上配置写入；这些动作必须进入 G6 或对应受控 gate，在 P0 闭合且用户明确说出“确认发布 / 确认执行 pipeline / 确认 merge”后才能执行。

如果目标资产有受控发布平台，G3 不能只停留在本地代码和本地 diff：必须把变更落到可访问的线上 Codebase 分支或已有 MR，并记录线上 diff / MR 链接供用户 check。只有用户明确声明本次是本地草稿或该资产没有发布平台时，才允许 `release_platform=not_applicable`。

## 当前 NexDE 能力状态

截至 2026-08-25，当前已验证能力边界如下，后续执行 G3 时必须如实写入 `code-diff.md`，不得把未闭合能力写成可发布：

- `CAN_CREATE_ONLINE_MR`：当前账号可以在已授权 Codebase / NexDE GitOps 仓库创建分支、提交、推送和 MR；这只代表代码审查链路可用。
- `CAN_INSPECT_ONLINE_DIFF`：可以通过 Codebase MR files / diff / status / checks 读取线上 diff，作为用户 check 和 G4/G6 输入。
- `CANNOT_EXECUTE_NEXDE_RELEASE_YET`：当前不能由 agent 直接完成 NexDE 生产发布；G3 必须记录为 `release_execution_status=NEEDS_HUMAN` 或 `PENDING_G6_CONFIRMATION`，并停止在发布交接。
- 已知缺口必须逐项记录：
  - `NEXDE_TOKEN` 或等价发布凭证不可用，无法执行本地 `nexde deploy` 或需要 token 的发布接口。
  - 目标仓库必须已绑定真实 NexDE project，并能读到 `tenant`、`namespace`、region `project_id/project_name`、`allowedReleaseBranches`；只创建 Codebase 仓库不等于 NexDE 可发布。
  - 发布候选必须来自真实可读的 MR / pipeline / release 入口；找不到入口时不得编造“一键发布链接”。
  - 若项目只允许从 `main` 发布，开发分支 MR 只能作为审查输入；发布候选必须是 MR 合入 `main` 后基于 `main` 或合入结果执行。
  - Work Item / Meego、reviewer、必需 CI、Schema / external action、回滚和监控未闭合前不得进入发布执行。

G3 的职责是把上述缺口变成 G6 可检查的发布交接清单，而不是绕过缺口发布。

## 触发条件

- 用户明确调用 `g3-simple-development`。
- `workflow-development-agent` 在 `g2-tech-design` 通过后进入 G3 开发阶段。

## 输入要求

- `requirement/<需求名>/state.json` 中 G1、G2 已经为 `PASS` 或 `WARN`。
- 已有 `demand-analysis-checklist.md`。
- 已有 G2 Tech Design 工作文档，且其中记录了线上 Tech Design 链接、开发范围、目标资产、验证计划和人工 review 结论。
- 如果存在候选代码、SQL、DDL、Dorado / Oceanus 任务变更、NexDE 项目路径、Codebase 仓库链接或 CR/MR 链接，必须作为证据读取。
- 如果用户给的是 NexDE 项目链接或 Codebase 仓库链接，必须先解析项目、仓库、默认分支、当前用户权限、项目映射 region / tenant / namespace，再决定开发入口。

## 输出文件

固定输出：

```text
requirement/<需求名>/code-diff.md
```

如果文件不存在，使用 workflow 模板 `skills/workflows/workflow-development-agent/templates/code-diff.md` 初始化。G3 完成前必须在该文件记录：

- 输入范围：G1 checklist、G2 工作文档、线上 Tech Design、用户开发授权。
- 本次生成的候选 SQL/DDL、diff、测试 SQL、审查备注、发布计划等开发过程产物；默认都放在当前 `requirement/<需求名>/` 目录内。只有用户当前消息明确要求 `import` 时，才把外部材料导入 `raw/`；没有 `ingest` 时不得写 `wiki/` 或 `WIKI-LOG.md`。
- 仓库、分支、commit、CR/MR 草稿或本地 diff 来源。
- NexDE 项目、Codebase 仓库、默认分支、目标开发分支、MR、CI / pipeline 入口和权限结论。
- 变更文件列表和每个文件对应的 Tech Design 章节。
- 每个资产的 SQL / DDL / Task / Schema / Sync 闭包。
- 范围检查：是否只实现 G2 审过的内容，是否有新增未审查范围。
- 线上 diff 检视：使用 Codebase MR diff 或本地 git diff 读取到的文件级和片段级证据。
- 发布交接：G6 所需的 MR merge / pipeline run 候选命令、前置条件、需要用户确认的发布动作。
- helper 审查：需要时请求 `ncmd-dw-code-review`，并把结果写回。
- 阻塞项、非阻塞风险和下一步测试输入。

`code-diff.md` frontmatter 中 `artifact_status` 只能在实现范围闭合后改为 `READY`。

## 执行步骤

1. 读取 `state.json`，确认 G1/G2 已通过或 WARN 可接受；否则返回 `BLOCK` 或 `NEEDS_HUMAN`。
2. 读取 G1 checklist、G2 工作文档和线上 Tech Design 链接，抽取开发范围和不可越界项。
3. 发现并读取候选开发证据：本地 diff、SQL、DDL、任务配置、NexDE / Dorado / Oceanus 映射、Codebase 仓库、CR/MR 草稿。
4. 将每个变更映射到 G2 的资产块；无法映射的改动标为 `out_of_scope`，不得直接放行。
5. 核对 SQL、DDL、Task、Schema、同步动作和发布资源是否互相一致。
6. 若是 NexDE GitOps 项目，执行 “NexDE / Codebase 开发流”。
7. 如需专门数仓规范审查，返回 helper request 给 `workflow-development-agent` 调度 `ncmd-dw-code-review`，不要在 atomic skill 内直接调用。
8. 更新 `code-diff.md`，给出 G3 状态建议。

## NexDE / Codebase 开发流

当用户提供 NexDE 项目链接、Codebase 仓库链接，或说“用 NexDE / 线上 git / 看 diff / 发布”时，按以下顺序处理。

### 0. Search / NCMD 默认 NexDE 项目

当用户的需求属于 Search Ads / NCMD 数仓开发，且用户没有另行指定 NexDE 项目时，默认优先核验并使用以下线上 GitOps 项目；不得再回退到临时 demo 仓库：

```yaml
codebase_repo: ad/nexde_dw
repository_url: https://code.byted.org/ad/nexde_dw
repo_id: 932970
default_branch: main
risk_level: L2
nexde_project_id: 9
nexde_project_name: NCMD - Data Warehouse Global
nexde_owner: branky.shao
tenant: Bytedance
namespace: NCMD - Data Warehouse Global
project_mappings:
  - region: Global
    project_id: 1156
    project_name: NCMD - Data Warehouse Global
allowed_release_branches:
  - main
```

使用该项目时必须额外记录：

- 当前账号在 `ad/nexde_dw` 的 `accessLevel` 和 `canPush`；`canPush=false` 时不得创建分支 / MR，必须让用户或 repo owner 先授予 Developer 权限。
- 仓库启用了小写 ref 检查；分支名必须全小写。
- 该 NexDE 项目 `allowedReleaseBranches` 只包含 `main`。因此 G3 只能创建开发分支和 MR；发布候选动作默认应写成“MR 合入 main 后从 main / 合入结果发布”。除非 NexDE 平台对当前 MR 明确返回可发布，否则不得把未合入开发分支当作生产发布分支。
- 本地 `nexde deploy` 需要 `NEXDE_TOKEN` 或等价发布凭证；缺失时发布交接必须标为 `NEEDS_HUMAN`。

### 1. 识别项目和仓库

优先使用只读命令确认项目，而不是依赖截图或聊天记忆：

```bash
bytedcli nexde project list
bytedcli codebase repo get -R <namespace>/<repo>
bytedcli codebase repo member get -R <namespace>/<repo>
bytedcli codebase repo branch list -R <namespace>/<repo> --page-size 20
```

必须记录：

- NexDE project id / name / owner。
- `repositoryUrl`、Codebase `repo id`、默认分支。
- `projectMappings` 中的 region、project id、project name、tenant、namespace。
- 当前用户权限，尤其是 `canPush`。

若只能从 `nexde project list` 找到仓库，记录匹配依据；若找不到唯一项目或仓库，返回 `NEEDS_HUMAN`。

如果用户要求“新建 NexDE / GitOps 项目”但 CLI 只能创建 Codebase 仓库，G3 必须区分两件事：Codebase 仓库创建成功不等于 NexDE 项目绑定完成。仓库可以先初始化并推送 `main`，但 NexDE project creation / repository binding / region mapping 若没有可用 CLI 或 API 证据，必须在 `code-diff.md` 里标成 `NEEDS_HUMAN`，并给出需要用户在平台 UI 补齐的入口和字段。

### 2. 读取项目结构

对 NexDE GitOps 仓库，优先检查这些路径：

```bash
bytedcli codebase repo directory list -R <namespace>/<repo> --path . --revision <default_branch> --page-size 100
bytedcli codebase repo directory list -R <namespace>/<repo> --path src --revision <default_branch> --page-size 100
bytedcli codebase repo directory list -R <namespace>/<repo> --path src/code --revision <default_branch> --page-size 100
bytedcli codebase repo directory list -R <namespace>/<repo> --path src/config --revision <default_branch> --page-size 100
bytedcli codebase pipeline list -R <namespace>/<repo> --branch <default_branch>
```

常见 NexDE 数据仓库结构：

- `specs/<meego_id>/req_spec.md`、`design_spec.md`、`impl_spec.md`、`verif_spec.md`：需求、设计、实现、验证规格。
- `src/code/sql/<layer_or_owner>/<table>_<Region>.sql`：DML / Spark SQL。
- `src/code/ddl/<db>/<table>_<Region>.ddl.sql`：Hive DDL。
- `src/config/table/<db>/<table>_<Region>.table.yml`：Coral / table 配置。
- `src/config/task/<layer_or_owner>/<table>_<Region>.task.yml`：Dorado / Oceanus task 配置。
- `.codebase/pipelines/*.yaml`：MR gate 或发布 / 同步 pipeline。

不得根据示例项目硬编码路径；必须以目标仓库真实目录为准。

### 3. 开发表变更

开发表时，G3 需要从 G2 抽出表名、region、owner、SLA、上游、字段列表、分区、主键或唯一粒度，然后按目标仓库已有风格生成或修改：

- DDL：`CREATE TABLE` 是 schema source of truth；新增列要有类型、comment、分区影响说明。
- SQL：字段表达式、聚合粒度、Join、Filter、Union 列序必须能回溯到 G2。
- Table config：`kind`、`tenant`、`namespace`、`region`、`database`、`tableName`、owner、business tag、storage、TTL、field config、`ddlPath` 必须闭合。
- Task config：`kind`、`projectName`、`taskName`、owner、`exec.codePath`、schedule、queue、dependencies、input/output params 必须闭合。
- Test：若目标仓库约定 `test/<meego_id>/`，按 `verif_spec.md` 生成可复用测试 SQL / DDL，不把测试输出写入生产表。

跨 region 时必须判断是否可 `coalesce`：如果 SQL 逻辑和 schema 完全一致，仅 region / zone 字面值不同，优先单一 coalesced task；如果上游、权限、队列或逻辑不同，才拆 region 文件，并写明原因。

### 4. 本地 diff 与线上 MR diff

本地开发时至少执行：

```bash
git status --short
git diff --stat <base>...HEAD
git diff --name-status <base>...HEAD
git diff -- <changed_file>
```

已有 MR 时必须使用线上 diff 重新读取，不依赖本地缓存：

```bash
bytedcli codebase mr get -R <namespace>/<repo> --mr-id <mr_id> --work-items
bytedcli codebase mr files -R <namespace>/<repo> --mr-id <mr_id>
bytedcli codebase mr diff -R <namespace>/<repo> --mr-id <mr_id> --context 5 --max-patch-bytes 60000
bytedcli codebase mr status -R <namespace>/<repo> --mr-id <mr_id>
bytedcli codebase checks mr -R <namespace>/<repo> --mr-id <mr_id>
```

如果 patch 被截断或 `TooLarge=true`，必须按文件补读：

```bash
bytedcli codebase mr diff -R <namespace>/<repo> --mr-id <mr_id> --file <path> --context 5 --max-patch-bytes 120000
bytedcli codebase repo file <path> -R <namespace>/<repo> --revision <source_commit_or_branch>
```

`code-diff.md` 中必须记录 diff 的读取时间、MR id、MR URL、source / target branch、source / target / base commit、文件列表和关键片段摘要。

### 5. 提交和 MR

只有用户明确要求“创建分支 / 提交 / 推送 / 建 MR”时，G3 才能执行写操作。执行前必须输出即将运行的目标仓库、分支名、文件列表和命令摘要；若用户授权已经在当前消息中清楚给出，可以直接执行。

分支规则：

```text
<english_requirement_slug>-<attempt_number>
```

示例：`search-intent-dimension-1`。`english_requirement_slug` 来自当前需求英文名，必须小写、用 `-` 分隔、只保留字母数字和短横线；`attempt_number` 从 `1` 开始。同一需求后续小改优先复用当前分支追加 commit；只有并行方案、推倒重来、目标分支不同或用户明确要求时，才创建 `-2`、`-3` 等新分支。

可用命令：

```bash
git checkout -b <english_requirement_slug>-<attempt_number> origin/<default_branch>
git add <changed_files>
git commit -m "[codex/<model>] <short description>"
git push origin <english_requirement_slug>-<attempt_number>
bytedcli codebase mr create -R <namespace>/<repo> --head <english_requirement_slug>-<attempt_number> --base <default_branch> --title "<title>" --body "<summary>" --push
```

如果仓库要求 Meego / Work Item，创建 MR 时必须带 `--meego <url_or_id>` 或在 `code-diff.md` 标为 `BLOCK` / `NEEDS_HUMAN`。

### 6. 发布交接

G3 不直接发布，但必须给 G6 留下“一键发布”候选动作。候选动作只能来自目标仓库真实 pipeline / MR 状态，不得编造。

可记录的发布动作类型：

- `MR_MERGE`：`bytedcli codebase mr merge -R <namespace>/<repo> --mr-id <mr_id> ...`
- `MERGE_QUEUE`：`bytedcli codebase mr queue enqueue -R <namespace>/<repo> --mr-id <mr_id> ...`
- `PIPELINE_RUN`：`bytedcli codebase pipeline run -R <namespace>/<repo> --branch <branch> --pipeline <pipeline_name> --file <pipeline_yaml> [--inputs <json>]`

写入 `code-diff.md` 时必须把这些动作标成 `PENDING_G6_CONFIRMATION`，并列出阻塞条件：G4 测试、MR review、CI、schema / external action、回滚和监控。只有 G6 通过并且用户在当前消息明确确认执行，才允许实际 merge 或触发发布 pipeline。

如果用户要求“像 NexDE 一样一键发布”，但当前只具备 MR 能力，G3 必须输出：

```yaml
release_execution_status: NEEDS_HUMAN
known_missing:
  - NEXDE_TOKEN_or_equivalent_release_credential
  - verified_nexde_project_binding_and_mapping
  - verified_release_pipeline_or_platform_publish_entry
handoff_to_g6:
  - reread_mr_status_and_checks
  - confirm_work_item_review_schema_monitoring_rollback
  - ask_user_for_explicit_publish_or_merge_confirmation
```

不要把 diff-only 仓库或 Draft MR 当成生产发布动作。用于 diff 检视的 `search_diff_show` 工作区（当前物理仓库 `ad/search_nexde`）只提供线上 diff 审查，不代表 NexDE 生产发布。

## 最小检查集

| 检查项 | 通过条件 |
|---|---|
| 范围一致 | 所有变更都能追溯到 G2，新增范围已回到 G2 或获得明确确认。 |
| 资产闭包 | 每个改动资产都有代码 / SQL / DDL / Task / Schema / Sync 的处理结论。 |
| 字段闭包 | 字段名、类型、comment、列序、分区影响与 Tech Design 一致。 |
| SQL 闭包 | SELECT、GROUP BY、Join、Filter、Union、NULL 策略与方案一致。 |
| NexDE 闭包 | 项目映射、仓库、region、tenant、namespace、branch、MR、pipeline 入口均有真实证据。 |
| 线上 diff | 若已有 MR，已用 Codebase 重新读取 files / diff / status / checks，并处理截断 patch。 |
| 发布输入 | G4 测试所需样例日期、测试 SQL、目标分区或 CI 检查入口明确。 |
| 发布交接 | 若用户期望一键发布，已列出 G6 可执行的 MR merge / pipeline run 候选命令和前置条件。 |
| 风险记录 | 未执行或无法本地证明的检查记录为 G4/G6 residual risk。 |

## 输出口径

被 workflow 调用时，返回阶段状态建议：

- `PASS`：开发改动已按 Tech Design 完成，diff 和发布交接输入已记录，且没有阻塞下一步测试的问题。
- `WARN`：开发已完成但存在非阻塞 caveat，需要在 G4 测试报告中继续跟踪。
- `NEEDS_HUMAN`：开发范围、变更位置、代码 owner 或执行授权不明确。
- `BLOCK`：缺少可执行方案、目标资产不可写、关键依赖缺失或继续开发会误导。

## 边界

- 默认不执行线上写操作；创建分支、提交、推送、创建 MR 必须有用户当前明确授权。
- 不 merge、不触发生产发布 pipeline、不创建回溯、不发布生产变更。
- 需要代码审查时，返回 helper request 给 `workflow-development-agent` 调度 `ncmd-dw-code-review`。
- 不把本地 diff 当作生产真相；涉及 Dorado / NexDE / Oceanus 映射时必须记录证据来源和查询时间。
