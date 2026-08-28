---
name: eval-prd-dev-items
description: 'Fill a fixed Lark/Feishu "需求开发项" spreadsheet from a PRD in two steps: draft PRD-backed field rows for user review, validate them, then append approved rows with light coloring. Use when the user gives a PRD and asks to 拆解开发项/填需求开发项/写到开发项表格.'
author: lizhuorui.7716
---

# eval-prd-dev-items

## Highest-Priority Row Content Rule

For every field / metric / dimension row, decompose only the current PRD. Do not supplement, infer, expand, enrich, or add any PRD-only column value that is not present in the PRD. If the PRD does not contain a value for a target column, leave that cell blank. If the PRD contains an English name, fill the English-name column; if it contains a Chinese name, fill the Chinese-name column; if either is missing, leave the missing side blank. At least one field / metric / dimension that requires development must be identified from the PRD before drafting or writing; list a field only when the PRD itself supports that it needs development.

Exception: `方向`, `难易程度评估`, `模型能力测试`, and `备注` are skill-generated review fields. The skill may draft an initial `方向` and `备注` value, but they must be shown to the user for review and can be changed before writing.

## Fixed Target Sheet

Always use this target spreadsheet URL:

```text
https://bytedance.larkoffice.com/wiki/R5dxwdzX9iG3mTkYQn0cR9IKnzc
```

Do not ask the user for another target sheet URL, do not use the ambient browser URL, and do not switch to any other spreadsheet unless the user explicitly asks to edit this skill again.

## Target Template Lookup Mode

If the user only wants to see the target sheet, target headers, or the row template, answer directly in chat with the fixed target sheet link and the Fixed Row Template below. Do not start PRD decomposition, do not invoke the online append flow, and do not write anything.

## Two-Step Workflow

Step 1 is draft-and-review. Inspect the fixed target sheet, decompose the PRD into the full appended table block, validate the draft rows locally, then answer in chat with the entire proposed appended table using the mandatory vertical review format. The skill may draft `方向`, `难易程度评估`, `模型能力测试`, and `备注`; these fields are not PRD-only fields, so the user must review them. Ask whether anything needs to change, explicitly state the currently judged direction, and allow the user to edit the direction or edit / clear `备注`.

Step 2 is approved online append. Only after the user explicitly says the draft is OK / approved / no changes, treat `write_permission` as satisfied, validate the final rows again, choose append position and light fill color, then append to the fixed target sheet.

Do not write to the online sheet during Step 1.

## Atomic Skill Boundary

This is an atomic skill. Do not invoke `grilling` or any other atomic skill from inside it. This skill owns fixed target inspection, draft table generation, validation, user review, append, row coloring, merge handling, write, and verification.

If a required P0 decision is missing or conflicting, return a structured P0 boundary status to the caller. If invoked directly, ask the single earliest unresolved user-owned P0 question and stop. A calling workflow may route the returned status to `grilling`.

While any active P0 slot is `missing` or `conflict`, do not draft rows, choose append ranges, choose fill colors, merge cells, write online, call downstream workflow skills, or describe downstream implementation steps.

### P0 Boundary Status

Before any non-P0 action, close or return the boundary with a structured status block like this:

```p0-boundary
atomic_skill: eval-prd-dev-items
action_to_unblock: draft_then_append_field_level_prd_dev_items_to_fixed_lark_sheet
p0_contract: fixed_two_step_append
boundary_satisfied: false
status_table: |
  Slot | Mode | Status | Source / Reason | Next action
  prd_source | must_ask | <known|missing|conflict> | <source_or_reason> | <ask|proceed|stop>
  target_sheet_url | not_applicable | known | fixed by eval-prd-dev-items: https://bytedance.larkoffice.com/wiki/R5dxwdzX9iG3mTkYQn0cR9IKnzc | proceed
  sheet_tab | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|ask|proceed|stop>
  target_format | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|proceed|stop>
  field_rows | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|ask|proceed|stop>
  draft_validation | must_discover | <known|missing|conflict> | <source_or_reason> | <discover|stop>
  draft_review | must_ask | <known|missing|conflict> | <source_or_reason> | <ask|proceed|stop>
  write_permission | must_ask | <known|missing|conflict> | default write target is fixed sheet; satisfied only by explicit write approval | <ask|proceed|stop>
  append_start_row | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|proceed|stop>
  previous_requirement_color | must_discover | <known|inferred_with_source|missing|conflict> | <source_or_reason> | <discover|proceed|stop>
allowed_while_unresolved:
  - update P0 Boundary Status
  - run P0-required read-only discovery
  - ask exactly one earliest unresolved user-owned P0 question
  - return status and stop
forbidden_while_unresolved:
  - write or modify online artifacts
  - choose final append range or merge range before draft review is approved
  - choose final fill color before draft review is approved
```

