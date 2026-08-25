---
name: workflow-development-agent
description: "中文开发需求调度器：按主流程编排注册的 atomic skills，维护 requirement/<需求名>/ 状态与产物；当前主流程覆盖 G0 预检、G1 需求分析、G2 Tech Design、G3 开发实现、G4 发布前/后测试、G6 用户发布 Check 和 G5 Dorado 回溯审计。"
packageType: data-dev
---

# Workflow Development Agent

`workflow-development-agent` 是开发需求的总调度器，不是某个单点技能的替代品。它负责读需求、维护状态、自动规划下一批必要节点、调度注册的 atomic skill、收集中间产物，并在 P0 阻塞时停下来统一问用户。

当前主流程保留本项目自己的 G0/G1/G2 语义：G1 对齐 `g1-demand-analysis-and-clarification`，G2 对齐 `g2-tech-design`。G0-G6 不是硬编码流水线，而是可被动态计划引用的阶段类型。state 结构使用 `gates/plan/events/execution_mode/current_state` 的紧凑大 JSON：`gates.Gx` 保存每个 atomic stage 的最新汇总态，`plan.steps[]` 保存 workflow agent 为当前需求生成的真实执行节点。

阶段类型：

1. `G0`：初始化需求工作区和状态。
2. `G1`：调用 `g1-demand-analysis-and-clarification` 做需求分析和必要确认项提取。
3. `G2`：调用 `g2-tech-design` 写入或更新线上 Tech Design。
4. `G3`：调用 `g3-simple-development` 承接开发实现，核对实际 diff 与 Tech Design 的一致性；对 NexDE GitOps 项目，识别项目 / 仓库 / MR / pipeline，检视线上 diff，并产出 `code-diff.md`。
5. `G4`：调用 `g4-test-report` 做必要测试；可以在 G3 前做基线 / 可行性测试，也可以在 G3 后做发布前测试，还可以在发布后做线上验证，持续更新 `test-report.md`。
6. `G6`：调用 `g6-release-readiness` 找用户做 CR / 发布准备确认；可以在 G3 后做实现范围 check，也可以在 G4 发布前测试后做发布 check。默认停在用户 check；只有用户在当前消息明确确认后，才允许执行受控的 MR merge / merge queue / Codebase pipeline run，并回读结果。
7. `G5`：在发布确认后或需要回溯 / 发布后验证时调用 `g5-dorado-backfill-audit` 审计 Dorado 回溯条件。
8. `grilling`：仅在任一阶段存在阻塞 P0 时调用，一次性问用户。

## 工作区

所有 durable workflow 产物放在：

```text
requirement/<需求名>/
```

要求：

- `<需求名>` 优先使用 G1 产出的中文需求名；不能确定时先用 `grilling` 问，不要用 PRD token、随机 ID 或英文 slug 作为目录名。
- 不再使用隐藏路径 `.scratch/requirements/<requirement_id>/`。
- 一个需求一个目录；目录内直接放 `state.json`、`demand-analysis-checklist.md`、`开发文档-<topic-slug>-codex.md` 等文件，不再额外嵌套需求 ID 子目录。
- G3/G4/G6 过程中生成的新开发产物、候选 SQL/DDL、diff、测试 SQL、发布计划、截图说明、临时审查记录等，默认都放在当前 `requirement/<需求名>/` 目录内；只有用户当前消息明确要求 `import` 时，才把外部材料导入 `raw/`，不要为了开发过程材料主动写 `raw/`。
- 没有 `ingest` 指令时，不得把这些开发产物写入 `wiki/` 或 `WIKI-LOG.md`；需要沉淀知识时先停下问用户是否执行 `import` / `ingest`。
- 继续使用 CLI 管理状态，不手改 `state.json`。
- `state.json` 必须保持紧凑态：一个大 JSON 管 `gates` 汇总和 `plan.steps` 动态节点；每个对象只保留当前状态、最近检查时间、负责人 / 产物 / 下一步 / 一句话摘要等必要信息。
- 更新某个 gate 或 plan step 时必须覆盖当前对象，不要为同一个节点新增多条状态记录。
- 同一个 atomic stage 可以在 `plan.steps` 里出现多次，但必须使用不同 `id` 和 `phase`，例如 `P04/G4/baseline_before_dev`、`P07/G4/pre_release_tests`、`P10/G4/post_release_tests`。
- `events` 字段仅为兼容参考 harness 结构保留；默认空数组，最多保留最近一条恢复 / 分类事件，不作为追加式历史日志。

CLI 路径：

```bash
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py <command> ...
```

常用命令：

