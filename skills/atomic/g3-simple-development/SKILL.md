---
name: g3-simple-development
description: "G3 开发实现阶段 Skill：用于 workflow-agent-development 在 G2 Tech Design 通过后承接开发改动，支持 non_dexde_development 非 NexDE 开发 + diff-show 审查，以及 nexde_development NexDE 平台开发 + MR diff / 受控 merge / 手动发布交接，并产出 code-diff.md。"
packageType: data-dev
---

# G3 Simple Development

`g3-simple-development` 是 `workflow-agent-development` 的 G3 开发实现阶段 atomic skill。它负责把已经通过人工审计的 G1/G2 方案落到可审查的开发变更记录中，并确认实现没有偏离 Tech Design。进入 G3 前必须先确定本次开发实现模式：`non_dexde_development`（non-dexde / 非 NexDE 开发）或 `nexde_development`。

- `non_dexde_development`：在当前工作区、本地候选 SQL/DDL/配置、或非 NexDE 平台开发入口中完成开发记录；需要用户审查差异时，必须通过 `diff-show` 生成线上 diff 链接，而不是创建生产 MR 或发布。
- `nexde_development`：通过真实 NexDE 绑定的 Codebase GitOps 仓库开发；G3 负责分支、commit、MR、线上 MR diff、merge 前用户 check、受控 MR merge，以及 NexDE 手动发布输入交接。

G3 可以协助用户整理、检查、修改 non-dexde 候选代码或 SQL，并可在用户明确授权后创建分支、提交、推送或创建 MR。G3 默认不 merge、不触发生产发布 pipeline、不执行生产回溯、破坏性 DDL、权限变更或线上配置写入；MR merge 必须在 G3 的 `pre_merge_user_check` / `merge_execution` 阶段完成受控 gate：先返回 MR 链接、线上 diff 链接、CI / review / Work Item / schema / 回滚摘要让用户 check；只有用户在当前消息明确说出“确认 merge / 确认合并”后，才允许重新读取状态并执行 merge 或 merge queue。NexDE 平台上的“新发布 / publish 对比 / 最终发布”必须由用户手动执行，agent 只返回入口链接、版本号和操作提示。

## G3 硬性最新代码基线

G3 的任何开发实现都必须先拉取线上最新代码 / 配置 / DDL / 平台快照，再基于该最新 baseline 做改动；不得只依赖历史聊天、旧本地片段、上一次 G3 产物或过期缓存直接开发。

- 对 Dorado / DataLeap 任务：必须用只读接口拉取最新任务代码，并记录 task id、region、读取时间和代码快照路径。
- 对 Hive / Coral 表：必须用只读接口拉取最新 DDL / schema，并记录 db、table、region、读取时间和快照路径。
- 对 Aeolus / DataHub / Dataset / Dashboard 配置：若本轮涉及配置开发，必须优先读取当前线上字段 / 指标 / 配置快照；确实无法读取时，在 `code-diff.md` 中标为 `WARN` 或 `NEEDS_HUMAN`，不能把缺失配置伪装成已实现。
- 对 Codebase / NexDE 仓库：必须从目标默认分支或已指定分支 fetch 最新 revision 后再改；已有 MR 也要重新读取线上 files / diff / status / checks。
- `non_dexde_development` 也必须执行该基线步骤：候选代码应由线上最新 baseline 派生，并把 before/after 快照作为 `diff-show` 输入。
- `code-diff.md` 必须记录每个开发对象的 latest-baseline 来源、拉取命令 / 读取方式、读取时间、快照路径、after 产物路径，以及是否存在无法线上验证的残余风险。

如果用户选择 `nexde_development`，G3 不能只停留在 non-dexde 代码和 diff：必须把变更落到可访问的线上 Codebase 分支或已有 MR，并记录线上 diff / MR 链接供用户 check。只有用户选择 `non_dexde_development` 时，才走非 NexDE 开发 + `diff-show` 审查路径。

