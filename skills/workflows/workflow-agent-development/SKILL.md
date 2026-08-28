---
name: workflow-agent-development
description: "中文端到端数据开发总调度器：围绕 requirement/<需求名>/ 维护状态、动态规划 G0-G5 或其他 atomic skill 节点，统一处理 P0 阻塞、子 agent 调度、开发、测试、发布交接和回溯审计。"
packageType: data-dev
---

# workflow-agent-development

`workflow-agent-development` 是端到端数据开发总调度器。它不替代任何 atomic skill，而是负责读需求、维护状态、动态规划、调度 atomic skill、收集中间产物，并在 P0 阻塞时统一停下来问用户。

常用主线通常是 `G0 -> G1 -> G2 -> G3 -> G4 -> G5`，但这不是硬编码流水线。真实执行顺序必须由 `plan.steps[]` 决定：可以先 G4 做基线测试再 G3 开发，可以 G3/G4 多轮交替，也可以插入任意相关 atomic skill 做字段查询、血缘图、diff 展示、代码审查或评估记录。

## G0 / P0 问题清单

G0 是所有开发需求的入口。进入任何实质性分析、写文档、开发、测试或线上动作前，workflow 必须先判断是否存在 P0 缺口。P0 的定义是：不问清楚就会让下一步无效、不安全、误导、写错线上文档、越权写入、选错业务范围或选错开发资产的问题。

### G0 必查项

| Slot | 需要确认什么 | 什么时候阻塞 |
|---|---|---|
| `requirement_name` | 中文需求名，用作 `requirement/<需求名>/` 目录 | 不能确定唯一需求名时阻塞 |
| `prd_or_source` | PRD、用户原始描述、链接或可读材料 | 没有可执行需求输入时阻塞 |
| `business_scope` | 唯一业务方向，例如 `search` | 业务方向会影响 wiki / playbook / 表资产选择且无法推断时阻塞 |
| `desired_terminal_state` | 本轮目标到哪里：只做 G1、写 G2、开发到 G3、测试到 G4、发布交接 / 回溯到 G5 | 用户目标含糊且继续会多做或少做时阻塞 |
| `per_step_subagent_dispatch` | 每个 gate / helper 节点启动前，是否拉起新的子 agent / 新 Codex 任务，或复用已有绑定 | 即将启动新逻辑节点且没有本节点可复用绑定，也没有用户对该节点的明确分发选择时阻塞 |
| `development_delivery_mode` | 如果进入 G3，选择 `non_dexde_development` 还是 `nexde_development` | 需求涉及开发、diff、MR、发布、NexDE、线上 Git 时阻塞 |
| `release_platform` | 是否存在受控发布平台；若无则写 `not_applicable` | 用户期待上线 / 发布但平台不明时阻塞 |
| `online_git_or_nexde` | NexDE / Codebase 项目、仓库、默认分支、权限、reviewer、owner、risk、region / tenant / namespace / project mapping | 选择 `nexde_development` 但信息缺失或权限不足时阻塞 |
| `online_tech_design_target` | 如果进入 G2，线上 Tech Design 文档链接或创建位置、写入授权、作者 | G2 需要正式写线上文档但输入不全时阻塞 |
| `test_or_shadow_table` | 如果 G4 需要建影子 / 测试表，目标库、表名、DDL、风神入口和人工建表确认 | 测试依赖 DDL，但用户尚未手动建表时阻塞 |
| `production_action_approval` | merge、发布、回溯、重跑、权限、生产 DDL/DML 等线上动作的当前轮明确授权 | 任何生产写动作前必阻塞，直到用户明确确认 |

### P0 提问方式

每次需要停下来问用户时，必须执行同一套动作：

1. 把本轮阻塞项写入或更新 `requirement/<需求名>/p0-questions.md`。
2. 将所有 `missing` / `conflict` / 需要人工确认的 slot 合并成一个 `grilling_input`。
3. 调用 `grilling`，使用它的 Markdown checklist 格式提问。
4. `grilling` 问完后停止，不继续执行下游节点。
5. 用户回答后，先更新 `p0-questions.md` 的 `用户回答`、`关闭依据`、`下一步`，再更新 `state.json` 并继续动态规划。

P0 记录字段：

| Round | Stage / Node | Slot | Status | Source / Reason | 需要用户回答 | 为什么阻塞 | 用户回答 | 关闭依据 | 下一步 |
|---|---|---|---|---|---|---|---|---|---|

