---
name: g1-demand-analysis-and-clarification
description: "Analyze a data-platform requirement against the local wiki and raw evidence, then produce required confirmation items before Tech Design. Use as the first atomic step in workflow-development-agent, or when the user wants requirement type, assets, lineage, source, and business-scope clarification before drafting."
packageType: data-dev
---

# Demand Analysis And Clarification

Use this atomic skill before Tech Design drafting. Its job is to convert a PRD, user request, or rough development idea into a user-facing confirmation checklist: enough of an overall development route to check whether the plan is viable, plus only the user confirmations that affect whether the plan itself is correct.

This skill does not draft the final Tech Design and does not ingest wiki pages. If wiki coverage is missing, return the missing assets and ask whether the user wants a separate `ingest` run.

## Inputs

Accept any combination of:

- PRD / one-pager / user message / Lark link / pasted requirement.
- Existing local raw references, SQL snippets, screenshots, or previous working docs.
- Candidate table, dataset, metric, dimension, pipeline, DataPi, Dorado, Aeolus, Hive, or DataHub names.
- Optional business direction and expected output target.

If a required fact cannot be discovered from provided material, wiki, raw, or platform evidence, mark it `待用户确认` instead of inventing a value.

## Required Discovery

1. Scan local skills and read task-relevant skill descriptions when called inside the repo.
2. Identify candidate business direction, usually from `wiki/<business>/` coverage and requirement keywords.
3. Search existing wiki pages before asking the user:

   ```bash
   find wiki -maxdepth 3 -type f \( \
     -path '*/tables/*' -o -path '*/datasets/*' -o -path '*/metrics/*' -o \
     -path '*/dimensions/*' -o -path '*/pipelines/*' -o -path '*/topics/*' -o \
     -path '*/playbooks/*' \
   \) | sort
   rg -n "<requirement_keyword>|<asset_name>|<metric_name>|<dimension_name>" wiki raw
   ```

4. Read the specific pages that appear relevant; do not rely only on filenames.
5. If the requirement mentions DataPi / Dorado / Aeolus / Hive / DataHub facts that are not in wiki/raw, collect read-only platform evidence when available, or list the exact missing evidence.
6. For every target dataset, check whether adding the requested dimension is feasible at the current dataset grain and stability boundary. Do not assume a dataset can accept a new dimension. If the new dimension may change grain, duplicate rows, break metric additivity, or conflict with a stable consumption surface, make it a scheme-level `风险与确认项`.

## Development Type Rules

The user-visible development type has only two stable values:

| Type | Use when |
|---|---|
| `新增` | The requirement needs a new physical table, view, dataset, report exposure, or other new durable asset. |
| `存量` | The requirement modifies, extends, exposes, syncs, or clarifies existing assets, even when the change is complex. |

If the type cannot be safely determined, set `development_type: "待确认（新增/存量）"` in frontmatter and ask the user to choose in `风险与确认项`. Do not use richer enum values such as `existing_lineage_iteration` or `new_table_or_dataset` in the user-facing properties.

More specific concerns, such as口径语义、跨区同步、回溯、schema 变更, should appear as concise route/risk text only when they affect confirmation. They are not separate `development_type` values.

## Required Output

Produce a demand-analysis document or chat block with the shape below. When called by `workflow-development-agent`, write exactly one durable G1 artifact in the requirement-name workspace:

```text
requirement/<需求名>/demand-analysis-checklist.md
```

Artifact budget:

- G1's only required durable artifact is `demand-analysis-checklist.md`.
- Do not create G1 sidecar files such as field allocation sheets, evidence manifests, copied platform dumps, SQL drafts, or separate P0 question files unless the current user explicitly asks for that specific artifact.
- The body of the G1 artifact is only for user confirmation. Do not add internal audit sections, evidence indexes, process tables, detailed analysis, SQL, DDL, validation plans, or full field inventories.
- Keep the G1 artifact compact and readable. Target 35-70 lines and avoid exceeding 90 lines unless the user explicitly asks for a longer checklist.
- Use a plain Markdown visual style inspired by concise cards: short title, one-line basis, note properties in frontmatter, simple tables, and highlighted risk blocks. Do not build frontend/HTML/CSS or decorative UI.
- Reference evidence only inside the sentence that needs it, using short names such as PRD, DataPi, target table, or wiki page. Do not create a separate evidence section.
- If a long inventory or deep investigation is needed for G2, state the scheme-level decision it affects and leave implementation detail to G2 or an explicit helper request.
- G1 should not ask about implementation choices that do not change the overall plan, such as clone-vs-direct rollout, exact SQL, field ordering, validation query shape, release batch, or rollback mechanics. Put those in G2.

