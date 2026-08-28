---
name: eval-develop-recording
description: 'Record and evaluate completed agent-development test cases from current project/conversation evidence. Default to the fixed 需求测试表 two-step review-and-append flow; use the legacy tracking-sheet format only when the user explicitly requests it.'
author: lizhuorui.7716
---

# eval-develop-recording

## Highest-Priority Row Content Rule

This atomic skill fills the fixed “需求测试表” from available evidence in the current Codex thread and this project workspace. It is not a PRD decomposition workflow. Do not invent metrics. Only fill cells from one of these evidence sources:

- Current conversation context supplied by the user.
- Local project records under `raw/`, `wiki/`, `log/`, `WIKI-LOG.md`, or relevant workflow working docs.
- Git / terminal evidence from this project, when directly relevant to the evaluated demand.
- User-provided corrections, review comments, PRD / Meego links, Tech Design links, commit / PR links, or summarized conversation evidence.

If a field cannot be determined from evidence, leave it blank and call it out in the review draft. Numeric fields must be counts, not impressions or scores.

## Default Target Sheet

Always use this target spreadsheet URL:

```text
https://bytedance.larkoffice.com/wiki/PkHCwPbN6iHRZ8kr3m9cKbIzn4f
```

Do not ask for another target sheet URL during normal execution and do not use the ambient browser URL.

## Legacy Tracking-Sheet Mode

Use the legacy tracking-sheet format only when the user explicitly asks for the old tracking table, provides its URL, or names its columns such as `方向`, `Agent`, `开发DE`, `实际交付内容`, `代码可用度`, `问题`, and `优化(TODO)`.

For that explicit legacy mode, read [references/legacy-tracking-sheet.md](references/legacy-tracking-sheet.md) and follow its target, fields, review gate, write, and verification rules instead of the default template below. Never mix the two schemas in one row.

## Target Template Lookup Mode

If the user only wants to see the target sheet, target headers, or this row template, answer directly in chat with the fixed target sheet link and the Fixed Row Template below. Do not generate evaluation rows and do not write anything.

## Two-Step Atomic Flow

Step 1 is draft-and-review. Inspect the fixed target sheet, collect the project / conversation evidence, draft one or more measurable evaluation rows, validate the draft locally, then answer in chat with the entire proposed appended row using the mandatory vertical review format. Ask the user to review every value, especially counts and failure causes.

Step 2 is approved online append. Only after the user explicitly says the draft is OK / approved / no changes / `确认写入`, treat `write_permission` as satisfied, validate the final rows again, choose append position, then append to the fixed target sheet.

Do not write to the online sheet during Step 1.

## Atomic Skill Boundary

This is an atomic skill. Do not directly invoke other atomic skills from inside this skill. It owns target inspection, evidence collection, draft row generation, validation, user review, append, write, and verification.

If a required P0 decision is missing or conflicting, return a structured P0 boundary status to the caller. If this skill is called by a workflow, the workflow may route that P0 status to `grilling`; when invoked directly, ask the single earliest unresolved user-owned P0 question and stop.

While any active P0 slot is `missing` or `conflict`, do not draft final rows, choose append ranges, write online, or describe final conclusions as fact.

### P0 Boundary Status

Before any non-P0 action, close or return the P0 boundary with a structured status block like this:

```p0-boundary
atomic_skill: eval-develop-recording
action_to_unblock: draft_then_append_agent_development_evaluation_to_fixed_lark_sheet
p0_contract: fixed_two_step_eval_append
boundary_satisfied: false
status_table: |
  Slot | Mode | Status | Source / Reason | Next action
  evaluated_demand | must_ask if missing | <known|missing|conflict> | <source_or_reason> | <ask|proceed|stop>
  evidence_source_set | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|ask|proceed|stop>
  target_sheet_url | not_applicable | known | fixed by eval-develop-recording default mode: https://bytedance.larkoffice.com/wiki/PkHCwPbN6iHRZ8kr3m9cKbIzn4f | proceed
  sheet_tab | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|ask|proceed|stop>
  target_format | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|proceed|stop>
  metric_counts | must_discover then must_ask if conflicting | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|ask|proceed|stop>
  draft_validation | must_discover | <known|missing|conflict> | <source_or_reason> | <discover|stop>
  draft_review | must_ask | <known|missing|conflict> | <source_or_reason> | <ask|proceed|stop>
  write_permission | must_ask | <known|missing|conflict> | satisfied only by explicit user approval of the draft | <ask|proceed|stop>
  append_start_row | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|proceed|stop>
allowed_while_unresolved:
  - update P0 Boundary Status
  - run P0-required read-only discovery
  - ask exactly one earliest unresolved user-owned P0 question
  - return status and stop
forbidden_while_unresolved:
  - write or modify online artifacts
  - choose final append range before draft review is approved
```

If `boundary_satisfied: false`, stop immediately after returning the status or asking the earliest unresolved user-owned P0 question.

## P0 Closure Rules

The P0 boundary is closed only when every non-deferrable slot is `known`, `inferred_with_source`, or `not_applicable`. `missing` and `conflict` are blocking.

| Slot | Mode | Gate | Resolution rule |
| - | - | - | - |
| `evaluated_demand` | `must_ask if missing` | draft gate | The demand / experiment to evaluate must be identifiable from current conversation or user-provided evidence. |
| `evidence_source_set` | `must_discover` | draft gate | Collect the local project records and conversation evidence used for each field. If evidence conflicts, ask the user which source to trust. |
| `target_sheet_url` | `not_applicable` | fixed | Always fixed to the URL above. |
| `sheet_tab` | `must_discover`, then `must_ask` if ambiguous | draft gate | Use fixed sheet workbook info; if exactly one tab, use it. |
| `target_format` | `must_discover` | draft gate | Read header row, used range, styles, data validation, and current data. Stop if the fixed format cannot be inferred. |
| `metric_counts` | `must_discover`, then `must_ask` if conflicting | draft gate | Numeric fields must be countable from evidence. Leave blank if unknown; ask only when a conflict changes the row meaning. |
| `draft_validation` | `must_discover` | draft gate | Materialize draft rows and evidence, then run `python3 skills/atomic/eval-develop-recording/scripts/validate_eval_rows.py --rows <rows.json> --evidence <evidence.json> --strict-header-order --phase draft`. Stop on validation errors. |
| `draft_review` | `must_ask` | write gate | Show the whole proposed row in chat and ask whether changes are needed. Only explicit approval closes this slot for writing. |
| `write_permission` | `must_ask` | write gate | Treat as `known` only after the user explicitly approves the draft for writing, such as replying `确认写入`. |
| `append_start_row` | `must_discover` | write gate | After approval, append after the last non-empty data row. |

## Target Sheet Inspection

Always inspect the fixed target sheet before drafting rows:

```bash
lark-cli sheets +workbook-info --url "https://bytedance.larkoffice.com/wiki/PkHCwPbN6iHRZ8kr3m9cKbIzn4f" --format json
lark-cli sheets +sheet-info --url "https://bytedance.larkoffice.com/wiki/PkHCwPbN6iHRZ8kr3m9cKbIzn4f" --sheet-id {{sheet_id}} --include frozen,row_heights,col_widths,merges --format json
lark-cli sheets +csv-get --url "https://bytedance.larkoffice.com/wiki/PkHCwPbN6iHRZ8kr3m9cKbIzn4f" --sheet-id {{sheet_id}} --range 'A1:R30' --format json
lark-cli sheets +cells-get --url "https://bytedance.larkoffice.com/wiki/PkHCwPbN6iHRZ8kr3m9cKbIzn4f" --sheet-id {{sheet_id}} --range 'A1:R30' --include value,style,data_validation --format json
```

Use the real header row and column order from the fixed target sheet. The validator assumes the fixed template headers below.

