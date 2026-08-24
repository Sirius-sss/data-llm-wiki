---
name: g2-tech-design
description: Draft, review, and write online KDB Tech Design documents for Search Ads/data-platform work after requirement analysis is confirmed. Use as an atomic skill called by workflow-development-agent, or when explicitly requested for online Tech Design work. Requires local skill discovery, mandatory P0 closure, wiki context exploration, and playbook triage before drafting.
---

# Tech Design

Use this atomic skill when the user asks to write, update, review, or improve an online KDB / Search Ads data-platform Tech Design involving Hive tables, Aeolus/Fabric datasets, DataHub, Dorado/Oceanus, DataPi, DECC, lineage, metrics, dimensions, backfill, or rollout.

Do not use it for PRD writing, generic summaries, pure coding tasks, or wiki ingest unless the user explicitly asks to adapt the Tech Design workflow.

## Goal

Produce a review-ready online Tech Design with evidence-backed Research, a concise development lineage, concrete table/dataset changes, field or metric口径, validation, and backfill notes.

This skill is an SOP, not a loose writing prompt. A formal Tech Design draft may start only after the local skill inventory, mandatory P0 question list, online target / write authorization, wiki context pack, playbook triage, source set, and business scope are resolved.

The final Tech Design must also be implementation-ready: a developer should be able to identify the exact assets to change, the expected SQL / DDL / dataset / sync behavior, validation approach, rollout order, and unresolved owner decisions without reconstructing the plan from chat history. This is a rule overlay only. Preserve the existing `references/simple-tech-design-template.md` section names, table shapes, writing style, and review rules; do not introduce a new final Tech Design template.

Strictly follow the local reference templates. Do not copy long template rules into this skill, and do not use online reference-template links.

Local references:

- Tech Design template: `references/simple-tech-design-template.md`（default and only supported Tech Design template）
- DDL / DECC template: `references/decc-ddl-template.md`
- Review checklist: `references/tech-design-checklist.md`

## Atomic Skill Boundary

This atomic skill owns only the Tech Design document shape and review loop. Requirement clarification should be completed before this skill by `g1-demand-analysis-and-clarification` or the outer `workflow-development-agent` workflow.

- Do not directly invoke other atomic skills. When this skill needs lineage drawing, DataPi metadata, diff display, code review, PRD dev item decomposition, dataset-field inventory, or table-field inventory, return a structured helper request to `workflow-development-agent` with the needed skill, inputs, expected artifact, and blocking reason.
- Known helper requests include `pipeline-painting`, `datapi-metadata-query`, `diff-show`, `ncmd-dw-code-review`, `workflow-prd-dev-items`, `workflow-dataset-to-fields`, `workflow-dataset-to-fields-from-log`, and `workflow-table-to-fields`.
- After `workflow-development-agent` supplies the helper result, continue this skill from the earliest affected phase and record the helper evidence in the local working doc.

Do not invoke `grilling` from inside this skill. If a Draft Gate item is missing or conflicting and cannot be inferred from the approved demand-analysis checklist, target online document, PRD, wiki, raw evidence, SQL, or platform evidence, return `NEEDS_CLARIFICATION` with the exact unresolved P0 slots to the caller.

Atomic helper skills do not replace this Tech Design skill. After `workflow-development-agent` returns an atomic helper result, continue with `g2-tech-design` and the local templates above.

## SOP Overview

Run the phases in order, then review in a loop until the formal Tech Design is ready to write. Do not skip a phase because the requirement looks familiar.

| Phase                             | Required action                                                                                                          | Required output                                        |
| --------------------------------- | ------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------ |
| 0. Project Bootstrap              | Scan project skills and read task-relevant local skills.                                                                 | `project_skill_inventory`                              |
| 1. Online Tech Design P0 Boundary | Build and close the mandatory P0 question list for online Tech Design writing.                                           | P0 Boundary Status table                               |
| 2. Wiki Context Pack              | Deeply explore the relevant wiki/raw/platform context.                                                                   | `wiki_context_pack`                                    |
| 3. Playbook Triage                | Read and classify every playbook under the selected business.                                                            | `playbook_triage`                                      |
| 4. Implementation Evidence        | Resolve carriers, schema, source of truth, sync, validation, and rollout evidence.                                       | Implementation Gate status                             |
| 5. Draft                          | Draft in the simple local template, preserving section names and required table shapes.                                  | Local working doc plus online Tech Design draft/update |
| 6. Review Loop / Verify           | Checklist review, lineage QA, link preservation, local working doc validation, online write verification, and local log. | Review result, online link, caveats, and local log     |