Continue only when the boundary result is:

```text
boundary_satisfied: true
next_allowed_action: continue eval-prd-dev-items current phase
```

or:

```text
boundary_satisfied: false
blocking_slot: <slot>
next_p0_action: <discover|ask|stop>
```

If `boundary_satisfied: false`, stop immediately after returning the status or asking the earliest unresolved user-owned P0 question.

## P0 Closure Rules

The P0 boundary is closed only when every non-deferrable slot is `known`, `inferred_with_source`, or `not_applicable`. `missing` and `conflict` are blocking. `write_permission` is a write-gate P0 slot: the default write target is the fixed target sheet, but online writing still requires explicit user approval of the draft.

| Slot | Mode | Gate | Resolution rule |
| - | - | - | - |
| `prd_source` | `must_ask` if missing | draft gate | Required PRD URL or pasted PRD text. If URL is provided, preserve the raw URL for the `PRD` column. |
| `target_sheet_url` | `not_applicable` | fixed | Always fixed to the URL above. |
| `sheet_tab` | `must_discover`, then `must_ask` if ambiguous | draft gate | Use fixed sheet workbook info; if exactly one tab, use it. If multiple plausible tabs, ask which tab. |
| `target_format` | `must_discover` | draft gate | Read header row, used range, merges, styles/colors, and at least one existing data block. Stop if the format cannot be inferred. |
| `field_rows` | `must_discover`, then `must_ask` if conflicting | draft gate | Extract only PRD-supported fields / metrics / dimensions that need development. |
| `draft_validation` | `must_discover` | draft gate | Materialize draft rows and evidence, then run `python3 skills/workflows/eval-prd-dev-items/scripts/validate_field_rows.py --rows <rows.json> --evidence <evidence.json> --strict-header-order --phase draft`. Stop on validation errors. |
| `draft_review` | `must_ask` | write gate | Show the whole proposed appended table in chat and ask whether changes are needed, especially difficulty, model ability, and remarks. Only explicit approval closes this slot for writing. |
| `write_permission` | `must_ask` | write gate | Default to writing into `https://bytedance.larkoffice.com/wiki/R5dxwdzX9iG3mTkYQn0cR9IKnzc`. Treat as `known` only after the user explicitly approves the draft for writing, such as replying `确认写入`. Do not ask for another target URL. |
| `append_start_row` | `must_discover` | write gate | After approval, append after the last non-empty data row and never inside an existing merged block. |
| `previous_requirement_color` | `must_discover` | write gate | After approval, discover the fill color of the immediately previous requirement cell / merged block. |

## Target Sheet Inspection

Always inspect the fixed target sheet before drafting rows:

```bash
lark-cli sheets +workbook-info --url "https://bytedance.larkoffice.com/wiki/R5dxwdzX9iG3mTkYQn0cR9IKnzc" --format json
lark-cli sheets +sheet-info --url "https://bytedance.larkoffice.com/wiki/R5dxwdzX9iG3mTkYQn0cR9IKnzc" --sheet-id {{sheet_id}} --include merges,row_heights,column_widths --format json
lark-cli sheets +csv-get --url "https://bytedance.larkoffice.com/wiki/R5dxwdzX9iG3mTkYQn0cR9IKnzc" --sheet-id {{sheet_id}} --range 'A1:Z80' --format json
lark-cli sheets +cells-get --url "https://bytedance.larkoffice.com/wiki/R5dxwdzX9iG3mTkYQn0cR9IKnzc" --sheet-id {{sheet_id}} --range 'A1:Z80' --include value,style --format json
```

