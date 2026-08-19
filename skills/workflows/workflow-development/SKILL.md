---
name: workflow-development
description: "Orchestrate data-platform development requirements through registered atomic skills. Current MVP runs g1-demand-analysis-and-clarification, conditionally grilling, then g2-tech-design, while maintaining a deterministic local state workspace."
packageType: data-dev
---

# Workflow Development

Use this workflow when the user wants an end-to-end development-requirement path rather than a single atomic skill. The current MVP stops at Tech Design. Future stages may add implementation, review, testing, release, and backfill gates.

## Local paths in data-llm-wiki

This workflow skill lives at `skills/workflows/workflow-development/`. Use the bundled zero-install CLI:

```bash
python3 skills/workflows/workflow-development/scripts/workflow_development.py <command> ...
```

The deterministic state core, templates, registry, and tests are under:

- `skills/workflows/workflow-development/src/`
- `skills/workflows/workflow-development/templates/`
- `skills/workflows/workflow-development/registry/`
- `skills/workflows/workflow-development/tests/`

Keep `scripts/` as thin executable wrappers only. Keep importable Python modules under `src/` so tests and CLI entrypoints can share the same code without shelling out. Keep `tests/` because this workflow owns state transitions and gate rules; the tests guard against accidentally allowing G2 before G1, accepting a non-READY artifact, or breaking skill registry behavior.

## Role

You are the outer orchestrator. Do not duplicate atomic skill internals. Call atomic skills in order, record their outputs as artifacts, and advance state only through the CLI.

Registered atomic skills live in `registry/atomic-skills.json`. The current MVP registry is:

1. `g1-demand-analysis-and-clarification`
2. `grilling`（conditional; only for unresolved required confirmation items / P0 contract slots）
3. `g2-tech-design`

Future stages should be added with the CLI, then documented here:

```bash
python3 skills/workflows/workflow-development/scripts/workflow_development.py register-skill \
  --name g3-<atomic-skill-name> \
  --stage G3 \
  --after g2-tech-design \
  --description '<what this atomic skill contributes to the development workflow>'
```

The command updates `registry/atomic-skills.json` after checking that `skills/atomic/<name>/SKILL.md` exists. After registration, add the gate/artifact contract to this document and extend the state model only if the stage needs a new terminal state or gate. Do not hard-code long-term skill names in chat-only instructions.

`workflow-development` owns user-facing clarification. If `g1-demand-analysis-and-clarification`, `g2-tech-design`, or a future registered atomic skill returns unresolved user-owned decisions, build or update the P0 / required-confirmation contract, call local `grilling`, record `NEEDS_HUMAN`, and continue only after the user resolves the current checklist round.

When `grilling` is invoked, pass all currently ready unresolved required-confirmation slots as one checklist-style contract. `grilling` must ask that checklist round and stop. If the user's answers reveal new uncertainty, run another discovery / grilling round rather than asking ad hoc follow-up questions inside this workflow.

`g2-tech-design` is an atomic skill in `skills/atomic/g2-tech-design/`; it must not call `grilling` internally. It returns `NEEDS_CLARIFICATION` to this workflow when a Draft Gate decision is not closed.

## Required workspace

All durable workflow artifacts belong in:

```text
.scratch/requirements/<requirement_id>/
```

At the start of every run:

1. Locate or create the workspace with `python3 skills/workflows/workflow-development/scripts/workflow_development.py init <requirement_id>`.
2. Read `state.json`; do not infer state from chat history.
3. Read artifacts from completed gates before continuing.
4. Record every atomic skill invocation with `python3 skills/workflows/workflow-development/scripts/workflow_development.py skill <workspace> --skill <name> --status <STARTED|COMPLETED|NEEDS_HUMAN|BLOCKED> --actor codex`.
5. Run `python3 skills/workflows/workflow-development/scripts/workflow_development.py validate <workspace>` before reporting a gate as passed.

## Gates

### G0 Preflight

Verify requirement ID, source material, repository context, local skill inventory, and workspace. Do not require implementation target assets at intake.

### G1 Demand Analysis And Clarification

Invoke `g1-demand-analysis-and-clarification`.

Required artifact:

```text
demand-analysis-checklist.md
```

The artifact must include:

- Requirement name / topic candidate.
- `requirement_type` classification.
- Target development assets: table / dataset / metric / dimension / dashboard / DataPi asset.
- Metrics, dimensions, and correct wiki / platform paths.
- Involved lineage and wiki coverage; missing lineage should be marked as an `ingest` recommendation, not silently created.
- Data sources: PRD-provided vs inferred vs platform-backed.
- Business direction and whether it is covered by existing wiki business scope.
- Required confirmation items only when they are uncertain, conflicting, permission-sensitive, or would change the development path.
- `Grilling Contract` rows for any `missing` or `conflict` required confirmation item.

