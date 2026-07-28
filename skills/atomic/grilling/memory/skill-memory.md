# Grilling Skill Memory

## Purpose

Keep reusable grilling lessons local to this skill so plan-clarification behavior can improve without polluting `raw/`, `wiki/`, or project logs.

## Load Rule

Before substantive use of `grilling`, read this file after reading `AGENTS.md`.

If the task continues a prior durable grilling conclusion, also read the relevant note under `skills/atomic/grilling/memory/sessions/`.

## What This Skill Captures

Capture durable lessons about:

- question order that repeatedly prevents wrong wiki edits;
- common ambiguity patterns in `import`, `ingest`, query routing, and development advice;
- stop conditions that prevent premature `raw/` or `wiki/` writes;
- user corrections about how grilling should behave;
- reusable process decisions that belong to the skill, not to the knowledge base.

Do not capture canonical business facts here. Business facts belong in `raw/` or `wiki/` only through the explicit project workflows.

Do not capture ordinary conversation flow. This memory is for future behavior changes, not transcript storage.

## Current Durable Rules

- Grilling is a clarification gate, not a knowledge-base write path.
- Every grilling invocation must define a P0 boundary before substantive questions. If the P0 boundary is unclear, the first P0 question is to confirm what must be clear before the caller can proceed.
- If another skill invokes grilling, infer the P0 boundary from that skill plus the user conversation; if the user invokes grilling directly, infer it from the user's goal and repository rules.
- Default behavior is no file write after a grilling conversation.
- Skill-local session notes may live under `skills/atomic/grilling/memory/sessions/`, but only for durable reusable conclusions.
- Ordinary grilling must not write `raw/`, `wiki/`, or `WIKI-LOG.md`.
- If grilling reveals a knowledge-base update is needed, stop and ask the user to choose the proper operation: `import`, `ingest`, or `agent change：...`.
- Ask one blocking question at a time and include the recommended answer.
- Discover facts from existing files, docs, SQL, templates, scripts, and platform tools before asking the user.
- When a higher-level skill invokes grilling, the caller must send only P0 boundary questions into grilling. P1 / P2 refinements should be recorded as `TBD` / `待确认` by the caller instead of extending the grilling loop.
- Higher-level skills must not mix grilling with ordinary free-form clarification for the same boundary. If a question decides whether the caller may draft, write, import, ingest, or choose a target/template/author, it belongs to grilling.
- Do not create a session note unless at least two write-threshold conditions from `SKILL.md` are true.
- Prefer updating or consolidating existing notes over creating new ones.
- Keep local memory small; if a note would not change future grilling behavior, do not write it.

## Update Log

- 2026-07-21: Initialized project-local `grilling` skill memory. User clarified that grilling context should stay in the skill directory and must not affect `raw/` or `wiki/` unless a proper knowledge-base operation is explicitly requested.
- 2026-07-21: Tightened growth control. Grilling should not record ordinary conversation flow; default is no write, and session notes are only for durable reusable conclusions.
- 2026-07-24: User clarified that grilling must define and enforce P0 boundary conditions; if P0 questions are unclear, ask the user to confirm the boundary before proceeding.
- 2026-07-27: User clarified that composed skills must route only P0 boundary questions through grilling and must not bypass grilling with ordinary clarification prompts for template/target/author or other draft-gating decisions.