## Local Working Doc Contract

Formal Tech Design runs must maintain exactly one local working document under the active workflow workspace and use it as the single place for SOP process artifacts. The local working doc is not the final deliverable; the final deliverable is an online Feishu/Lark Tech Design document or update. Do not leave process artifacts only in chat, scratch notes, temporary files, or scattered raw files.

- Working doc path when called by `workflow-development-agent`: `requirement/<需求名>/开发文档-<topic-slug>-codex.md`
- Standalone Tech Design runs should first create or reuse a `requirement/<需求名>/` workspace, then use the same working-doc path shape.
- Code-like artifacts: `raw/code/tech-design-<topic-slug>-<suffix>.<ext>`
- The final online Tech Design must contain reviewer-facing conclusions only; keep detailed SOP evidence in the local working doc.
- If no online Tech Design target or write authorization is available, return `NEEDS_CLARIFICATION` to the caller before drafting reviewer-facing content. Do not complete G2 with a local-only Tech Design.
- Update the sections below in place. Do not append a fresh full copy of the same evidence on every loop; keep a compact `Change Log` only when history matters.

Required local working doc sections:

```text
---
artifact_status: DRAFT
artifact_type: tech_design_working_doc
requirement_id: <需求名>
topic_slug: <topic-slug>
---

# 开发文档-<topic>-codex

## Current Summary
## 0. Project Skill Inventory
## 1. P0 Boundary Status
## 2. Wiki Context Pack
## 3. Playbook Triage
## 4. Implementation Gate Status
## 5. Draft Notes
## 6. Review Checklist Result
## 7. Final Tech Design Link / Write Verification
## Change Log
```

Before delivery, run the bundled checker:

```bash
python3 skills/atomic/g2-tech-design/scripts/tech_design_check.py requirement/<需求名>/开发文档-<topic-slug>-codex.md
```

Set `artifact_status: READY` only after `tech_design_check.py` passes and the review result is recorded. `workflow-development-agent` uses this marker when recording G2.

For G2 delivery, run the checker with `--require-online-link`. G2 is not complete until the local working doc records the online Tech Design link and write verification.

## Review Loop Contract

Review is a loop, not a one-time last read. After drafting, classify every review issue and return to the earliest responsible phase:

| Review finding | Return to phase | Required fix |
| - | - | - |
| Missing or conflicting P0 boundary, source set, business scope, author, target doc, or write permission | Phase 1 | Infer from approved demand-analysis / evidence, or return `NEEDS_CLARIFICATION` to the caller; then update `## 1. P0 Boundary Status`. |
| Missing wiki page evidence, raw evidence, candidate assets, or assumptions | Phase 2 | Rebuild the relevant part of `wiki_context_pack`, then update `## 2. Wiki Context Pack`. |
| Playbook was skipped, ambiguous, or changed by new evidence | Phase 3 | Re-triage every affected playbook and update `## 3. Playbook Triage`. |
| Source of truth, carrier, schema, DECC, cross-region sync, validation, or backfill is incomplete | Phase 4 | Collect platform evidence or mark `TBD` with next verification action in `## 4. Implementation Gate Status`. |
| Template shape, section names, required per-asset tables, or final Tech Design wording is wrong | Phase 5 | Redraft in the simple local template and update `## 5. Draft Notes`. |
| Lineage diagram has unverified edges, fake links, wrong node types, wrong development/new/context coloring, missing SLA labels, stale/unsupported SLA values, or avoidable crossing lines | Helper request to `workflow-development-agent` for `pipeline-painting` | Use the returned diagram or QA findings and record the result in `## 6. Review Checklist Result`. |
| Local working doc is missing required sections or review results | Local Working Doc Contract | Fix the working doc and rerun `tech_design_check.py`. |

