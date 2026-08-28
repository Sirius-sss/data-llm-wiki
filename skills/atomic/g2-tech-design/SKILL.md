---
name: g2-tech-design
description: Draft, review, and write online KDB Tech Design documents for Search Ads/data-platform work after demand analysis is confirmed. Use when an online Feishu/Lark Tech Design must be created or updated with evidence-backed implementation details.
---

# Tech Design

G2 converts an approved demand-analysis checklist and supporting evidence into a reviewer-facing online Tech Design. The output must be concrete enough for later implementation: changed tables / views / datasets / sync targets, source-of-truth, schema / dataset / sync impact, validation, rollout, and unresolved decisions must be visible without reconstructing the plan from chat history.

Use this atomic skill when the user needs an online KDB / Search Ads data-platform Tech Design for Hive tables, Aeolus/Fabric datasets, DataHub, Dorado/Oceanus, DataPi, DECC, lineage, metrics, dimensions, backfill, rollout, or validation.

This skill is not for PRD writing, demand clarification, implementation, release, testing, or wiki ingest.

## Responsibility

G2 owns:

- Creating or updating the reviewer-facing online Feishu/Lark Tech Design.
- Maintaining one local G2 working doc in the active `requirement/<需求名>/` workspace.
- Converting approved demand-analysis decisions plus wiki/raw/platform evidence into implementation-ready design content.
- Recording unresolved non-blocking items as `TBD / 待确认` with concrete next actions.

G2 does not own:

- Changing approved demand-analysis route decisions. If new evidence challenges the approved route, return the issue to `workflow-agent-development`.
- Writing code, SQL, DDL, dataset config, release actions, merge actions, backfill execution, or production changes.
- Calling other atomic skills directly.
- Modifying `wiki/` or `WIKI-LOG.md` without an explicit `ingest` request.

## References

Detailed document shape and writing rules live in references. Do not duplicate them in this skill.

- Final online Tech Design template: `references/simple-tech-design-template.md`
- Local SOP working doc template: `references/local-working-doc-template.md`
- DECC / schema DDL template: `references/decc-ddl-template.md`
- Validator: `scripts/tech_design_check.py`

If this skill conflicts with a reference template, follow this priority:

1. This skill for G2 scope, gates, helper boundaries, and completion criteria.
2. `references/simple-tech-design-template.md` for the visible online Tech Design shape.
3. `references/local-working-doc-template.md` for the local working doc shape.
4. `references/decc-ddl-template.md` for copy-ready DECC / schema payloads.

## Entry Gate

Do not draft reviewer-facing Tech Design content until all G2 P0 slots below are resolved. If any P0 is missing, conflicting, or user-owned, return `workflow_input_request` to `workflow-agent-development`; do not call `grilling` directly and do not ask the user directly from this skill.

| Slot | Requirement |
| - | - |
| `action_mode` | Fixed to `online_tech_design`. Local-only output is not a completed G2 path. |
| `demand_analysis_approval` | Current demand-analysis checklist is explicitly approved or accepted with WARN by the user. |
| `online_doc_target` | Feishu/Lark Tech Design link, or explicit online creation destination. |
| `write_permission` | User explicitly authorizes create/update of the online Tech Design. |
| `topic` | Requirement name and stable topic slug. |
| `business_scope` | Exactly one business boundary, usually a `wiki/<business>/` directory such as `search`. |
| `source_set` | Authoritative PRD, target doc, local working doc, wiki/raw evidence, SQL, and platform links for this run. |
| `author` | Real author identity to render or preserve in the online Tech Design. |
| `lineage_diagram_requirement` | Required by default; omit or change format only if the user explicitly says so. |

Return unresolved P0 to the workflow like this:

```text
workflow_input_request:
  from: g2-tech-design
  needed_input: <missing/conflicting G2 P0 slots>
  reason: <why the missing material blocks Tech Design drafting or online writing>
  expected_artifact: <user answer / link / permission / evidence pack expected from workflow-agent-development>
  question_payload:
    - slot: <slot_name>
      question: <exact question for workflow-agent-development to record and pass to grilling>
  blocks_drafting: true
```

