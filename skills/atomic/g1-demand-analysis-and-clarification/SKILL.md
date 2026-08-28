---
name: g1-demand-analysis-and-clarification
description: "Analyze a data-platform requirement from business goals, requested metrics/dimensions, complete lineage, existing SQL semantics, local wiki, raw evidence, and related playbooks, then produce a scheme-level demand clarification checklist. Use when the user wants requirement type, assets, lineage, source, business-scope, reuse-vs-new-asset, and risk confirmations before detailed work."
packageType: data-dev
---

# Demand Analysis And Clarification

Use this G1 instruction for demand clarification. Its job is to convert a PRD, user request, or rough development idea into a fully considered, user-facing confirmation checklist: enough of an overall development route to check whether the plan is viable, plus only the user confirmations that affect whether the plan itself is correct.

This skill does not implement code, write SQL / DDL, publish assets, or ingest wiki pages. If wiki coverage is missing, record the missing coverage and ask the caller for the missing input or an explicit `ingest` decision.

## G1 Responsibility

G1 owns the full demand-clarification thinking for the current requirement. Before writing the checklist, it must decide the scheme-level route that the user needs to check:

- What the PRD actually needs the business to see or consume: business goal, consumption form, target / candidate assets, requested metrics, dimensions, fields, filters, grain, and expected output. G1 must stabilize this goal package first. If required fields or assets are missing, supplement from provided context / read-only evidence and necessary SQL/model evidence when possible; if still missing, record the gap as `待确认` before route design.
- Which requested metrics / dimensions are already covered by existing assets after tracing complete lineage and reading necessary online SQL / model code.
- Which existing tables, datasets, metrics, dimensions, pipelines, and playbooks can safely carry the demand without changing business semantics, grain, metric additivity, or downstream contracts.
- Whether missing metrics / dimensions are true source gaps, wiki coverage gaps, SQL/code evidence gaps, or only PRD wording gaps.
- Whether the requirement should reuse existing assets, modify existing assets, expose existing semantics, or only as a last resort create a new durable asset / introduce a new source.
- Which uncertainties are user-owned decisions that can change the route.

The PRD's proposed implementation route is not authoritative. Treat PRD方案、候选表、候选新建资产 and stakeholder implementation suggestions only as clues. G1 must start from the final business target: what metrics and dimensions the user needs, what data they want to observe, and what consumption surface they need. Then G1 decides the data-development route that best fits existing assets.

If G1 cannot complete a required analysis because an input, artifact, or auxiliary result is missing, return a structured `workflow_input_request` to the caller. Do not execute missing auxiliary work from inside G1, and do not create extra side-channel tasks.

## Core Thinking Contract

G1 must use this order of thought for every scheme-level requirement:

1. **目标先行**：first settle the goal package from the PRD / user request: business goal, consumption form, target / candidate assets, requested dimensions, metrics, fields, filters, date range, grain, expected output, and known exclusions. If fields or assets are missing, supplement them from context / read-only evidence when possible; if they still cannot be determined, record them as `待确认`.
2. **读代码补口径**：when the goal package is incomplete or ambiguous, use existing asset SQL / dataset model / DataPi expression / producer code to supplement it, especially metric口径, dimensions, field derivation, filters, joins, group by keys, and formula details. Do not invent formula details that are not supported by code or evidence; unsupported details stay `待确认`.
3. **血缘先行**：before choosing a development carrier, read the relevant wiki lineage / pipeline pages first, then follow the complete source -> processing -> target -> consumer chain. If the wiki lineage is incomplete, record the gap and use read-only platform evidence or request a helper artifact.
4. **向上溯源**：trace upstream until the requested metrics / dimensions /口径 can be explained by existing assets, source fields, or SQL expressions. Stop only when the source of truth is clear, missing, or blocked by permission / evidence gaps.
5. **维度优先**：treat dimensions as first-class route drivers after the lineage path is visible. For each requested dimension, check grain, join key, entity level, row expansion risk, metric additivity, required filters, and whether it already exists in current lineage.
6. **复用优先**：prefer reusing or safely extending existing assets when the business theme, grain, source semantics, metric additivity, and downstream boundary match.
7. **新增兜底**：propose a new asset or new data source only after proving existing lineage cannot cover the required metrics / dimensions or that reuse would be semantically unsafe. New sources are the last resort and should usually become a user confirmation item.

## G1 Execution Modes

G1 has two execution modes. Use one skill and one checklist contract; do not create a separate revision skill.

| Mode | Trigger | Required inputs | Core action | Output |
|---|---|---|---|---|
| `initial_mode` | First pass for a PRD, user request, or rough development idea. | PRD / user message / candidate assets / local wiki and raw evidence. | Run the full core contract from goal package and code-backed口径 completion to lineage-first tracing, dimension-first route judgment, and checklist. | `playbook-list.json` and `demand-analysis-checklist.md`. |
| `revision_mode` | The user reviews a G1 checklist and provides new facts, objections, corrections, dissatisfaction, or questions that may change the scheme. | Current checklist, current `playbook-list.json`, workflow state, user feedback, and new evidence. | Audit which old assumptions are affected, choose scoped rerun paths, re-check evidence, revise the checklist, and return a revision summary. | Updated `playbook-list.json` if needed, updated `demand-analysis-checklist.md`, and a concise revision summary for user confirmation. |

