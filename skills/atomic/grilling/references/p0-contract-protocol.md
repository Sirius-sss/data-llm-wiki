# P0 Contract Protocol

Use this reference when building, executing, checking, or handing off a `grilling` P0 contract.

## Contract Ownership

- Workflow skills define the P0 contract for their domain.
- `grilling` executes the contract in checklist-style question rounds: every ready unresolved `must_ask` slot is asked in one batch, while dependency-blocked slots wait for the next round.
- `skills/atomic/grilling/scripts/p0_contract_check.py` checks whether a machine-readable status is closed.

This split is intentional: workflows know what is blocking; `grilling` enforces question discipline; the script catches missing closure evidence.

## Slot Model

Each P0 slot needs:

| Field | Meaning |
| - | - |
| `slot` | Stable slot id, for example `target_artifact`, `scope_boundary`, or `write_permission`. |
| `mode` | `must_discover`, `must_ask`, or `not_applicable`. |
| `status` | `known`, `inferred_with_source`, `missing`, `conflict`, `not_applicable`, or `deferred`. |
| `source` / `evidence` / `reason` | Why this status is valid. |
| `next_action` | `discover`, `ask`, `proceed`, `stop`, or the concrete next verification. |

Mode rules:

- `must_discover`: first search the evidence sources allowed by the calling workflow. Ask the user only if sources conflict or the user must choose.
- `must_ask`: user-owned decision, permission boundary, or choice that changes the artifact/implementation. Ask all ready unresolved slots in the current checklist round.
- `not_applicable`: explicitly outside this run; keep a reason if the caller might expect it.

Status rules:

- `known`: explicit in the current conversation or confirmed by the user.
- `inferred_with_source`: inferred from cited local or platform evidence.
- `missing`: unresolved and blocking.
- `conflict`: sources disagree or user intent conflicts with project rules.
- `not_applicable`: resolved out of scope.
- `deferred`: caller explicitly allows visible `TBD` / `待确认` plus next verification. Never use for permission, target, template, business scope, or write-boundary slots.

## Gate Types

Use gates when a workflow has different closure standards.

| Gate | Default defer policy | Meaning |
| - | - | - |
| Non-deferrable gate | `defer_allowed: false` | Must close before the caller proceeds past its boundary. |
| Deferrable gate | `defer_allowed: true` | May proceed with visible `TBD` only after reasonable discovery and a concrete next verification. |

Even in defer-allowed gates, `missing` and `conflict` are not closed. Convert them to `deferred` only when the caller permits proceeding and the slot has `reason` plus `next_action`.

## Minimal JSON Shape

Use this shape when you want deterministic script checking:

```json
{
  "workflow": "example-workflow",
  "gates": {
    "draft": {
      "defer_allowed": false,
      "slots": {
        "target_artifact": {
          "mode": "must_ask",
          "status": "known",
          "source": "user_message"
        }
      }
    },
    "implementation": {
      "defer_allowed": true,
      "slots": {
        "external_dependency": {
          "mode": "must_discover",
          "status": "deferred",
          "reason": "external confirmation is not available yet",
          "next_action": "record TBD and verify before final handoff"
        }
      }
    }
  }
}
```

A flat shape is also valid for small direct grilling runs:

```json
{
  "slots": {
    "scope_boundary": {
      "mode": "must_ask",
      "status": "missing",
      "next_action": "ask"
    }
  }
}
```

## Execution Checklist

1. Build or receive the contract.
2. Resolve all `must_discover` slots before asking factual questions.
3. Ask all ready unresolved `must_ask` slots in one checklist-style round. Preserve dependency order and defer slots whose question depends on an earlier answer.
4. Stop after asking the checklist round and wait for the user.
5. Update status after every answer or discovery step.
6. Run the script if a JSON status exists.
7. Handoff only when no P0 issue remains.

## Unresolved Boundary Stop

If any active P0 slot is `missing` or `conflict`, the boundary is not satisfied. `grilling` and the caller may only update the P0 status, perform P0-required read-only discovery, ask the next checklist round of ready P0 questions, or stop with the updated status.

The caller must not plan, draft, implement, write, call downstream workflow skills, or describe downstream implementation steps until the boundary is closed. A composed handoff with unresolved P0 must explicitly say `boundary_satisfied: false` and include the current unresolved slot checklist.
