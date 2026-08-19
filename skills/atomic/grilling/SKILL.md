---
name: grilling
description: Atomic clarification executor for data-llm-wiki P0 contracts. Use when a user or higher-level project workflow needs unresolved must_ask decisions collected into one checklist-style question round, after discoverable facts have been checked.
disable-model-invocation: true
---

# Grilling

`grilling` is an atomic executor, not a workflow owner. It does three things only:

1. Read the caller's P0 contract, or infer the smallest safe contract when called directly.
2. Resolve discoverable P0 slots from evidence before asking the user.
3. Ask the current batch of unresolved user-owned `must_ask` slots as one checklist-style question round, then stop and return the updated status.

The caller owns the domain workflow, artifact shape, templates, implementation plan, and downstream gates. For the full protocol, read `references/p0-contract-protocol.md` when a contract/status is being built, checked, or handed off.

## Required Context

Before substantive grilling:

1. Read `AGENTS.md`.
2. Read `skills/atomic/grilling/memory/skill-memory.md`.
3. If the task continues a durable prior grilling conclusion, read the matching file under `skills/atomic/grilling/memory/sessions/`.

## Inputs

Preferred input is a P0 Boundary Status table or JSON status with these fields:

```text
Slot | Mode | Status | Source / Reason | Next action
```

Modes: `must_discover`, `must_ask`, `not_applicable`.

Statuses: `known`, `inferred_with_source`, `missing`, `conflict`, `not_applicable`, `deferred`.

If no caller contract exists, infer a minimal one from `AGENTS.md`, the user request, the active workflow, local templates, available evidence, and any target artifact. State that inferred contract before asking the first substantive question.

## Core Loop

1. Identify the calling workflow and the action it wants to unblock.
2. Load or infer the P0 contract. If the contract itself is unclear, ask only: `这次必须先确认哪些问题，确认到什么程度才可以继续？`
3. Resolve every `must_discover` slot from the caller's allowed evidence sources before asking factual questions.
4. Keep facts, assumptions, and user-owned decisions separate. Mark source conflicts as `conflict`; do not silently choose.
5. Pick every unresolved `must_ask` slot that is ready to ask in this round. Preserve dependency order; if a later question depends on an earlier answer, defer the later question to the next round and state why.
6. Ask one checklist-style P0 question round containing all ready unresolved slots. For each slot, include the exact question, recommended answer, why it blocks, and the expected answer shape.
7. Stop after presenting that checklist and wait when it is user-owned. Do not continue into downstream workflow actions in the same response.
8. Update the P0 Boundary Status after the user answers or after a discovery step.
9. If the first round still leaves uncertainty, run another discovery / checklist-question round. Continue round by round until all P0 slots are `known`, `inferred_with_source`, `not_applicable`, or validly `deferred`; then hand the status back to the user or calling workflow.

Do not ask P1/P2 refinements while any P0 slot remains unresolved. Do not continue just because a likely default exists.

## Unresolved P0 Hard Stop

This hard stop applies to `grilling` and to every higher-level workflow that invokes it.

While any P0 slot in the active boundary is `missing` or `conflict`, the only allowed actions are:

- build or update the P0 Boundary Status;
- perform read-only discovery required by a `must_discover` P0 slot;
- ask the current checklist round of ready unresolved user-owned `must_ask` P0 questions;
- return the updated P0 Boundary Status and stop.

Do not plan, draft, implement, write, edit target artifacts, call downstream workflow skills, or describe a downstream implementation plan while the P0 boundary is unresolved. In composed use, the caller must receive `boundary_satisfied: false` and no next action except the next P0 discovery or question.

## Closure Check

When a machine-readable status file exists, validate it with the local script before treating the boundary as closed:

```bash
python3 skills/atomic/grilling/scripts/p0_contract_check.py <status.json>
```

The script is a guardrail for closure. It does not replace judgment, discovery, or the caller's workflow contract.

## Handoff

When closed, return a compact status summary and the next allowed action.

- Direct use: tell the user which P0 slots are resolved and what can happen next.
- Composed use: return the updated P0 Boundary Status to the caller and explicitly say whether the boundary is satisfied.
- If unresolved, return the current unresolved slot checklist and stop.

## Hard Stops

- Do not perform the caller's domain action yourself. Return the updated P0 status to the owning workflow.
- Do not make writes, online changes, irreversible edits, or permission-sensitive actions unless the owning workflow explicitly permits them after the P0 boundary is satisfied.
- Do not add new P0 slots beyond the caller's contract unless the contract is absent or internally unsafe; if you must add one, state why it is blocking.

## Skill-Local Memory

Default: write no note.

Create or update `skills/atomic/grilling/memory/sessions/YYYY-MM-DD-<topic-slug>.md` only when the conversation produces a durable reusable grilling rule, ambiguity pattern, stop condition, or user-requested record. Use `references/session-note-template.md` and keep notes concise.

Update `skills/atomic/grilling/memory/skill-memory.md` only for future behavior changes, not ordinary answers.