Mode selection rules:

- Start with `initial_mode` when no current G1 checklist exists for the requirement.
- Use `revision_mode` when a checklist exists and the user supplies feedback, new context, or a challenge to the current route.
- Do not handle revision feedback as a shallow text patch unless it is explicitly non-scheme-level, such as typo fixes or wording clarification that does not affect target assets, semantics, lineage, scope, new-vs-reuse judgment, or risk items.
- Both modes end at a human checkpoint. G1 completion does not mean approval; after every initial or revised checklist, the caller must wait for explicit user approval.

## Initial Mode: Demand Development Triage

When analyzing a warehouse / data-platform requirement, follow this goal-first core thinking flow. It is the primary scheme reasoning order. Older "candidate asset first", "wiki search first", or "follow the PRD build plan" habits must not drive G1.

Run this triage before producing the first `demand-analysis-checklist.md`:

Initial mode must execute the core thinking steps inside this mode, not only rely on the global contract above:

1. **目标先行**：start from the final business target and make the goal package explicit: business goal, consumption form, requested output, target / candidate assets, metrics, dimensions, fields, filters, time range, grain, and known exclusions. If required fields or assets are missing, supplement them when possible; otherwise mark them `待确认`.
2. **读代码补口径**：when the goal package is incomplete, read necessary online SQL, dataset model, DataPi expression, or producer code for the named / implied assets to supplement metric口径, dimensions, field derivation, filters, joins, group by keys, and formula details. Unsupported formula details stay `待确认`.
3. **血缘先行**：use wiki pipeline / lineage pages as the discovery map before choosing the development carrier. If lineage coverage is incomplete, record the gap and supplement with read-only platform evidence or a helper request.
4. **向上溯源**：trace from consumer / target asset back through intermediate assets to source tables, events, or platform expressions until each requested metric / dimension can be explained or a concrete gap is proven.
5. **维度优先**：after the lineage path is visible, treat dimensions as route drivers. For every dimension, check entity level, join path, grain impact, row expansion risk, additivity impact, required-filter meaning, and whether it exists in the current asset chain.
6. **覆盖判断**：classify each metric / dimension as `covered`, `covered_with_exposure`, `covered_with_transformation`, `missing_semantics`, `missing_source`, or `unsafe_reuse`.
7. **复用优先**：choose the smallest safe reuse / exposure / transformation route when business theme, grain, source semantics, additivity, SLA, downstream impact, and stable consumer boundary match.
8. **新增兜底**：propose a new table, dataset, or source only after proving existing lineage cannot cover the demand or reuse is semantically unsafe; make the reason explicit in user confirmation items.

Detailed initial triage:

1. Extract and stabilize the final development goal from the PRD / user request. List what the business needs to see or consume: business goal, consumption form, target / candidate assets, metrics, dimensions, fields, filters, time range, output surface, expected granularity, and decision / analysis scenario. Treat PRD-proposed tables, datasets, or "please create X" wording as candidate clues only. If the target fields or assets are missing, supplement them from provided context or read-only evidence when possible; if still unresolved, mark them `待确认` before route design.
2. Read necessary online SQL / model code for the named or implied assets when the goal package is incomplete. SQL / DataPi expressions / dataset model / producer code are the best evidence for口径, field derivation, filters, joins, group by keys, formulas, and sometimes missing dimensions / metrics. If code is unavailable, record the exact permission or evidence gap.
3. Start discovery from lineage. Read relevant `wiki/<business>/pipelines/` pages or pipeline references, then read linked table / dataset / metric / dimension pages. Use lineage as the map of complete information, not as an optional appendix.
4. Trace upstream along the complete chain: consumer surface -> target dataset / table -> intermediate assets -> source tables / events / platform expressions. Keep tracing until each requested metric / dimension /口径 is covered by an existing asset / SQL expression, or until a concrete gap is proven.
5. Build a metric / dimension demand map against the traced lineage. Dimensions are more important for route choice than ordinary fields: each requested dimension must have an entity level, join path, grain impact, row expansion risk, and additivity impact. For each metric, split atomic metric, modifiers, filters, aggregation method, and formula if available.
6. Decide coverage for each requested metric / dimension:
   - `covered`: existing lineage and SQL/code can provide it with compatible grain and semantics.
   - `covered_with_exposure`: existing asset already has or can safely expose it without changing grain / additivity.
   - `covered_with_transformation`: existing source can support it, but an existing carrier needs a safe transformation or pass-through.
   - `missing_semantics`: business definition or formula is too vague to implement safely.
   - `missing_source`: no existing source / field / expression in the traced lineage can cover it.
   - `unsafe_reuse`: a source exists, but reuse would break grain, additivity, business theme, or downstream contract.