## G3 P0：开发实现方式

进入 G3 前必须先确认 `development_delivery_mode`，这是 G3 的 P0 决策。无论是被 workflow 调用，还是用户直接调用 `g3-simple-development`，只要当前上下文没有明确给出开发方式，都必须阻塞，不得直接开发、不得猜测默认路径。

## G3 Execution Modes

G3 has two execution modes. Use one skill and one `code-diff.md` contract; do not mix the two modes in one G3 run unless the user explicitly changes mode and the workflow重新记录 P0。

| Mode | Trigger | Development carrier | Diff / review | Publish boundary |
|---|---|---|---|---|
| `non_dexde_development` | 用户选择“non-dexde / 非 NexDE 开发”，或只需要本地 SQL/DDL/配置/平台外草稿开发。 | 当前项目工作区、需求目录中的代码/SQL/DDL/配置，或用户提供的本地/平台快照。 | 调用 `diff-show` 生成线上 diff 审查链接；不创建生产 MR。 | 不执行线上发布；只返回 non-dexde 变更、diff-show 链接、测试输入和后续人工动作。 |
| `nexde_development` | 用户选择“通过 NexDE 开发”，或需要真实 NexDE 绑定仓库、Codebase MR、merge 和 NexDE 发布交接。 | NexDE 绑定的 Codebase GitOps 仓库。 | 使用 Codebase MR files / diff / status / checks 作为线上审查链接。 | 只能在用户明确确认后受控 merge；NexDE 最终发布由用户手动执行。 |

Mode selection rules:

- 缺失或冲突时必须阻塞询问：`本次 G3 选择 non-dexde 开发，还是需要通过 NexDE 开发？`
- 用户回答“non-dexde / 本地开发 / local / 不走 NexDE / 只看 diff / 先本地改”时，记录 `development_delivery_mode=non_dexde_development`。
- 用户回答“NexDE / 线上 Git / Codebase MR / 需要合入后发布 / 走平台发布”时，记录 `development_delivery_mode=nexde_development`。
- 如果用户同时提到两种方式，或资产既能本地处理又能通过 NexDE 开发，必须让用户选择一种作为本次 G3 主路径；另一种只能作为辅助证据或后续动作，不能混用导致发布边界不清。

调用形态：

- Workflow 调用：缺失或冲突时返回 `workflow_input_request` 给 `workflow-agent-development`，由 workflow 记录 G3 P0 并调用 `grilling` 统一询问用户。
- 直接调用：缺失或冲突时在当前对话直接询问用户并停止，问题固定为：`本次 G3 选择 non-dexde 开发，还是需要通过 NexDE 开发？`

Workflow 返回格式：

```text
workflow_input_request:
  from: g3-simple-development
  needed_input: development_delivery_mode
  reason: G3 必须先确定开发实现方式，否则会选错开发入口、diff 载体和发布边界。
  expected_artifact: 用户选择 non_dexde_development 或 nexde_development
  question_payload:
    - slot: development_delivery_mode
      question: 本次 G3 选择 non-dexde 开发，还是需要通过 NexDE 开发？
  blocks_development: true
```

## 当前 NexDE 能力状态

截至 2026-08-26，当前已验证能力边界如下，后续执行 G3 时必须如实写入 `code-diff.md`：