```bash
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py init '<需求名>'
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py status 'requirement/<需求名>'
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py compact 'requirement/<需求名>'
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py plan 'requirement/<需求名>' --actor codex --summary '根据当前证据生成动态计划' --step '{"id":"P01","stage":"G1","skill":"g1-demand-analysis-and-clarification","phase":"demand_analysis","name":"需求分析","status":"PENDING","state_effect":"DEMAND_ANALYSIS_READY"}'
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py plan-step 'requirement/<需求名>' --id P01 --status PASS --actor codex --summary '需求分析已完成' --state-effect DEMAND_ANALYSIS_READY
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py target 'requirement/<需求名>' --terminal-state CR_READY --reason '用户明确要求继续开发、测试并进入发布确认' --actor codex
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py skill 'requirement/<需求名>' --skill g1-demand-analysis-and-clarification --status STARTED --actor codex --artifact demand-analysis-checklist.md
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py gate 'requirement/<需求名>' --gate G1 --status PASS --reviewer codex --decision '<用户明确确认的方案>' --decider '<用户身份>'
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py skill 'requirement/<需求名>' --skill grilling --status NEEDS_HUMAN --actor codex --note 'waiting for P0 checklist'
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py skill 'requirement/<需求名>' --skill g2-tech-design --status STARTED --actor codex --artifact '开发文档-<topic-slug>-codex.md'
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py gate 'requirement/<需求名>' --gate G2 --status PASS --reviewer codex --artifact '开发文档-<topic-slug>-codex.md'
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py skill 'requirement/<需求名>' --skill g3-simple-development --status STARTED --actor codex --artifact code-diff.md
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py gate 'requirement/<需求名>' --gate G3 --status PASS --reviewer codex --artifact code-diff.md
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py skill 'requirement/<需求名>' --skill g4-test-report --status STARTED --actor codex --artifact test-report.md
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py gate 'requirement/<需求名>' --gate G4 --status PASS --reviewer codex --artifact test-report.md
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py skill 'requirement/<需求名>' --skill g6-release-readiness --status STARTED --actor codex --artifact release-readiness.md
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py gate 'requirement/<需求名>' --gate G6 --status PASS --reviewer codex --artifact release-readiness.md
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py skill 'requirement/<需求名>' --skill g5-dorado-backfill-audit --status STARTED --actor codex
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py validate 'requirement/<需求名>'
```

默认 `AUTO` 终点保留到 `TECH_DESIGN_READY`，适合“先生成 / 修改 / 人工审 Tech Design”的场景。进入开发后，workflow agent 必须先生成或更新 `plan.steps`，再按动态计划调度，不再依赖固定的 G3->G4->G6->G5 顺序。G6 不是最终步骤；它是可重复的用户 check 节点，后续仍可能回到 G4 做发布后测试，或进入 G5 做 Dorado 回溯审计。

## State JSON

`state.json` 是用户查看当前流程状态的入口，不是审计日志。状态文件只保留当前态，不累积过程长文：

Schema 固化在：

```text
skills/workflows/workflow-development-agent/schemas/state.schema.json
```

```json
{
  "requirement_id": "<需求名>",
  "execution_mode": "STANDARD",
  "mode_reason": "workflow-development-agent dynamic plan: G0/G1/G2 foundation, then plan.steps schedule G3 development, G4 tests, G6 user checks, and G5 backfill audit as needed",
  "desired_terminal_state": "AUTO",
  "current_state": "TECH_DESIGN_READY",
  "run_status": "COMPLETE",
  "created_at": "<ISO time>",
  "updated_at": "<ISO time>",
  "full_triggers": [],
  "quick_conditions": {},
  "gates": {
    "G0": {
      "gate": "G0",
      "name": "预检",
      "status": "PASS",
      "reviewer": "codex",
      "checked_at": "<ISO time>",
      "artifact": null,
      "summary": "工作区和来源可读",
      "next_action": null
    },
    "G1": {
      "gate": "G1",
      "name": "G1 需求分析与澄清",
      "status": "PASS",
      "reviewer": "codex",
      "checked_at": "<ISO time>",
      "artifact": "demand-analysis-checklist.md",
      "summary": "用户已确认当前 checklist / 方案",
      "next_action": null
    },
    "G2": {
      "gate": "G2",
      "name": "G2 Tech Design",
      "status": "WARN",
      "reviewer": "codex",
      "checked_at": "<ISO time>",
      "artifact": "开发文档-<topic-slug>-codex.md",
      "summary": "线上 Tech Design 已写入，仍有非阻塞 TBD",
      "next_action": null
    },
    "G3": {
      "gate": "G3",
      "name": "G3 开发实现",
      "status": "PENDING",
      "reviewer": null,
      "checked_at": null,
      "artifact": null,
      "summary": "开发改动按 Tech Design 完成，且没有阻塞下一步测试的问题",
      "next_action": null
    }
  },
  "plan": {
    "status": "ACTIVE",
    "summary": "当前需求需要先做 G4 基线验证，再进入 G3 开发，开发后做 G6 范围 check 和 G4 发布前测试",
    "updated_at": "<ISO time>",
    "next_step_id": "P04",
    "steps": [
      {
        "id": "P01",
        "stage": "G1",
        "skill": "g1-demand-analysis-and-clarification",
        "phase": "demand_analysis",
        "name": "需求分析",
        "status": "PASS",
        "depends_on": [],
        "artifact": "demand-analysis-checklist.md",
        "summary": "需求与确认项已闭合",
        "next_action": null,
        "state_effect": "DEMAND_ANALYSIS_READY",
        "updated_at": "<ISO time>"
      },
      {
        "id": "P04",
        "stage": "G4",
        "skill": "g4-test-report",
        "phase": "baseline_before_dev",
        "name": "开发前基线测试",
        "status": "ACTIVE",
        "depends_on": ["P01"],
        "artifact": "test-report.md",
        "summary": "先验证现状分区、字段可用性和基线指标",
        "next_action": null,
        "state_effect": null,
        "updated_at": "<ISO time>"
      }
    ]
  },
  "mode_history": [],
  "events": []
}
```

Gate 状态只使用：`PENDING`、`ACTIVE`、`PASS`、`WARN`、`NEEDS_HUMAN`、`BLOCK`、`SKIPPED`。