Start the artifact with a short `用户确认 Checklist` for the user. Keep it first-screen simple and include only decisions that affect continuation, development scope, or Tech Design direction. Put process-level confirmation domains later in the artifact; already-resolved domains should be shown as conclusions with evidence, not as boxes for the user to tick.

Record G1 as:

- `PASS`: checklist is complete and no blocking user decision remains.
- `WARN`: checklist is usable but contains explicit caveats or non-blocking TBDs.
- `NEEDS_HUMAN`: the user must resolve one or more rows in the `Grilling Contract`, such as requirement type, assets, metric / dimension paths, lineage ingest decision, data source authority, or business direction.
- `BLOCK`: source material is unreadable or evidence is too contradictory to produce a useful checklist.

### G2 Tech Design

Invoke `g2-tech-design` only after G1 is `PASS` or `WARN`, or after the user has resolved a G1 `NEEDS_HUMAN` decision.

Required artifact:

```text
.scratch/requirements/<requirement_id>/开发文档-<topic-slug>-codex.md
```

This artifact is the atomic `g2-tech-design` local working doc itself. `tech-design-result.md` is intentionally not used: the working doc already contains the process evidence, draft notes, review result, final online target, and `tech_design_check.py` verification.

When recording G2, pass the dynamic working-doc path explicitly:

```bash
python3 skills/workflows/workflow-development/scripts/workflow_development.py gate \
  .scratch/requirements/<requirement_id> \
  --gate G2 \
  --status PASS \
  --reviewer codex \
  --artifact '开发文档-<topic-slug>-codex.md'
```

Record G2 as:

- `PASS`: Tech Design working doc / online draft is ready for review.
- `WARN`: Tech Design is reviewable with explicit TBDs and next verification actions.
- `NEEDS_HUMAN`: a formal Tech Design decision remains user-owned, such as online doc target, write permission, author, business scope conflict, or output mode.
- `BLOCK`: required evidence is unavailable and the Tech Design would be misleading.

## State CLI

The CLI owns deterministic state transitions. Do not hand-edit `state.json`.

```bash
python3 skills/workflows/workflow-development/scripts/workflow_development.py init <requirement_id>
python3 skills/workflows/workflow-development/scripts/workflow_development.py status .scratch/requirements/<requirement_id>
python3 skills/workflows/workflow-development/scripts/workflow_development.py skill .scratch/requirements/<requirement_id> --skill g1-demand-analysis-and-clarification --status STARTED --actor codex --artifact demand-analysis-checklist.md
python3 skills/workflows/workflow-development/scripts/workflow_development.py gate .scratch/requirements/<requirement_id> --gate G1 --status PASS --reviewer codex
python3 skills/workflows/workflow-development/scripts/workflow_development.py skill .scratch/requirements/<requirement_id> --skill grilling --status NEEDS_HUMAN --actor codex --note 'waiting for required confirmation checklist'
python3 skills/workflows/workflow-development/scripts/workflow_development.py skill .scratch/requirements/<requirement_id> --skill g2-tech-design --status STARTED --actor codex --artifact '开发文档-<topic-slug>-codex.md'
python3 skills/workflows/workflow-development/scripts/workflow_development.py gate .scratch/requirements/<requirement_id> --gate G2 --status PASS --reviewer codex --artifact '开发文档-<topic-slug>-codex.md'
python3 skills/workflows/workflow-development/scripts/workflow_development.py register-skill --name g3-<atomic-skill-name> --stage G3 --after g2-tech-design --description '<description>'
python3 skills/workflows/workflow-development/scripts/workflow_development.py validate .scratch/requirements/<requirement_id>
```

Terminal states:

- `DEMAND_ANALYSIS_READY`: stop after G1 and wait for user review.
- `TECH_DESIGN_READY`: complete the current MVP through G2.
- `AUTO`: defaults to `TECH_DESIGN_READY` unless the user explicitly asks only for demand analysis.

## Human decisions

When any required confirmation item is unresolved, route it through `grilling`. Present one checklist-style round containing every currently ready blocking item:

- Slot / confirmation domain.
- Exact question.
- Recommended answer and evidence.
- Options or expected answer shape.
- What cannot continue without the decision.

Do not ask the items one by one when they are independent and already known to be blocking. Do not mix `grilling` with ordinary free-form clarification for the same boundary.

Record `NEEDS_HUMAN` with a concrete `next_action`. Never treat silence as approval.

## Boundaries

- Do not modify `wiki/` or `WIKI-LOG.md` unless the current user message explicitly includes `ingest` and the workflow intentionally switches to the project ingest workflow.
- Do not execute production changes,回溯, release, or online writes unless the relevant atomic skill and user authorization allow it.
- Do not bypass the CLI or edit `state.json` to manufacture progress.
- Do not use the old migrated release semantics for this workflow; future stages should be added as new gates when needed.

## Final response

Always report:

- Requirement ID.
- Current state and completed gates.
- Artifacts created or changed.
- Blocking findings, warnings, and unresolved human decisions.
- Exact next action.
