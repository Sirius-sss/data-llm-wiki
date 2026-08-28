---
name: g1-demand-analysis-and-clarification
description: "Analyze a data-platform requirement against local wiki, raw evidence, and related playbooks, then produce a scheme-level demand clarification checklist. Use when the user wants requirement type, assets, lineage, source, business-scope, reuse-vs-new-asset, and risk confirmations before detailed work."
packageType: data-dev
---

# Demand Analysis And Clarification

Use this G1 instruction for demand clarification. Its job is to convert a PRD, user request, or rough development idea into a fully considered, user-facing confirmation checklist: enough of an overall development route to check whether the plan is viable, plus only the user confirmations that affect whether the plan itself is correct.

This skill does not implement code, write SQL / DDL, publish assets, or ingest wiki pages. If wiki coverage is missing, record the missing coverage and ask the caller for the missing input or an explicit `ingest` decision.

## G1 Responsibility

G1 owns the full demand-clarification thinking for the current requirement. Before writing the checklist, it must decide the scheme-level route that the user needs to check:

- Whether the requirement should reuse existing assets or create a new durable asset.
- Which target assets carry the change, and whether each asset is new or existing.
- Whether the requested change is mainly adding dimensions, adding grain, adding metrics, changing metric / field semantics, exposing an asset, or a combination.
- Whether existing asset reuse is safe for business theme, grain, source semantics, downstream consumption, and stable metric additivity.
- Which uncertainties are user-owned decisions that can change the route.

If G1 cannot complete a required analysis because an input, artifact, or auxiliary result is missing, return a structured `workflow_input_request` to the caller. Do not execute missing auxiliary work from inside G1, and do not create extra side-channel tasks.

## G1 Execution Modes

G1 has two execution modes. Use one skill and one checklist contract; do not create a separate revision skill.

| Mode | Trigger | Required inputs | Core action | Output |
|---|---|---|---|---|
| `initial_mode` | First pass for a PRD, user request, or rough development idea. | PRD / user message / candidate assets / local wiki and raw evidence. | Run the full demand-development triage from requirement elements to checklist. | `playbook-list.json` and `demand-analysis-checklist.md`. |
| `revision_mode` | The user reviews a G1 checklist and provides new facts, objections, corrections, dissatisfaction, or questions that may change the scheme. | Current checklist, current `playbook-list.json`, workflow state, user feedback, and new evidence. | Audit which old assumptions are affected, choose scoped rerun paths, re-check evidence, revise the checklist, and return a revision summary. | Updated `playbook-list.json` if needed, updated `demand-analysis-checklist.md`, and a concise revision summary for user confirmation. |

Mode selection rules:

- Start with `initial_mode` when no current G1 checklist exists for the requirement.
- Use `revision_mode` when a checklist exists and the user supplies feedback, new context, or a challenge to the current route.
- Do not handle revision feedback as a shallow text patch unless it is explicitly non-scheme-level, such as typo fixes or wording clarification that does not affect target assets, semantics, lineage, scope, new-vs-reuse judgment, or risk items.
- Both modes end at a human checkpoint. G1 completion does not mean approval; after every initial or revised checklist, the caller must wait for explicit user approval.

## Initial Mode: Demand Development Triage

When analyzing a warehouse / data-platform requirement, follow this demand-development thinking flow. It is derived from the user-provided mind map and should be used as the internal reasoning order before writing any checklist.

Run this triage before producing the first `demand-analysis-checklist.md`:

