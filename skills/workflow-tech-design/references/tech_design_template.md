# Tech Design Raw Reference Template

Use this template when `workflow-tech-design` creates a technical design under `raw/references/`. This workflow should create a tech design for every clarified development recommendation, whether or not external source documents also exist.

This document is raw evidence, not canonical wiki knowledge.

Suggested path:

```text
raw/references/<topic-slug>-tech-design-YYYY-MM-DD.md
```

## Header

```md
# <Topic> Tech Design

- Source: conversation with user / agent-generated design analysis
- Created: YYYY-MM-DD
- Import reason: preserve clarified requirement and development recommendation as raw evidence
- Status: raw reference, not canonical wiki
- Related business: <business or TBD>
```

## 1. Clarified Problem

- User problem / requirement:
- Why this matters:
- Current pain / ambiguity:
- Success criteria:

## 2. Evidence Used

List only evidence actually inspected.

- Existing wiki pages:
- Existing raw files:
- SQL / task / platform checks:
- User-provided context:
- Missing external sources:

## 3. Facts / Assumptions / Decisions

### Facts

- <source-backed fact>

### Assumptions

- <plausible but unconfirmed item>

### User Decisions

- <decision explicitly made by user>

## 4. Recommendation

- Recommended approach:
- Why this is the shortest safe path:
- Alternatives considered:
- Why alternatives are weaker or deferred:

## 5. Development Shape

Use only sections that apply.

- Target tables:
- Candidate source tables:
- Metrics / dimensions affected:
- Dataset / dashboard exposure:
- Pipeline / scheduling impact:
- Target modification artifact, if any:
- Expected `diff-show` raw/code artifacts:

## 6. Diff-Show Preparation

Fill this section when the clarified recommendation has a concrete target modification table, SQL task, or code/text artifact.

- Diff-show used: yes/no
- Artifact type: SQL | script | config | markdown | other
- Target table / task / artifact:
- Current version source:
- Current/before file: `raw/code/<current-filename>`
- Proposed/after file: `raw/code/<proposed-filename>`
- Diff review anchor: `raw/code/diff_<current-filename>_<proposed-filename>`
- Review mode status: not requested | pending user confirmation | prepared for review
- Notes:

## 7. SQL / Data Logic Sketch

This is not production SQL unless explicitly backed by source evidence.

```sql
-- Optional pseudo-SQL or skeleton only.
```

## 8. Validation Plan

- Happy path:
- Boundary cases:
- Protected behavior:
- Data availability check:
- Manual review points:

## 9. Risks And Caveats

- Evidence gaps:
- Schema / grain / partition risks:
- Metric interpretation risks:
- Platform or permission risks:

## 10. Open Questions

- <question that must be confirmed before implementation>

## 11. Suggested Next Step

- If implementing SQL: `workflow-sql-branch-patch-assistant`
- If reviewing prepared before/after code: `diff-show review` after user confirmation
- If preserving more source material: `import`
- If compiling canonical knowledge later: explicit `ingest` only after raw evidence is sufficient
