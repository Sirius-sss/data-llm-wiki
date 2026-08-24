---
name: grilling
description: Lightweight P0 question asker for data-llm-wiki workflows. Use only when a caller has unresolved blocking P0 decisions and needs one concise user question round.
disable-model-invocation: true
---

# Grilling

`grilling` is a small clarification helper. It does not own the domain workflow, write artifacts, run downstream skills, or keep long-term memory. Its job is to help the caller think through unresolved P0 decisions and ask the user the minimum blocking questions.

## Inputs

The caller should provide a P0 list with, for each item:

- slot name;
- current status: `known`, `inferred_with_source`, `missing`, `conflict`, `not_applicable`, or `deferred`;
- source / reason;
- exact answer needed;
- why it blocks the caller.

If the caller gives no list, infer only the smallest P0 list needed for the immediate next action. Do not expand into a full workflow audit.

## What To Do

1. Separate facts already known from user-owned decisions.
2. Close any slot that is clearly answered by the caller's evidence.
3. Keep only blocking `missing` or `conflict` P0 slots.
4. Ask all currently answerable blocking P0 questions in one Markdown checklist.
5. Stop after asking. Do not continue the caller's downstream work in the same response.

## Question Format

Use this exact shape when asking the user:

```text
进入 <next action> 前，需要先确认这些 P0 问题；没有回答前我会先停在这里：

- **<明确问题 1>？**
  需要回答：<具体答案形态，例如链接、日期、owner、yes/no>。
  阻塞原因：<为什么不问就不能继续>。

- **<明确问题 2>？**
  需要回答：<具体答案形态>。
  阻塞原因：<为什么不问就不能继续>。
```

Rules:

- The bold line must be a real question or a concrete value request.
- Ask only P0 blockers. Do not ask P1/P2 polish questions.
- Do not replace a question with a default recommendation. A recommendation may appear after the question, but the user still needs to answer.
- If later questions depend on an earlier answer, ask the earlier one first and state that later questions are deferred.

## Hard Stops

- Do not make online writes, code edits, data changes, release actions, or backfills.
- Do not invent missing user decisions.
- Do not mark P0 closed from silence or from a generic “按默认继续” unless the immediately previous grilling round explicitly asked that slot.
- Return control to the caller after the user answers or after the question round is sent.
