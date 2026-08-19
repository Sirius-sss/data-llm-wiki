---
name: dw-evidence-pack-builder
description: "Build an auditable evidence pack for a data warehouse requirement from Wiki, repository, Hive, Dorado, Datapi, and source-table metadata before solution review."
---

# DW Evidence Pack Builder

## Local paths in data-llm-wiki

This migrated atomic skill lives at `skills/atomic/dw-evidence-pack-builder/` in the `data-llm-wiki` repository. Its referenced templates are bundled under `skills/atomic/dw-evidence-pack-builder/references/templates/`.

## Required evidence

Use the passed requirement contract to define claims, then inspect all applicable sources:

1. Wiki `table`, `dimension`, `metric`, `pipeline`, `dataset`, and related bidirectional links.
2. Candidate repository SQL, DDL, and task configuration when already discoverable. Nexde project URLs are not required from the user during discovery.
3. Live Hive Schema, partitions, table or column lineage, and required data checks.
4. Dorado source task ID, source code, deployed version, schedule, dependencies, business-date instances, cross-DC transfers, and ROW/EU/US differences. Query these through `bytedcli`; Dorado is the task-code source.
5. Datapi source dimension, metric, event, and attribution semantics.
6. Source-table core dimensions, common dimension tables, enums, keys, and mapping logic.
7. Conflicts across Schema, SQL, versions, semantics, grain, dependencies, or time definitions. Record unresolved Dorado-to-Nexde mapping as a later implementation-preflight item, not automatically as a G2 blocker.

## Evidence contract

Each claim records source, method, region/date/version scope, observation time, status, confidence, and what it proves. Distinguish API error, permission failure, timeout, empty records, successful task instance, and readable target partition.

Do not silently choose one side of a conflict. Record both sources, likely cause, impact, owner, and resolution action. `bytedcli` Dorado results define source task code, deployed version, schedule, and dependencies; Nexde defines the mapped engineering, CR, and release path; live Hive metadata defines deployed Schema; authoritative business definitions define semantics; Wiki connects knowledge but does not override conflicting live evidence.

## Output

Standard, Full, and `UNCLASSIFIED` discovery write `evidence-manifest.md`; Quick writes minimal evidence into `quick-spec.md`. G2 must identify candidate tables/tasks and enough risk signals for mode classification. Return `PASS`, `IN_PROGRESS`, or `BLOCKED`. An unresolved Nexde URL alone does not prevent G2 `PASS`; missing source logic, core field origin, applicable region chain, or critical conflicts do.

## Boundaries

Do not redefine the requirement, approve a technical solution, modify production systems, or expand collection beyond claims relevant to the requirement.