- `CAN_CREATE_ONLINE_MR`：当前账号可以在已授权 Codebase / NexDE GitOps 仓库创建分支、提交、推送和 MR；这只代表代码审查链路可用。
- `CAN_INSPECT_ONLINE_DIFF`：可以通过 Codebase MR files / diff / status / checks 读取线上 diff，作为用户 check 和 G4 输入。
- `CAN_HANDOFF_NEXDE_MANUAL_RELEASE`：当 MR 合入 `main` 后，G3 必须返回 NexDE release center 链接、publish compare 链接和可复制版本号，帮助用户在平台上手动完成“新发布 -> 搜索版本号 -> 对比 -> 发布”。
- `CANNOT_CLICK_NEXDE_FINAL_PUBLISH`：agent 不执行 NexDE 平台最终发布按钮，不绕过用户在发布中心的人工对比和确认。
- 已知边界必须逐项记录：
  - 目标仓库必须已绑定真实 NexDE project，并能读到 `tenant`、`namespace`、region `project_id/project_name`、`allowedReleaseBranches`；只创建 Codebase 仓库不等于 NexDE 可发布。
  - 发布交接必须来自真实可读的 MR、合入结果、release / publish 页面入口；找不到入口时不得编造发布链接或版本号。
  - 若项目只允许从 `main` 发布，开发分支 MR 只能作为审查输入；用户手动 NexDE 发布应基于 MR 合入 `main` 后的平台生成版本。
  - Work Item / Meego、reviewer、必需 CI、Schema / external action、回滚和监控未闭合前不得进入 MR merge。

G3 的职责是把上述边界变成可由用户 check 的合并前阻断项、受控 merge 结果和用户可执行的 NexDE 手动发布指引，而不是替用户点击最终发布。

## 触发条件

- 用户明确调用 `g3-simple-development`。
- `workflow-agent-development` 在 `g2-tech-design` 通过后进入 G3 开发阶段。

## 输入要求

- `requirement/<需求名>/state.json` 中 G1、G2 已经为 `PASS` 或 `WARN`。
- 已有 `demand-analysis-checklist.md`。
- 已有 G2 Tech Design 工作文档，且其中记录了线上 Tech Design 链接、开发范围、目标资产、验证计划和人工 review 结论。
- 如果存在候选代码、SQL、DDL、non-dexde / 平台配置快照、NexDE 项目路径、Codebase 仓库链接或 CR/MR 链接，必须作为证据读取。
- 本轮涉及的线上开发对象必须先完成 latest-baseline 读取；如果无法读取线上最新代码 / DDL / 配置，必须在开发前阻塞或把该对象标成 `WARN`，不得继续产出看似完整的实现。
- 如果用户给的是 NexDE 项目链接或 Codebase 仓库链接，必须先解析项目、仓库、默认分支、当前用户权限、项目映射 region / tenant / namespace，再决定开发入口。
- 必须有 `development_delivery_mode`：`non_dexde_development` 或 `nexde_development`。缺失或冲突时按调用形态阻塞：workflow 调用返回 `workflow_input_request`；直接调用则在当前对话询问用户并停止。

## 输出文件

固定输出：

```text
requirement/<需求名>/code-diff.md
```

如果文件不存在，使用 G3 本 skill 模板 `skills/atomic/g3-simple-development/references/code-diff.md` 初始化。G3 完成前必须在该文件记录：

- 输入范围：G1 checklist、G2 工作文档、线上 Tech Design、用户开发授权。
- 本次生成的候选 SQL/DDL、diff、测试 SQL、审查备注、发布计划等开发过程产物；默认都放在当前 `requirement/<需求名>/` 目录内。只有用户当前消息明确要求 `import` 时，才把外部材料导入 `raw/`；没有 `ingest` 时不得写 `wiki/` 或 `WIKI-LOG.md`。
- latest-baseline 证据：线上最新代码 / DDL / 配置的来源、读取时间、快照路径和 after 产物路径。
- non-dexde 开发产物、diff-show 输入，或 NexDE 仓库、分支、commit、CR/MR 草稿来源。
- `nexde_development` 模式需记录 NexDE 项目、Codebase 仓库、默认分支、目标开发分支、MR、CI / pipeline 入口和权限结论。
- G3 开发实现方式：`non_dexde_development` 或 `nexde_development`，以及选择依据和用户确认来源。
- 变更文件列表和每个文件对应的 Tech Design 章节。
- 每个资产的 SQL / DDL / Task / Schema / Sync 闭包。
- 范围检查：是否只实现 G2 审过的内容，是否有新增未审查范围。
- 线上 diff 检视：`non_dexde_development` 使用 diff-show 链接；`nexde_development` 使用 Codebase MR diff 读取到的文件级和片段级证据。
- 发布交接：
  - `non_dexde_development`：non-dexde 开发产物、diff-show 链接、测试输入、人工后续动作；不创建生产 MR，不发布。
  - `nexde_development`：G3 所需的 MR merge / merge queue 候选命令、前置条件、需要用户确认的合并动作；MR 合入后返回 NexDE release center、publish compare 页面和可复制版本号。