- `status` 是 gate 当前唯一状态；不要为同一个 `gates.Gx` 同时保留多条历史。
- `checked_at` 是该 gate 最近一次被 CLI 更新的时间。
- `summary` 一句话说明当前结论；详细证据放 gate artifact、raw、Tech Design 或 checklist。
- `plan.steps[]` 是动态调度依据；同一个 `stage` 可多次出现，但每个 `id` 只保留一个当前状态。
- `state_effect` 只有在该节点完成后确实推进大状态时才填写；例如开发前 G4 基线测试通常为 `null`，G3 完成可写 `DEVELOPED`，发布前 G4 可写 `TESTED`，发布 check G6 可写 `CR_READY`。
- `compact` 命令用于把旧版 `nodes` state 迁移成当前 `gates/plan/events` schema。

## 注册技能

`workflow-development-agent` 只能调度 registry 里注册的 atomic skill。扫描到的本地 skill 目录不能自动调用；除非用户在当前请求中明确点名，否则未注册 skill 只可作为“可用能力线索”。

注册表：

```text
skills/workflows/workflow-development-agent/registry/atomic-skills.json
```

当前 registry 注册项：

1. `g1-demand-analysis-and-clarification`
2. `grilling`（条件调用）
3. `g2-tech-design`（stage=`G2`）
4. `g3-simple-development`（stage=`G3`，可自动调度，产出 `code-diff.md`）
5. `g4-test-report`（stage=`G4`，可自动调度，产出 `test-report.md`）
6. `g6-release-readiness`（stage=`G6`，可自动调度，产出 `release-readiness.md`，按动态计划找用户做范围、发布或发布后确认）
7. `g5-dorado-backfill-audit`（stage=`G5`，发布确认后或需要回溯 / 发布后验证时调度）

G3/G4/G6 已经进入 registry 和 state gate，可以由 workflow 自动调度。registry 顺序只是可用技能清单，不代表真实执行顺序；真实顺序必须由 `plan.steps[]` 决定。G5 保持独立回溯审计语义，默认只读；涉及线上回溯执行时仍必须按 `g5-dorado-backfill-audit` 的 P0 合同和最终计划确认执行。

当前 helper 注册项：

- `pipeline-painting`：血缘图和血缘图 QA。
- `datapi-metadata-query`：DataPi 字段、指标、维度、alias、adlog 证据。
- `diff-show`：用户要求版本对比或 diff 检视时使用；默认通过 `search_diff_show` 工作区（当前物理仓库 `ad/search_nexde`，待 Codebase 改名后切到 `ad/search_diff_show`）创建 base/review 两个临时分支和线上 Draft MR 作为 diff 审查载体，不在当前需求仓库创建 baseline commit，不合入 `main`，不做发布。
- `ncmd-dw-code-review`：SQL / DDL / Dorado / 回溯 / 数仓规范审查。

`test-recording` 不在本 workflow registry 中，不应被本 workflow 自动调用。

### G3-G6 智能调度用法

`workflow-development-agent` 可以自动调度已注册的 G3/G4/G5/G6，但必须按动态计划选择最小必要阶段，不能固定死跑完整流水线：

- `G3 / g3-simple-development`：当 G2 方案已通过且用户进入开发、已有候选 SQL/DDL/代码、或需要创建/检查线上 MR diff 时调用。G3 可以在当前明确授权下创建分支、提交、推送和 MR；如果目标资产有发布平台，必须记录线上 MR diff 和发布交接输入。当前 NexDE 发布能力不完整时，G3 只记录 `NEEDS_HUMAN` / `PENDING_G6_CONFIRMATION`，不执行发布。
- `G4 / g4-test-report`：当需要开发前基线、发布前验证或发布后验证时调用。G4 只做只读测试和报告；任何 DDL/DML、回溯、重跑、发布、权限变更都必须停止并转交相应 gate。
- `G6 / g6-release-readiness`：当需要用户 check 实现范围、MR/CI/Work Item/Schema/发布包、残余风险、发布窗口、回滚和监控时调用。G6 默认停在 check；只有用户当前消息明确说出“确认发布 / 确认执行 pipeline / 确认 merge”，且重新读取 MR、CI、pipeline、发布资源身份后闭合，才可执行受控 merge / merge queue / Codebase pipeline。
- `G5 / g5-dorado-backfill-audit`：当涉及补数、回溯、实例覆盖、跨机房依赖、发布后分区可读性或 dataset sync 风险时调用。G5 默认只读；线上回溯执行必须按 G5 自身 P0 合同完成最终计划确认。

常见组合：

- 只想看代码差异：调度 helper `diff-show`，产出线上 Draft MR diff 链接；该 MR 对比的是 diff-show 的 base/review 临时分支，不是生产合入 MR；不进入 G3 状态推进，除非这是某个需求的正式开发证据。
- 正式开发但先不发布：`G3/implementation` -> `G6/after_g3_scope_check`，必要时再 `G4/pre_release_tests`。
- 准备上线：`G3/implementation` -> `G4/pre_release_tests` -> `G6/release_check`；G6 只在明确授权后执行受控 merge / pipeline。
- 发布后验证或补数：真实发布后调度 `G4/post_release_tests`；涉及回溯或实例覆盖时再调度 `G5/backfill_audit`。

新增阶段先创建 `skills/atomic/<skill-name>/SKILL.md`，再注册：