Only deliver after the review loop passes or remaining issues are explicitly marked `TBD` / `待确认` with visible next verification actions.

The user may manually check the online Tech Design and request multiple revision rounds. Treat each user review round as part of G2 audit, not as a new requirement by default:

- Read the latest local working doc and the current online Tech Design before editing.
- Classify the feedback against the table above and return to the earliest affected phase.
- Update the same local working doc in place, record the feedback and action in `## Change Log`, rerun the review checklist, then write/update the same online Tech Design.
- Keep G2 in `NEEDS_HUMAN` until the user explicitly confirms the current Tech Design can proceed to development, or until the outer workflow records G2 `PASS` / `WARN` after the online write and verification are complete.
- If the feedback changes the approved G1 demand scope, target asset, field口径, business boundary, or acceptance standard, return `NEEDS_CLARIFICATION` to `workflow-development-agent` so it can reopen G1 instead of silently patching G2.

## Implementation-Ready Overlay

Do not change the final Tech Design template, but make sure the content inside the existing template closes these development inputs:

| Input | Required content |
| - | - |
| `asset_closure` | One concrete block per changed table, view, sync target, dataset, dashboard, or task; do not collapse multiple assets into "改数据集". |
| `code_location` | Dorado / Oceanus / Nexde / repo path / owner evidence when discoverable; if not discoverable, mark `TBD` with the exact discovery action. |
| `sql_change` | SELECT expression, GROUP BY impact, Join / Filter / Union / NULL handling, partition impact, and old-vs-new grain when relevant. |
| `schema_change` | Field name, type, English comment, column order, DECC / external schema action, and whether it is repo-managed or manual. |
| `region_release_order` | Applicable regions / IDCs, cross-region dependency or sync order, and evidence-backed `NOT_APPLICABLE` when a region is out of scope. |
| `validation_input` | Minimum required checks, sample business date, expected comparison grain, and known unavailable test environment or CI-only checks. |
| `backfill_rollout` | Business date range, upstream-to-downstream rerun order, monitoring, rollback trigger, and owner when backfill or historical data is in scope. |

If a development input is not yet known but does not block review, write it as `TBD / 待确认` with a concrete next action. If the missing input would cause G3 to choose the wrong asset, wrong code path, unsafe schema action, or wrong business口径, stop and return `NEEDS_CLARIFICATION`.

## Phase 0: Project Bootstrap And Skill Discovery

Before P0 questions or drafting, enumerate local skills:

```bash
find skills -maxdepth 3 -type f -name 'SKILL.md' | sort
```

Then read this skill and list any helper capabilities the design may need. Do not call those helper skills directly; return helper requests to `workflow-development-agent` when their outputs are needed.

Materialize a compact `project_skill_inventory` before drafting:

| Skill | Reason used / skipped | Action |
| - | - | - |
| `<skill name>` | `<why it matters or why not>` | `read / not_relevant / invoke_later` |

Local project skills take precedence over global/system skills with similar names or overlapping abilities.

## Clarification Boundary Contract

Do not call `grilling` from this atomic skill. If an item can be inferred from the current user message, approved demand-analysis checklist, target online document, PRD, wiki, raw evidence, SQL, or platform evidence, infer it and do not ask. If any user-owned P0 decision remains unresolved, stop and return `NEEDS_CLARIFICATION` with all currently ready unresolved P0 slots to the caller so the outer workflow can call `grilling` once.

### Mandatory First Branch: Online Tech Design Target And Authorization

This skill is only for online Tech Design writing or updating. Do not ask whether the user wants local-only output or development advice, and do not offer a local-only path as a G2 completion option.

Before any drafting, build a P0 Boundary Status table. The first branch is mandatory online write readiness:

- target online Feishu/Lark Tech Design document or creation destination;
- explicit write/update authorization for that online document;
- author and reviewer / owner identity to render or preserve in the document;
- whether this is a new online Tech Design, an update to an existing one, or a review-and-rewrite of an existing one.

If any of these cannot be resolved from explicit user input or verified document metadata, return them as unresolved `must_ask` slots. The caller must route the list through `grilling` and stop before this skill drafts or writes reviewer-facing content. A local `requirement` working doc may be created only to store the P0 status and discovery notes while waiting; it is not a valid substitute for the online Tech Design.