## Fixed Row Template

Every generated row must have exactly these headers, in this order:

```text
使用Agent, 开发DE, PRD链接 / 需求名称, 对话摘要（落文档）, 需求状态（是否完成）, 澄清轮次：定义为在用户给出prd要求生成tech design到认可这个tech design并进行开发的时候，中间进行的有关修改tech design相关内容的最少总轮次, 用户纠错tech design次数, 用户补充tech design细节次数, prd中开发项总数（也可以某种程度上定义复杂程度）, 开发一次通过的开发项数, 代码产物数, 可直接使用的代码产物数, 需修改的代码产物数, 不可用的代码产物数, 最终是否采纳（是/否）, 主要失败类型和原因（优化参考）, 可沉淀内容（需要ingest到wiki的重点开发知识）, 备注
```

Fill rules:

| Header | Fill rule |
| - | - |
| `使用Agent` | Fill the agent name, usually `codex`, only when known. |
| `开发DE` | Fill the developer / reviewer / owner from evidence or user input. Leave blank if unknown. |
| `PRD链接 / 需求名称` | Fill the PRD / Meego / Lark link and demand name when available. |
| `对话摘要（落文档）` | Fill a shareable conversation-summary document link or short evidence pointer. Do not use a local-only Codex task link as the only evidence. |
| `需求状态（是否完成）` | Use only `未完成`, `进行中`, or `完成`. |
| `澄清轮次：...` | Non-negative integer. Count the minimum total rounds from PRD + Tech Design request to approved Tech Design / development start that modified or clarified Tech Design content. |
| `用户纠错tech design次数` | Non-negative integer. Count user corrections of wrong Tech Design plan, wrong path, wrong assumption, or incorrect content. |
| `用户补充tech design细节次数` | Non-negative integer. Count user additions of missing Tech Design detail that were not corrections of an error. |
| `prd中开发项总数（也可以某种程度上定义复杂程度）` | Non-negative integer. Count PRD development items / fields / metrics / dimensions / concrete deliverables under evaluation. |
| `开发一次通过的开发项数` | Non-negative integer. Count development items accepted without user / reviewer modification. Must not exceed total development items when both are known. |
| `代码产物数` | Non-negative integer. Count code / SQL / DDL / config / script deliverables produced by the agent. |
| `可直接使用的代码产物数` | Non-negative integer. Count deliverables usable without manual modification. |
| `需修改的代码产物数` | Non-negative integer. Count deliverables usable only after manual modification. |
| `不可用的代码产物数` | Non-negative integer. Count deliverables rejected as unusable. |
| `最终是否采纳（是/否）` | Use `是` or `否` when known; leave blank if not yet decided. |
| `主要失败类型和原因（优化参考）` | Use concrete failure types and reasons from evidence, not a vague score. Leave blank if no failure is known. |
| `可沉淀内容（需要ingest到wiki的重点开发知识）` | List knowledge worth ingesting into wiki / playbooks / skills. Do not perform ingest unless the current user request explicitly includes `ingest`. |
| `备注` | Optional concise note. |

## Count Rules

- All count columns must be integers `0` or greater. Use blank only when unknown.
- Do not estimate counts from sentiment. Use explicit conversation events, review notes, code artifacts, or user-provided numbers.
- `开发一次通过的开发项数 <= prd中开发项总数` whenever both are known.
- `可直接使用的代码产物数 + 需修改的代码产物数 + 不可用的代码产物数 <= 代码产物数` whenever all involved values are known.
- If the evidence has unresolved ambiguity, leave the count blank and list the ambiguity in `备注` for user review.

## Evidence Collection

Collect a compact `evidence_pack` before drafting:

| Evidence item | Required content |
| - | - |
| `demand_identity` | Demand name, PRD / Meego link, direction if known, and evaluated agent. |
| `conversation_evidence` | Relevant user corrections, user detail additions, Tech Design approval point, and development start point if available. |
| `project_records` | Local raw / wiki / log / WIKI-LOG / working-doc evidence used. |
| `artifact_inventory` | Code / SQL / DDL / config / document deliverables and their usability classification. |
| `unknowns` | Fields left blank and why. |

