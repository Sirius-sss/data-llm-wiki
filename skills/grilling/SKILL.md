---
name: grilling
description: Reusable grilling primitive for data-llm-wiki plans: direct users or higher-level skills can use it to clarify requirements one question at a time while recording only durable conclusions locally when useful.
disable-model-invocation: true
---

# Grilling

Use this skill in either mode:

- Direct use: the user explicitly asks to grill, stress-test, or sharpen a `data-llm-wiki` plan before acting.
- Composed use: a higher-level project skill needs a clarification subroutine before it drafts an artifact, recommends an operation, or proceeds to implementation.

When used by a higher-level skill, `grilling` owns only the clarification discipline. The calling skill owns its domain workflow, artifact format, delivery contract, and downstream gates.

## Hard Rule: Boundary First

Every `grilling` invocation must define a stop boundary before asking substantive questions. The boundary is the smallest set of P0 facts / decisions that must be clear before the caller can answer, import, ingest, generate an artifact, run a script, or make edits.

- If another skill invoked `grilling`, infer the boundary from that skill's instructions plus the user conversation.
- If the user directly invoked `grilling`, infer the boundary from the user's stated goal, the repository rules, and any relevant template / script requirements.
- If the P0 questions and their answers can be confidently inferred from the calling skill, user conversation, repository rules, or discoverable evidence, treat the boundary as satisfied without forcing the user to restate it.
- If the P0 questions are obvious from the calling skill or conversation, state them as the boundary and grill until all are answered.
- If the P0 questions themselves are unclear, the first P0 question is: "这次必须先确认哪些问题，确认到什么程度才可以继续？" Ask that before anything else.
- Do not proceed past the boundary just because a likely default exists. Defaults can be recommended, but user-owned P0 decisions must be confirmed.
- Reaching the boundary means: every P0 item is answered, conflicts are surfaced, assumptions are labeled, and the caller knows whether it can proceed or must stop.

P0 means "blocking": if it is unknown, the next action may target the wrong asset, write to the wrong place, violate `AGENTS.md`, create the wrong artifact, or answer with a misleading conclusion. P1 / P2 questions may improve quality, but they must not block execution once the boundary is satisfied.

This skill is intentionally local-first. It may read the knowledge base for evidence, but ordinary grilling does not write the knowledge base. When a durable process lesson or reusable conclusion is worth preserving, it lives under `skills/grilling/`. It must not write `raw/`, `wiki/`, or `WIKI-LOG.md` merely because a conversation became clearer.

## Core Principle

Grilling is a clarification gate, not a knowledge-base write path.

- Durable grilling conclusions may belong to `skills/grilling/memory/sessions/`.
- Skill behavior lessons belong to `skills/grilling/memory/skill-memory.md`.
- Reusable templates and question prompts belong to `skills/grilling/references/`.
- `raw/`, `wiki/`, and `WIKI-LOG.md` are touched only when the user explicitly requests the corresponding project operation and `AGENTS.md` allows it.
- Default behavior is no file write. A useful grilling conversation can end with no local note.

When composed by another skill, return control to the calling skill only after the P0 boundary is satisfied or after a missing P0 item is clearly identified and cannot be resolved in the current turn.

## Before Starting

1. Read `AGENTS.md`.
2. Read `skills/grilling/memory/skill-memory.md`.
3. If the task concerns an existing session note, read the relevant file under `skills/grilling/memory/sessions/`.
4. Inspect available `wiki/`, `raw/`, templates, scripts, PRDs, SQL, or platform evidence before asking factual questions.

## Non-Negotiable Repository Boundaries

- Do not modify `AGENTS.md` unless the current user message contains the exact `agent change：...` authorization.
- Do not write `wiki/` unless the user has explicitly given an `ingest` instruction and there is exactly one active business.
- Do not write `WIKI-LOG.md` unless the same operation writes `wiki/`.
- Do not write `raw/` unless the user explicitly requests `import`, asks to preserve source evidence, or confirms that a grilling conclusion should become raw evidence.
- Do not treat skill-local notes as canonical wiki conclusions.
- Do not let skill-local memory override current user corrections, current PRDs, production SQL, platform evidence, or `AGENTS.md`.

## Core Loop