## Draft Gate P0 Contract

All Draft Gate slots must be resolved before drafting or writing a formal Tech Design. Do not defer these slots.

| Slot | Type | Resolution rule |
| - | - | - |
| `action_mode` | must_resolve_first | Fixed to `online_tech_design` for this skill. If the user wants advice-only or local-only output, this skill is the wrong tool and must return `NEEDS_CLARIFICATION` / hand back to the caller rather than drafting. |
| `project_skill_inventory` | must_discover | Must enumerate local `skills/**/SKILL.md`, read relevant local skills, and record which skills are used/skipped. |
| `online_doc_target` | must_ask | Required Feishu/Lark doc/wiki link, or an explicit online creation destination. Never mark `not_applicable` for G2. |
| `topic` | must_ask if unclear | Requirement name and topic slug. Infer from PRD / target doc title only when unambiguous. |
| `business_scope` | must_ask if unclear | Exactly one business boundary, usually `search`; include in/out-of-scope assets when needed. |
| `source_set` | must_discover then must_ask if conflicting | PRD, local dev doc, wiki pages, raw evidence, SQL, target doc, and platform links that are authoritative for this run. Ask only if sources conflict or user must choose the boundary. |
| `wiki_context_pack` | must_discover | Must include candidate wiki pages from tables/datasets/metrics/dimensions/pipelines/topics/playbooks plus raw/platform evidence needed for the run. |
| `playbook_triage` | must_discover | Must classify every `wiki/<business>/playbooks/*.md` as `relevant`, `not_relevant`, or `needs_evidence`, with reason and action. |
| `local_working_doc` | must_discover | Resolve existing `requirement/<需求名>/开发文档-<topic-slug>-codex.md` or create it once writing is allowed. Formal Tech Design runs must store all SOP process artifacts in this file. |
| `author` | must_discover then must_ask if missing | Preserve existing Author, use explicit user-provided author, or return `NEEDS_CLARIFICATION` when no safe source exists. Online docs require a real Feishu user identity when possible. |
| `reviewer_or_owner` | must_discover then must_ask if missing | Preserve existing reviewer / owner, infer from PRD only when unambiguous, or ask the user. |
| `write_permission` | must_ask | Required before writing Feishu/Lark or changing online artifacts. Never mark `not_applicable` for G2. |
| `lineage_diagram_requirement` | must_ask only if user wants to omit | Default is required. If helper execution is needed, request `pipeline-painting` through `workflow-development-agent`; only ask if the user requests omission or a nonstandard format. The request must include the G2 lineage rules: minimize crossing lines, color existing modified assets orange, new data assets light blue, context assets gray, and append `（SLA:...）` / `（预计SLA:...）` to every node. |

## Phase 2: Wiki Context Pack

Build a `wiki_context_pack` before drafting. This is a read-only discovery step unless the user explicitly requests an allowed write workflow.

For the selected `<business>`, scan the relevant local wiki areas:

```bash
find wiki/<business> -maxdepth 3 -type f \( \
  -path '*/tables/*' -o -path '*/datasets/*' -o -path '*/metrics/*' -o \
  -path '*/dimensions/*' -o -path '*/pipelines/*' -o -path '*/topics/*' -o \
  -path '*/playbooks/*' \
\) | sort
rg -n "<requirement_keyword>|<asset_name>|<field_name>|<metric_name>" wiki/<business> raw skills template
```

The context pack must be compact but explicit:

| Item | Required content |
| - | - |
| `business_scope` | Selected business and excluded adjacent scope. |
| `source_set` | PRD/doc/wiki/raw/SQL/platform sources used as authority, with conflicts called out. |
| `touched_assets` | Tables, views, sync targets, datasets, dashboards, reports, and tickets likely touched. |
| `candidate_wiki_pages` | Existing table/dataset/metric/dimension/pipeline/topic pages to read or cite. |
| `missing_evidence` | Platform facts still needed: producer SQL, DDL, lineage, dataset model, DECC, sync, owner, backfill. |
| `assumptions` | Any inferred scope or facts, each with source. |

When table/dataset/metric/dimension/pipeline pages exist, read the specific pages relevant to the design. Do not rely only on page filenames. If a page points to platform evidence or another wiki page that affects implementation, follow it.