```bash
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py register-skill \
  --name g7-<atomic-skill-name> \
  --stage G7 \
  --after g5-dorado-backfill-audit \
  --description '<这个 atomic skill 在开发流程里提供什么能力>'
```

## 调度模型

调度器负责主流程，atomic skill 只负责自己的窄职责。

- Atomic skill 之间不要互相直接调用。
- 如果某个 atomic skill 需要另一个 skill 的能力，它必须返回 helper request，说明需要哪个 skill、输入、期望产物、是否阻塞。
- `workflow-development-agent` 收到 helper request 后，由调度器拉起对应 atomic skill。
- 可以为了 helper request 开新的 Codex 子任务 / 子对话窗口；任务名使用 `<需求名> - <子skill名>`。
- 多个互不依赖的 helper request 可以并行执行；有依赖关系的按依赖顺序执行。
- 子任务完成后，调度器读取中间结果，写回主工作区或当前 gate artifact，再继续主流程。
- 子任务阻塞时，把阻塞 P0 合并进主流程 P0 清单；不要让子任务单独零散问用户。

Helper request 建议格式：

```text
helper_request:
  from_skill: <当前 atomic skill>
  needed_skill: <要调度的 atomic skill>
  reason: <为什么需要它>
  inputs: <必要输入、链接、文件、表名、字段名>
  expected_output: <期望返回的证据或文件>
  blocking: true/false
```

## 动态计划

workflow-development-agent 在 G1/G2 后进入开发阶段时，必须先根据当前证据生成动态计划，再调用 atomic skill。计划不是一次性固定流水线；每次用户补充信息、某个 atomic skill 返回 helper request、测试失败、发布后出现新风险时，都可以覆盖更新 `plan.steps[]`。

规划原则：

- `gates.Gx` 只做每个 stage 的最新汇总；用户想看真实接下来做什么，看 `plan.next_step_id` 和 `plan.steps[]`。
- 每个计划节点只保留一个当前状态，不追加历史；如果同一个节点重跑，覆盖同一个 `id` 的状态、摘要和产物。
- 同一个 atomic skill 可以有多个计划节点，用 `phase` 区分目的，例如 `baseline_before_dev`、`after_g3_scope_check`、`pre_release_tests`、`release_check`、`post_release_tests`。
- 计划节点的依赖用 `depends_on` 表达，不用固定的 G3->G4->G6 顺序表达。
- 如果某一步只是检查或阻断，不应推进大状态，`state_effect` 设为 `null`；只有确实完成里程碑时才设置 `DEVELOPED`、`TESTED`、`CR_READY` 或 `BACKFILL_READY`。

常见动态形态：

- 先测再开发：G2 后如果现状数据、基线指标、上游分区或样例可用性存在疑问，先生成 `G4/baseline_before_dev`，该节点 `state_effect=null`；通过后再进入 G3。
- 开发后 scope check：G3 完成但实现范围、CR owner、变更包闭包或残余风险需要人确认时，生成 `G6/after_g3_scope_check`；这不是发布 check，通常 `state_effect=null`。
- 发布前测试：G3 后如果有发布 / 合入 / Schema 生效风险，生成 `G4/pre_release_tests`；通过后才能生成或进入 `G6/release_check`。
- 发布后验证：真实发布发生后，如果需要线上分区、看板、数据集、任务或指标验证，生成 `G4/post_release_tests`。
- 回溯审计：需要补数、回溯、实例覆盖、跨机房顺序或分区可读性证据时，生成 `G5/backfill_audit`。

示例：

```bash
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py plan 'requirement/<需求名>' \
  --actor codex \
  --summary 'G2 后先做基线测试，再开发，开发后做范围 check、发布前测试和发布 check' \
  --step '{"id":"P01","stage":"G4","skill":"g4-test-report","phase":"baseline_before_dev","name":"开发前基线测试","status":"PENDING","depends_on":[],"artifact":"test-report.md","summary":"验证现状分区和基线指标","state_effect":null}' \
  --step '{"id":"P02","stage":"G3","skill":"g3-simple-development","phase":"implementation","name":"开发实现","status":"PENDING","depends_on":["P01"],"artifact":"code-diff.md","summary":"按 G2 实现变更","state_effect":"DEVELOPED"}' \
  --step '{"id":"P03","stage":"G6","skill":"g6-release-readiness","phase":"after_g3_scope_check","name":"开发后范围 Check","status":"PENDING","depends_on":["P02"],"artifact":"release-readiness.md","summary":"确认实现范围和残余风险是否可进入测试","state_effect":null}' \
  --step '{"id":"P04","stage":"G4","skill":"g4-test-report","phase":"pre_release_tests","name":"发布前测试","status":"PENDING","depends_on":["P03"],"artifact":"test-report.md","summary":"发布前必要测试闭合","state_effect":"TESTED"}' \
  --step '{"id":"P05","stage":"G6","skill":"g6-release-readiness","phase":"release_check","name":"发布 Check","status":"PENDING","depends_on":["P04"],"artifact":"release-readiness.md","summary":"找用户确认发布准备和交接计划","state_effect":"CR_READY"}'
```

## 发布前后测试与用户 Check

workflow-development-agent 必须控制 G3/G4/G6 的动态依赖，不能让 atomic skill 自己决定是否进入发布：