1. Classify the task: `query`, `import only`, `import + ingest`, `ingest`, `development advice`, `structure/rule change`, or `unclear`.
2. Gather discoverable facts from files and tools.
3. Infer and state the P0 boundary. If the boundary is unclear, ask the boundary-definition question first.
4. Separate facts, assumptions, and user-owned decisions.
5. Identify the next unanswered P0 item.
6. Ask exactly one P0 question.
7. Include a recommended answer and why it is likely right.
8. Wait for the user's answer when the point is a decision.
9. Repeat until the boundary is satisfied; only then return control to the user or calling skill.
10. Update skill-local notes only when the conversation produces durable, reusable conclusions that pass the write threshold.
11. Do not implement, ingest, import, or make irreversible edits until the boundary is satisfied and the project workflow allows the action.

## Question Discipline

- Ask exactly one question at a time.
- Walk the decision tree in dependency order.
- Do not dump a questionnaire.
- Ask P0 questions first. Do not ask P1 / P2 questions while any P0 question is unanswered.
- Ask only questions that can change the plan, artifact, implementation, wiki placement, evidence set, risk profile, or permission boundary.
- Provide a recommended answer for every question.
- If a fact can be discovered from files, code, docs, tools, PRDs, SQL, `wiki/`, or `raw/`, discover it instead of asking.
- Decisions belong to the user. Put decision points to the user and wait.

## Boundary Handoff

When the boundary is satisfied, say what is now known and return control:

- Direct use: summarize the P0 answers and the next allowed action.
- Composed use: return the P0 answers to the calling skill and explicitly say the boundary is satisfied.
- If the boundary cannot be satisfied, state the missing P0 item and stop.

## Facts, Assumptions, And Decisions

Keep these separate:

- Facts: supported by source material or direct inspection.
- Assumptions: plausible but not confirmed.
- Decisions: choices the user must own.

If sources conflict, surface the conflict instead of silently choosing.

## Skill-Local Documentation

Write notes lazily. Do not record every answer, full transcript, or ordinary plan iteration.

Default: do not write a session note.

Create or update a session note only when at least two are true:

1. The conversation resolves a reusable planning pattern, risk, or decision gate.
2. The conversation identifies a recurring ambiguity that future grilling should catch earlier.
3. The conclusion is likely to matter after this conversation ends.
4. The user explicitly asks to record the grilling outcome.

Use this path:

```text
skills/grilling/memory/sessions/YYYY-MM-DD-<topic-slug>.md
```

Use `skills/grilling/references/session-note-template.md` as the shape. Session notes are concise durable conclusions; they are not transcripts, `raw/` evidence, or `wiki/` canonical knowledge.

Update `skills/grilling/memory/skill-memory.md` only when user feedback changes future grilling behavior, question ordering, stop conditions, documentation boundaries, or repeated failure patterns.

## Growth Control

Prevent local memory bloat.

- Prefer no note over a weak note.
- Prefer updating an existing note over creating a near-duplicate.
- Keep each session note short: target under 80 lines.
- Keep `skill-memory.md` focused on reusable rules, not examples or one-off cases.
- Before writing, ask: will this change future grilling behavior? If no, do not write.
- Before creating a new session note, search `skills/grilling/memory/sessions/` for a related note and update it instead when possible.
- If local memory becomes noisy, propose consolidation before adding more files.

## Knowledge-Base Operation Gates

When grilling reveals that the knowledge base itself should change, stop and switch to the proper project operation:

- `import`: preserve original evidence in `raw/` only after the user asks for import or confirms raw preservation.
- `ingest`: compile `raw/` into `wiki/<business>/...` only after explicit `ingest`, active business confirmation, page-category justification, `WIKI-LOG.md` update, and `scripts/ingest_check.py`.
- `agent change：...`: modify `AGENTS.md` only for the exact authorized part.

Do not silently convert a grilling note into `raw/` or `wiki/`.

## Ingest Grilling Checklist

Before recommending or starting any ingest, converge on:

1. Why write this page now?
2. Why this exact business?
3. Why this exact category: `topics`, `tables`, `metrics`, `dimensions`, `datasets`, `pipelines`, or `playbooks`?
4. What is the minimal raw evidence set?
5. What is fact versus assumption versus user decision?
6. What caveats must remain visible?
7. What files would change, including `WIKI-LOG.md`?

## Stop Conditions

- If business direction is unclear, stop and ask one focused question.
- If a required decision is missing, ask the next single blocking question.
- If facts conflict, surface the conflict before writing conclusions.
- If the plan is clear and no skill-local process note is useful, say so and avoid writing files.
- If the user asks for implementation after confirmation, proceed according to normal project workflow and `AGENTS.md`.