1. Extract requirement elements and business goal first. Do not start by choosing `新增` / `存量`; first understand the business question, analysis theme, business domain, consumer, expected output, candidate metrics / dimensions / fields, candidate tables / datasets, why this demand exists, what business / product / analytics problem it solves, and whether it belongs to an existing business theme.
2. Check development fields and semantics before deciding the asset route. Confirm whether field / metric / dimension names are clear, business semantics are explicit, derived metrics can be decomposed into atomic metrics plus modifiers, and existing source tables / fields can be found.
3. Check whether the field semantics and sources are credible. If names are ambiguous, source is missing,同名不同义 / 同义不同名 exists, or the available source cannot cover the requested semantics, record it as a route-changing risk or request missing evidence from the caller.
4. Check the existing data lineage. Determine whether related tables, datasets, metrics, dimensions, SLA, grain, downstream consumers, and source -> process -> target asset -> consumer path already exist and are complete enough to support a route decision.
5. Select and narrow the development scope before deciding whether to create a new asset. Identify candidate target assets, source assets, and consumer assets, then narrow the true development carriers: table, dataset, dashboard, DataPi asset, Dorado / Oceanus task, or another stable consumption surface.
6. Only after business goal, field semantics, source credibility, lineage completeness, and target scope are understood, decide whether a new table or durable asset is required.
7. If a new table / asset is needed, explain the scheme-level reason in the target asset and lineage sections. Common triggers:
   - The demand is for a new analysis theme or business domain.
   - Existing assets have a business theme mismatch.
   - Existing assets have an incompatible grain.
   - Existing asset semantics / metric口径 are not suitable for reuse.
   - Changing the existing asset would have broad downstream impact.
   - The route needs a new public/detail/intermediate/summary layer asset.
8. If a new table / asset is not needed, explain why reuse is safe. Common evidence:
   - Business theme matches the existing asset.
   - Grain is consistent or the route does not change consumer-visible grain.
   - Source can be traced to table / field / expression / platform semantics.
   - Downstream impact is controlled.
   - The change will not break core口径 or stable consumer boundaries.
9. For existing-asset routes, classify the main change intent and evaluate the matching risk:
   - `加维度`: evaluate whether to directly join, join upstream then pass through, process dimension logic, or use dataset Fabric / semantic-layer exposure; check dimension semantics, grain impact, row-count changes, metric additivity, and DSL/code paths when relevant.
   - `加粒度`: evaluate whether the table / dataset can safely add the grain; if not, route toward a new table / asset. The wiki should contain table grain information; if not, mark coverage as missing.
   - `加指标`: evaluate metric口径; split derived metrics into atomic metrics and modifiers; confirm source fields, expression, business semantics, and aggregation method where available.
   - `改口径`: clarify what semantic change is required, which fields / metrics / downstream consumers may be affected, and what evidence is needed before the route can be considered safe.
   - `暴露/同步/消费变更`: evaluate dataset, dashboard, DataPi, Dorado / Oceanus, NexDE, and cross-region sync impacts.
10. Regardless of whether the route is new-asset or existing-asset reuse, re-review the route with all gathered PRD / wiki / raw / platform / playbook evidence before writing outputs.
11. Convert the result into checklist content:
   - The route choice and scoped target assets go into `一、目标开发资产` and `三、涉及的数据链路`.
   - Metric / dimension semantics go into `二、指标 / 维度与口径`.
   - Source-of-truth paths go into `四、数据来源`.
   - Route-changing uncertainty goes into `五、风险与确认项`.
   - Missing prerequisite evidence or permissions go into `六、执行前置条件`.

Do not expose this triage as a separate visible section in the generated checklist. The user-facing checklist should show the resulting route and only the decisions that matter.

Internal thinking flow. Every judgment node in this graph carries the same rule: if current evidence is insufficient, search PRD / wiki / raw / platform / playbook before deciding; if evidence is still missing or conflicting, keep the decision as `待确认` and write it into the checklist risk section.