## Phase 3: Playbook Triage

Read every playbook under the selected business before drafting:

```bash
find wiki/<business>/playbooks -maxdepth 1 -type f -name '*.md' | sort
```

Create a `playbook_triage` table:

| Playbook | Status | Reason | Action for this Tech Design |
| - | - | - | - |
| `datapi.md` | `relevant / not_relevant / needs_evidence` | `<why>` | `<read/apply/check/skip>` |

Rules:

- `relevant`: the requirement touches that platform, contract, exposure path, validation style, or rollout pattern; apply the playbook to the relevant Tech Design sections.
- `needs_evidence`: the playbook might apply but a platform fact is missing; add that fact to Implementation Gate evidence.
- `not_relevant`: briefly explain why it is out of scope; do not silently skip it.

Do not draft the formal Tech Design until this table exists. This is the main guardrail against missing incremental knowledge hidden in playbooks.

## Implementation Gate P0 Contract

Implementation Gate slots must be resolved before presenting a final implementation path as fact. If a slot is still unknown after reasonable discovery, the Tech Design may proceed only with explicit `TBD` / `待确认` and a visible next verification action.

| Slot | Type | Resolution rule |
| - | - | - |
| `touched_assets` | must_discover then must_ask if conflicting | Tables, views, sync targets, datasets, dashboards, and tickets that the design may touch. Ask only when the user must choose between viable carriers. |
| `development_carriers` | must_discover | One concrete carrier per asset block in `Tables&Datasets`: source view, physical table, sync target, dataset, dashboard. Do not collapse carriers into vague dataset work and do not combine multiple assets into one large table. |
| `source_of_truth` | must_discover then must_ask if conflicting | Source table / DataPi / dataset formula / PRD口径 for each field or metric. Ask when sources disagree or the choice changes implementation. |
| `physical_schema_change` | must_discover | Whether any Hive / view schema changes are required, and which fields / types / comments are involved. |
| `decc_schema_ticket` | must_discover | Existing sync / DECC links and whether a new schema / field-change ticket is required. If not created, write `待创建，创建后回填真实工单链接`. |
| `cross_region_sync` | must_discover | SG / US / EU / TTP / replica / DES-HDFS / distcp / cross-region impact. If sourceRegionInfos or equivalent is required but unavailable, mark explicit `TBD` with attempted evidence. |
| `downstream_exposure` | must_discover then must_ask if conflicting | Aeolus/Fabric/DataHub/dashboard exposure and compatibility. Ask only when the user must choose exposure scope. |
| `validation_plan` | must_discover | Validation SQL / checks for every changed or consuming layer. Placeholders are allowed only when real test table or partition is unknown. |
| `backfill_rollout` | must_ask only when launch behavior changes | Backfill scope, rollout order, rollback, and owner. Default unknowns may be `TBD` if they do not change the draft structure. |

Do not grill for P1/P2 refinements. Mark them as `TBD` / `待确认` in the Tech Design or final note. Do not state an implementation decision as final until the relevant Implementation Gate slot is resolved or visibly deferred with next verification.

## Phase 5: Draft SOP

