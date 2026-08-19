---
name: g2-tech-design
description: Draft, review, and revise KDB Tech Design documents for Search Ads/data-platform work after requirement analysis is confirmed. Use as an atomic skill called by workflow-development, or when explicitly requested for Tech Design work. Requires local skill discovery, wiki context exploration, and playbook triage before drafting.
---

# Tech Design

Use this atomic skill when the user asks to write, update, review, or improve a KDB / Search Ads data-platform Tech Design involving Hive tables, Aeolus/Fabric datasets, DataHub, Dorado/Oceanus, DataPi, DECC, lineage, metrics, dimensions, backfill, or rollout.

Do not use it for PRD writing, generic summaries, pure coding tasks, or wiki ingest unless the user explicitly asks to adapt the Tech Design workflow.

## Goal

Produce a review-ready Tech Design with evidence-backed Research, a concise development lineage, concrete table/dataset changes, field or metric口径, validation, and backfill notes.

This skill is an SOP, not a loose writing prompt. A formal Tech Design draft may start only after the local skill inventory, wiki context pack, playbook triage, source set, and business scope are resolved.

Strictly follow the local reference templates. Do not copy long template rules into this skill, and do not use online reference-template links.

Local references:

- Tech Design template: `references/simple-tech-design-template.md`（default and only supported Tech Design template）
- DDL / DECC template: `references/decc-ddl-template.md`
- Review checklist: `references/tech-design-checklist.md`

## Atomic Skill Boundary

This atomic skill owns only the Tech Design document shape and review loop. Requirement clarification should be completed before this skill by `g1-demand-analysis-and-clarification` or the outer `workflow-development` workflow.

- Invoke local `pipeline-painting` for every Tech Design lineage / bloodline diagram unless the user explicitly says not to include one. If local `pipeline-painting` is unavailable, fall back to global `painting-blood`.
- Invoke local `datapi-metadata-query` when the design depends on DataPi adlog, dimension, metric, ETL binding, or分流 facts.
- Invoke local `diff-show` only when the user asks to compare versions or review a native diff.

Do not invoke `grilling` from inside this skill. If a Draft Gate item is missing or conflicting and cannot be inferred from the approved demand-analysis checklist, target document, PRD, wiki, raw evidence, SQL, or platform evidence, return `NEEDS_CLARIFICATION` with the exact unresolved slot to the caller.

Atomic helper skills do not replace this Tech Design skill. After an atomic helper returns, continue with `g2-tech-design` and the local templates above.

## SOP Overview

Run the phases in order, then review in a loop until the formal Tech Design is ready to write. Do not skip a phase because the requirement looks familiar.

| Phase | Required action | Required output |
| - | - | - |
| 0. Project Bootstrap | Scan project skills and read task-relevant local skills. | `project_skill_inventory` |
| 1. Output Mode / P0 Boundary | Decide advice-only vs formal Tech Design, then close Draft Gate P0 slots. | P0 Boundary Status table |
| 2. Wiki Context Pack | Deeply explore the relevant wiki/raw/platform context. | `wiki_context_pack` |
| 3. Playbook Triage | Read and classify every playbook under the selected business. | `playbook_triage` |
| 4. Implementation Evidence | Resolve carriers, schema, source of truth, sync, validation, and rollout evidence. | Implementation Gate status |
| 5. Draft | Draft in the simple local template, preserving section names and required table shapes. | Local working doc and optional online draft |
| 6. Review Loop / Verify | Checklist review, lineage QA, link preservation, local working doc validation, and write verification. | Review result, final links, caveats, and local log |

## Local Working Doc Contract

Formal Tech Design runs must maintain exactly one local working document under the active workflow workspace and use it as the single place for SOP process artifacts. Do not leave process artifacts only in chat, scratch notes, temporary files, or scattered raw files.

