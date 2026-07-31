---
name: workflow-tech-design
description: Draft, grill, review, and revise KDB Tech Design documents for Search Ads/data-platform work. Use when explicitly requested for Tech Design work; before drafting, resolve only the P0 boundary through grilling: template, online landing doc link, local dev doc, author, topic, source set, and user-owned blocking design decisions.
---

# workflow-tech-design

Use this skill only when the user explicitly asks for `workflow-tech-design`, asks to write / grill / review / improve a KDB Tech Design, or asks for a Search Ads data-platform technical design involving Hive tables, Aeolus/Fabric datasets, DataHub, Dorado/Oceanus, Datapi, Manta, DECC, lineage, metrics, or data-platform delivery.

Do not use it for PRD writing, generic non-KDB architecture docs, pure coding tasks, or non-technical summaries unless the user explicitly asks to adapt this workflow.

## Goal

Produce or improve a KDB Tech Design that is ready for user review, with the right template, evidence-backed research, explicit data model decisions, lineage, test plan, and backfill/rollout notes. Every run must have an online Feishu / Lark landing document link as the formal Tech Design target, plus a local `raw/references/开发文档-<topic-slug>-codex.md` working document for Codex notes, source boundaries, and evolving development advice.

Do not hardcode a personal author. Resolve the author for each run from the current request or target document.

## Atomic Skill Calls

This workflow composes atomic skills instead of expanding their internals here.

- Invoke `grilling` before drafting whenever the Tech Design format, goal, source evidence, doc target, or blocking decision is unclear.
- Invoke `painting-blood` whenever a lineage / bloodline diagram is needed. A lineage diagram is mandatory in every Tech Design unless the user explicitly says not to include one.
- Invoke `diff-show` only when the user explicitly asks to compare two Tech Design versions or review a native diff.

The `grilling` boundary is: the selected template is known, the online landing document link is known, the local development document path is known, the document author is resolved, the design topic is clear, the minimum source set is identified, and any user-owned P0 decision that would change the document structure or implementation direction has been answered.

## Grilling Invocation Contract

This workflow must not bypass `grilling` with ordinary assistant questions.

- All pre-draft clarification questions must be routed through `grilling` unless the answer is already explicit in the current user message or target document.
- Do not write free-form instructions like `ask the user...`, `confirm...`, or `询问...` for P0 boundary items. The wording must say `invoke grilling` and name the single P0 question.
- A `grilling` invocation for this workflow may ask only P0 boundary questions. Do not ask P1 / P2 quality questions before drafting; capture them as `TBD` / `待确认` in the Tech Design or final notes.
- Ask exactly one P0 question at a time and include a recommended answer. Wait for the user's answer when the item is a user-owned decision.
- If multiple P0 items are missing, resolve them in dependency order: template -> online landing document link -> local development document path -> author -> design topic -> minimum source set -> blocking implementation direction.
- A likely default is not authorization to draft. Defaults may be recommended, but user-owned P0 decisions must be confirmed through `grilling`.
- Do not create or update a Tech Design draft, including a local preview, until the P0 boundary is satisfied. A scratch preview before boundary closure is allowed only if the user explicitly asks for a scratch preview.
- Once the boundary is satisfied, stop grilling and draft. Do not keep grilling for details that can be marked `TBD`.

## First Principles

- Start from the raw business/data problem, not from a template.
- If the goal is unclear, invoke `grilling` for the next single P0 boundary question before writing.
- Before drafting, resolve whether the user wants the `Simple Tech Design` or `Complex Tech Design` template through `grilling`, unless the current user message has already specified one explicitly.
- Before drafting, resolve the online Feishu / Lark landing document link through `grilling` unless the current user message already provides one. This workflow must not draft a formal Tech Design with only a local target.
- Before drafting, resolve or create the local development document path under `raw/references/` using the `开发文档-<topic-slug>-codex.md` naming rule. Treat this file as the mutable Codex working document, not as the formal Tech Design.
- If the goal is clear, inspect available sources instead of asking the user to repeat them.
- Every design choice must answer: why this layer, why this field, why this calculation, why this validation.

## Required Source Order

When available, read sources before drafting:

1. User-provided PRD / demand doc.
2. Existing KDB Tech Design references.
3. User's Feishu daily notes or chat notes as clues for progress and search terms only; do not cite them as Research sources.
4. Local SQL/table/code files under the active workspace, especially `raw/code/`, or user-provided repo / KDB path when relevant.
5. Aeolus/Fabric/DataHub/Dorado/Coral/Manta links, when accessible.

If a source cannot be read, mention it briefly in the final note; do not invent details.

## Choose Simple Vs Complex Format

Do not auto-pick the format silently.

- If the user has already explicitly said `simple / 简洁 / 简单模板` or `complex / 复杂模板`, follow that choice.
- Otherwise, invoke `grilling` for this single P0 question first, including the project template links: `这次 Tech Design 你要用简洁模板还是复杂模板？推荐：<recommended template and reason>。简洁模板参考：<simple template links>；复杂模板参考：<complex template links>。`
- Only after the user answers and the document target is known may drafting begin.

Template links to include in that first question:

- 简洁模板参考：`https://bytedance.larkoffice.com/docx/E8TPd0VFgo9s8fxR9VBle2F1gBf`、`https://bytedance.larkoffice.com/docx/LfVdd0DkaoBs9XxQ8AMltD5RgSh`
- 复杂模板参考：`https://bytedance.larkoffice.com/wiki/B36mweKtmiFeP0k2Vh3cgPqVn04`

Local empty templates:

- Simple: `references/simple-tech-design-template.md`
- Complex: `references/complex-tech-design-template.md`
- DECC-DDL: `references/decc-ddl-template.md`

## Choose Document Target

Do not silently choose where the Tech Design lands. A formal Tech Design must have an online Feishu / Lark landing document link, and the repo must keep a local development document beside it.

- If the user provides a Feishu / Lark doc link, treat that link as the online landing document target.
- If no Feishu / Lark landing link is specified, invoke `grilling` for this single P0 question: `请提供这次 Tech Design 的线上飞书 / Lark 落地文档链接。推荐：先给一个 wiki/docx 空文档链接作为正式落点；本地我会同步维护 raw/references/开发文档-<topic-slug>-codex.md 供你随时查看和手改。`
- If the user asks to land only in the current repo, invoke `grilling` for the missing online landing link instead of creating a formal local-only Tech Design. A local-only scratch is allowed only when the user explicitly says it is not the formal Tech Design.
- Only perform online document write actions after the target is known and the user has authorized writing. Reading the online target for context is allowed when needed. Local development document updates are allowed once the target and topic are known.

### Local Output Rule

Every formal Tech Design run maintains a local development document in `raw/references/` and stores supporting code artifacts in `raw/code/`.

- Local development document file name: `开发文档-<topic-slug>-codex.md`.
- The local development document is not a duplicate of the online Tech Design. It should contain: online Tech Design link, PRD link, current topic, allowed evidence / wiki page boundary, current development process log, current development decisions, field naming notes, open questions, and local artifact links.
- Users may edit this local development document at any time. Before giving later development advice for the same requirement, read this local development document first and respect its latest scope and decisions.
- If the local document defines an allowed evidence boundary, do not read broad wiki pages beyond that boundary unless the user explicitly expands it or the current task cannot be completed safely without one additional named source.
- Supporting SQL, DDL, producer proposals, validation SQL, or code-like artifacts created for that Tech Design: `raw/code/tech-design-<topic-slug>-<suffix>.<ext>`.
- Do not put `.sql`, generated diff files, producer code, DDL proposals, or validation scripts under `raw/references/`; `raw/references/` is for research/source notes and markdown design evidence, not code files.
- Do not create `tech-designs/` or write Tech Design drafts in the repo root.

## Resolve Author

Do not assume the author from the original skill creator, current OS username, git config, or Lark login identity.

Author resolution order:

1. If the user explicitly provides an author, use that value.
2. If updating an existing Tech Design and the document already has an `Author` field, preserve the existing author unless the user asks to change it.
3. If the project has a clearly documented owner / author convention in the target template or request context, use that convention and mention the basis in the final note.
4. Otherwise, invoke `grilling` for this single P0 question: `这次 Tech Design 的 Author 要写谁？推荐：<recommended author if there is evidence, otherwise say no safe default>。`
5. Do not draft with `Author: <author>` or a guessed author before this P0 item is resolved, unless the user explicitly asked for a scratch preview.

### Simple Tech Design

Use the simple format for narrow data-platform changes, such as:

- add/remove/modify metrics or dimensions in an existing dataset;
- split an existing metric by an existing dimension, e.g. inner/outer flow;
- rename, deprecate, or hide existing dataset fields;
- add a small number of Hive/table fields without changing the main data flow;
- adjust formulas, aliases, enum mapping, or dataset display logic;
- simple validation/backfill for an existing table or dataset.

Draft simple Tech Designs from `references/simple-tech-design-template.md`. Keep the section names and table columns unless the target document already has a compatible template that the user asks to preserve.

### Complex Tech Design

Use the complex format for work that is effectively a full implementation plan, such as:

- building a new dataset or rebuilding an existing dataset;
- creating new DWD/DWI/DWA/DM tables or changing the main data flow;
- multi-layer lineage changes across several tables/datasets;
- cross-region, TTP/EU/SG sync, DECC, or compliance-sensitive delivery;
- large schema design, primary key/grain changes, lifecycle/partition design;
- migration from multiple old datasets/links into one unified chain;
- downstream impact analysis, dashboard/app migration, or stability requirements.

Draft complex Tech Designs from `references/complex-tech-design-template.md`. Keep the section names and table columns unless the target document already has a compatible template that the user asks to preserve.

For complex docs, write enough detail that the Tech Design can act as the implementation plan. Include data flow, table grain, primary key, partition, lifecycle, schema, data logic, DECC/sync if relevant, dataset exposure, impact, test, and rollout plan.

## Common Rules

- Feishu document title must be set to `Tech Design - <topic>`; the body must not repeat this as an H1. If the title is missing after overwrite, set the Drive/docx title again.
- The `Author` field must follow `Resolve Author`; never fill a personal default just because it appeared in this skill's history.
- A lineage / bloodline diagram is mandatory in every Tech Design unless the user explicitly says not to include one.
- The lineage / bloodline diagram must be created through the `painting-blood` workflow, not omitted and not replaced by plain text only.
- Keep PRD content summarized; do not write a PRD.
- In `BackGround` / `Background`, write the business/data problem directly; avoid phrases like `PRD says` / `PRD 中的核心背景是`.
- `Research` should be presented as a compact table whenever possible, instead of long prose.
- `Research` should primarily contain related Feishu / Lark research docs, design docs, investigation docs, wiki pages, or meeting notes that materially inform the design, plus a brief one-line explanation for each.
- Preferred columns for `Research`: `调研文档` + `简要说明`.
- In `调研文档`, use direct Feishu / Lark document links whenever available. Platform links such as Dorado, Aeolus, DataHub, Fabric, lineage pages, or board links may be included only when no related Feishu research doc exists or when the platform page itself is the authoritative evidence needed for implementation.
- PRD must not appear as a row inside `Research`. Put PRD only in the title metadata / requirement link / background source, not as research evidence.
- Before first drafting, perform broad search for related Feishu / Lark documents using PRD keywords, table / dataset names, metric names, dashboard names, and stakeholder terms. Use platform links discovered during search as supporting evidence, but do not make them the default shape of Research when relevant Feishu docs exist.
- If a local `开发文档-<topic-slug>-codex.md` already exists and defines a related-page / evidence boundary, revisions and follow-up development advice must stay inside that boundary unless the user explicitly expands it or one additional named source is necessary to avoid an unsafe answer.
- Keep `Research` short: only retain the document or evidence item and the brief reason it matters to this Tech Design.
- Do not list PRD, daily notes, chat notes, or template references as Research.
- Daily notes/chat may be used to discover search terms and progress clues only.
- Mark uncertain or blocked items as `TBD` / `待确认`, not as facts.
- If a metric list is very large, link the source sheet/table instead of expanding many rows in the Tech Design body.
- In `Tables`, prefer the table list and field-change table; avoid extra prose if the table itself is clear.
- For validation SQL, include every layer where a field is added or consumed; if the test table name is unknown, use `测试表` / `${test_table_or_prod_table}` placeholder.
- Backfill defaults to `TBD` unless the user explicitly asks to document concrete backfill progress.
- If the design adds fields to a Hive / DWA / DM table, include a dedicated DECC / Schema 工单 section with the DDL artifact link and the actual ticket link. If the ticket is not created yet, write `待创建，创建后回填真实工单链接`; do not omit the ticket-link row.
- For multi-region / cross-region / outbound / DES-HDFS / DECC tables, document the delivery order explicitly: submit and approve DECC / schema field-change ticket first, confirm source and sync target schemas, then modify Dorado / Oceanus producer SQL, then validate SG / US / EU outputs and downstream dataset exposure.
- When adding physical fields to an existing Hive table, first inspect the existing field names in that table and preserve its naming style. Prefer `<filter_or_business_prefix>_<existing_atomic_field_name>` over invented semantic names. For example, if the table already uses `show_num`, `search_result_show_cnt`, `g_pos_0_ad_show_pv`, and `g_pos_0_to_3_ad_show_pv_without_pseudo_ads`, filtered fields should keep those suffixes instead of using new suffixes like `unique_*` or `top1_*`. Dataset display names may follow PRD wording, but physical table fields should follow the table.

