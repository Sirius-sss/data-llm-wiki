# Grilling Durable Note Template

Use this template only for durable conclusions that should stay local to the `grilling` skill.

Session notes are not transcripts, raw evidence, or canonical wiki knowledge. Do not use this template to record ordinary conversation flow.

```md
# <Topic> Grilling Durable Note

- Date: YYYY-MM-DD
- Caller workflow: <workflow or direct use>
- Task kind: <caller-defined kind>
- Status: active | converged | superseded
- Caller side effects allowed: no by default; yes only if the owning workflow explicitly permits them
- Why this note exists: <the durable conclusion that will change future grilling behavior>

## Starting Intent

<One or two lines only. What kind of task was being sharpened?>

## Facts Discovered

- <Facts read from files/docs/tools. Include source paths or commands when useful.>

## P0 Boundary Status

Record only the final compact status if it changes future grilling behavior.

| Slot | Mode | Status | Source / Reason | Next action |
| - | - | - | - | - |
| <slot> | must_discover / must_ask / not_applicable | known / inferred_with_source / not_applicable / deferred | <source or reason> | <next action> |

## Assumptions

- <Plausible but unconfirmed items.>

## User Decisions

- <Decisions explicitly made by the user.>

## Blocking Questions Asked

Record only questions that revealed a reusable gate or changed the final plan.

- Q: <question>
  - Recommended answer: <recommendation and why>
  - User answer: <answer>
  - Reusable lesson: <why future grilling should remember this>

## Durable Conclusion

<Short conclusion. Do not paste the full plan.>

## Follow-Up Gates

- <Caller-owned follow-up gate, if any.>

## Expiry / Consolidation

- Remove or merge this note when: <condition>
```