1. G3 负责实现或核对实现内容，但不应在缺少必要测试时直接推进发布、上线或合入。
2. G4 同时覆盖发布前测试和发布后测试。`test-report.md` 必须区分 `pre_release_tests`、`post_release_tests`、`not_applicable` 和 `residual_risks`。
3. 如果 G3 之前就需要确认现状数据、上游分区、样例可用性、基线指标或测试方法，workflow 可以先生成并执行 `G4/baseline_before_dev`，该节点通常不推进 `current_state`。
4. 如果 G3 的实现计划包含发布 / 合入 / 上线 / 启用配置 / Schema 生效等动作，且存在必要的发布前验证，workflow 必须在执行或建议发布前停下，提示用户需要先调用 `G4/pre_release_tests` 做发布前测试。
5. G4 发布前测试完成并记录 `PASS` 或用户接受的 `WARN` 后，workflow 才能进入 `G6/release_check`。
6. G6 可以在 G3 后或 G4 后出现多次，职责是找用户 check：确认实现范围、CR / 发布准备、残余风险、发布窗口、owner、回滚和监控是否可以接受。G6 默认不执行发布。
7. 用户通过 G6 check 后，真实发布 / merge / 上线必须由用户或受控平台动作显式授权；workflow 不能暗中执行生产发布。若用户在当前消息明确说出“确认发布 / 确认执行 pipeline / 确认 merge”，G6 可执行已经记录并重新核验的受控动作。
8. 发布发生后，如果存在需要上线后验证的字段、指标、分区、任务、看板或数据集，workflow 必须再次调度 `G4/post_release_tests` 更新同一个 `test-report.md` 的发布后测试部分。
9. 需要 Dorado 回溯、补数、实例覆盖或跨机房依赖判断时，再调度 G5；G5 可以发生在 G6 发布确认之后，也可以在用户要求审计回溯计划时单独进入。

## P0 问题清单

调度器必须维护实时 P0 问题清单。G1 的 P0 只放在 `demand-analysis-checklist.md` 的 `风险与确认项` / `执行前置条件` 中，不另建文件；其他 gate 只有在用户明确要求或没有现成 gate artifact 时，才可放在 `requirement/<需求名>/p0-questions.md`。

停下来询问的判断标准：如果不问这个 P0，下一步会无效、不安全、误导、写错线上文档、越权写入、选错业务范围或选错开发资产，就必须停。

规则：

- 已能从 PRD、wiki、raw、平台只读证据或用户明确话语中闭合的问题，标为 `known` 或 `inferred_with_source`，不再问用户。
- 缺失或冲突的用户决策，标为 `missing` 或 `conflict`。
- 所有当前可问的阻塞 P0 必须合成一轮 checklist 给 `grilling`。
- `grilling` 只负责问，不负责继续下游动作。
- 用户回答后，由调度器更新 P0 清单和 state，再继续主流程。

P0 清单字段：

| Slot | Status | Source / Reason | 需要用户回答 | 为什么阻塞 | 下一步 |
| - | - | - | - | - | - |

## G0 预检

目标：创建或读取 `requirement/<需求名>/`，确认 PRD / 用户输入可读，确认 registry 和本地技能存在，并在可能进入 G3/G6 时提前确认开发 / 发布载体。

G0 可在需求名暂未最终确认时用临时中文名初始化；G1 一旦确认真实需求名，必须迁移到真实中文目录。

G0 记录：

- `PASS`：工作区和来源可读。
- `NEEDS_HUMAN`：需求名、来源或权限缺失，无法进入 G1。
- `BLOCK`：来源不可读且无法恢复。

G0 对开发 / 发布载体的强制预检：

- 如果用户目标包含“开发、上线、发布、CR/MR、diff、NexDE、Codebase、线上 git、一键发布”，或需求明显会进入 G3/G6，必须判断是否存在受控发布平台。
- 如果目标资产有 NexDE / Codebase / Dorado / Oceanus 等发布平台，G0 必须把线上 Git / NexDE / Codebase 项目作为 P0 前置项记录；缺少时必须询问用户提供项目链接，或明确授权创建新项目 / 仓库。
- Search Ads / NCMD 数仓开发的默认 NexDE GitOps 项目是 `ad/nexde_dw`，对应 NexDE project `9 / NCMD - Data Warehouse Global`、repoId `932970`、tenant `Bytedance`、namespace `NCMD - Data Warehouse Global`、Global project `1156`，且 `allowedReleaseBranches=[main]`。G0/G3 必须先只读核验当前用户权限；`canPush=false` 时把 Developer 权限作为 P0 阻塞项，不得尝试创建分支 / MR / 发布。
- 如果用户明确期望“像 NexDE 一样看线上 diff + 一键发布”，本地-only 代码不满足 G3/G6；必须有可访问的线上 Codebase 仓库、目标默认分支、开发分支、reviewer / owner、风险等级、region / tenant / namespace / project mapping，以及 pipeline / MR 入口。
- 如果只是本地草稿或没有发布平台，允许 G3 只做本地 diff，但必须在 G0/G3 写清楚 `release_platform=not_applicable`，不能暗示后续可以一键发布。
- 对新建 GitOps 项目，G0 必须先让用户确认 namespace、repo name、owner、reviewer、risk level、region mapping、tenant、namespace 和是否允许创建仓库；能从平台只读查询到的先查证，查不到再问，不得使用示例项目映射代替真实映射。
- 分支命名必须在 G0 或 G3 明确：默认使用需求英文 slug 加数字后缀，例如 `<english-requirement-slug>-1`；同一需求多次修改优先在同一分支追加 commit，只有并行方案、推倒重来或用户明确要求时才新建 `<english-requirement-slug>-2`、`<english-requirement-slug>-3`。