`grilling_input` 语义：

```text
grilling_input:
  next_action: <问题闭合后要进入的下一步>
  p0_round: <Rxx-Gx-phase>
  requirement_workspace: requirement/<需求名>
  p0_record_file: requirement/<需求名>/p0-questions.md
  questions:
    - slot: <slot_name>
      status: missing | conflict
      source_or_reason: <来自哪个 gate / plan step / helper / workflow_input_request>
      exact_answer_needed: <希望用户给出的具体答案形态>
      blocking_reason: <为什么不回答就不能继续>
      next_step_if_answered: <回答后 workflow 要做什么>
```

展示格式必须遵循 `grilling`：

```text
进入 <next action> 前，需要先确认这些 P0 问题；没有回答前我会先停在这里：

- **<明确问题 1>？**
  需要回答：<具体答案形态>。
  阻塞原因：<为什么不问就不能继续>。
```

禁止：用普通段落零散提问、让 atomic skill / helper / 子 agent 直接问用户、把 `NEEDS_HUMAN` / `WAITING_HUMAN` 写入 state 后继续跑下游、从沉默或“继续”推断 P0 已闭合。

## 工作区与状态

所有 durable workflow 产物放在：

```text
requirement/<需求名>/
```

目录规则：

- 一个需求一个目录；目录内直接放 `state.json`、`p0-questions.md`、`demand-analysis-checklist.md`、`开发文档-<topic-slug>-codex.md`、`code-diff.md`、`test-report.md` 等文件。
- G3/G4/G5 过程中生成的新开发产物、候选 SQL/DDL、diff、测试 SQL、发布计划、截图说明、临时审查记录等，默认都放在当前需求目录。
- 只有用户当前消息明确要求 `import` 时，才把外部材料导入 `raw/`；没有 `ingest` 指令时，不得写 `wiki/` 或 `WIKI-LOG.md`。
- 不手改 `state.json`；状态只能通过 CLI 更新。
- `state.json` 只记录当前态，不做长审计日志；长证据放对应阶段产物。

状态结构：

- `gates.Gx`：阶段汇总态，只保留每个 Gx 的最新状态、artifact、summary、next_action。
- `plan.steps[]`：真实执行计划。每个 step 必须有 `id/stage/skill/phase/depends_on/status/run_count/rerun_count/dispatch/state_effect`。
- `run_count` 是节点实际开始执行次数；`rerun_count=max(run_count-1, 0)`。
- 重排计划时，同一 `id`、同一 `stage+skill+phase` 或同一 `stage+skill` 的节点应继承计数和可复用 dispatch 绑定。
- `events` 默认空数组，仅保留最近恢复 / 分类事件，不作为追加式历史日志。

常用 CLI：

```bash
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py init '<需求名>'
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py status 'requirement/<需求名>'
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py plan 'requirement/<需求名>' --actor codex --summary '<计划摘要>' --step '<JSON step>'
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py node-next 'requirement/<需求名>'
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py node-dispatch 'requirement/<需求名>' --id P01 --actor codex --mode codex_thread --title '<需求名> - <节点名>'
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py node-result 'requirement/<需求名>' --id P01 --status PASS --actor codex --artifact '<artifact>' --summary '<结果摘要>'
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py gate 'requirement/<需求名>' --gate G1 --status PASS --reviewer codex --decision '<用户确认原意>' --decider '<用户身份>'
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py target 'requirement/<需求名>' --terminal-state CR_READY --reason '<用户目标>' --actor codex
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py validate 'requirement/<需求名>'
```

## 动态规划

workflow 必须先规划，再执行。规划不是固定模板，而是基于当前证据、用户目标、阶段产物、P0 状态、helper request 和测试结果不断更新。

规划原则：

