# workflow-tech-design Skill Memory

## Purpose

Keep durable behavior rules for the front-half data-llm-wiki workflow: clarify a problem, give development advice, preserve a tech design, and prepare versioned code artifacts through `diff-show` when a concrete target change is clear, without entering ingest.

## Current Rules

- Use atomic `grilling` for unclear requirements and user-owned decisions.
- Stop before `ingest`; this workflow never writes `wiki/` or `WIKI-LOG.md`.
- Always write the clarified recommendation as a tech design under `raw/references/`.
- Preserve external source material in the right `raw/` category when the user provided it or the workflow used it as evidence.
- If a concrete target modification table, SQL task, or text/code artifact is clear and needs comparison, call `diff-show` with the current/before text file and proposed/after text file.
- Follow `diff-show` two-file naming: it creates `diff_<file1-name>_<file2-name>` as the review anchor; do not use legacy `new_` naming for new runs.
- Generated tech design is raw evidence, not canonical wiki knowledge.
- Do not keep per-run histories inside the skill. Update this memory only for reusable workflow behavior changes.

## Update Log

- 2026-07-21: Renamed prior spec workflow to `workflow-tech-design` and scoped it to grilling + development advice + raw evidence / tech design import, with no ingest.
- 2026-07-21: Required every clarified development recommendation to produce a tech design in `raw/references/`, and added `diff-show` prepare-mode handoff for concrete target code/table changes.