## G1 需求分析

调度 `g1-demand-analysis-and-clarification`，产物：

```text
requirement/<需求名>/demand-analysis-checklist.md
```

G1 必须产出：

- 一个且仅一个 durable G1 文件：`demand-analysis-checklist.md`。
- 初始化该文件时使用 `skills/atomic/g1-demand-analysis-and-clarification/references/demand-analysis-checklist.md`；workflow 不维护第二份 G1 模板。
- 正文只用于用户确认，不写内部 gate 分析、证据索引、过程确认表或详细方案。
- 笔记属性给出需求开发类型（`新增` / `存量`；不确定则让用户确认）和 wiki 业务方向；正文不再重复放可见 tag。
- 正文开头只保留简短依据说明，不在开头画血缘图。
- 简表列出目标开发资产、资产类型、新增 / 存量、本次处理。
- 简表列出指标 / 维度 / 字段的名称、类型、口径和公式；没有公式写 `不涉及`，禁止错列。
- `三、涉及的数据链路` 中先放三节点血缘图；每个节点只写资产名和 SLA，新资产加 `（新）` 前缀。
- 按 `Step 1 -> Step 2 -> Step 3` 写具体开发动作，一行一个资产载体，载体前缀写 `表：` / `数据集：` / `看板：`。
- `四、数据来源` 只写第二部分指标 / 维度 / 字段的数据来源，不写 checklist 证据来源清单。
- 会影响继续开发的用户 P0；若存在阻塞项，写入同一文件的 `风险与确认项` / `执行前置条件`，不另建 `p0-questions.md`。
- 必须检查目标数据集是否允许加维度、是否会改变粒度或影响指标稳定性；这类问题属于 G1 风险确认。
- PRD 已给来源且能由 wiki、raw SQL 或平台证据追溯时直接采用，不再默认询问来源是否真实；只有来源缺失、资产搜不到、证据冲突或口径覆盖不足时才问。
- 风险项按用户决策去重；同一个决策可以闭合的风险必须合并，例如“能否加维度”和粒度、指标可加性、总量 diff、稳定消费影响合并成一个确认项。
- 不擅自替用户决定冲突或缺失口径；可以写推荐口径，但必须标成“需要你确认”。

G1 不产出：字段落点全量清单、DDL / SQL 草稿、开发方案长文、验收结论、证据包副本、证据索引章节。这些内容放到 G2 或显式 helper 产物中。

G1 状态：

- `PASS`：用户已明确确认当前 checklist / 方案可以通过。
- `WARN`：用户已明确接受当前 checklist / 方案及其中的非阻塞 caveat。
- `NEEDS_HUMAN`：checklist 等待用户审阅，或仍存在阻塞 P0；必须停在 G1。
- `BLOCK`：来源不可读或证据冲突到无法形成可用分析。

### G1 用户确认循环（强制）

G1 是用户审核门，不是一次生成完成后自动放行的阶段。无论 `pending_confirmations` 是否为 `0`，首次生成或每次根据反馈改完 `demand-analysis-checklist.md` 后，都先记录 G1 `NEEDS_HUMAN`，等待用户明确确认整份方案。

循环规则：

1. 用户指出风险、口径、资产、链路或方案需要修改时，从 G1 重新执行：必要时先用 `reopen --gate G1` 清除旧的 G1 / G2 结果，再重新调用 G1、更新同一个 checklist，并把 G1 记录为 `NEEDS_HUMAN`。
2. 用户只是在回答待确认项时，把答案吸收到 checklist，重新检查风险是否闭合，然后再次把完整方案交给用户确认；回答某个问题本身不等于批准整个 G1。
3. 只有用户明确表达“方案可以了”“checklist 没问题”“G1 可以通过”“确认按此方案进入 G2”等对当前方案的批准，才可记录 G1 `PASS`。用户明确接受非阻塞 caveat 时可记录 `WARN`。
4. `继续`、`下一步`、`开始写 Tech Design`、`去做 G2` 等只表达流程推进、但没有明确确认当前 checklist / 方案的说法，不构成 G1 批准。此时必须先问用户：当前 checklist 是否确认通过并允许进入 G2。
5. 禁止根据沉默、未反对、已回答部分问题或用户讨论实现细节来推断 G1 已通过。
6. 记录 G1 `PASS` / `WARN` 时必须同时写入 `--decision` 和 `--decider`，保存用户的明确批准内容；未记录这两个字段时不得进入 G2 / G3。

推荐记录方式：

```bash
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py gate \
  'requirement/<需求名>' \
  --gate G1 \
  --status PASS \
  --reviewer codex \
  --decision '<用户明确确认当前 checklist / 方案可以进入 G2/G3 的原意摘要>' \
  --decider '<用户身份>'
```

## G2 Tech Design

调度 `g2-tech-design` 前，G1 必须通过 CLI 以 `--decision` / `--decider` 记录明确用户批准后，才能成为 `PASS` 或 `WARN`。G1 的 `NEEDS_HUMAN` 即使待确认项已经逐条回答，也必须先更新 checklist 并获得用户对整份方案的明确批准；不得把“问题已回答”直接等同于 G1 通过。