7. Choose the smallest safe route from existing lineage. Prefer reusing or extending an existing table / dataset / semantic surface when theme, grain, source semantics, downstream impact, and stable consumer boundary are safe.
8. Only consider a new table, new dataset, or new source after coverage analysis proves that current assets cannot supply required metrics / dimensions, or that reuse is semantically unsafe. New data source introduction is the last resort and should usually become a user confirmation item.
9. Convert the route into checklist content:
   - The development target and carrier assets go into `一、目标开发资产`.
   - Requested metrics / dimensions and supplemented口径 go into `二、指标 / 维度与口径`.
   - The complete route summary and concrete lineage actions go into `三、涉及的数据链路`.
   - Source-of-truth paths for the requested metrics / dimensions go into `四、数据来源`.
   - Missing metric / dimension coverage, unsafe reuse, source gaps, and new-source decisions go into `五、风险与确认项`.
   - Missing permissions, missing SQL/model evidence, or required helper artifacts go into `六、执行前置条件`.

Do not expose this triage as a separate visible section in the generated checklist. The user-facing checklist should show the route, requested metrics / dimensions, lineage-backed evidence, and only the decisions that matter.

Internal thinking flow. Every judgment node in this graph carries the same rule: if evidence is insufficient, search PRD / wiki / raw / platform / playbook and read necessary SQL/model code before deciding; if evidence is still missing or conflicting, keep the decision as `待确认` and write it into the checklist risk section.

```mermaid
flowchart LR
    A[需求输入<br/>PRD / 用户描述 / 链接 / 候选资产] --> B[抽取最终开发目标<br/>业务要看什么<br/>指标/维度/字段<br/>筛选/时间/粒度<br/>消费面]
    B --> C[读取必要 SQL / model / DataPi 表达式<br/>goal package 未完整时补口径/字段/维度/指标<br/>补不到则标记待确认]
    C --> D[从 wiki 血缘图进入<br/>pipeline / table / dataset / metric / dimension / playbook]
    D --> E[完整链路向上溯源<br/>consumer -> target -> intermediate -> source]
    E --> F[维度优先检查<br/>实体层级/粒度/join key<br/>行数膨胀/指标可加性/required filters]
    F --> G{每个指标/维度是否被现有链路覆盖}
    G -->|覆盖| H[选择最小安全复用路线<br/>透传 / 暴露 / 安全加工]
    G -->|部分覆盖| I[记录转换或暴露方案<br/>检查粒度/加性/下游影响]
    G -->|无法覆盖| J[记录缺失口径/缺失来源/不安全复用]
    H --> K[复审业务主题/粒度/口径/下游边界]
    I --> K
    J --> L{是否必须新增资产或数据源}
    L -->|否或未确认| M[形成用户确认项或 helper_request]
    L -->|是| N[新增资产兜底方案<br/>说明为什么现有链路无法覆盖]
    K --> O[生成 playbook-list.json]
    M --> O
    N --> O
    O --> P[生成 demand-analysis-checklist.md]
```

Step execution details:

1. `最终开发目标抽取`: identify the business goal and requested output. List consumption form, target / candidate assets, metrics, dimensions, fields, filters, expected grain, consumer, and decision scenario. Explicitly separate "business target" from "PRD-proposed implementation".
2. `读取必要 SQL / model / expression`: when the goal package is incomplete, use read-only SQL/model code to supplement formulas, filters, group by keys, joins, field derivations, and missing metric / dimension details. If evidence cannot be obtained, keep the affected goal element as `待确认`.
3. `从血缘图进入`: search relevant pipeline pages after the goal package has been stabilized as far as possible. If a pipeline page exists, use it as the navigation spine and then read linked tables / datasets / playbooks. If no pipeline page exists, search related tables / datasets and record the lineage coverage gap.
4. `完整链路向上溯源`: trace from the intended consumer asset up to source assets. Do not stop at a convenient candidate table if upstream semantics are still unclear.
5. `维度优先`: normalize every requested metric / dimension against the traced chain. Dimensions must include entity level, join key / path expectation, grain impact, and whether they are required filters or observation axes. Metrics must include atomic metric, modifiers, aggregation method, formula / expression, and PRD口径 gaps.
6. `覆盖判断`: mark each metric / dimension as `covered`, `covered_with_exposure`, `covered_with_transformation`, `missing_semantics`, `missing_source`, or `unsafe_reuse`. The route cannot be considered safe until this coverage table is internally clear, even if the visible checklist stays compact.
7. `复用路线`: prefer existing assets when the target business theme, grain, dimension path, metric additivity, source semantics, SLA, and downstream contract are compatible.
8. `新增兜底`: propose new assets or new data sources only after proving the existing chain cannot cover the demand or cannot be safely changed. Explain the missing coverage, not the PRD's suggested build plan, as the reason.
9. `复审`: before writing the checklist, re-run the route against PRD, wiki, raw, SQL/model evidence, platform metadata, and `playbook-list.json`. Do not let an early assumption bypass final review.
10. `生成产物`: write `playbook-list.json` first, then `demand-analysis-checklist.md`. The checklist is for user confirmation and must show the route implied by business goals, metrics / dimensions, lineage, and source coverage.

## Revision Mode: Feedback Rethinking Loop

Use `revision_mode` when the user reacts to an existing G1 checklist with new information, dissatisfaction, a correction, an objection, or a question that may affect the scheme. Revision mode is not a direct checklist patch. It is a controlled loop: read state, audit assumptions, rerun the necessary parts of G1, revise outputs, and ask the user to confirm again.

Revision mode must preserve continuity:

- Read the current `requirement/<需求名>/demand-analysis-checklist.md`.
- Read the current `requirement/<需求名>/playbook-list.json`.
- Read the workflow `state.json` when available to understand current gate status and previous confirmation state.
- Treat user feedback as a new observation in the loop, not as an instruction to blindly overwrite the old plan.
- Compare the feedback against the old scheme-level assumptions before deciding what to rerun.

Revision mode must also execute the same scheme thinking steps for the affected scope. Do not treat revision as a wording patch merely because a checklist already exists:

1. **重新回到目标**：translate the user feedback into the final business target it affects. Re-list changed or unchanged business goal, consumption form, target / candidate assets, metrics, dimensions, fields, filters, grain, consumer surface, and exclusions before touching the checklist. If the revised goal has missing fields or assets, supplement them when possible or mark them `待确认`.
2. **重读必要 SQL / model / expression**：when the revised goal package is incomplete or feedback touches口径, source fields, filters, joins, grain, metric, dimension, or target carrier, reread the necessary SQL / dataset model / DataPi expression / producer code. Do not rely only on the previous checklist text.
3. **从旧血缘重新进入**：start from the lineage / pipeline path used by the previous checklist, then verify whether the feedback invalidates, extends, or narrows that path. If the old checklist lacked lineage evidence, treat that as a revision gap to close.
4. **按影响范围向上溯源**：for every affected metric / dimension / source assumption, trace upstream again until the source of truth is clear, missing, or blocked.
5. **重新检查维度影响**：if any dimension, observation axis, required filter, or grain changed, rerun the dimension-first route check after the lineage path is visible: entity level, join key, row expansion, metric additivity, and stable consumption boundary.
6. **重算覆盖状态**：update each affected metric / dimension coverage classification: `covered`, `covered_with_exposure`, `covered_with_transformation`, `missing_semantics`, `missing_source`, or `unsafe_reuse`.
7. **重判复用路线**：keep existing asset reuse only if the revised business theme, grain, source semantics, SLA, downstream impact, and stable consumer boundary still match.
8. **新增仍是兜底**：only introduce or keep a new table / dataset / source if the revised evidence proves existing lineage cannot cover the demand or reuse is unsafe. Otherwise, prefer reuse / exposure / safe transformation.
9. **重写而非追加矛盾**：rewrite affected checklist sections so the final document reflects the current route; do not append a note that contradicts old conclusions.

Revision mode flow:

```mermaid
flowchart LR
    A[用户反馈/新信息/质疑<br/>-方案不满意<br/>-补充字段/来源/资产<br/>-质疑口径/链路/范围<br/>-提出新的业务约束] --> B[读取当前 G1 状态<br/>-demand-analysis-checklist.md<br/>-playbook-list.json<br/>-state.json 中 G1 gate<br/>-已确认项/待确认项<br/>-上一版方案关键假设]

    B --> C[反馈归类<br/>-新增事实<br/>-修正事实<br/>-质疑判断<br/>-新增范围<br/>-缩小范围<br/>-实现细节问题<br/>-证据冲突<br/>-纯文案修改]

    C --> D{是否影响 G1 方案判断}

    D -->|不影响| D1[轻量响应<br/>-解释为什么不影响方案<br/>-必要时只改非方案级描述<br/>-不重跑完整 G1<br/>-不改变目标资产/口径/链路/风险]
    D1 --> Z[等待用户确认当前 checklist]

    D -->|影响| E[定位被影响的旧假设<br/>-业务目标是否变化<br/>-字段口径是否变化<br/>-来源是否变化<br/>-链路是否变化<br/>-开发范围是否变化<br/>-新建/复用判断是否变化<br/>-风险确认是否变化]

    E --> F{影响类型分流}

    F -->|业务目标变化| F1[从需求要素重新分析<br/>-业务问题<br/>-分析主题<br/>-业务域<br/>-消费方<br/>-期望产出<br/>-是否属于已有业务主题]

    F -->|字段口径变化| F2[重跑字段与口径检查<br/>-字段/指标/维度名称<br/>-业务语义<br/>-原子指标+修饰条件<br/>-公式/聚合方式<br/>-同名不同义/同义不同名]

    F -->|来源变化| F3[重跑来源可信度检查<br/>-来源表/字段是否存在<br/>-是否能覆盖目标语义<br/>-PRD/wiki/raw/platform 是否冲突<br/>-是否需要用户确认 source of truth]

    F -->|链路变化| F4[重跑数据链路检查<br/>-来源到加工到消费是否完整<br/>-是否已有相关表/数据集<br/>-SLA/粒度/下游是否完整<br/>-是否存在链路缺口]

    F -->|开发范围变化| F5[重跑开发范围圈选与收敛<br/>-目标表<br/>-目标数据集<br/>-DataPi<br/>-Dorado/Oceanus 任务<br/>-来源资产/消费资产<br/>-本次真正要改哪个资产]

    F -->|新建/复用判断变化| F6[重跑资产路线判断<br/>-是否需要新建表/新建资产<br/>-是否安全复用存量<br/>-主题/粒度/口径/下游影响<br/>-公共层/明细层/中间层/汇总层定位]

    F -->|风险确认变化| F7[重算风险与确认项<br/>-哪些风险已闭合<br/>-哪些风险被新信息放大<br/>-哪些风险需要合并<br/>-哪些风险需要新增]

    F -->|只是实现细节| F8[不改 G1 方案<br/>-记录为后续实现注意项<br/>-必要时交给后续阶段<br/>-G1 不展开 SQL/DDL/发布细节]

    F1 --> G[重新查证据<br/>-PRD<br/>-wiki<br/>-raw<br/>-platform<br/>-playbook]
    F2 --> G
    F3 --> G
    F4 --> G
    F5 --> G
    F6 --> G
    F7 --> G

    G --> H{证据是否足够且无冲突}

    H -->|否| H1[形成新的确认项<br/>-旧判断是什么<br/>-新信息是什么<br/>-冲突或缺口是什么<br/>-需要用户确认什么]
    H -->|是| I[生成修订后方案判断<br/>-保留仍成立的结论<br/>-推翻不成立的结论<br/>-新增目标资产/口径/链路/范围判断<br/>-更新新建/复用路线]

    H1 --> J[更新 playbook-list.json 如有必要]
    I --> J

    J --> K[重写 demand-analysis-checklist.md<br/>-不是局部 patch<br/>-按当前证据重写相关章节<br/>-保留最终用户可审核形态]

    K --> L[输出 revision summary<br/>-本轮反馈类型<br/>-被影响的旧假设<br/>-重新查了哪些证据<br/>-哪些结论改变<br/>-哪些结论保持<br/>-剩余待确认项]

    L --> Z
```

