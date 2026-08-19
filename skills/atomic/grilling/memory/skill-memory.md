# Grilling Skill Memory

## Purpose

Keep reusable grilling lessons local to this skill so P0 contract execution improves without absorbing the caller's domain workflow.

## Load Rule

Before substantive use of `grilling`, read this file after reading `AGENTS.md`.

If the task continues a prior durable grilling conclusion, also read the relevant note under `skills/atomic/grilling/memory/sessions/`.

## What This Skill Captures

Capture durable lessons about:

- question order that repeatedly prevents wrong downstream actions;
- common ambiguity patterns in caller contracts;
- stop conditions that prevent premature writes or irreversible actions;
- user corrections about how grilling should behave;
- reusable process decisions that belong to this atomic executor, not to the caller workflow.

Do not capture canonical domain facts here. Domain facts belong to the owning workflow and its normal storage path.

Do not capture ordinary conversation flow. This memory is for future behavior changes, not transcript storage.

## Current Durable Rules

- Grilling is a clarification gate, not a knowledge-base write path.
- Every grilling invocation must define a P0 boundary before substantive questions. If the P0 boundary is unclear, the first P0 question is to confirm what must be clear before the caller can proceed.
- If another skill invokes grilling, infer the P0 boundary from that skill plus the user conversation; if the user invokes grilling directly, infer it from the user's goal and repository rules.
- Default behavior is no file write after a grilling conversation.
- Skill-local session notes may live under `skills/atomic/grilling/memory/sessions/`, but only for durable reusable conclusions.
- Ordinary grilling must not perform the caller's domain action. It returns updated P0 status to the owning workflow.
- Ask all currently ready blocking P0 questions in one checklist-style round and include recommended answers. If a later question depends on an earlier answer, defer it to the next round and state why.
- Discover facts from existing files, docs, SQL, templates, scripts, and platform tools before asking the user.
- When a higher-level skill invokes grilling, the caller must send only P0 boundary questions into grilling. P1 / P2 refinements should be recorded as `TBD` / `待确认` by the caller instead of extending the grilling loop.
- Higher-level skills must not mix grilling with ordinary free-form clarification for the same boundary. If a question decides whether the caller may proceed past its P0 boundary, it belongs to grilling.
- Higher-level workflows should define an explicit P0 contract and maintain a P0 Boundary Status table. Grilling executes that contract in checklist-style rounds over all ready unresolved `must_ask` slots; discoverable slots must be resolved from the caller's allowed evidence sources before asking the user.
- P0 contracts should distinguish non-deferrable gates from gates that may proceed only as visible `TBD` / `待确认` with next verification. Permission, target, and write-boundary slots are never silently deferred.
- If any active P0 slot is `missing` or `conflict`, neither `grilling` nor the invoking workflow may plan, draft, implement, write, call downstream workflow skills, or describe downstream implementation steps. Only P0 status updates, P0-required read-only discovery, the next checklist-style P0 question round, and handoff/stop are allowed.
- When a machine-readable P0 status exists, use `skills/atomic/grilling/scripts/p0_contract_check.py` as the closure guard before handoff; the script checks status completeness, not domain truth.
- Do not create a session note unless at least two write-threshold conditions from `SKILL.md` are true.
- Prefer updating or consolidating existing notes over creating new ones.
- Keep local memory small; if a note would not change future grilling behavior, do not write it.

## Update Log

- 2026-07-21: Initialized project-local `grilling` skill memory. User clarified that grilling context should stay in the skill directory and should not perform the caller's domain writes.
- 2026-07-21: Tightened growth control. Grilling should not record ordinary conversation flow; default is no write, and session notes are only for durable reusable conclusions.
- 2026-07-24: User clarified that grilling must define and enforce P0 boundary conditions; if P0 questions are unclear, ask the user to confirm the boundary before proceeding.
- 2026-07-27: User clarified that composed skills must route only P0 boundary questions through grilling and must not bypass grilling with ordinary clarification prompts for template/target/author or other draft-gating decisions.
- 2026-08-10: User clarified that previous workflow use sometimes missed P0 questions. Added the durable rule that workflows must provide explicit P0 contracts and status tables, with grilling asking only the next unresolved user-owned P0 slot; closure should be script-checked when a JSON status exists.
- 2026-08-10: User clarified that `grilling` must stay contract-agnostic. Operation-specific gates belong in the calling workflow, not in `grilling` references.
- 2026-08-11: User clarified that unresolved P0 hard-stop behavior belongs in `grilling`: while any P0 is `missing` or `conflict`, invoking workflows must not plan, draft, execute, write, or call downstream workflow skills.
- 2026-08-19: User clarified that `grilling` should no longer ask one P0 slot at a time by default. When invoked, it should ask all ready unresolved contract slots in one checklist-style round, then stop and wait; if answers reveal new uncertainty, continue with another round.