- `gates.G0-G5` 是阶段汇总，不是强制顺序；真实顺序只看 `plan.steps[].depends_on` 和 `plan.next_step_id`。
- G0-G5 是常用主线：G0 预检，G1 需求分析，G2 Tech Design，G3 开发实现 / diff / merge check，G4 测试报告，G5 Dorado 回溯审计。
- 可以动态插入任意 atomic skill 作为计划节点，例如字段元数据查询、维度定义查询、血缘图、代码审查、diff 展示、评估记录。
- 每次用户补充信息、节点返回 `NEEDS_MAIN` / `workflow_input_request`、测试失败、G1/G2 reopen、发布后出现新风险、目标终点变化，都必须重新评估并覆盖 `plan.steps[]`。
- 一个 atomic skill 可以在计划中出现多次，用 `phase` 区分目的，例如 `baseline_before_dev`、`implementation`、`pre_release_tests`、`pre_merge_user_check`、`merge_execution`、`post_release_tests`。
- 只做检查或阻断的 step 不推进大状态，`state_effect=null`；完成真实里程碑才写 `DEMAND_ANALYSIS_READY`、`TECH_DESIGN_READY`、`DEVELOPED`、`TESTED`、`CR_READY`、`BACKFILL_READY`。
- 用户点名预跑某节点时，可以用 `--allow-waiting-prereqs` 按现有材料执行该节点，但不能把未确认的前置 gate / plan step 改成通过，不能推进 `current_state` 越过未闭合依赖。
- 每个新计划节点都必须有独立的 dispatch 决策；不要把 G0 的一次性偏好自动套用到所有 gate。可以继承用户明确说“后续所有节点都用 / 都不用子 agent”的全局选择，但仍要在每个 step 的 `dispatch` 中落具体模式。

常见计划形态：

- `G1 -> G2`：只做需求分析和线上 Tech Design。
- `G1 -> G2 -> G4/baseline_before_dev -> G3/implementation -> G4/pre_release_tests`：先测再开发。
- `G3/implementation -> G4/pre_release_tests -> G3/pre_merge_user_check -> G3/merge_execution`：开发、测试、merge 前用户 check、受控 merge。
- `G4/post_release_tests -> G5/backfill_audit`：发布后验证和回溯审计。
- `G1 -> helper/pipeline-painting -> G2`：需要血缘图证据时插入 helper。
- `G3/non_dexde_development -> helper/diff-show -> G4/pre_release_tests`：非 NexDE 开发但需要线上 diff 审查链接。

## Atomic Skill 调度

workflow 不维护人工注册清单。需要可用能力时，扫描本项目：

```text
skills/atomic/*/SKILL.md
```

调度规则：

- 根据用户目标和当前计划选择最合适的 atomic skill；只要计划认为需要，任何 atomic skill 都可以作为 step 或 helper 调用。
- `g1-*`、`g2-*`、`g3-*`、`g4-*`、`g5-*` 默认映射到对应 Gx gate；没有 Gx 前缀的 skill 作为 helper，不直接推进大状态，除非计划明确写入 `state_effect`。
- atomic skill 之间不要互相直接调用。若某个 atomic skill 需要另一个能力，返回 `helper_request` 给 workflow，由 workflow 统一规划和调度。
- 子 agent / 新 Codex 任务只是一种执行方式，不改变调度职责。每个 gate / helper 节点启动前，如果没有该节点可复用子 agent 绑定，必须先问用户是否唤起子 agent；用户选择后写入 `dispatch.mode`。
- 同一需求中同一 `stage+skill` 默认复用既有子 agent / thread；revision、scoped rerun、用户补充信息后继续在对应子 agent 中处理。只有旧绑定不可用或用户明确要求新开时才新建。
- 子节点缺证据、缺权限或需要用户决策时，必须写 `handoff_artifact` 并返回 `NEEDS_MAIN`；主 workflow 合并 P0 后调用 `grilling`。

### 每个 Gate / Step 的子 agent 询问

workflow 必须把子 agent 选择作为逐节点决策，而不是一次性隐式策略。适用范围包括 G1、G2、G3、G4、G5 和所有 helper step。

启动任一 `plan.steps[]` 前，按顺序检查：

1. 如果该 step 已有可复用 `dispatch` 绑定，默认复用，并在本轮摘要中说明复用的 thread / mode。
2. 如果用户在当前需求中明确声明“后续所有节点都拉子 agent”或“后续所有节点都不要子 agent”，可以沿用该全局选择，但仍必须把当前 step 的 `dispatch.mode` 写清楚。
3. 如果没有可复用绑定，也没有全局选择，必须通过 P0 / `grilling` 问用户：当前这个 gate / helper 是否要拉起新的子 agent，还是由主线程直接执行。
4. 用户选择新子 agent 时，调用 `node-dispatch --mode codex_thread` 并记录标题、thread 绑定和该节点输入。
5. 用户选择主线程执行时，调用 `node-dispatch --mode main`，并记录不拉子 agent 的原因。
6. 不允许在未记录 dispatch 决策的情况下启动新 gate / helper；也不允许因为上一个 gate 用了子 agent，就默认下一个 gate 也使用同一个选择。