Use the real header row and column order from the fixed target sheet. The validator assumes the fixed template headers below. The leftmost column must be `方向`.

## Fixed Row Template

Every generated row must have exactly these headers, in this order:

```text
方向, PRD, 业务背景, 指标/维度, 中文名, 英文名, 指标含义, 目标数据集/底表, 加工逻辑, 涉及原子指标, 数据源, 难易程度评估, 模型能力测试, 备注
```

Fill rules:

| Header | Fill rule |
| - | - |
| `方向` | Skill-generated review field. Default labels are only `Search` and `APP`. Judge the current PRD direction before review, show that judgment to the user, and ask the user to explicitly name any new direction label if neither existing label fits. |
| `PRD` | Paste the raw PRD URL directly if the PRD is a URL. If pasted PRD text has no explicit PRD name, leave blank. |
| `业务背景` | Fill only business background explicitly present in the PRD. |
| `指标/维度` | Fill `指标`, `维度`, or the exact PRD category only when explicit. |
| `中文名` | Fill only the Chinese field / metric / dimension name present in the PRD. |
| `英文名` | Fill only the English field / metric / dimension name present in the PRD. |
| `指标含义` | Fill only the definition explicitly present in the PRD. |
| `目标数据集/底表` | Fill only target dataset / bottom table explicitly present in the PRD. If the PRD gives a link for the target dataset or bottom table, include that link in this cell. |
| `加工逻辑` | Fill only processing logic explicitly present in the PRD. |
| `涉及原子指标` | Fill only affected atomic metrics explicitly present in the PRD. |
| `数据源` | Fill only source table / dataset / DataPi / dimension table explicitly present in the PRD. |
| `难易程度评估` | Skill-generated review field. Use only `简单`, `中等`, or `复杂`, then ask the user to review. |
| `模型能力测试` | Skill-generated review field. Use only `检索能力` or `泛化能力`, then ask the user to review. |
| `备注` | Skill-generated review field. The skill may draft a concise remark based on the PRD and row context, then ask the user to review. Write the reviewed value; if the user clears it or says no remark is needed, leave blank. |

## Direction Label Rule

`方向` is the leftmost column and is a skill-generated review field. It is not a PRD-only field, but it must still be reviewed by the user before writing.

Default available direction labels:

- `Search`
- `APP`

Drafting rules:

- Use `Search` when the PRD is about Search Ads, search traffic, search intent, Search datasets / dashboards / adlog / adengine / overture / relevance / adload / PVR, or other Search Ads data-platform work.
- Use `APP` when the PRD is about App Ads, Gaming, Mini Games, ROI2, post-delivery app datasets, app performance metrics, or other App / Gaming data-platform work.
- If the PRD clearly belongs to neither `Search` nor `APP`, do not silently force it into one of the two labels. In the draft review, explicitly say `当前判断为新增方向：<label>` and ask the user to confirm the new direction label name.
- If the PRD is ambiguous between existing labels, choose the best-supported label, then explicitly say `目前判断为 <label> 方向` and mention the uncertainty in `备注` for user review.
- For multiple rows from the same PRD, use the same `方向` value across the whole requirement block unless the PRD explicitly contains multiple independent requirements with different directions.

New direction registration rules:

- If the user explicitly chooses a new direction label during review, add that label to the online dropdown / tag options for the appended `方向` cells, then write the reviewed direction value.
- Do not create a new direction label based only on the agent's guess. A non-`Search` / non-`APP` label requires explicit user confirmation, such as `新增方向：Brand` or `方向改成 Brand`.
- When final-validating rows that use a new direction, include the approved new label in the validation evidence under `direction_labels` or `approved_new_directions`.