- helper 审查：需要时请求 `ncmd-dw-code-review`，并把结果写回。
- 阻塞项、非阻塞风险和下一步测试输入。

`code-diff.md` frontmatter 中 `artifact_status` 只能在实现范围闭合后改为 `READY`。

## 执行步骤

1. 读取 `state.json`，确认 G1/G2 已通过或 WARN 可接受；否则返回 `BLOCK` 或 `NEEDS_HUMAN`。
2. 读取 G1 checklist、G2 工作文档和线上 Tech Design 链接，抽取开发范围和不可越界项。
3. 确认 `development_delivery_mode`。若缺失或冲突，立即阻塞：workflow 调用返回 `workflow_input_request`；直接调用询问 `本次 G3 选择 non-dexde 开发，还是需要通过 NexDE 开发？`
4. 拉取线上最新 baseline：按目标资产读取最新 Dorado 任务代码、Hive/Coral DDL、Aeolus / Dashboard 配置或 Codebase 分支，并保存快照；无法读取的对象必须在 `code-diff.md` 标注阻塞或 WARN。
5. 发现并读取候选开发证据：non-dexde diff、SQL、DDL、任务配置、non-dexde / 平台快照、NexDE 映射、Codebase 仓库、CR/MR 草稿。
6. 将每个变更映射到 G2 的资产块；无法映射的改动标为 `out_of_scope`，不得直接放行。
7. 核对 SQL、DDL、Task、Schema、同步动作和发布资源是否互相一致。
8. 若是 `non_dexde_development`，执行 “non-dexde 开发 + diff-show 审查流”，before 必须来自本轮最新 baseline，after 必须由该 baseline 派生。
9. 若是 `nexde_development`，执行 “NexDE 平台开发流”，开发分支必须从最新远端目标分支创建或 rebase。
10. 如需专门数仓规范审查，返回 helper request 给 `workflow-agent-development` 调度 `ncmd-dw-code-review`，不要在 atomic skill 内直接调用。
11. 更新 `code-diff.md`，给出 G3 状态建议。

## NexDE 平台开发流

当 `development_delivery_mode=nexde_development`，或用户提供 NexDE 项目链接、Codebase 仓库链接，或说“用 NexDE / 线上 git / 看 diff / 发布”且已经选择 NexDE 开发时，按以下顺序处理。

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
- 该 NexDE 项目 `allowedReleaseBranches` 只包含 `main`。因此 G3 只能创建开发分支和 MR；用户在 NexDE 平台手动发布前，通常需要先由 G3 在用户明确确认后合并 MR 到 `main`。
- NexDE 平台手动发布入口固定记录为：
  - Release center：`https://dataleap-nexde.tiktok-row.net/release?project=9`
  - Publish compare：`https://dataleap-nexde.tiktok-row.net/publish?project=9`
- 如果平台或用户提供发布版本号，例如 `ttmp_6795137227_lizhuorui`，必须记录为 `nexde_release_version`，并在最终回复中单独给出可复制版本号。若 MR 尚未合入或版本号尚未生成，必须写成 `version_pending_after_merge`，不得编造。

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

### 4. non-dexde diff 与线上 MR diff

non-dexde 开发时至少执行：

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

### 6. 合并前用户 Check 与 NexDE 手动发布交接

G3 不默认 merge，也不点击 NexDE 最终发布按钮，但必须在 merge 前设置用户阻断项：先返回 MR 链接、线上 diff 链接、文件变更摘要、CI / checks、reviewer / Work Item、schema / external action、回滚和监控摘要，让用户 check。候选动作只能来自目标仓库真实 MR 状态，不得编造。

