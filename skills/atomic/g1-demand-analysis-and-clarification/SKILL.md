---
name: g1-demand-analysis-and-clarification
description: "Analyze a data-platform requirement against the local wiki and raw evidence, then produce required confirmation items before Tech Design. Use as the first atomic step in workflow-development, or when the user wants requirement type, assets, lineage, source, and business-scope clarification before drafting."
packageType: data-dev
---

# Demand Analysis And Clarification

Use this atomic skill before Tech Design drafting. Its job is to convert a PRD, user request, or rough development idea into reviewable requirement-analysis facts and required confirmation items backed by local wiki / raw / platform evidence.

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

## Classification Rules

Classify only when the final Tech Design path would materially differ.

Recommended `requirement_type` values:

| Type | Use when | Tech Design impact |
|---|---|---|
| `new_table_or_dataset` | New physical table, view, dataset, or new exposure surface is needed. | Must emphasize target asset, schema / dataset model, producer, downstream exposure, lineage, rollout, backfill, and ownership. |
| `existing_lineage_iteration` | Existing table / dataset / pipeline is reused and only fields, metrics, dimensions, filters, or logic change. | Must emphasize source-of-truth, compatibility, affected downstream, validation diff, and rollout / backfill scope. |
| `metric_or_dimension_semantics` | Main risk is口径, enum, alias, DataPi, formula, or dashboard interpretation. | Must emphasize canonical metric / dimension page, DataPi / Aeolus / SQL consistency, and consumer-facing caveats. |
| `sync_or_region_change` | DECC, cross-region sync, sourceRegionInfos, TTP / ROW / EU, distcp, or replica behavior changes. | Must emphasize sync path, region-specific carrier, DECC ticket, sourceRegionInfos, backfill order, and rollback caveat. |
| `analysis_only_or_unknown` | The user is still exploring or the development carrier is not decided. | Stop at checklist / recommendation; ask user to confirm before Tech Design. |

If only two buckets are useful for the current project, prefer `new_table_or_dataset` vs `existing_lineage_iteration`; use the more specific values only when they change required evidence or Tech Design sections.

## Required Output

Produce a demand-analysis document or chat block with the shape below. When called by `workflow-development`, write it to:

```text
.scratch/requirements/<requirement_id>/demand-analysis-checklist.md
```

Standalone runs may answer in chat unless the user asks for a local artifact.

Required fields:

| Field | Requirement |
|---|---|
| `requirement_name` | A concise demand name and slug candidate. If not inferable, propose 1-3 names and mark `待用户确认`. |
| `requirement_type` | Classify the development type and say why. If uncertain, show the top candidates and the one question needed to decide. |
| `target_development_assets` | Target table / dataset / dashboard / DataPi asset / doc target. Distinguish existing vs new. |
| `metrics_dimensions_and_paths` | Metrics, dimensions, fields, aliases, and their correct wiki / DataPi / table / dataset path. |
| `involved_data_lineage` | Existing wiki pipeline coverage, missing lineage, and whether separate ingest is recommended. |
| `data_sources` | PRD-provided sources, inferred sources, SQL/platform-backed sources, and conflicts. |
| `business_direction` | Whether the business direction is already covered by wiki, and which `wiki/<business>/` should be used. |
| `wiki_coverage` | Candidate existing pages read, missing pages, and pages that should not be used. |
| `recommended_solution_outline` | Short implementation thinking: likely carriers, source-of-truth, validation, backfill / rollout caveats. |
| `user_confirmation_checklist` | A short first-screen checklist for the user. Include only decisions that affect continuation, development scope, or Tech Design direction; put detailed process evidence later. |
| `required_confirmation_items` | Process-level confirmation items used by workflow / grilling. Keep this near the end of the artifact, not at the top. |
| `grilling_contract` | A table of unresolved user-owned P0 slots for `workflow-development` to send into `grilling` when any required confirmation item is uncertain. |

The artifact must start with `## 用户确认 Checklist`. Keep it simple: usually 5-8 rows covering requirement name, requirement type, target assets, key fields / metrics / dimensions, lineage / wiki coverage, data-source conflicts, and whether to enter Tech Design. Already-resolved domains should appear as concise conclusions, not as things the user must re-confirm.

Process-level confirmation items should be derived from the analysis, not copied as a large fixed checklist. Include only items that are either uncertain, source-conflicting, permission-sensitive, or would change the development path. The standard confirmation domains are:

- `requirement_type`: whether the demand is a new table / dataset, an existing lineage iteration, metric / dimension semantics work, sync / region work, or analysis-only.
- `target_development_assets`: tables, datasets, metrics, dimensions, dashboards, DataPi assets, and whether each is new or existing.
- `metrics_dimensions_and_paths`: metric / dimension / field names, canonical paths, aliases, and source-of-truth paths.
- `involved_data_lineage`: existing wiki coverage and whether missing lineage / assets should trigger a separate `ingest` run.
- `data_sources`: whether the source is PRD-provided, user-provided, SQL-backed, platform-backed, or inferred from wiki.
- `business_direction`: whether the requirement belongs to an existing `wiki/<business>/` scope or needs a new business direction.

For every process-level domain, mark status as `known`, `inferred_with_source`, `missing`, `conflict`, `not_applicable`, or `deferred`. If a domain is already safely resolved, show the concise conclusion and evidence. If it is `missing` or `conflict`, add it to `grilling_contract` with a recommended answer and why it blocks continuing.

## Output Format

When producing a file, use `references/templates/demand-analysis-checklist.md` as the starting shape and set `artifact_status: READY` only after the analysis is complete enough for workflow review. If unresolved P0 confirmation items remain, the file may still be `READY` for G1 `NEEDS_HUMAN`, but the relevant rows must be present in `grilling_contract`.

When answering in chat, use concise headings:

1. `用户确认 Checklist`
2. `简要结论`
3. `推荐方案草图`
4. `Grilling 合同清单`（仅当存在 unresolved P0）
5. `详细证据`（仅当用户需要展开）

## Boundaries

- Do not modify `wiki/` or `WIKI-LOG.md` unless the current user message explicitly includes `ingest` and the caller switches to the project ingest workflow.
- Do not draft final Tech Design prose; return a checklist and solution outline for the user to check.
- Do not ask broad free-form questions. If decisions block classification or continuation, return structured required confirmation items for `workflow-development` to route into `grilling`.
- Do not treat a wiki page as complete just because a filename matches; read the page and record coverage gaps.
- If called by `workflow-development`, return enough structured status for the workflow to record G1 as `PASS`, `WARN`, `NEEDS_HUMAN`, or `BLOCK`.