```mermaid
flowchart LR
    A[需求输入<br/>-PRD<br/>-用户描述<br/>-截图/链接<br/>-候选资产] --> B[需求要素与业务目标抽取<br/>-业务问题<br/>-分析主题<br/>-业务域<br/>-消费方<br/>-期望产出<br/>-候选指标/维度/字段<br/>-候选表或数据集<br/>-为什么要做这个需求<br/>-要解决什么分析/经营/产品问题<br/>-是否属于已有业务主题]

    B --> C[开发字段与口径检查<br/>-字段/指标/维度名称是否清楚<br/>-业务口径是否明确<br/>-是否能拆成原子指标+修饰条件<br/>-存量来源是否能找到<br/>-缺证据先查 PRD/wiki/raw/platform/playbook]

    C --> D{字段口径与来源是否可信}
    D -->|否| D1[记录口径/来源风险<br/>-口径缺失<br/>-来源缺失<br/>-同名不同义<br/>-同义不同名<br/>-来源无法覆盖目标语义<br/>-写入风险与确认项]
    D -->|是| E[检查现有数据链路<br/>-是否已有相关表<br/>-是否已有相关数据集<br/>-是否已有相关指标/维度<br/>-链路是否覆盖来源到加工到消费<br/>-是否有 SLA/粒度/下游信息<br/>-缺证据先查资料]

    D1 --> E

    E --> F{现有链路是否完整且可复用}
    F -->|不完整或未知| F1[标记链路缺口<br/>-缺来源<br/>-缺加工表<br/>-缺目标资产<br/>-缺下游消费<br/>-缺 SLA<br/>-缺粒度<br/>-缺口径证据]
    F -->|完整| G[圈选候选开发范围<br/>-目标表<br/>-目标数据集<br/>-目标看板<br/>-DataPi asset<br/>-Dorado/Oceanus 任务<br/>-来源资产<br/>-消费资产]

    F1 --> G

    G --> H[开发范围收敛<br/>-本次真正要改哪个资产<br/>-表层是否新增字段/改口径/改粒度/新建表<br/>-数据集是否暴露维度/指标/筛选/语义层<br/>-看板或 DataPi 是只消费还是也要改口径]

    H --> I{是否需要新建表/新建资产}

    I -->|需要| J[确认新建原因<br/>-全新分析主题<br/>-现有业务主题不匹配<br/>-现有粒度不匹配<br/>-现有口径不适合复用<br/>-改动会影响大量下游<br/>-需要公共层/明细层/中间层/汇总层新资产]
    J --> K[新建资产方案复审<br/>-新资产承载哪些核心维度/指标<br/>-来源表是否明确<br/>-目标粒度是否明确<br/>-SLA 是否明确<br/>-下游消费边界是否明确]

    I -->|不需要| L[确认存量复用安全<br/>-业务主题一致<br/>-粒度一致或不改变消费粒度<br/>-来源可追溯<br/>-口径兼容<br/>-下游影响可控]

    L --> M{判断主要变化类型}
    M -->|加维度| M1[维度接入评估<br/>-直接 join<br/>-上游加工<br/>-下游透传<br/>-Fabric/语义层<br/>-是否改变粒度/行数/指标可加性]
    M -->|加粒度| M2[粒度变更评估<br/>-当前表粒度是否允许扩展<br/>-当前数据集粒度是否允许扩展<br/>-是否影响总量 diff<br/>-不安全则回到新建资产路线]
    M -->|加指标| M3[指标新增评估<br/>-拆原子指标和修饰词<br/>-核对来源字段<br/>-核对表达式<br/>-核对业务语义<br/>-核对聚合方式]
    M -->|改口径| M4[口径变更评估<br/>-语义变化是什么<br/>-影响哪些字段<br/>-影响哪些指标<br/>-影响哪些下游]
    M -->|暴露/同步/消费变更| M5[消费链路评估<br/>-数据集影响<br/>-看板影响<br/>-DataPi 影响<br/>-Dorado/Oceanus 影响<br/>-跨区同步影响]

    K --> N[结合 PRD/wiki/raw/platform/playbook 复审方案]
    M1 --> N
    M2 --> N
    M3 --> N
    M4 --> N
    M5 --> N

    N --> O[生成 playbook-list.json<br/>-列出可能影响方案判断的 playbook]
    O --> P[生成 demand-analysis-checklist.md<br/>-目标资产<br/>-字段口径<br/>-数据链路<br/>-数据来源<br/>-风险确认<br/>-执行前置条件]
```

Step execution details:

1. `需求要素与业务目标抽取`: identify what the user is actually asking to answer or build. Extract business problem, analysis theme, business direction, consumer, expected output, candidate metrics / dimensions / fields, and any mentioned tables / datasets. Also state why the demand exists and whether it appears to belong to an existing wiki business theme.
2. `开发字段与口径检查`: normalize each requested metric / dimension / field into a clear name, business meaning, source expectation, and formula / aggregation shape when applicable. For derived metrics, split atomic metrics and modifiers before judging the carrier asset.
3. `字段口径与来源是否可信`: compare PRD wording, wiki, raw SQL, platform metadata, and playbooks. If a source is traceable and not conflicting, use it; if it is absent, ambiguous, or semantically insufficient, record the exact missing decision under `风险与确认项`.
4. `检查现有数据链路`: search whether the related source tables, intermediate / summary tables, datasets, metrics, dimensions, SLA, grain, and downstream consumers already exist. The output must distinguish "asset not found" from "asset exists but wiki coverage is incomplete".
5. `圈选候选开发范围`: identify all plausible carriers, then separate source assets, development target assets, and consumer assets. Candidate assets may include physical tables, datasets, dashboards, DataPi assets, Dorado / Oceanus tasks, or other stable consumption surfaces.
6. `开发范围收敛`: reduce candidate assets to the smallest safe development scope. Decide whether the table layer changes, dataset layer changes, semantic exposure changes, or only consumer-facing configuration changes.
7. `是否需要新建表/新建资产`: make this decision only after the previous evidence checks. New asset decisions must be based on business theme, grain, source semantics, downstream impact, and layer positioning, not on user wording alone.
8. `新建资产方案复审`: for a new asset route, confirm source table, target grain, carried core dimensions / metrics, SLA, downstream consumption boundary, and whether the asset should be public/detail/intermediate/summary layer.
9. `确认存量复用安全`: for an existing route, prove that reuse is safe for theme, grain, source traceability,口径 compatibility, downstream impact, and stable consumer boundary. If any one of these is unsafe, either route back to new asset or create a user confirmation item.
10. `判断主要变化类型`: classify the route as adding dimensions, adding grain, adding metrics, changing semantics, or exposure / sync / consumer changes. Mixed routes are allowed, but the checklist must make the primary carrier and risk clear.
11. `结合 PRD/wiki/raw/platform/playbook 复审方案`: before writing any final checklist, re-run the full route against gathered evidence and `playbook-list.json`. Do not let an early branch decision bypass final review.
12. `生成 playbook-list.json` and `demand-analysis-checklist.md`: first write all possibly relevant playbooks, then write the user-facing checklist. The checklist is the final G1 output and must contain target assets, field semantics, lineage actions, data sources, route-changing risks, and execution prerequisites.

## Revision Mode: Feedback Rethinking Loop

Use `revision_mode` when the user reacts to an existing G1 checklist with new information, dissatisfaction, a correction, an objection, or a question that may affect the scheme. Revision mode is not a direct checklist patch. It is a controlled loop: read state, audit assumptions, rerun the necessary parts of G1, revise outputs, and ask the user to confirm again.

Revision mode must preserve continuity:

- Read the current `requirement/<需求名>/demand-analysis-checklist.md`.
- Read the current `requirement/<需求名>/playbook-list.json`.
- Read the workflow `state.json` when available to understand current gate status and previous confirmation state.
- Treat user feedback as a new observation in the loop, not as an instruction to blindly overwrite the old plan.
- Compare the feedback against the old scheme-level assumptions before deciding what to rerun.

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

    F -->|开发范围变化| F5[重跑开发范围圈选与收敛<br/>-目标表<br/>-目标数据集<br/>-看板/DataPi<br/>-Dorado/Oceanus 任务<br/>-来源资产/消费资产<br/>-本次真正要改哪个资产]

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
| Field / metric / dimension semantics changed | Development field and semantics check. | Source credibility, formula / aggregation, carrier asset scope, risk items. |
| Source table / source field changed | Source credibility check. | Data lineage, existing assets, target scope, new-vs-reuse judgment. |
| Existing table / dataset / dashboard candidate changed | Data lineage check and development scope selection. | Grain, SLA, downstream impact, reuse safety. |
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
2. Run the demand-development mind map triage above and keep the result internal unless a route decision requires user confirmation.
3. At every triage judgment, if any required evidence is missing, search wiki / raw / platform / playbook before deciding. This applies especially to business theme, business domain, asset existence, table grain, metric口径, dimension path, source table, data range, SLA, downstream impact, Fabric / semantic-layer suitability, and stable consumer boundary.
4. In `revision_mode`, first perform the old-assumption impact audit and decide the scoped rerun path. A user feedback item may affect multiple assumptions; rerun every affected downstream check needed to keep the scheme coherent.
5. Identify candidate business direction, usually from `wiki/<business>/` coverage and requirement keywords. If multiple business directions are plausible, scan all plausible directions and return a `workflow_input_request` for the caller to resolve the business boundary.
6. Search existing wiki pages before asking for missing information. Search broadly first, then read specific pages that appear relevant:

   ```bash
   find wiki -maxdepth 3 -type f \( \
     -path '*/tables/*' -o -path '*/datasets/*' -o -path '*/metrics/*' -o \
     -path '*/dimensions/*' -o -path '*/pipelines/*' -o -path '*/topics/*' -o \
     -path '*/playbooks/*' \
   \) | sort
   rg -n "<requirement_keyword>|<asset_name>|<metric_name>|<dimension_name>" wiki raw
   ```

