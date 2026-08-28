---
artifact_status: DRAFT
artifact_type: tech_design_working_doc
requirement_id: <需求名>
topic_slug: <topic-slug>
---

# 开发文档-<topic>-codex

<!--
Local working doc rules:

1. This file stores G2 SOP process evidence. It is not the reviewer-facing final Tech Design.
2. Keep one working doc per requirement/topic at `requirement/<需求名>/开发文档-<topic-slug>-codex.md`.
3. Update sections in place. Do not append repeated full copies of the same phase evidence on every loop.
4. Keep each section compact and evidence-backed. Link or name the source used for every important conclusion.
5. The final online Tech Design link and write verification must be recorded before `artifact_status: READY`.
6. `tech_design_check.py --require-online-link` validates the required section headings and online link.
7. Remove this comment block when creating a real working doc.
-->

## Current Summary

<当前 G2 状态、已确认路线、线上文档目标、最大剩余风险。>

## 0. Project Skill Inventory

| Skill | Reason used / skipped | Action |
| - | - | - |
| g2-tech-design | 当前 G2 主 skill | read |

## 1. P0 Boundary Status

| Slot | Status | Evidence / Source | Next action |
| - | - | - | - |
| action_mode | online_tech_design | <source> | <closed / ask user> |
| demand_analysis_approval | <PASS / WARN / missing> | <source> | <closed / ask user> |
| online_doc_target | <resolved / missing / conflict> | <link/source> | <closed / ask user> |
| write_permission | <resolved / missing> | <source> | <closed / ask user> |
| topic | <resolved / missing> | <source> | <closed / ask user> |
| business_scope | <resolved / conflict> | <source> | <closed / ask user> |
| source_set | <resolved / conflict> | <source> | <closed / ask user> |
| author | <resolved / missing> | <source> | <closed / ask user> |
| reviewer_or_owner | <resolved / missing> | <source> | <closed / ask user> |
| lineage_diagram_requirement | <required / omitted by user> | <source> | <closed / helper_request> |

## 2. Wiki Context Pack

<!--
Wiki Context Pack rules:

1. `candidate_wiki_pages` must not be compressed into one cell. Use the `Wiki Related Pages` table below and write exactly one wiki page per row.
2. Include all pages that may affect design judgment, including low-confidence pages when they may change asset choice, grain, source-of-truth, SLA, downstream impact, or rollout.
3. For unreadable or missing pages, still write one row with `Status = missing / unreadable` and explain the gap.
-->

| Item | Required content |
| - | - |
| business_scope | <selected business and excluded adjacent scope> |
| source_set | <PRD/doc/wiki/raw/SQL/platform sources used as authority, with conflicts called out> |
| touched_assets | <tables, views, sync targets, datasets, dashboards, reports, tickets> |
| candidate_wiki_pages | See `Wiki Related Pages`; one row per wiki page. |
| missing_evidence | <producer SQL, DDL, lineage, dataset model, DECC, sync, owner, backfill> |
| assumptions | <inferred scope/facts, each with source> |

### Wiki Related Pages

| Wiki Page | Page Type | Relevance | Used For | Status |
| - | - | - | - | - |
| <wiki/<business>/<category>/<page>.md> | <table / dataset / metric / dimension / pipeline / topic / playbook> | <high / medium / low> | <asset choice / grain / SLA / source_of_truth / downstream / rollout / validation / risk> | <read / to_read / missing / unreadable> |

## 3. Playbook Triage

| Playbook | Status | Reason | Action for this Tech Design |
| - | - | - | - |
| <playbook path> | <relevant / not_relevant / needs_evidence> | <why> | <read / apply / check / skip> |

## 4. Implementation Gate Status

| Slot | Status | Evidence / Source | Next action |
| - | - | - | - |
| development_carriers | <resolved / missing / conflict> | <source> | <closed / ask / helper> |
| source_of_truth | <resolved / missing / conflict> | <source> | <closed / ask / helper> |
| validation_plan | <resolved / missing> | <source> | <closed / ask / helper> |
| touched_assets | <resolved / missing / conflict> | <source> | <closed / ask / helper> |
| physical_schema_change | <resolved / missing> | <source> | <closed / ask / helper> |
| decc_schema_ticket | <resolved / TBD / N/A> | <source> | <closed / create later> |
| cross_region_sync | <resolved / TBD / N/A> | <source> | <closed / check later> |
| downstream_exposure | <resolved / TBD / N/A> | <source> | <closed / check later> |
| backfill_rollout | <resolved / TBD / N/A> | <source> | <closed / owner confirm> |

## 5. Draft Notes

<本次写入/更新线上 Tech Design 的关键段落摘要、使用的模板、helper 结果、未进入正文的 SOP 证据。>

## Final Tech Design Link / Write Verification

- Online Tech Design: <https://...>
- Write verification: <写入时间、命令/工具、写入范围、校验结果>

## Change Log

- <YYYY-MM-DD>: <本轮 G2 修改摘要>