可记录的发布动作类型：

- `MR_MERGE`：`bytedcli codebase mr merge -R <namespace>/<repo> --mr-id <mr_id> ...`
- `MERGE_QUEUE`：`bytedcli codebase mr queue enqueue -R <namespace>/<repo> --mr-id <mr_id> ...`

写入 `code-diff.md` 时必须把这些动作标成 `PENDING_USER_MERGE_CONFIRMATION`，并列出阻塞条件：G4 测试、MR review、CI、schema / external action、回滚和监控。只有用户在当前消息明确确认执行，且 G3 重新读取 MR status / checks / diff 后仍闭合，才允许实际 merge 或进入 merge queue。

MR 合入后，G3 的最终回复必须给用户返回：

```text
NexDE 新发布入口：https://dataleap-nexde.tiktok-row.net/release?project=9
NexDE 发布对比入口：https://dataleap-nexde.tiktok-row.net/publish?project=9
发布版本号：<nexde_release_version 或 version_pending_after_merge>
用户操作：点击“新发布”后，在 publish 页面搜索上述版本号，对比无误后由用户手动发布。
```

如果 MR 尚未合入或平台尚未生成版本号，必须告诉用户先完成 G3 merge，再到 release center 生成或查找版本号；不得把 MR id、commit hash 或本地分支名冒充 NexDE 发布版本号。

如果用户要求“像 NexDE 一样一键发布”，G3 必须解释为“agent 准备并可在用户明确授权后合并 MR；NexDE 最终发布由用户在平台手动执行”，并输出：

```yaml
release_execution_status: HUMAN_NEXDE_PLATFORM_REQUIRED
nexde_release_center: https://dataleap-nexde.tiktok-row.net/release?project=9
nexde_publish_compare: https://dataleap-nexde.tiktok-row.net/publish?project=9
nexde_release_version: <version_or_version_pending_after_merge>
merge_gate_in_g3:
  - reread_mr_status_and_checks
  - confirm_work_item_review_schema_monitoring_rollback
  - ask_user_for_explicit_merge_confirmation
handoff_to_user_after_merge:
  - click_new_release_in_nexde_release_center
  - search_release_version_in_publish_compare
  - compare_and_publish_manually
```

不要把 diff-only 仓库或 Draft MR 当成生产发布动作。用于 diff 检视的 `search_nexde` 工作区（仓库 `ad/search_nexde`）只提供线上 diff 审查，不代表 NexDE 生产发布。

## Non-dexde Development + diff-show 审查流

当 `development_delivery_mode=non_dexde_development` 时，G3 不要求 NexDE GitOps 仓库作为主路径，也不创建生产 MR。G3 负责在当前需求工作区完成 non-dexde 开发产物记录，并通过 `diff-show` 生成线上 diff 审查链接供用户点击检查。

### 1. 识别 non-dexde 开发对象

必须从 G2 或平台只读证据中确认：

- 本次要生成或修改的 SQL、DDL、配置、说明文档或平台快照。
- 对应的目标资产、owner、region、调度周期、输入输出表。
- 开发前 baseline 内容必须来自本轮拉取的线上最新代码 / DDL / 配置快照；开发后候选内容必须由该 baseline 派生，二者必须能作为 `diff-show` 输入。
- 如果用户提供外部平台链接，只作为 non-dexde 模式的证据或后续人工操作入口记录；不把它当成 G3 的发布模式。

### 2. 开发与展示

如果用户授权 non-dexde 开发，G3 可在当前需求工作区生成或修改候选 SQL / DDL / 配置 / 测试输入。所有新开发产物默认放在当前 `requirement/<需求名>/` 目录，只有用户明确要求 `import` 时才写入 `raw/`。

完成后必须返回：