## Difficulty Label Rule

`难易程度评估` can only be one of three labels: `简单`, `中等`, or `复杂`. This is a skill-generated review field, so show it to the user for review before writing.

Apply the labels by the highest applicable difficulty. If a row matches both a lower and a higher difficulty condition, use the higher difficulty.

- `简单`: use when the PRD describes a direct exposure, reuse, or light derivative of an existing field / metric / dimension, and the row has an explicit reference caliber or existing source field. Typical simple work includes adding an already-available field to a dataset, exposing a field with no special mapping, adding a metric with an existing formula pattern, or making a narrow display-level change. Do not use `简单` if the PRD requires multi-data-center rollout, historical backfill, non-trivial mapping, new joins, or producer-chain changes.
- `中等`: use when the PRD provides a clear reference caliber or source but development still needs meaningful data work. Typical medium work includes adding a new field / metric / dimension to an existing dataset, applying a small explicit mapping or CASE logic, joining or reusing an existing upstream source, supporting multiple data centers, performing a bounded historical backfill, or validating parity against old and new dashboards. Use `中等` when the work is not 0-to-1 but still requires implementation plus data validation.
- `复杂`: use when the PRD requires a new end-to-end data link, new bottom table or producer task, unclear or disputed caliber, multi-source joins with non-obvious keys, large or risky historical backfill, cross-asset refactoring, changes that affect multiple core datasets / metrics, or a dependency on upstream modeling / dimension-table construction. Also use `复杂` when the PRD lacks enough implementation detail and the missing detail could change the data model or source selection.

Do not invent hidden complexity that is not supported by the PRD or target-sheet context. If difficulty is uncertain after reading the PRD and fixed target sheet, choose the most conservative supported label and explain the uncertainty in `备注` for user review.

## Model Ability Label Rule

`模型能力测试` can only be one of two labels:

- `泛化能力`: use when any of these conditions is met: the PRD requires a brand-new field / dimension development and the original table or related tables do not have a similar flattened metric / reference field; the PRD requires a brand-new end-to-end data link / 0-to-1 chain development; or the PRD does not specify a reference caliber / reference metric and the available PRD and target context clearly show there are no similar metrics or dimensions.
- `检索能力`: use when the PRD describes derivative development, provides a reference caliber / reference metric, or there is a similar reference metric / field / dimension that can be searched and reused as a pattern.

Do not use labels such as `SQL理解`, `链路推理能力`, or any other value.

## Row Generation Rules

Generate only rows for fields / metrics / dimensions that the PRD explicitly says need development. If one PRD asks for several fields or metrics, append one row per field / metric. Do not append rows for upstream tables, DECC tickets, Dorado nodes, validation queries, dashboard configs, or implementation tasks unless the target headers are task-level and the PRD explicitly lists those items.

Before showing the draft, create rows JSON and evidence JSON, then run:

```bash
python3 skills/workflows/eval-prd-dev-items/scripts/validate_field_rows.py --rows <rows.json> --evidence <evidence.json> --strict-header-order --phase draft
```

For every non-empty PRD-only cell, the evidence JSON must contain either the full `prd_text` where the value appears, or `cell_evidence` with a PRD quote. For generated fields, the evidence JSON must mark them as reviewed only after user review; before review, validation is used to catch header, value, link, direction-label, and PRD-evidence problems, and final validation must be run again after review. `方向` and `备注` may be skill-drafted, but they are only writeable after the user reviews the full draft table. If a reviewed row uses a new non-default direction, the evidence JSON must include that label in `direction_labels` or `approved_new_directions`.

## Draft Review Response

After local draft validation, answer in chat with the full proposed appended table using a **vertical review table**. This is mandatory: do not show the review draft as a wide horizontal table with many columns. Put field names on the left and values on the right so the user can review easily.

For one generated row, use exactly this Markdown shape:

```markdown
### 待追加开发项 1

| 字段 | 内容 |
| - | - |
| 方向 | <value> |
| PRD | <value> |
| 业务背景 | <value> |
| 指标/维度 | <value> |
| 中文名 | <value> |
| 英文名 | <value> |
| 指标含义 | <value> |
| 目标数据集/底表 | <value> |
| 加工逻辑 | <value> |
| 涉及原子指标 | <value> |
| 数据源 | <value> |
| 难易程度评估 | <value> |
| 模型能力测试 | <value> |
| 备注 | <value> |
```

For multiple generated rows, repeat the same vertical block as `待追加开发项 1`, `待追加开发项 2`, and so on. Keep the header order exactly the same as the Fixed Row Template. Never use a wide horizontal review table in chat.

Before asking for approval, include one concise direction review line:

```text
方向判断：目前判断为 <Search|APP> 方向；如果需要新增方向，请明确回复“新增方向：<方向名>”。
```

If the draft cannot fit `Search` or `APP`, use this line instead and wait for confirmation before writing:

```text
方向判断：当前判断为新增方向：<方向名>；如果确认使用这个新增方向，请回复“新增方向：<方向名>，确认写入”。
```

After the vertical table block, ask exactly:

```text
请审查这次准备追加的开发项表格，尤其是「方向」「难易程度评估」「模型能力测试」「备注」。方向是我目前判断的一版，如果需要新增方向，请明确回复“新增方向：<方向名>”；备注也是我先拟的一版，如果需要调整或删除请直接告诉我；如果没有问题，请回复“确认写入”。
```

Do not write online until the user explicitly approves.

## Row Color Rules

Every newly appended requirement block must receive a light background fill color. Inspect the fill color of the immediately previous requirement cell / merged block above the new appended block. Choose a different pale color that keeps text readable, such as light yellow, light blue, light green, light purple, light orange, or light gray. Never use dark or saturated colors. If multiple rows are appended for the same PRD, use one consistent light color across the new block.

## Append And Merge Handling

After user approval:

1. Re-run `skills/workflows/eval-prd-dev-items/scripts/validate_field_rows.py --phase final` on the final approved rows and evidence.
2. Identify the last non-empty data row from `+csv-get`.
3. Identify merged columns from `+sheet-info.merged_cells`.
4. Choose `append_start_row = last_non_empty_row + 1`, unless that row is inside an existing merged range; if so append after the merged range end.
5. Select the new light fill color according to Row Color Rules.
6. Write values with `--allow-overwrite=false` whenever possible.
7. Ensure the `方向` cells have a dropdown / tag validation whose options include `Search`, `APP`, and any explicitly approved new direction labels for this append. If a new direction was approved, register it in the dropdown options before or while writing the appended direction cells.
8. For multiple rows from the same PRD, merge repeated requirement-level columns over the new row span to match the target pattern. `方向` is a requirement-level column: merge it over the same row span as the same PRD / requirement block.
9. Preserve existing rows, merges, sheet names, and columns.

Recommended value write:

```bash
lark-cli sheets +csv-put \
  --url "https://bytedance.larkoffice.com/wiki/R5dxwdzX9iG3mTkYQn0cR9IKnzc" \
  --sheet-id {{sheet_id}} \
  --start-cell "A{{append_start_row}}" \
  --allow-overwrite=false \
  --csv @{{csv_file}}
```

Use `+batch-update` when performing several writes / merges / formatting operations that should succeed together.

## Verification

After writing, re-read the written range plus one row above and below. Confirm the new rows are appended after the original range, the fill color is light and different from the previous requirement color, the PRD-only values are supported by PRD evidence, `方向` is present in the dropdown / tag options, `模型能力测试` is only `检索能力` or `泛化能力`, and `备注` matches the reviewed draft value or is blank if the user cleared it. If verification fails, stop and report exactly what failed; do not blindly retry.

## Safety Rules

- Never replace existing example rows unless the user explicitly asks.
- Never use the ambient browser URL as the write target.
- Never ask for a target sheet URL during normal workflow execution.
- Never write before user draft approval.
- Never fill missing content from general knowledge, team knowledge, local wiki, raw files, or likely business context when the PRD itself does not contain that content.