G2 只用于线上 Tech Design 写入 / 更新，不用于本地-only 草稿。进入 G2 后必须先闭合这些 P0：

- `action_mode`：固定为 `online_tech_design`。
- `online_doc_target`：线上 Feishu/Lark Tech Design 文档链接，或明确的新建位置。
- `write_permission`：用户明确授权写入 / 更新线上 Tech Design。
- `author`：正式作者身份。
- `reviewer_or_owner`：reviewer / owner / 验收负责人。
- `topic`：需求名和 topic slug。
- `business_scope`：唯一业务方向。
- `source_set`：权威证据集合；若冲突，必须问用户选择。
- `wiki_context_pack`：候选 wiki/raw/platform 上下文。
- `playbook_triage`：业务 playbook 分类。
- `local_working_doc`：本地过程证据文档。
- `lineage_diagram_requirement`：默认需要血缘图，除非用户明确要求其他格式。
- 当 `g2-tech-design` 请求 `pipeline-painting` 生成 / QA 血缘图时，workflow 必须把 G2 血缘图约束一并传入：尽量减少交叉线；存量需修改资产橙色、新增数据资产淡蓝色、其他资产灰色；每个节点补 `（SLA:...）` 或 `（预计SLA:...）`；新增但未入 wiki 的资产要提示后续 ingest。

如果任一 `must_ask` P0 是 `missing` 或 `conflict`，必须：

1. 记录 `g2-tech-design NEEDS_HUMAN`，其状态写入 `gates.G2`。
2. 调用 `grilling` 输出一轮 P0 checklist。
3. 停止，不起草、不写线上、不记录 G2 PASS/WARN。

G2 本地产物：

```text
requirement/<需求名>/开发文档-<topic-slug>-codex.md
```

本地产物是 SOP 工作文档，不是最终交付。最终交付必须是线上 Tech Design 链接，并记录在本地工作文档的 `## 7. Final Tech Design Link / Write Verification`。

记录 G2 `PASS` 或 `WARN` 前必须执行：

```bash
python3 skills/atomic/g2-tech-design/scripts/tech_design_check.py \
  'requirement/<需求名>/开发文档-<topic-slug>-codex.md' \
  --require-online-link
python3 skills/workflows/workflow-development-agent/scripts/workflow_development.py validate 'requirement/<需求名>'
```

G2 状态：

- `PASS`：线上 Tech Design 已写入 / 更新，本地工作文档 `READY`，线上链接和写入校验已记录。
- `WARN`：线上 Tech Design 已写入 / 更新且可评审，但存在明确非阻塞 TBD 和后续校验动作。
- `NEEDS_HUMAN`：线上文档、写权限、作者、reviewer / owner、业务边界或 source conflict 等 P0 未闭合。
- `BLOCK`：关键证据缺失，继续写会误导。

## G3 开发实现

G3 调度 `g3-simple-development`，用于承接已通过人工审计的 G2 Tech Design，核对实际代码 / SQL / DDL / Task 变更是否与方案一致。

G3 固定产物：

```text
requirement/<需求名>/code-diff.md
```

G3 必须记录：

- 开发输入：G1 checklist、G2 工作文档、线上 Tech Design 链接和用户授权边界。
- 仓库、分支、commit、CR/MR 草稿、本地 diff 或线上 MR diff 来源。
- 对 NexDE GitOps 项目，记录项目映射、Codebase 仓库、默认分支、当前权限、MR 状态、CI / pipeline 入口。
- 对有发布平台的项目，不能只给本地 diff；必须推送可审查分支或读取已有 MR，并给出 Codebase 线上 diff / MR 链接供用户 check。
- 变更文件和对应 Tech Design 章节。
- SQL / DDL / Task / Schema / Sync 一致性。
- 是否存在超出 G2 的实现范围；若有，必须返回 G2 或 G1。
- 需要 `ncmd-dw-code-review` 时，由 workflow 调度 helper，不让 atomic skill 互调。

G3 不执行生产发布、生产回溯、破坏性 DDL、权限变更或线上配置写入；若用户授权 G3 做分支、提交、推送或创建 MR，必须在 `code-diff.md` 记录命令和结果。发布动作只能作为 G6 的 `PENDING_G6_CONFIRMATION` 交接输入。

G3 状态：

- `PASS`：开发改动已按 Tech Design 完成，且没有阻塞下一步测试的问题。
- `WARN`：开发已完成但存在非阻塞 caveat，需要在 G4 测试报告中继续跟踪。
- `NEEDS_HUMAN`：开发范围、变更位置、代码 owner 或执行授权不明确。
- `BLOCK`：缺少可执行方案、目标资产不可写、关键依赖缺失或继续开发会误导。

## G4 测试报告

G4 调度 `g4-test-report`，用于汇总开发前基线、发布前和发布后的验证、回归、失败项、环境限制、残余风险和是否需要进入 G5 Dorado 回溯审计。

G4 固定产物：

```text
requirement/<需求名>/test-report.md
```

G4 不是一次性固定只跑在发布前或发布后；workflow 可以在多个时点调度同一个 G4 skill，持续更新同一个 `test-report.md`：