### Old-Assumption Impact Audit

The most important step in revision mode is to locate which previous assumptions were affected. Use this audit before editing the checklist:

```mermaid
flowchart TD
    A[定位被影响的旧假设] --> B{业务目标是否变化}
    A --> C{字段口径是否变化}
    A --> D{来源是否变化}
    A --> E{链路是否变化}
    A --> F{开发范围是否变化}
    A --> G{新建/复用判断是否变化}
    A --> H{风险确认是否变化}

    B -->|是| B1[重跑需求要素与业务目标抽取]
    C -->|是| C1[重跑字段与口径检查]
    D -->|是| D1[重跑来源可信度检查]
    E -->|是| E1[重跑现有数据链路检查]
    F -->|是| F1[重跑开发范围圈选与收敛]
    G -->|是| G1[重跑新建/复用资产路线判断]
    H -->|是| H1[重算风险与确认项]

    B -->|否| Z[保留旧假设]
    C -->|否| Z
    D -->|否| Z
    E -->|否| Z
    F -->|否| Z
    G -->|否| Z
    H -->|否| Z

    B1 --> R[汇总影响范围并重新复审方案]
    C1 --> R
    D1 --> R
    E1 --> R
    F1 --> R
    G1 --> R
    H1 --> R
    Z --> R
```

Audit rules:

- Do not assume a user correction is local. A source change can also change lineage, carrier asset, new-vs-reuse judgment, and risk items.
- Do not assume user dissatisfaction is vague. Translate it into the exact old assumptions it challenges, or ask the caller for the missing feedback target.
- If the feedback changes only implementation mechanics, such as SQL shape, rollout batch, field order, release mechanics, or validation query form, keep G1 unchanged and mark the item for a later stage.
- If any affected assumption depends on missing evidence, search PRD / wiki / raw / platform / playbook before deciding.

### Scoped Rerun

Revision mode should rerun only the minimum safe G1 subflow, but it must rerun enough downstream checks to keep the route coherent.

| Feedback impact | Minimum rerun scope | Must also re-check |
|---|---|---|
| Business goal / consumer changed | Requirement elements and business goal. | Business direction, target assets, data lineage, new-vs-reuse judgment, risk items. |
| Field / metric / dimension semantics changed | Rebuild the metric / dimension demand map. | Complete lineage, source SQL / expression, formula / aggregation, carrier asset scope, risk items. |
| Dimension set or observation grain changed | Dimension-first route check. | Join path, entity level, row expansion, metric additivity, existing dataset / table grain, reuse safety. |
| Source table / source field changed | Source credibility check. | Complete lineage, existing assets, target scope, new-vs-reuse judgment. |
| Existing table / dataset candidate changed | Complete lineage check and development scope selection. | Grain, SLA, downstream impact, reuse safety, upstream SQL semantics. |
| Development scope expanded or reduced | Candidate scope selection and scope narrowing. | New-vs-reuse judgment, impacted checklist sections, risks. |
| New-vs-reuse decision challenged | Asset route judgment. | Business theme, grain, semantics, downstream impact, layer positioning. |
| Risk item answered or challenged | Risk recomputation. | Whether the answer closes the risk, creates new conflicts, or requires checklist rewrite. |
| Pure wording / typo / formatting feedback | No rerun. | Ensure the edit does not change scheme meaning. |
| Implementation detail only | No G1 rerun by default. | Record as later-stage note only if the caller needs it. |

Scoped rerun output requirements:

- State whether the rerun was full or scoped.
- State which old assumptions were kept, changed, or newly introduced.
- Update `playbook-list.json` if the feedback changes business direction, relevant assets, playbook relevance, or route decision use.
- Rewrite affected checklist sections so the document remains internally consistent; do not append contradictory notes to the old conclusion.
- Return the revised checklist to the user for approval. Do not mark G1 as approved without explicit user confirmation.