- Working doc path when called by `workflow-development`: `.scratch/requirements/<requirement_id>/开发文档-<topic-slug>-codex.md`
- Standalone Tech Design runs should first create or reuse a `.scratch/requirements/<requirement_id>/` workspace, then use the same working-doc path shape.
- Code-like artifacts: `raw/code/tech-design-<topic-slug>-<suffix>.<ext>`
- The final online Tech Design should contain reviewer-facing conclusions only; keep detailed SOP evidence in the local working doc.
- Update the sections below in place. Do not append a fresh full copy of the same evidence on every loop; keep a compact `Change Log` only when history matters.

Required local working doc sections:

```text
---
artifact_status: DRAFT
artifact_type: tech_design_working_doc
requirement_id: <requirement_id>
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
python3 skills/atomic/g2-tech-design/scripts/tech_design_check.py .scratch/requirements/<requirement_id>/开发文档-<topic-slug>-codex.md
```

Set `artifact_status: READY` only after `tech_design_check.py` passes and the review result is recorded. `workflow-development` uses this marker when recording G2.

If the run writes or updates an online Tech Design, add `--require-online-link`.

## Review Loop Contract

Review is a loop, not a one-time last read. After drafting, classify every review issue and return to the earliest responsible phase:

| Review finding | Return to phase | Required fix |
| - | - | - |
| Missing or conflicting P0 boundary, source set, business scope, author, target doc, or write permission | Phase 1 | Infer from approved demand-analysis / evidence, or return `NEEDS_CLARIFICATION` to the caller; then update `## 1. P0 Boundary Status`. |
| Missing wiki page evidence, raw evidence, candidate assets, or assumptions | Phase 2 | Rebuild the relevant part of `wiki_context_pack`, then update `## 2. Wiki Context Pack`. |
| Playbook was skipped, ambiguous, or changed by new evidence | Phase 3 | Re-triage every affected playbook and update `## 3. Playbook Triage`. |
| Source of truth, carrier, schema, DECC, cross-region sync, validation, or backfill is incomplete | Phase 4 | Collect platform evidence or mark `TBD` with next verification action in `## 4. Implementation Gate Status`. |
| Template shape, section names, required per-asset tables, or final Tech Design wording is wrong | Phase 5 | Redraft in the simple local template and update `## 5. Draft Notes`. |
| Lineage diagram has unverified edges, fake links, wrong node types, or wrong development coloring | `pipeline-painting` | Regenerate or fix the diagram and record the result in `## 6. Review Checklist Result`. |
| Local working doc is missing required sections or review results | Local Working Doc Contract | Fix the working doc and rerun `tech_design_check.py`. |

Only deliver after the review loop passes or remaining issues are explicitly marked `TBD` / `待确认` with visible next verification actions.

## Phase 0: Project Bootstrap And Skill Discovery

Before P0 questions or drafting, enumerate local skills:

```bash
find skills -maxdepth 3 -type f -name 'SKILL.md' | sort
```

Then read the relevant local `SKILL.md` files. At minimum, read this skill plus any local skill directly named by the user or matched by the task: `pipeline-painting`, `datapi-metadata-query`, `diff-show`, code review, PRD dev item decomposition, dataset/field workflows, or table/field workflows.

Materialize a compact `project_skill_inventory` before drafting:

| Skill | Reason used / skipped | Action |
| - | - | - |
| `<skill name>` | `<why it matters or why not>` | `read / not_relevant / invoke_later` |

Local project skills take precedence over global/system skills with similar names or overlapping abilities.

## Clarification Boundary Contract

Do not call `grilling` from this atomic skill. If an item can be inferred from the current user message, approved demand-analysis checklist, target document, local dev doc, PRD, wiki, raw evidence, SQL, or platform evidence, infer it and do not ask. If a user-owned P0 decision remains unresolved, stop and return the single earliest unresolved slot to the caller.

### Mandatory First Branch: Advice Vs Tech Design