## Workflow Phases

Run these phases in order. Keep phase evidence in the local working doc, not only in chat.

| Phase | Action | Working doc output |
| - | - | - |
| 0. Project Bootstrap | Enumerate local `skills/**/SKILL.md`, read relevant local skill summaries, and decide which helpers may be needed. | `0. Project Skill Inventory` |
| 1. P0 Boundary | Resolve the entry gate slots above. | `1. P0 Boundary Status` |
| 2. Wiki Context Pack | Search and read relevant `wiki/<business>/` pages plus raw/platform evidence. | `2. Wiki Context Pack` |
| 3. Playbook Triage | Read every `wiki/<business>/playbooks/*.md` and classify as `relevant`, `not_relevant`, or `needs_evidence`. | `3. Playbook Triage` |
| 4. Implementation Gate | Resolve assets, source of truth, schema/sync, exposure, validation, rollout, and backfill inputs. | `4. Implementation Gate Status` |
| 5. Draft And Write | Draft/update the online Tech Design using the reference template, then record write verification. | `5. Draft Notes` and `Final Tech Design Link / Write Verification` |

Discovery commands normally used by G2:

```bash
find skills -maxdepth 3 -type f -name 'SKILL.md' | sort
find wiki/<business> -maxdepth 3 -type f \( \
  -path '*/tables/*' -o -path '*/datasets/*' -o -path '*/metrics/*' -o \
  -path '*/dimensions/*' -o -path '*/pipelines/*' -o -path '*/topics/*' -o \
  -path '*/playbooks/*' \
\) | sort
rg -n "<requirement_keyword>|<asset_name>|<field_name>|<metric_name>" wiki/<business> raw skills template
find wiki/<business>/playbooks -maxdepth 1 -type f -name '*.md' | sort
```

Read specific relevant wiki/playbook files before relying on them. Do not rely on filenames alone.

## Local Working Doc

Formal G2 runs maintain exactly one local working doc:

```text
requirement/<需求名>/开发文档-<topic-slug>-codex.md
```

Use `references/local-working-doc-template.md` as the single source of truth for required local sections. Update sections in place; do not append repeated full copies on every loop. Code-like artifacts belong under `raw/code/tech-design-<topic-slug>-<suffix>.<ext>`.

In `## 2. Wiki Context Pack`, wiki-related pages must be represented as one row per wiki page in the template's `Wiki Related Pages` table. Do not compress multiple wiki pages into one `candidate_wiki_pages` cell.

The local working doc is not the final deliverable. The final deliverable is the online Feishu/Lark Tech Design link, recorded in the local working doc.

## Helper Requests

Atomic skills must not call each other directly. When G2 needs another capability, return a helper request to `workflow-agent-development` and stop at the earliest affected phase.

Known helper use:

| Needed skill | When to request |
| - | - |
| `pipeline-painting` | Need a lineage diagram or lineage QA for the Tech Design. |
| `datapi-metadata-query` | Need DataPi metric/dimension/adlog metadata evidence. |
| `diff-show` | Need online diff display for design alternatives or before/after artifacts. |
| `ncmd-dw-code-review` | Need SQL / DDL / Dorado / DW-standard review before finalizing design risk. |
| `eval-prd-dev-items` | Need PRD-backed development item extraction. |
| `workflow-wiki-dataset-to-fields` | Need Aeolus dataset field inventory evidence. |
| `workflow-wiki-dataset-to-fields-from-log` | Need dataset field inventory from usage logs. |
| `workflow-wiki-table-to-fields` | Need Hive/Coral table field inventory evidence. |

Helper request format:

```text
helper_request:
  from_skill: g2-tech-design
  needed_skill: <skill name>
  reason: <why the helper result affects Tech Design>
  inputs: <required links / files / table names / fields>
  expected_output: <expected artifact or structured result>
  blocking: true/false
```