### Three-Layer Loop Design

G1 revision uses a three-layer loop. The workflow controls when to reopen G1; G1 controls the scheme reasoning loop; the user controls approval.

```mermaid
flowchart LR
    A[Workflow 外循环<br/>-识别用户反馈<br/>-判断是否 reopen G1<br/>-保存 state 和产物路径<br/>-阻止未确认方案进入后续阶段] --> B[G1 Revision 内循环<br/>-旧假设审计<br/>-scoped rerun<br/>-重新查证据<br/>-复审方案<br/>-更新 checklist]
    B --> C[Human Checkpoint<br/>-用户 approve<br/>-用户 edit<br/>-用户 reject<br/>-用户补充新信息]
    C -->|approve| D[G1 PASS/WARN<br/>-记录 decision 和 decider<br/>-允许进入后续阶段]
    C -->|edit/reject/new info| A
```

Layer responsibilities:

- `Workflow 外循环`: detect whether a user message is new feedback on the current G1 checklist, reopen G1 when needed, keep `state.json` consistent, and prevent accidental progress to later stages.
- `G1 Revision 内循环`: perform assumption audit, scoped rerun, evidence lookup, playbook update, checklist rewrite, and revision summary.
- `Human Checkpoint`: make the final scheme decision. The user can approve, edit, reject, or add new information. Any edit / reject / new information returns to the workflow loop.

Revision summary format:

```text
G1 revision summary:
- feedback_type: <新增事实|修正事实|质疑判断|新增范围|缩小范围|证据冲突|实现细节|文案修改>
- rerun_scope: <full|scoped: business_goal|field_semantics|source|lineage|scope|new_vs_reuse|risk>
- changed_assumptions: <list>
- kept_assumptions: <list>
- evidence_checked: <PRD/wiki/raw/platform/playbook paths or names>
- updated_artifacts: <playbook-list.json and/or demand-analysis-checklist.md>
- pending_confirmations: <count and short labels>
```

## Inputs

Accept any combination of:

- PRD / one-pager / user message / Lark link / pasted requirement.
- Existing local raw references, SQL snippets, screenshots, or previous working docs.
- Candidate table, dataset, metric, dimension, pipeline, DataPi, Dorado, Aeolus, Hive, or DataHub names.
- Optional business direction and expected output target.

If a required fact cannot be discovered from provided material, wiki, raw, or platform evidence, mark it `待用户确认` instead of inventing a value.

## Required Discovery

1. Select `initial_mode` or `revision_mode` before doing any analysis. If a current G1 checklist exists and the user provides feedback, use `revision_mode`; do not silently fall back to a shallow checklist edit.
2. Run the goal-first core triage above and keep the result internal unless a route decision requires user confirmation. Do not run the old "PRD方案 -> candidate asset -> implement" flow.
3. Extract and stabilize the requested goal package before treating the PRD's proposed solution as a route. The goal package includes business goal, consumption form, target / candidate assets, metrics, dimensions, fields, filters, time range, expected grain, consumer surface, expected output, and known exclusions. If target fields or assets are missing, supplement them from provided context / read-only evidence when possible; if still unresolved, record them as `待确认`.
4. When the goal package is incomplete or PRD口径 / field derivation is ambiguous, read necessary online SQL / dataset model / DataPi expression / producer code to supplement dimensions, metrics, formulas, filters, joins, group by keys, and field derivations. Unsupported formula details remain `待确认`.
5. Then start evidence discovery from lineage. Search relevant pipeline / lineage pages first, then read connected table / dataset / metric / dimension / playbook pages. If no lineage page exists, record missing lineage coverage and search related assets directly.
6. Treat dimensions as route-driving inputs after the lineage path is visible: check grain, join path, entity level, row expansion, metric additivity, and required filters for each one.
7. At every triage judgment, if any required evidence is missing, search wiki / raw / platform / playbook and read necessary SQL / model / expression evidence before deciding. This applies especially to business theme, asset existence, table grain, metric口径, dimension path, source table, data range, SLA, downstream impact, Fabric / semantic-layer suitability, and stable consumer boundary.
8. In `revision_mode`, first perform the old-assumption impact audit and decide the scoped rerun path. A user feedback item may affect multiple assumptions; rerun every affected downstream check needed to keep the scheme coherent.
9. Identify candidate business direction, usually from `wiki/<business>/` coverage and requirement keywords. If multiple business directions are plausible, scan all plausible directions and return a `workflow_input_request` for the caller to resolve the business boundary.
10. Search existing wiki pages before asking for missing information. Search broadly first, then read specific pages that appear relevant:

   ```bash
   find wiki -maxdepth 3 -type f \( \
     -path '*/tables/*' -o -path '*/datasets/*' -o -path '*/metrics/*' -o \
     -path '*/dimensions/*' -o -path '*/pipelines/*' -o -path '*/topics/*' -o \
     -path '*/playbooks/*' \
   \) | sort
   rg -n "<requirement_keyword>|<asset_name>|<metric_name>|<dimension_name>" wiki raw
   ```