Before any other P0 discovery, resolve the requested output mode as the first branch. This first P0 item is a user-owned decision that should usually be resolved by `g1-demand-analysis-and-clarification` or `workflow-development` before invoking this skill. If it is not resolved, return the question `你是只要开发建议，还是要生成 Tech Design？` as `NEEDS_CLARIFICATION`.

The current user message is the only authority for closing this branch. Do not infer `action_mode` from context, prior turns, memory, source documents, local docs, platform evidence, apparent user need, or the fact that a Tech Design would be useful. Even if the answer seems already known, return this first P0 question to the caller instead of asking from inside this atomic skill.

Only treat this branch as closed when the current user message or approved demand-analysis checklist is explicit and imperative about the output mode, for example: `只要开发建议，不要 Tech Design`、`不要写 Tech Design`、`生成正式 Tech Design`、`写到这个 Tech Design 文档`、`更新这个 Tech Design`、`review 这个 Tech Design`。A conditional, mixed, or weakly implied phrase such as `如果要写 tech design`、`帮我看看怎么做，给开发建议`、`方案可行的话写个 design`、`给个草案`、`生成开发建议` is not enough to close this branch; return the first P0 question to the caller.

Recommend `开发建议` when the user asks for analysis / suggestions without explicit write intent. Recommend `Tech Design` only when the current user message explicitly requests a Tech Design artifact or online Tech Design update.

If the user chooses only development advice, keep output in chat as advice, mark unresolved implementation facts as `TBD` / `待确认`, and do not proceed into formal Tech Design Draft Gate questions unless the user later asks for a Tech Design.

If the user chooses Tech Design, build a P0 Boundary Status table with the Draft Gate slots below. Mark each slot as `known`, `inferred_with_source`, `missing`, `conflict`, `not_applicable`, or `deferred`. Return only the earliest unresolved `must_ask` slot to the caller; do not ask broad free-form clarification from inside this skill. If the status is materialized as JSON, validate closure with `skills/atomic/grilling/scripts/p0_contract_check.py` before treating the P0 boundary as closed.

## Draft Gate P0 Contract

All Draft Gate slots must be resolved before drafting or writing a formal Tech Design. Do not defer these slots.

| Slot | Type | Resolution rule |
| - | - | - |
| `action_mode` | must_resolve_first | Resolved only by the Mandatory First Branch above: development advice only vs Tech Design artifact. If Tech Design is selected, continue resolving formal online write, formal online update, local scratch, or review. If formal write/update, write intent must be explicit. |
| `project_skill_inventory` | must_discover | Must enumerate local `skills/**/SKILL.md`, read relevant local skills, and record which skills are used/skipped. |
| `online_doc_target` | must_ask for formal docs | Required Feishu/Lark doc or wiki link for formal Tech Designs. Not applicable only for explicit local scratch / advice-only. |
| `topic` | must_ask if unclear | Requirement name and topic slug. Infer from PRD / target doc title only when unambiguous. |
| `business_scope` | must_ask if unclear | Exactly one business boundary, usually `search`; include in/out-of-scope assets when needed. |
| `source_set` | must_discover then must_ask if conflicting | PRD, local dev doc, wiki pages, raw evidence, SQL, target doc, and platform links that are authoritative for this run. Ask only if sources conflict or user must choose the boundary. |
| `wiki_context_pack` | must_discover | Must include candidate wiki pages from tables/datasets/metrics/dimensions/pipelines/topics/playbooks plus raw/platform evidence needed for the run. |
| `playbook_triage` | must_discover | Must classify every `wiki/<business>/playbooks/*.md` as `relevant`, `not_relevant`, or `needs_evidence`, with reason and action. |
| `local_working_doc` | must_discover | Resolve existing `.scratch/requirements/<requirement_id>/开发文档-<topic-slug>-codex.md` or create it once writing is allowed. Formal Tech Design runs must store all SOP process artifacts in this file. |
| `author` | must_discover then must_ask if missing | Preserve existing Author, use explicit user-provided author, or return `NEEDS_CLARIFICATION` when no safe source exists. |
| `write_permission` | must_ask for online writes | Required before writing Feishu/Lark or changing online artifacts. Reading is allowed when needed. |
| `lineage_diagram_requirement` | must_ask only if user wants to omit | Default is required through `pipeline-painting`; only ask if the user requests omission or a nonstandard format. |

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
5. Build the lineage diagram through `pipeline-painting` and keep it implementation-facing: draw the complete known development chain, color every node that requires development with the same development color, use only solid arrows for verified lineage, never use dashed / dotted edges, and do not turn the Tech Design diagram into a full wiki pipeline graph.
6. Put schema / DECC / sync decisions in the relevant `Tables&Datasets` asset block. Each developed asset gets its own table; do not put all developed assets into one large combined table. Do not create a standalone DECC table unless the local template or user asks for it.
7. Preserve existing DECC, outbound, cross-region, sync, and ticket links from the target document unless new evidence proves them wrong. If a field-change ticket is not created, write `待创建，创建后回填真实工单链接` in the relevant row.
8. Respect actual data types and source-of-truth口径. Do not recast a DataPi boolean, metric, or dimension into another口径 unless the target layer explicitly requires a presentation mapping.
9. Write validation SQL for the layers that add or consume the changed field/metric. Use placeholders only when the real test table or partition is unknown.
10. Keep SOP evidence in the required local working doc sections, updating sections in place instead of appending repeated full copies.
11. If local files change, run `scripts/log.py "<summary>"` before finishing.