After the workflow returns helper evidence, continue G2 from the earliest impacted phase and update the same local working doc.

## Implementation Gate

Before presenting an implementation path as fact, resolve these slots from the approved demand-analysis checklist, PRD, wiki, raw SQL, online document, or platform evidence. If unknown but non-blocking, write `TBD / 待确认` with a concrete next action. If the missing input could cause the wrong asset, code path, schema action, or business口径, return `workflow_input_request`.

| Slot | Required decision/evidence |
| - | - |
| `touched_assets` | Tables, views, sync targets, datasets, DataPi assets, and tickets touched by this design. |
| `development_carriers` | One concrete carrier per changed asset; do not collapse multiple assets into vague dataset work. |
| `source_of_truth` | Source table / DataPi / dataset formula / PRD口径 for each field or metric. |
| `physical_schema_change` | Hive/view schema changes, fields, types, comments, and partition impact. |
| `decc_schema_ticket` | Existing sync / DECC links and whether a new schema / field-change ticket is required. |
| `cross_region_sync` | SG / US / EU / TTP / replica / DES-HDFS / distcp / cross-region impact. |
| `downstream_exposure` | Aeolus/Fabric/DataHub/DataPi exposure and compatibility. |
| `validation_plan` | Validation SQL / checks for every changed or consuming layer. |
| `backfill_rollout` | Backfill scope, rollout order, rollback trigger, monitoring, and owner when historical data is in scope. |

## Draft And Online Write

1. Read `references/simple-tech-design-template.md`; do not ask the user to choose a template.
2. Draft or revise strictly in that template shape. Preserve section names, table shapes, author mention rules, lineage rules, `Tables&Datasets`, metric/source rules, test case, and backfill rules.
3. Keep reviewer-facing content in the online Tech Design concise and implementation-ready. Keep SOP evidence in the local working doc.
4. Keep `BackGround` and its `交付` list stable and business-facing. The `交付` list is the G1 goal package translated into final deliverables: business goal, consumption form, final target asset or interface, requested metrics, requested dimensions, fields, filters, date range, expected grain, expected output, and known exclusions. Do not put implementation assets, producer tasks, SQL steps, lineage choices, DDL details, sync plans, per-table development tasks, or other intermediate changes in `BackGround`; those belong in `Data Models`, `Tables&Datasets`, metric口径, Test Case, or Backfill. When the implementation plan changes but the PRD-facing goal package does not, do not rewrite the `BackGround` delivery list except to remove accidental implementation detail.
5. Preserve existing online document content such as author, DECC/outbound/sync/ticket links unless new evidence proves it wrong.
6. If a new data asset appears and no local wiki page exists, recommend follow-up `ingest`; do not create wiki pages unless the user explicitly asks.
7. Write or update the online Feishu/Lark Tech Design only after `write_permission` is closed.
8. Record the final online link and write verification in the local working doc.

Before G2 delivery, run:

```bash
python3 skills/atomic/g2-tech-design/scripts/tech_design_check.py \
  'requirement/<需求名>/开发文档-<topic-slug>-codex.md' \
  --require-online-link
```

Set `artifact_status: READY` only after the checker passes and online write verification is recorded.

## Output

On success, return:

- Online Feishu/Lark Tech Design link.
- Local working doc path.
- Validation command result.
- Any remaining `WARN` / `TBD` items and their next action.

## Boundaries

- Do not complete G2 with a local-only Tech Design.
- Do not draft before P0 closure.
- Do not call `grilling` or other atomic skills directly.
- Do not write code, DDL, SQL, release actions, backfill actions, or production changes.
- Do not modify `wiki/` or `WIKI-LOG.md` unless the current user explicitly requests `ingest`.
- Do not create repo-root Tech Design files or new top-level directories.
- Do not add final online Tech Design sections absent from `references/simple-tech-design-template.md` unless the user explicitly asks.
- If local files change, run `scripts/log.py "<summary>"` before finishing.