11. Read the specific wiki pages that appear relevant; do not rely only on filenames. Prefer more rather than fewer related links when the route is uncertain, because missing context can cause the scheme to be wrong.
12. Scan the relevant business playbook directory and index before finalizing the route:

   ```bash
   find "wiki/<business>/playbooks" -maxdepth 2 -type f | sort
   test -f "wiki/<business>/playbooks/index.md" && sed -n '1,220p' "wiki/<business>/playbooks/index.md"
   rg -n "<requirement_keyword>|<asset_name>|<metric_name>|<dimension_name>|fabric|维度|粒度|口径|截断|同步|SLA|下游" "wiki/<business>/playbooks"
   ```

   If `business_direction` is uncertain, scan every plausible `wiki/*/playbooks/` directory and mark the business boundary as unresolved.
13. Produce or update `requirement/<需求名>/playbook-list.json` before producing the checklist. The JSON must include every possibly relevant playbook discovered from the relevant business `playbooks/` directory, including low-confidence candidates when they may change the route.
14. For candidate existing tables / datasets, read or infer the business theme, grain, known data range, SLA, downstream impact, and stable-consumer boundary from wiki/raw/platform evidence. Missing wiki coverage is itself a G1 finding.
15. For candidate carriers and source assets, use the SQL / dataset model / DataPi expressions / producer code from the early code-caliber step and supplement further only when wiki/raw summaries are insufficient to prove metric口径 or dimension path. If access is missing, write the blocked evidence into `执行前置条件`.
16. If the requirement mentions DataPi / Dorado / Aeolus / Hive / DataHub facts that are not in wiki/raw, collect read-only platform evidence when available, or list the exact missing evidence.
17. For every target dataset or stable consumption surface, check whether adding the requested dimension or grain is feasible at the current grain and stability boundary. Do not assume a dataset can accept a new dimension. If the new dimension may change grain, duplicate rows, break metric additivity, or conflict with a stable consumption surface, make it a scheme-level `风险与确认项`.
18. For every requested metric / dimension, state whether existing lineage covers it, covers it only after exposure / transformation, lacks semantics, lacks source, or is unsafe to reuse. This coverage result should drive the route even when the visible checklist stays compact.
19. Re-review both new-asset and existing-asset routes after the goal package, SQL/model evidence, wiki pages, raw evidence, platform evidence, and `playbook-list.json` are available. Only then write or revise `demand-analysis-checklist.md`.

## Development Type Rules

The user-visible development type has only two stable values:

| Type | Use when |
|---|---|
| `新增` | The requirement needs a new physical table, view, dataset, DataPi exposure, or other new durable data asset. |
| `存量` | The requirement modifies, extends, exposes, syncs, or clarifies existing assets, even when the change is complex. |

If the type cannot be safely determined, set `development_type: "待确认（新增/存量）"` in frontmatter and ask the user to choose in `风险与确认项`. Do not use richer enum values such as `existing_lineage_iteration` or `new_table_or_dataset` in the user-facing properties.

More specific concerns, such as口径语义、跨区同步、回溯、schema 变更, should appear as concise route/risk text only when they affect confirmation. They are not separate `development_type` values.

## Required Output

Produce a demand-analysis document or chat block with the shape below. When called by a workflow-agent, write the G1 artifacts in the requirement-name workspace:

```text
requirement/<需求名>/playbook-list.json
requirement/<需求名>/demand-analysis-checklist.md
```

Artifact budget:

- G1's required durable artifacts are `playbook-list.json` and `demand-analysis-checklist.md`.
- Do not create other G1 sidecar files such as field allocation sheets, copied platform dumps, SQL drafts, or separate P0 question files unless the current user explicitly asks for that specific artifact.
- In `revision_mode`, do not create a separate revision artifact by default. Put the final revised scheme in the same `demand-analysis-checklist.md` and return the revision summary in chat or the caller's gate summary. Only create a separate revision note if the current user explicitly asks for it.
- The body of the G1 artifact is only for user confirmation. Do not add internal audit sections, evidence indexes, process tables, detailed analysis, SQL, DDL, validation plans, or full field inventories.
- Keep the G1 artifact compact and readable. Target 35-70 lines and avoid exceeding 90 lines unless the user explicitly asks for a longer checklist.
- Use a plain Markdown visual style inspired by concise cards: short title, one-line basis, note properties in frontmatter, simple tables, and highlighted risk blocks. Do not build frontend/HTML/CSS or decorative UI.
- Reference evidence only inside the sentence that needs it, using short names such as PRD, DataPi, target table, or wiki page. Do not create a separate evidence section.
- If a long inventory, diagram, platform dump, or auxiliary analysis is required before G1 can decide the route, return a `workflow_input_request` that states the missing input, why it blocks G1, and the expected returned artifact.
- G1 should not ask about implementation choices that do not change the overall plan, such as clone-vs-direct rollout, exact SQL, field ordering, validation query shape, release batch, or rollback mechanics.

`playbook-list.json` structure:

```json
{
  "requirement_name": "<需求名>",
  "business_direction": "<business or 待确认>",
  "scan_paths": ["wiki/<business>/playbooks/index.md", "wiki/<business>/playbooks/"],
  "query_terms": ["<requirement_keyword>", "<asset_name>", "<metric_or_dimension>"],
  "playbooks": [
    {
      "path": "wiki/<business>/playbooks/<file>.md",
      "title": "<playbook title>",
      "relevance": "high|medium|low",
      "matched_terms": ["<term>"],
      "why_relevant": "<why this may affect route choice>",
      "route_decision_use": "<new_vs_reuse|add_dimension|add_grain|add_metric|change_semantics|source_or_sync|risk_only>",
      "used_in_checklist": true
    }
  ],
  "missing_or_unreadable": [
    {
      "path": "<path>",
      "reason": "<not_found|permission|ambiguous_business_direction>"
    }
  ]
}
```

Workspace naming rules:

- Use a visible top-level `requirement/` directory, not hidden `requirement/`.
- Use the human-readable Chinese requirement name as the child directory. Do not use PRD tokens, random IDs, or English-only slugs as the workflow folder when a Chinese requirement name is known.
- If the requirement name is not yet known, return it as a `workflow_input_request`; once confirmed, the caller should create or migrate to `requirement/<需求名>/`.

Standalone runs may answer in chat unless the user asks for a local artifact.

Checklist content contract:

- Use `references/demand-analysis-checklist.md` as the single source of truth for the visible checklist shape, frontmatter fields, table columns, lineage diagram rules, source table rules, risk confirmation scope, and generation constraints.
- Do not duplicate or invent another checklist structure in this skill. If the template and this skill conflict, follow the template for visible output shape and follow this skill for G1 responsibility / discovery / mode selection boundaries.
- The checklist should cite the most relevant wiki pages and playbooks inline in the sentence or table row they support. Do not create a separate evidence index section in the checklist; the complete playbook list belongs in `playbook-list.json`.
- The checklist must make uncertainty explicit. If a choice cannot be safely decided from PRD, wiki, raw, read-only platform evidence, or explicit user wording, do not choose it silently. Put it under `风险与确认项` or `执行前置条件` as something the user must confirm.

## Output Format

When producing a file, use `references/demand-analysis-checklist.md` as the exact visible shape and set `artifact_status: READY` only after the checklist is complete enough for workflow review. If unresolved P0 confirmation items remain, the file may still be `READY` for G1 `NEEDS_HUMAN`, but every unresolved item must appear under `风险与确认项` or `执行前置条件`.

If an input or auxiliary artifact is required before the checklist can be safely written, return this block to the caller and stop:

```text
workflow_input_request:
  from: g1-demand-analysis-and-clarification
  needed_input: <缺失输入或辅助产物>
  reason: <为什么它会影响 G1 路线判断>
  expected_artifact: <期望返回的文件/链接/结构化结果>
  blocks_checklist: true
```

When answering in chat, use concise headings:

1. `目标开发资产`
2. `指标 / 维度与口径`
3. `涉及的数据链路`
4. `数据来源`（仅有必要时）
5. `风险与确认项`
6. `执行前置条件`

## Boundaries

- Do not modify `wiki/` or `WIKI-LOG.md` unless the current user message explicitly includes `ingest` and the caller switches to the project ingest workflow.
- Do not write detailed implementation plans, DDL, validation SQL, full per-field inventories, acceptance reports, or final delivery docs unless the user explicitly asks for a separate G1-side artifact.
- Do not add visible sections outside the template. In particular, do not add `结论概览`, `详细分析`, `过程确认项`, `Evidence`, `Open Questions`, `G1 Gate Decision`, `开发范围契约`, `证据索引`, or a visible inline tag row for type/business/pending confirmations.
- Do not follow the PRD's proposed technical plan as the development route unless lineage / SQL / existing asset analysis proves it is the right route. PRD implementation suggestions are evidence to evaluate, not instructions to obey.
- Do not decide new assets before the goal package is explicit, necessary SQL/model evidence has been checked, and complete lineage has been analyzed. New table, new dataset, or new source is a fallback after existing assets fail coverage or reuse-safety checks.
- Do not treat metric口径 in a PRD as complete when it is underspecified. Supplement it from existing SQL / expressions / model code when possible, and mark unsupported formula details as missing.
- Do not underweight dimensions. A dimension request can change grain, join path, row count, additivity, and downstream contracts; it must be analyzed before choosing the carrier asset.
- Do not treat adding a dimension to a dataset as automatically safe. Always check the dataset's grain and stable consumption boundary; if the added dimension can change grain or metric behavior, ask at G1.
- Do not treat existing table reuse as automatically safe. First evaluate business theme match, grain match, semantic fit, downstream impact, and public-layer suitability; if any route-changing condition fails, explicitly propose or ask about a new table / asset route.
- Do not show the internal goal-first core triage as a separate checklist section. Fold its conclusions into the required template sections.
- Do not ask broad free-form questions. If decisions block classification or continuation, return structured required confirmation items to the caller.
- Do not treat a wiki page as complete just because a filename matches; read the page and record coverage gaps.
- Do not skip `playbook-list.json`; if no playbook is relevant, write an empty `playbooks` array with scan paths and query terms.
- Return the analysis result and unresolved confirmations, but do not treat analysis completion as user approval. After every generated or revised checklist, the caller must wait for explicit approval of the current checklist / scheme.
