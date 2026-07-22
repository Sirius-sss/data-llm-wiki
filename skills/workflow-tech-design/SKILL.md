---
name: workflow-tech-design
description: Clarify a data-llm-wiki problem or requirement with grilling, give development advice, preserve a tech design in raw/references, and when target code/table changes are clear, call diff-show to review current and proposed text files without entering ingest.
disable-model-invocation: true
---

# Workflow: Tech Design

Use this workflow skill when the user gives a problem, requirement, PRD, design idea, or development question and wants the front-half pipeline only: clarify the problem, produce a development answer or recommendation, preserve a tech design in `raw/references/`, and optionally prepare a two-file diff review when a target modification table or text artifact is clear.

This workflow stops before `ingest`. It must not write `wiki/` or `WIKI-LOG.md`.

## Atomic Skill Calls

- Use `grilling` for requirement clarification, one blocking question at a time.
- Use `diff-show` when the clarified recommendation includes a concrete target modification table, SQL task, or text/code artifact that should be compared. Provide exactly two text files: current/before and proposed/after.
- Do not duplicate `grilling`'s question discipline inside this workflow.
- Do not duplicate `diff-show`'s review-anchor workflow inside this workflow.

## Before Starting

1. Read `AGENTS.md`.
2. Read `skills/workflow-tech-design/memory/skill-memory.md`.
3. Read `skills/workflow-tech-design/references/tech_design_template.md`.
4. Inspect existing `wiki/`, `raw/`, templates, scripts, SQL, provided docs, and platform evidence before asking factual questions.

## Inputs

Required:

- A user problem, requirement, PRD, design idea, or development question.

Optional:

- External source docs, links, screenshots, SQL snippets, task/table ids, existing raw files, existing wiki pages, platform metadata, owner notes, validation examples.

## Workflow

1. Classify the request:
   - `answer_only`: existing `wiki/` / `raw/` evidence is enough to answer; no new raw import needed unless the user asks.
   - `external_source_import`: user provided or tools found external source material that should be preserved in `raw/`.
   - `tech_design_only`: the clarified problem and recommendation should be preserved as a raw tech design, but no code/table artifact is ready to prepare.
   - `tech_design_with_diff_show`: a target modification table, SQL task, or text/code artifact is clear enough to compare current/proposed files via `diff-show`.
   - `unclear`: call `grilling`.
2. Use `grilling` until the problem is clear enough to answer or until the next required user decision is identified.
3. Gather facts from current repo and platform tools before asking factual questions.
4. Separate facts, assumptions, and user-owned decisions.
5. Produce the development answer / recommendation:
   - recommended approach;
   - minimal release or investigation surface;
   - relevant tables / metrics / datasets / pipelines when known;
   - risks, caveats, and open confirmations;
   - next workflow if implementation is requested later.
6. Always create or update a tech design raw reference under `raw/references/` using `references/tech_design_template.md`.
7. Preserve additional raw evidence only through `raw/`:
   - PRD or formal requirement -> `raw/prds/`.
   - Design analysis, platform check, investigation, generated tech design -> `raw/references/`.
   - SQL, scripts, configs, implementation snippets -> `raw/code/`.
   - Background overview or broad system summary -> `raw/onepagers/`.
8. If a concrete target modification table / SQL task / text artifact is clear and the user wants a diff review, call `diff-show` with two files:
   - fetch or identify the current artifact content;
   - save or identify the proposed changed content as a second text file;
   - call `diff-show` with current/before file and proposed/after file;
   - let `diff-show` create `diff_<file1-name>_<file2-name>` as the review anchor.
9. Return the answer and list raw artifacts written, including the tech design and any `diff-show` input/review files.
10. Stop. Do not recommend or perform `ingest` unless the user separately asks for `ingest` later.

## Raw Tech Design Rules

- A generated tech design is raw evidence, not canonical wiki knowledge.
- Filename pattern: `raw/references/<topic-slug>-tech-design-YYYY-MM-DD.md`.
- The document must clearly mark source as conversation / agent-generated analysis.
- It must separate facts, assumptions, user decisions, recommendation, and open questions.
- It must not claim that planned behavior is already implemented unless supported by evidence.

## Diff-Show Rules Inside This Workflow

- Use `diff-show` only after the target modification artifact is concrete enough to compare.
- For SQL/table code changes in this repository, current/proposed comparison files normally belong in `raw/code/`.
- `diff-show` creates `diff_<file1-name>_<file2-name>` as the review anchor.
- Do not use legacy `new_` naming for new runs.
- Do not create version archive files unless the user separately asks for them.
- Even when `diff-show` prepares a review anchor, still create the tech design under `raw/references/`.

## Output Contract

Return:

1. clarified problem statement;
2. development answer / recommendation;
3. evidence used;
4. tech design path under `raw/references/`;
5. additional raw import actions performed, or why none were needed;
6. `diff-show` input paths and review-anchor path when target code/table diff review was prepared;
7. open questions / confirmations;
8. optional next workflow for implementation, such as `workflow-sql-branch-patch-assistant`, but no automatic handoff.

## Boundaries

- Do not modify `wiki/`.
- Do not update `WIKI-LOG.md`.
- Do not modify `AGENTS.md` unless the current user message contains `agent change：...`.
- Do not run downstream SQL patch, draft update, validation, or ingest workflows automatically.
- Do not keep per-run histories in this skill; raw evidence belongs in `raw/`, and skill behavior lessons belong in `memory/skill-memory.md` only when reusable.