Workspace naming rules:

- Use a visible top-level `requirement/` directory, not hidden `requirement/`.
- Use the human-readable Chinese requirement name as the child directory. Do not use PRD tokens, random IDs, or English-only slugs as the workflow folder when a Chinese requirement name is known.
- If the requirement name is not yet known, return it as a required confirmation item for `workflow-development-agent`; once confirmed, the workflow should create or migrate to `requirement/<需求名>/`.

Standalone runs may answer in chat unless the user asks for a local artifact.

Required content:

Use only the sections defined in `references/demand-analysis-checklist.md`:

1. Note properties / frontmatter.
2. Title and basis line.
3. `一、目标开发资产`.
4. `二、指标 / 维度与口径`.
5. `三、涉及的数据链路`, including the three-node Mermaid lineage diagram inside this section.
6. `四、数据来源`.
7. `五、风险与确认项`.
8. `六、执行前置条件`.

Frontmatter is the note-property area. Keep only the properties needed here: `artifact_status` for workflow validation, plus `development_type`, `business_direction`, and `pending_confirmations` for user confirmation. Do not add `artifact_type`, `requirement_id`, `requirement_name`, `requirement_type`, `g1_decision`, `topic_slug`, or other properties unless the user explicitly asks.

`development_type` must be only `新增` or `存量` when it is known. If it cannot be safely determined, write `待确认（新增/存量）` in frontmatter and add a `风险与确认项` block asking the user to choose; do not silently choose one. `business_direction` must use the wiki business directory name such as `search`; if uncertain, write `待确认` in frontmatter and ask under `风险与确认项`. `pending_confirmations` must equal the number of unresolved user-owned confirmation items in `风险与确认项`.

Lineage diagram rules:

- Draw exactly three nodes with Mermaid `flowchart LR`, placed inside `三、涉及的数据链路` before the action table.
- Each node label must contain only the development asset name and SLA in this form: `<asset_name>(<SLA>)`.
- If an asset is new, prefix the asset name with `（新）`, for example `（新）dwd_xxx(SLA未知)`.
- Tables use table names; datasets use dataset names. Do not put asset type, IDs, owners, arrows labels, notes, or other metadata inside nodes.
- Read SLA only from the corresponding wiki page frontmatter/header. If the page has no SLA or the asset has no page, write `SLA未知`.
- Do not add a visible caption or explanatory note around the lineage diagram in the generated checklist; the diagram itself is the route summary.

Metric / dimension table rules:

- The column order is fixed: `名称 | 类型 | 口径 | 公式`.
- Every row must have exactly four cells. Do not shift口径 into the `公式` column.
- `口径` is a concise natural-language definition or business meaning.
- `公式` contains only formula / expression text. If there is no formula, write `不涉及`.

Data lineage action table rules:

- `三、涉及的数据链路` must describe what the development will do, not only where evidence came from.
- Write one concrete action per row in the `链路动作` column, in execution order: for example add a dimension to a table, add a metric, aggregate to a new table, pass through a dimension to a dataset, expose a filter to a dashboard, or split a route into a new asset if modifying the existing dataset is unsafe.
- Keep actions detailed enough for the user to understand the proposed route, but do not include implementation SQL, DDL, validation SQL, rollout batch, or rollback mechanics.
- Each row must name exactly one carrier asset in `载体 / 资产`, prefixed by its asset type, such as `表：ad_dwa.xxx` or `数据集：TTSA xxx`. Do not put multiple assets in one row.
- For new-table or new-dataset plans, state the main dimensions / metrics carried by that asset in the action sentence, limited to the 3-5 fields that define the route.

Data source table rules:

- `四、数据来源` is the source table for the metrics / dimensions listed in `二、指标 / 维度与口径`, not a general evidence list for the whole checklist.
- Use columns `名称 | 类型 | 数据来源 | 来源说明`.
- Include one row per metric / dimension that matters to the proposed route.
- `数据来源` should name the source table / dataset / field path when known. If the source is conflicting or missing, write `待用户确认` and add a matching risk block.
- Do not list PRD, wiki, raw, or platform pages as generic sources unless they are the actual source-of-truth for a metric / dimension.
- Do not ask the user to reconfirm a metric / dimension source merely because it appears in the requirement. If the PRD names a source and local wiki, raw SQL, or read-only platform evidence can trace that source into the proposed route without contradiction, record it as the current source and continue.
- Ask a source question only when the source is absent, the named asset cannot be found, multiple credible sources conflict, or the available source cannot cover the requested metric / dimension semantics.