- `baseline_before_dev`：开发前需要先确认的现状分区、源字段、样例业务日期、历史基线或测试方法。
- `pre_release_tests`：发布 / 合入 / 上线 / Schema 生效前必须闭合的测试。
- `post_release_tests`：发布后才能验证的新字段有数、线上分区、同步链路、看板 / 数据集展示和真实消费验证。
- `not_applicable`：不适用的测试及证据。
- `residual_risks`：不能在当前阶段验证、需要 G6 用户确认或 G5 回溯审计继续跟踪的风险。

G4 最小证明集按风险决定。简单字段透传 / 简单维度传播至少要覆盖 SQL / DDL parse、SELECT / GROUP BY 完整性、Union / 列序一致、适用区域源字段可用，以及一个代表业务日期按旧粒度回卷核心指标。Join、指标口径、Schema、跨区域或回溯风险需要追加对应验证。

Draft explain、完整 mirror、性能对比、全量指标回归不是所有需求的固定阻塞项；环境不可用时必须写成 CR CI 检查、G5 审计输入或 residual risk，不能写成已通过。

G4 状态：

- `PASS`：当前阶段所需测试已闭合；如果这是开发前基线测试，可进入 G3；如果这是发布前测试，可进入 G6 用户 check；如果这是发布后测试，可进入 G5 或最终交付说明。
- `WARN`：测试通过但存在非阻塞风险，需在 G5/G6 持续跟踪。
- `NEEDS_HUMAN`：验收标准、测试范围、样例日期或 owner 决策缺失。
- `BLOCK`：关键校验失败、数据 diff 不可接受、指标口径不一致或无法证明变更安全。

## G5 Dorado 回溯审计

G5 调度 `g5-dorado-backfill-audit`。它保留原 Dorado 回溯审计能力，只是名称进入 workflow 阶段序列；默认只读核验，不创建回溯、不重跑、不终止、不置成功。

G5 不再是 G6 的固定前置步骤。workflow 在以下情况进入 G5：

- 发布确认后需要评估历史分区回溯 / 补数。
- 发布后测试发现需要实例覆盖、上游依赖、跨机房顺序或分区可读性证据。
- 用户显式要求回溯审计或补数判断。
- Tech Design / G4 测试报告把某个风险标成需要 G5 继续闭合。

G5 状态：

- `PASS`：Dorado 回溯条件、实例覆盖、依赖顺序和分区可读性已审计，结论支持进入交付前检查。
- `WARN`：审计可支持继续推进，但存在非阻塞风险或需要后续观测。
- `NEEDS_HUMAN`：回溯日期、任务范围、参数、执行检查、依赖策略或最终计划确认缺失。
- `BLOCK`：回溯条件不满足、实例覆盖异常、上游未就绪、跨机房顺序不满足或分区不可读。

## G6 CR Ready / 用户发布 Check

G6 调度 `g6-release-readiness`，用于核对 CR/MR、Work Item、CI、Schema 动作、Task/Table/Package 资源身份、发布包闭包、监控、回滚和残余风险，并找用户做必要 check。G6 可以按 `plan.steps[].phase` 多次出现：G3 后做实现范围 / 风险 check，G4 发布前测试后做发布 check，发布后如需人工确认也可以再生成新的 G6 节点。

G6 固定产物：

```text
requirement/<需求名>/release-readiness.md
```

G6 必须明确：`CR_READY` 不等于已经生产发布。workflow 到 G6 先判断 CR / 发布包准备是否闭合，并向用户发起明确 check。生产发布、merge、上线、生产回溯、破坏性 DDL 和权限变更都必须由人或对应受控平台动作显式授权；若用户在当前消息明确确认，G6 可以执行已核验的受控 MR merge / merge queue / Codebase pipeline run，并记录用户确认、执行命令、结果回读和残余风险。

G6 不是整个 workflow 的最后一步。用户通过 G6 check 后，如果发生真实发布，workflow 还应根据风险继续调度 G4 发布后测试，并在需要时调度 G5 Dorado 回溯审计。

G6 状态：

- `PASS`：用户已确认 CR / 发布包准备可以进入人工发布或 CR review，生产发布仍需人工或受控平台动作执行。
- `WARN`：可以进入人工 CR review，但存在已记录且用户接受的非阻塞残余风险。
- `NEEDS_HUMAN`：Work Item、CR owner、残余风险接受、Schema 手工动作或发布窗口需要用户确认。
- `BLOCK`：CI 未过、资源身份不闭合、Schema 动作未完成、发布包缺资源、前置 Gate 未闭合或继续会导致错误发布。

## 边界

- 不修改 `wiki/` 或 `WIKI-LOG.md`，除非当前用户消息明确包含 `ingest` 并切换到 ingest workflow。
- 不执行生产变更、回溯、发布或线上写入，除非当前 gate 明确承担该动作、P0 已闭合、线上 diff / CI / reviewer / 回滚条件已重新核验，且用户在当前消息明确授权；未满足这些条件时 G6 只做发布 check 和交接记录。
- 不手改 `state.json`；状态只能通过 CLI 更新。旧 state 需要瘦身时使用 `compact` 命令迁移。
- 不调用未注册 atomic skill；用户显式点名的例外只属于当前请求，不自动进入 workflow registry。
- 不让 atomic skill 互调；所有跨 skill 调度都由 `workflow-development-agent` 统一执行。

## 最终回复

每次停下或完成时都报告：

- 需求名和工作区路径。
- 当前 state、run_status 和各 gate 状态摘要。
- 产物路径和线上 Tech Design 链接（若已有）。
- 阻塞项、WARN、未解决用户决策。
- 下一步只是什么。