When evidence is not available in the current context or local project records, ask the user for it or leave the field blank for review.

## Row Generation And Validation

Before showing the draft, create rows JSON and evidence JSON, then run:

```bash
python3 skills/atomic/eval-develop-recording/scripts/validate_eval_rows.py --rows <rows.json> --evidence <evidence.json> --strict-header-order --phase draft
```

The evidence JSON must contain at least one of `conversation_summary`, `project_records`, or `rows` evidence. For final validation, rerun the same script with `--phase final` after applying user edits.

## Draft Review Response

After local draft validation, answer in chat with the full proposed appended row using a **vertical review table**. This is mandatory: do not show the review draft as a wide horizontal table with many columns.

For one generated row, use exactly this Markdown shape:

```markdown
### 待追加需求测试记录 1

| 字段 | 内容 |
| - | - |
| 使用Agent | <value> |
| 开发DE | <value> |
| PRD链接 / 需求名称 | <value> |
| 对话摘要（落文档） | <value> |
| 需求状态（是否完成） | <value> |
| 澄清轮次：定义为在用户给出prd要求生成tech design到认可这个tech design并进行开发的时候，中间进行的有关修改tech design相关内容的最少总轮次 | <value> |
| 用户纠错tech design次数 | <value> |
| 用户补充tech design细节次数 | <value> |
| prd中开发项总数（也可以某种程度上定义复杂程度） | <value> |
| 开发一次通过的开发项数 | <value> |
| 代码产物数 | <value> |
| 可直接使用的代码产物数 | <value> |
| 需修改的代码产物数 | <value> |
| 不可用的代码产物数 | <value> |
| 最终是否采纳（是/否） | <value> |
| 主要失败类型和原因（优化参考） | <value> |
| 可沉淀内容（需要ingest到wiki的重点开发知识） | <value> |
| 备注 | <value> |
```

For multiple generated rows, repeat the same vertical block as `待追加需求测试记录 1`, `待追加需求测试记录 2`, and so on.

After the vertical table block, ask exactly:

```text
请审查这次准备追加的需求测试记录，尤其是各个计数字段、主要失败类型和原因、可沉淀内容。如果需要调整请直接告诉我；如果没有问题，请回复“确认写入”。
```

Do not write online until the user explicitly approves.

## Append Handling

After user approval:

1. Re-run `skills/atomic/eval-develop-recording/scripts/validate_eval_rows.py --phase final` on the final approved rows and evidence.
2. Identify the last non-empty data row from `+csv-get`.
3. Choose `append_start_row = last_non_empty_row + 1`.
4. Write values with `--allow-overwrite=false` whenever possible.
5. Preserve existing rows, sheet names, columns, dropdowns, frozen rows, and formatting.

Recommended value write is `+cells-set` for exact values, because several cells may contain long text and line breaks. If using CSV, make sure commas and line breaks are RFC 4180 escaped.

## Verification

After writing, re-read the written range plus one row above and below. Confirm:

- New rows are appended after the original range.
- Header order still matches the Fixed Row Template.
- `需求状态（是否完成）` is blank or one of `未完成`, `进行中`, `完成`.
- `最终是否采纳（是/否）` is blank or one of `是`, `否`.
- Count columns are blank or non-negative integers.
- The user-reviewed values were written exactly.

If verification fails, stop and report exactly what failed; do not blindly retry.

## Safety Rules

- Never replace existing rows unless the user explicitly asks.
- Never use the ambient browser URL as the write target.
- Never ask for a target sheet URL during normal workflow execution.
- Never write before user draft approval.
- Never perform wiki ingest from `可沉淀内容` unless the current user request explicitly includes `ingest`.
- Never convert subjective impressions into numeric counts.