## Simple Format Content Requirements

- BackGround: write it directly from the PRD. Only do two things: `1)` briefly introduce the business background, and `2)` clearly list what needs to be delivered. Do not expand into technical方案、分层设计、风险、血缘或实现细节 in this section.
- For the user's preferred simple-background style, default to this shape unless the user asks otherwise:
  - paragraph 1: what this board / dataset / product is used for and why this demand exists;
  - paragraph 2: what is currently missing or insufficient;
  - paragraph 3: what this demand needs to deliver, usually as a short list of metrics / dimensions / outputs.
- Research: related Feishu / Lark research documents first; platform links only as supporting or authoritative fallback evidence.
- Research: present it as a short table by default.
- Research: do not include the PRD itself as one of the rows.
- Research: do not expand raw investigation conclusions in the table; keep one brief explanation per linked document.
- Recommended simple-format Research table:
  - `调研文档`: related Feishu / Lark doc, wiki page, design doc, investigation doc, meeting note, or authoritative platform fallback link
  - `简要说明`: one short sentence only
- Data Models / Tables: actual upstream/downstream lineage. Include every table that needs field changes or validation; do not collapse known chains into vague `related tables`.
- Always include a dedicated `血缘图` section near `Data Models`, and render the lineage as an actual Feishu whiteboard via `painting-blood`.
- Data Models / Dataset: include only datasets that truly exist in the demand. Avoid status columns unless the user asks.
- Tables&Datasets: for simple Tech Designs, write one implementation-chain table that combines the development recommendation and touched assets. Do not split each table / dataset into separate mini tables unless the user explicitly asks.
- Tables&Datasets must use the strict development-carrier style from the 2026-07-29 Search local-service adload/PVR revision: one row per concrete development carrier, ordered upstream to downstream, with the `开发说明` cell explaining exactly which fields/metrics are developed on that carrier and why they belong there. Treat views, physical tables, datasets, sync targets, and dashboards as separate carriers when they have different work.
- The `开发说明` cell must be implementation-facing, not a generic description. For every row, state the specific new/modified fields or metric display names, whether the row is a physical schema change, a view projection, a dataset formula/config change, a sync/schema approval item, or dashboard configuration, plus the source/denominator/numerator ownership when relevant.
- When a metric spans multiple sources, explicitly split the physical fields by source table/view and put the final ratio/formula only in the dataset row. Example: adload numerator from a Fabric/view row, Search Result Show or request-level PV from a traffic table row, ecom/Toko denominator branch from an ecom table row, and final `local_service_*` ratios from the Aeolus/Fabric dataset row.
- If a row touches a table or view, the `开发说明` must think through DECC/schema/sync even when the conclusion is no existing DECC: preserve any existing DECC/outbound/cross-region/replica links already present in the target document or verified sources; state whether field新增 still needs a separate schema/DECC ticket; if no DECC is found after code/outputs review, write that explicitly instead of omitting it.
- Do not drop existing DECC links while rewriting Tables&Datasets. If the old row contains DECC data links, Transfer Job IDs, outbound links, or caveats, carry them forward unless new evidence proves they are wrong.
- If any table schema changes are required, include `DECC / Schema 工单` immediately after `Tables&Datasets` and before the metric/field table. The section must contain at least: scope, DDL artifact or inline DDL, ticket link, status, and notes. If the target document's current structure has a `Dataset 新增指标` / metric table and the user asks for DDL after it, add a dedicated `新增字段 DDL` subsection immediately after that dataset metric table as well.
- The `Tables&Datasets` section must follow this format:

```text
## Tables&Datasets

| Data Center | Timezone | Table / Dataset Name | 开发说明 |
| - | - | - | - |
| <region / data center> | <timezone> | <upstream table link or table name> | <字段来源、透传方式、表结构是否调整、分区 / 时效要求、需要校验的字段。多条说明用 `<br/>` 换行。> |
| <region / data center> | <timezone> | <dataset link or dataset name> | <dataset 需要新增 / 修改的指标、维度、公式、过滤条件，以及沿用的既有口径。多条说明用 `<br/>` 换行。> |
| <region / data center> | <timezone> | <dashboard / downstream link or asset name> | <字段发布后的看板配置、展示方式、筛选 / 下钻要求、验收口径。多条说明用 `<br/>` 换行。> |
```

- Add one row per touched table, dataset, downstream dashboard, or sync target, ordered upstream to downstream.
- The chain table should answer the full development path: which source table supplies the field / metric, whether table schema changes are needed, where dataset formulas or dimensions are added, and which downstream dashboard / product needs configuration.
- The table must be complete enough that an engineer can answer `which table/view/dataset owns each development metric?` without reading later sections. If a requested metric requires 1 view, 2 tables, and 1 dataset, all 4 carriers must appear in the table.
- For table/view rows, include DECC/schema notes inside `开发说明` even when there is also a separate DECC section. Mention existing sync links/caveats inline so reviewers do not lose them during copy-editing.
- For dataset rows, list the final user-facing metric names and specify which table/view fields feed numerator and denominator. Avoid hiding physical field ownership behind a vague `dataset新增指标` phrase.
- DDL format for schema tickets should be generated from `references/decc-ddl-template.md`, using concrete `ALTER TABLE <db>.<table_or_view> ADD COLUMNS (...)` blocks with field type and English COMMENT. Keep ratio metrics out of Hive DDL when they are dataset-calculated fields.
- Field tables: keep columns to Type, Name, Description, Data Source, Calculation Logic unless another column changes implementation.
- Test Case: short unordered list of required checks, then SQL snippets.

Example Research shape:

```text
| 调研文档 | 简要说明 |
| - | - |
| <link or asset> | one-line conclusion |
| <link or asset> | one-line conclusion |
```

## Reference Tech Designs

Maintain a reference pool. For each new Tech Design, randomly choose about 3 relevant references from the applicable pool; do not always use the first 3. Use references for format/style only; do not copy them into `Research`.

Simple references:

- `https://bytedance.larkoffice.com/wiki/CmEJwfnEUiayiWkDR9scLS6bnWf`
- `https://bytedance.larkoffice.com/wiki/AN5zwJQvuiEYMLkERSncwz8Tn9f`
- `https://bytedance.larkoffice.com/docx/E8TPd0VFgo9s8fxR9VBle2F1gBf` - reviewed template for Search Ads data-platform field changes
- `https://bytedance.larkoffice.com/docx/LfVdd0DkaoBs9XxQ8AMltD5RgSh` - template for dataset metric split Tech Designs

Complex references:

- `https://bytedance.larkoffice.com/wiki/B36mweKtmiFeP0k2Vh3cgPqVn04` - complex dataset reconstruction / implementation-plan style

When more complex references are added later, include them in this pool and still sample randomly.

## Review Feedback Rules

When the user comments on a generated Tech Design, summarize reusable rules back into this skill, not only into the current document.

## Grill Behavior

If drafting is blocked by a missing P0 decision, invoke `grilling`, ask one question at a time, and include a recommended answer. If the answer can be inferred from PRD, daily notes, SQL, Feishu docs, or the target document, infer it and mark the confidence. Do not invoke `grilling` for P1 / P2 refinements; write those as `TBD` / `待确认` in the Tech Design.

## Delivery

When creating or updating a Feishu Tech Design, return the Feishu link and the local development document path. When updating only the local development document, return `raw/references/开发文档-<topic-slug>-codex.md`. When creating or updating this skill itself, show a clickable local preview link.

## Companion Files

- `agents/openai.yaml`: display metadata and default prompt.
- `references/tech-design-checklist.md`: reusable checklist for drafting and reviewing technical designs.
- `references/simple-tech-design-template.md`: strict empty template for simple Tech Designs.
- `references/complex-tech-design-template.md`: strict empty template for complex Tech Designs.