The checklist should make uncertainty explicit. If a choice cannot be safely decided from PRD, wiki, raw, read-only platform evidence, or explicit user wording, do not choose it silently. Put it under `风险与确认项` or `执行前置条件` as something the user must confirm.

Process-level confirmation items should be derived from the analysis, not copied as a large fixed checklist. Include only items that are either uncertain, source-conflicting, permission-sensitive, or would change the development path. The standard confirmation domains are:

- `development_type`: whether the demand is `新增`, `存量`, or still needs the user to choose between them.
- `target_development_assets`: tables, datasets, metrics, dimensions, dashboards, DataPi assets, and whether each is new or existing.
- `metrics_dimensions_and_paths`: metric / dimension / field names, canonical paths, aliases, and source-of-truth paths.
- `involved_data_lineage`: existing wiki coverage and whether missing lineage / assets should trigger a separate `ingest` run.
- `data_sources`: whether the source is PRD-provided, user-provided, SQL-backed, platform-backed, or inferred from wiki.
- `business_direction`: whether the requirement belongs to an existing `wiki/<business>/` scope or needs a new business direction.

For every process-level domain that affects the G1 decision, decide whether it is already confirmed or still needs user confirmation. Confirmed domains can be one short row in the relevant table. Missing or conflicting domains must appear as risk blocks in `风险与确认项`; do not hide them in notes.

Risk confirmation scope:

- Ask only scheme-level questions that can change whether the overall route is valid, such as data source availability, source-of-truth conflict, dataset dimension-add feasibility, grain changes, metric additivity, missing wiki business direction, or whether the asset is new vs existing.
- Before adding a confirmation item, state the exact user decision that would close it. If two findings require the same decision, merge them into one risk block.
- Treat “whether an existing dataset can add the dimension” and its consequences, including grain change, row expansion, metric additivity, total-volume diff, and stable-consumer impact, as one confirmation item unless they require genuinely different user decisions.
- Do not ask whether a traceable source is authoritative by default. Ask only when source evidence is missing, unresolvable, contradictory, or semantically incomplete for the requested field.
- Minimize confirmation count. A risk observation is not automatically a user question; keep it in `当前判断` under the single decision it supports.
- Do not ask implementation-detail questions in G1, such as whether to clone a gray dataset, exact publish batch, SQL expression details, field order, validation SQL, or rollback procedure.

## Output Format

When producing a file, use `references/demand-analysis-checklist.md` as the exact visible shape and set `artifact_status: READY` only after the checklist is complete enough for workflow review. If unresolved P0 confirmation items remain, the file may still be `READY` for G1 `NEEDS_HUMAN`, but every unresolved item must appear under `风险与确认项` or `执行前置条件`.

When answering in chat, use concise headings:

1. `目标开发资产`
2. `指标 / 维度与口径`
3. `涉及的数据链路`
4. `数据来源`（仅有必要时）
5. `风险与确认项`
6. `执行前置条件`

## Boundaries

- Do not modify `wiki/` or `WIKI-LOG.md` unless the current user message explicitly includes `ingest` and the caller switches to the project ingest workflow.
- Do not draft final Tech Design prose; return a checklist and solution outline for the user to check.
- Do not use G1 to write detailed implementation plans, DDL, validation SQL, full per-field inventories, acceptance reports, or final delivery docs. Those belong to G2 or later unless the user explicitly asks for a separate G1-side artifact.
- Do not add visible sections outside the template. In particular, do not add `结论概览`, `详细分析`, `过程确认项`, `Evidence`, `Open Questions`, `G1 Gate Decision`, `开发范围契约`, `证据索引`, or a visible inline tag row for type/business/pending confirmations.
- Do not treat adding a dimension to a dataset as automatically safe. Always check the dataset's grain and stable consumption boundary; if the added dimension can change grain or metric behavior, ask at G1.
- Do not ask broad free-form questions. If decisions block classification or continuation, return structured required confirmation items for `workflow-development-agent` to route into `grilling`.
- Do not treat a wiki page as complete just because a filename matches; read the page and record coverage gaps.
- If called by `workflow-development-agent`, return the analysis result and unresolved confirmations, but do not treat analysis completion as user approval. After every generated or revised checklist, the workflow keeps G1 at `NEEDS_HUMAN` until the user explicitly approves the current checklist / scheme; only then may it record G1 as `PASS` or an explicitly accepted `WARN`.