子 agent 询问项建议合并进已有 P0 round，避免每个问题单独打断：

```text
slot: per_step_subagent_dispatch
status: missing
source_or_reason: <即将启动的 plan step，例如 G1 initial_mode>
exact_answer_needed: 当前节点是否拉起新的子 agent / 新 Codex 任务；如不拉，则由主线程执行
blocking_reason: 执行方式影响上下文隔离、产物归属和后续复用绑定
next_step_if_answered: 写入当前 step 的 dispatch.mode 后启动该节点
```

Helper request 格式：

```text
helper_request:
  from_skill: <当前 atomic skill>
  needed_skill: <要调度的 atomic skill>
  reason: <为什么需要它>
  inputs: <必要输入、链接、文件、表名、字段名>
  expected_output: <期望返回的证据或文件>
  blocking: true/false
```

## 阶段契约

### G1 需求分析

默认调用 `g1-demand-analysis-and-clarification`。

产物：

```text
requirement/<需求名>/playbook-list.json
requirement/<需求名>/demand-analysis-checklist.md
```

要求：

- 首次执行用 `initial_mode`；用户补充信息、反驳、不满意或要求调整方案时用 `revision_mode`。
- 必须先从 PRD / 用户输入抽取并稳定最终业务目标包：指标、维度、字段、筛选、目标 / 候选资产、粒度和消费面；缺字段或资产时先补证，补不到就记录为 `待确认`，PRD 中的候选技术方案只作为线索，不作为默认开发路线。
- 必须在 wiki 搜索和方案设计前，先对目标 / 候选资产读取必要 SQL / dataset model / DataPi 口径 / producer code 来补齐指标口径和字段来源；没有证据支撑的公式细节保留 `待确认`。
- 目标包和代码口径明确后，再以血缘为入口：读相关 pipeline / lineage wiki，沿完整链路向上溯源到来源表、表达式、producer SQL / dataset model / DataPi 口径；wiki 缺失时记录缺口并按只读平台证据补查或返回 helper_request。
- 必须完成 requested metric / dimension coverage 判断：现有链路是否覆盖、是否只需暴露 / 透传 / 加工、是否缺口径、是否缺来源、是否不适合复用。
- 必须结合 PRD、wiki、raw、必要 SQL / model 证据、平台只读证据和相关业务 `playbooks/index.md` / `playbooks/` 复审方案。
- 必须完成来源可信度、现有数据链路、目标资产范围、新建 vs 复用、风险确认的判断；新建表 / 新建资产 / 新数据源只能作为现有资产无法覆盖或复用不安全后的兜底路线。
- 首次生成或每次 revision 后，都先记录 G1 `NEEDS_HUMAN`，等待用户明确确认整份方案；不能因“用户回答了某个问题”自动通过。
- 只有用户明确说“方案可以 / checklist 没问题 / G1 通过 / 按此进入 G2”时，才能记录 G1 `PASS` 或 `WARN`，并必须写 `--decision` 和 `--decider`。

### G2 Tech Design

默认调用 `g2-tech-design`。

产物：

```text
requirement/<需求名>/开发文档-<topic-slug>-codex.md
```

要求：

- G2 目标是线上 Tech Design 写入 / 更新；本地文档只是过程工作文档。
- 进入 G2 前必须闭合：G1 用户确认、线上文档链接或创建位置、写入授权、作者、topic、业务范围、权威证据集合、wiki / playbook 上下文、血缘图要求。
- 如果需要血缘图、字段元数据、DataPi 证据或代码审查，由 workflow 插入对应 atomic helper。
- 记录 G2 `PASS` / `WARN` 前必须通过 `tech_design_check.py --require-online-link` 和 workflow `validate`。

### G3 开发实现

默认调用 `g3-simple-development`，也可按计划插入 `diff-show`、`ncmd-dw-code-review` 等 helper。

产物：

```text
requirement/<需求名>/code-diff.md
```

进入 G3 前必须闭合 `development_delivery_mode`：