## Phase 6: Review Loop / Verify SOP

Before delivery, verify and loop back as needed:

- `project_skill_inventory`, `wiki_context_pack`, `playbook_triage`, Implementation Gate status, and review results are present in the local working doc.
- Every formal Draft Gate slot is closed.
- Every Implementation Gate slot is closed or explicitly marked `TBD` with next verification action.
- The lineage diagram passes the `pipeline-painting` QA checklist.
- The Tech Design follows `references/simple-tech-design-template.md` and `references/tech-design-checklist.md`.
- Existing Feishu/Lark links, DECC links, Dorado/Oceanus links, dataset links, and ticket links were preserved unless replaced with verified evidence.
- `python3 skills/atomic/g2-tech-design/scripts/tech_design_check.py <local_working_doc>` passes; use `--require-online-link` when writing or updating an online Tech Design.
- `artifact_status: READY` is set in the working-doc frontmatter before `workflow-development` records G2.
- Online writes were explicitly authorized and verified after update.
- Local project modifications were logged through `scripts/log.py`.

## Local Output Rule

Formal Tech Design runs maintain a local working document under `.scratch/requirements/<requirement_id>/` and code-like artifacts under `raw/code/`.

- Working doc: `.scratch/requirements/<requirement_id>/开发文档-<topic-slug>-codex.md`
- SQL / DDL / validation artifacts: `raw/code/tech-design-<topic-slug>-<suffix>.<ext>`
- Do not create repo-root Tech Design files or new top-level directories.
- Store all SOP process artifacts in the working doc, not scattered temporary files.
- Keep the working doc compact by overwriting current-state sections in place; use `## Change Log` for short dated deltas only.

Before later follow-up advice for the same requirement, read the local working doc first and respect its latest scope, evidence boundary, and decisions.

## Review Feedback Rules

When the user corrects a generated Tech Design in a way that should affect future designs, summarize the reusable rule back into this skill or the relevant local reference template. Keep the rule concise and avoid duplicating whole template sections.

## Delivery

When updating or creating an online Tech Design, return the Feishu/Lark link and the local working doc path. When updating only local workflow/template files, return clickable local file links.

## Companion Files

- `agents/openai.yaml`: display metadata and default prompt.
- `references/simple-tech-design-template.md`: default and only supported Tech Design template.
- `references/decc-ddl-template.md`: schema / DECC DDL template.
- `references/tech-design-checklist.md`: reusable review checklist.
- `scripts/tech_design_check.py`: validates required local working doc sections and review evidence before delivery.