7. Read the specific wiki pages that appear relevant; do not rely only on filenames. Prefer more rather than fewer related links when the route is uncertain, because missing context can cause the scheme to be wrong.
8. Scan the relevant business playbook directory and index before finalizing the route:

   ```bash
   find "wiki/<business>/playbooks" -maxdepth 2 -type f | sort
   test -f "wiki/<business>/playbooks/index.md" && sed -n '1,220p' "wiki/<business>/playbooks/index.md"
   rg -n "<requirement_keyword>|<asset_name>|<metric_name>|<dimension_name>|fabric|维度|粒度|口径|截断|同步|SLA|下游" "wiki/<business>/playbooks"
   ```

   If `business_direction` is uncertain, scan every plausible `wiki/*/playbooks/` directory and mark the business boundary as unresolved.
9. Produce or update `requirement/<需求名>/playbook-list.json` before producing the checklist. The JSON must include every possibly relevant playbook discovered from the relevant business `playbooks/` directory, including low-confidence candidates when they may change the route.
10. For candidate existing tables / datasets, read or infer the business theme, grain, known data range, SLA, downstream impact, and stable-consumer boundary from wiki/raw/platform evidence. Missing wiki coverage is itself a G1 finding.
11. If the requirement mentions DataPi / Dorado / Aeolus / Hive / DataHub facts that are not in wiki/raw, collect read-only platform evidence when available, or list the exact missing evidence.
12. For every target dataset or stable consumption surface, check whether adding the requested dimension or grain is feasible at the current grain and stability boundary. Do not assume a dataset can accept a new dimension. If the new dimension may change grain, duplicate rows, break metric additivity, or conflict with a stable consumption surface, make it a scheme-level `风险与确认项`.
13. Re-review both new-asset and existing-asset routes after wiki pages, raw evidence, platform evidence, and `playbook-list.json` are available. Only then write or revise `demand-analysis-checklist.md`.

## Development Type Rules

The user-visible development type has only two stable values:

| Type | Use when |
|---|---|
| `新增` | The requirement needs a new physical table, view, dataset, report exposure, or other new durable asset. |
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
- Do not treat adding a dimension to a dataset as automatically safe. Always check the dataset's grain and stable consumption boundary; if the added dimension can change grain or metric behavior, ask at G1.
- Do not treat existing table reuse as automatically safe. First evaluate business theme match, grain match, semantic fit, downstream impact, and public-layer suitability; if any route-changing condition fails, explicitly propose or ask about a new table / asset route.
- Do not show the internal demand-development mind map triage as a separate checklist section. Fold its conclusions into the required template sections.
- Do not ask broad free-form questions. If decisions block classification or continuation, return structured required confirmation items to the caller.
- Do not treat a wiki page as complete just because a filename matches; read the page and record coverage gaps.
- Do not skip `playbook-list.json`; if no playbook is relevant, write an empty `playbooks` array with scan paths and query terms.
- Return the analysis result and unresolved confirmations, but do not treat analysis completion as user approval. After every generated or revised checklist, the caller must wait for explicit approval of the current checklist / scheme.