- `non_dexde_development`：开发产物放当前需求工作区，通过 `diff-show` 生成线上 diff 审查链接；不创建生产 MR，不发布。
- `nexde_development`：通过 NexDE / Codebase GitOps 仓库开发，必须给出线上分支或 MR diff；merge 前必须停下让用户 check。

要求：

- 记录开发输入、开发模式、仓库 / 分支 / commit / MR、diff 链接、变更文件、SQL / DDL / Task / Schema / Sync 一致性、是否超出 G2。
- Search Ads / NCMD 默认优先核验 `ad/nexde_dw`：NexDE project `9 / NCMD - Data Warehouse Global`，repoId `932970`，allowed release branch `main`。
- NexDE MR merge 前必须返回 MR / diff 链接、CI / review / Work Item / schema / 回滚摘要，并记录 `PENDING_USER_MERGE_CONFIRMATION`。
- 只有用户当前消息明确确认 merge，且 G3 重新核验 MR status / checks / diff 后仍闭合，才允许 merge / merge queue。
- NexDE 最终发布按钮始终由用户在平台手动执行；workflow 只返回 release center、publish compare 链接和版本号状态。

### G4 测试报告

默认调用 `g4-test-report`。

产物：

```text
requirement/<需求名>/test-report.md
```

用途：

- `baseline_before_dev`：开发前确认现状分区、源字段、样例可用性、基线指标或测试方法。
- `pre_release_tests`：发布 / 合入 / Schema 生效前闭合测试。
- `post_release_tests`：发布后验证新字段、指标、分区、任务、看板或数据集真实表现。

要求：

- G4 可以自行执行只读 Aeolus / Hive / Coral 查询，并必须把 Query Editor / dataQuery 链接写回报告。
- 如果测试需要新建测试表 / 影子表，G4 只生成 DDL 和风神入口，不代跑 `CREATE TABLE`；必须停在 `NEEDS_HUMAN`，等待用户粘贴运行并回传链接 / task id。
- 测试至少覆盖当前变更能证明安全所需的最小集合：SQL / DDL parse、字段存在、字段覆盖、Union / 列序、粒度、Join 放大、核心指标回归、区域和残余风险。
- 环境不可用或成本过高时，写成 residual risk / 后续检查，不能写成已通过。

### G5 Dorado 回溯审计

默认调用 `g5-dorado-backfill-audit`。

用途：

- 发布后需要评估历史分区回溯 / 补数。
- 发布后测试发现实例覆盖、上游依赖、跨机房顺序或分区可读性风险。
- 用户显式要求回溯审计或补数判断。

要求：

- G5 默认只读，不创建回溯、不重跑、不终止、不置成功。
- 若涉及线上回溯执行，必须先形成最终计划并通过 P0 / `grilling` 获得用户当前轮明确确认。

## 发布与人工 Check

- workflow 不能暗中执行生产发布、回溯、权限变更、生产 DDL/DML 或线上配置写入。
- 任何生产写动作前，都必须确认当前 gate 承担该动作、P0 已闭合、线上 diff / CI / reviewer / 回滚条件已重新核验，且用户在当前消息明确授权。
- `继续`、`下一步`、`先跑一下` 不等于批准 G1/G2/G3/G4/G5 gate，也不等于授权 merge / 发布 / 回溯。
- G3 merge 前必须先给用户 MR / diff / 风险摘要并停下；用户确认后才可执行受控 merge。
- NexDE 发布最终由用户在平台手动点击；workflow 只提供链接、版本号、比较页面和操作说明。

## 边界

- 不修改 `wiki/` 或 `WIKI-LOG.md`，除非当前用户消息明确包含 `ingest` 并切换到 ingest workflow。
- 不为临时开发产物新建根目录文件夹；默认写入当前 `requirement/<需求名>/`。
- 不手改 `state.json`；只通过 CLI 更新。
- 不让 atomic skill 互调；跨 skill 调度由 workflow 统一规划。
- 不把 atomic skill 的 `PASS` 当成用户审核门自动通过；需要用户确认的 gate 必须保留 `NEEDS_HUMAN` / `WAITING_HUMAN`。

## 最终回复

每次停下或完成时只报告必要信息：

- 需求名和工作区路径。
- 当前 `current_state`、`run_status`、关键 gate / plan step 状态。
- 本轮产物路径和线上链接。
- 阻塞 P0、WARN、未解决用户决策。
- 下一步只是什么；如果有 P0，必须已经通过 `grilling` checklist 问出。