- non-dexde 开发产物路径。
- 变更摘要和影响资产。
- `diff-show` 线上审查链接。
- 后续如果要进入真实平台开发 / 发布，需要用户选择 `nexde_development` 或提供对应平台人工操作入口。

### 3. diff-show

`non_dexde_development` 路径必须调用 `diff-show` 展示开发前后差异：

- Workflow 调用时：G3 返回 helper request 给 `workflow-agent-development` 调度 `diff-show`，用开发前快照和开发后快照生成线上 diff 链接。
- 直接调用时：如果可直接使用 `diff-show`，生成线上审查链接；如果缺少开发前或开发后文本，先询问用户补齐对应输入。
- `code-diff.md` 必须记录 `diff_show=required_for_non_dexde_development`、diff-show 输入来源、线上 diff 链接和用户 check 状态。

### 4. 发布边界

`non_dexde_development` 不执行生产发布、生产回溯、任务启停、权限变更、线上配置写入或真实 MR merge。它只交付 non-dexde 开发产物、线上 diff-show 审查链接、测试输入和后续人工操作建议。如果用户后续要求通过 NexDE 发布，必须重新确认或切换到 `nexde_development`。

## 最小检查集

| 检查项 | 通过条件 |
|---|---|
| 范围一致 | 所有变更都能追溯到 G2，新增范围已回到 G2 或获得明确确认。 |
| 最新基线 | 已按目标资产拉取线上最新代码 / DDL / 配置 baseline，并记录来源、时间和快照路径；无法读取的对象有明确 WARN / BLOCK。 |
| 资产闭包 | 每个改动资产都有代码 / SQL / DDL / Task / Schema / Sync 的处理结论。 |
| 字段闭包 | 字段名、类型、comment、列序、分区影响与 Tech Design 一致。 |
| SQL 闭包 | SELECT、GROUP BY、Join、Filter、Union、NULL 策略与方案一致。 |
| NexDE 闭包 | `nexde_development` 模式下，项目映射、仓库、region、tenant、namespace、branch、MR、pipeline 入口均有真实证据。 |
| 线上 diff | `non_dexde_development` 已生成 diff-show 链接；`nexde_development` 已用 Codebase 重新读取 files / diff / status / checks，并处理截断 patch。 |
| 发布输入 | G4 测试所需样例日期、测试 SQL、目标分区或 CI 检查入口明确。 |
| 发布交接 | NexDE 路径已列出 G3 可执行的 MR merge / merge queue 候选命令、NexDE release / publish 入口和版本号状态；non-dexde 路径已列出开发产物、diff-show 链接和后续人工动作。 |
| 风险记录 | 未执行或无法本地证明的检查记录为 G4/G5 residual risk 或 G3 merge 前阻断项。 |

## 输出口径

被 workflow 调用时，返回阶段状态建议：

- `PASS`：开发改动已按 Tech Design 完成，diff 和发布交接输入已记录，且没有阻塞下一步测试的问题。
- `WARN`：开发已完成但存在非阻塞 caveat，需要在 G4 测试报告中继续跟踪。
- `NEEDS_HUMAN`：开发实现方式、开发范围、变更位置、代码 owner、diff 展示选择或执行授权不明确。
- `BLOCK`：缺少可执行方案、目标资产不可写、关键依赖缺失或继续开发会误导。

## 边界

- 默认不执行线上写操作；创建分支、提交、推送、创建 MR 或修改任何线上平台任务必须有用户当前明确授权，且不得混淆为 `non_dexde_development`。
- 不默认 merge、不点击 NexDE 最终发布、不创建回溯、不发布生产变更。MR merge 只能由 G3 在用户当前明确确认且重新核验通过后执行；NexDE 最终发布始终由用户在平台手动执行。
- 需要代码审查时，返回 helper request 给 `workflow-agent-development` 调度 `ncmd-dw-code-review`。
- 不把 non-dexde diff 当作生产真相；涉及 NexDE 或其他外部平台映射时必须记录证据来源和查询时间。
