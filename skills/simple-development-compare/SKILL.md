# Skill: `simple-development-compare`

## Use When

Use this skill only when the user explicitly asks to use this skill for development advice.

## Goal

Handle a simple development comparison flow around an existing production SQL and a proposed new SQL version.

## Workflow

1. Confirm the exact release target table or tables for this task.
2. Fetch SQL only for the table or tables that are actually going to be changed. Do not pull extra upstream or downstream SQL just for context if those tables are not release targets.
3. Use the `bytedance-dorado` tool to get the latest online SQL for the target table, then save the full original SQL under `raw/code/`.
4. The original SQL filename must include the table name, source version, and fetch date. Example: `raw/code/dwa_search_traffic_adgap_di_utc0_v20_2026-07-15.sql`.
5. The original SQL file should also include a short header with source metadata such as task id, region, version, and fetch date.
6. Give development suggestions based on the minimal release surface. Do not expand the suggested change set unless the user explicitly asks for a broader release plan.
7. Save the full modified SQL under `raw/code/` with a `new_` prefix and only the target table name. Example: `raw/code/new_dwa_search_traffic_adgap_di_utc0.sql`.
8. Do not delete the `new_` SQL file later in the same task. It must remain available as the post-change working version.
9. Ask the user whether they want a code diff. This question is mandatory.
10. If the user says yes, do not create any extra files. Directly modify the previously saved original SQL file, keep its version-and-date filename, and tell the user only: `请进行审查`.

## Scope Guards

- This skill is for SQL comparison around release targets, not for broad platform investigation.
- If the task also mentions tech design or other documents, do not edit online documents unless the user explicitly asks for online edits.
- If document changes are needed but the user did not explicitly ask for online edits, prefer local raw documents.
- Do not fetch additional table SQL just because those tables are referenced in the requirement or design.

## Output Rules

- Save full SQL files instead of partial snippets.
- Keep the original SQL and the `new_` SQL clearly separated before the diff decision.
- The original SQL file must carry version and date in its filename.
- The `new_` SQL file must be preserved after the development step.
- In diff mode, reuse the saved original SQL file instead of creating a third artifact.
- In diff mode, do not change any unrelated files and do not return extra side outputs.
- Do not use this skill unless the user explicitly mentions it.

## Companion Files

- `references/adgap-intent-real-run.md`: an actual recorded run for this skill, including the concrete artifacts that were written into `raw/`.
- `scripts/README.md`: what is worth automating later, and why it is not scripted yet.