1. Read `references/simple-tech-design-template.md` and `references/tech-design-checklist.md`; do not ask the user to choose a template.
2. Read or create the local working doc, then read the PRD / target online doc / wiki / raw / SQL / platform evidence selected in the context pack.
3. Draft or revise strictly in the simple local template shape. Keep section names and required per-asset table columns from the template, follow the writing method embedded in the template, and do not add sections absent from that template.
4. Keep Research compact and evidence-backed. Use PRD as requirement source, not as a Research row.
5. If lineage help is needed, request `pipeline-painting` through `workflow-development-agent`; then keep the returned diagram implementation-facing: draw the complete known development chain; minimize crossing lines by ordering nodes/edges by layer and splitting complex branches when needed; color existing assets that require modification orange, new data assets light blue, and context/source assets gray; append `（SLA:...）` to every existing asset node and `（预计SLA:...）` to every new asset node; use only solid arrows for verified lineage; never use dashed / dotted edges; and do not turn the Tech Design diagram into a full wiki pipeline graph.
6. Resolve SLA for existing assets from local wiki page properties / page content first. If a wiki page is missing or has no SLA, use online operation / producer evidence such as Dorado/DataLeap latest output, schedule, partition freshness, or dataset refresh status to infer `T` / `T-1` / `T-N`; if unresolved, write `未知`. For new assets, write the planned SLA as `预计SLA:<value>`; use `预计SLA:未知` only when the plan has not been decided.
7. When a Tech Design introduces a new data asset that is not present in the local wiki, recommend a follow-up wiki ingest / asset page creation in the local working doc and the final note. Do not create wiki pages unless the user explicitly asks for ingest.
8. Put schema / DECC / sync decisions in the relevant `Tables&Datasets` asset block. Each developed asset gets its own table; do not put all developed assets into one large combined table. Do not create a standalone DECC table unless the local template or user asks for it.
9. Preserve existing DECC, outbound, cross-region, sync, and ticket links from the target document unless new evidence proves them wrong. If a field-change ticket is not created, write `待创建，创建后回填真实工单链接` in the relevant row.
10. Respect actual data types and source-of-truth口径. Do not recast a DataPi boolean, metric, or dimension into another口径 unless the target layer explicitly requires a presentation mapping.
11. Write validation SQL for the layers that add or consume the changed field/metric. Use placeholders only when the real test table or partition is unknown.
12. Keep SOP evidence in the required local working doc sections, updating sections in place instead of appending repeated full copies.
13. If local files change, run `scripts/log.py "<summary>"` before finishing.

## Phase 6: Review Loop / Verify SOP

Before delivery, verify and loop back as needed:

- `project_skill_inventory`, `wiki_context_pack`, `playbook_triage`, Implementation Gate status, and review results are present in the local working doc.
- Every formal Draft Gate slot is closed.
- Every Implementation Gate slot is closed or explicitly marked `TBD` with next verification action.
- The lineage diagram passes the `pipeline-painting` QA checklist, using a helper result supplied by `workflow-development-agent` when needed. It must have low-crossing layout, required orange/light-blue/gray color classes, and SLA text on every node.
- The Tech Design follows `references/simple-tech-design-template.md` and `references/tech-design-checklist.md`.
- Existing Feishu/Lark links, DECC links, Dorado/Oceanus links, dataset links, and ticket links were preserved unless replaced with verified evidence.
- `python3 skills/atomic/g2-tech-design/scripts/tech_design_check.py <local_working_doc> --require-online-link` passes.
- `artifact_status: READY` is set in the working-doc frontmatter before `workflow-development-agent` records G2.
- Online writes were explicitly authorized and verified after update; without an online link, G2 must remain `NEEDS_HUMAN`.
- Local project modifications were logged through `scripts/log.py`.

## Local Output Rule

Formal Tech Design runs maintain a local working document under `requirement/<需求名>/` and code-like artifacts under `raw/code/`.

- Working doc: `requirement/<需求名>/开发文档-<topic-slug>-codex.md`
- SQL / DDL / validation artifacts: `raw/code/tech-design-<topic-slug>-<suffix>.<ext>`
- Do not create repo-root Tech Design files or new top-level directories.
- Store all SOP process artifacts in the working doc, not scattered temporary files.
- Keep the working doc compact by overwriting current-state sections in place; use `## Change Log` for short dated deltas only.

Before later follow-up advice for the same requirement, read the local working doc first and respect its latest scope, evidence boundary, and decisions.

## Review Feedback Rules

When the user corrects a generated Tech Design in a way that should affect future designs, summarize the reusable rule back into this skill or the relevant local reference template. Keep the rule concise and avoid duplicating whole template sections.

## Delivery

When updating or creating an online Tech Design, return the Feishu/Lark link and the local working doc path. Local-only Tech Design drafts are not a completed G2 deliverable.

## Companion Files

- `agents/openai.yaml`: display metadata and default prompt.
- `references/simple-tech-design-template.md`: default and only supported Tech Design template.
- `references/decc-ddl-template.md`: schema / DECC DDL template.
- `references/tech-design-checklist.md`: reusable review checklist.
- `scripts/tech_design_check.py`: validates required local working doc sections and review evidence before delivery.
