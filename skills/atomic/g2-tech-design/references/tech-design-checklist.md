# Tech Design Checklist

Use this checklist when drafting or reviewing a technical design.

## Must-Have Decisions

| Area | Decision to force |
| --- | --- |
| Problem | What breaks or remains impossible if we do nothing? |
| Goal | What measurable signal proves success? |
| Non-goal | What tempting adjacent work is out of scope? |
| Owner | Who owns build, review, rollout, and operation? |
| Architecture | What components change? What stays untouched? |
| Interface | API/event/table/schema contract, versioning, compatibility. |
| Data | Source of truth, freshness, partitions, backfill, data quality. |
| Failure | What happens on retry, duplicate, partial failure, timeout? |
| Security | AuthN/AuthZ, PII, secrets, auditability, compliance. |
| Observability | Metrics, logs, traces, alerts, dashboards. |
| Testing | Unit, integration, e2e, data reconciliation, canary. |
| Rollout | Phases, feature flag, rollback, monitoring window. |

## Good Grilling Questions

1. If this design ships and fails, what is the most likely root cause?
2. What invariant must always hold? Where is it enforced?
3. Which table/API/event becomes source of truth? Why not the other candidate?
4. What breaks for existing consumers? How do they migrate?
5. How do we prove historical data and new data match?
6. What is the rollback path if downstream has already consumed new output?
7. What dashboard or alert catches silent data drift?
8. Which dependency could block launch? Who owns it?

## Data/Metrics-Specific Additions

- Define metric grain, dimensions, numerator, denominator, timezone, and dedupe rule.
- Define partition strategy and late-arrival behavior.
- List upstream tables/jobs and downstream dashboards/datasets.
- Include validation SQL or reconciliation plan.
- Include backfill scope, cost, SLA, and rollback.
- In `Tables&Datasets`, use one subsection and one table per concrete development carrier: source view, physical table, sync target, dataset, and dashboard. Do not combine multiple assets into one large table.
- Inside each asset table, use one row per concrete development item. The `开发项目` and `开发说明` cells must say exactly which fields, metrics, dimensions, configs, or release items are developed for that asset.
- For every table/view row, check DECC / schema / sync: preserve existing DECC/outbound/cross-region links, state whether field新增 needs a separate schema/DECC ticket, and write the verified no-DECC conclusion when applicable.
- For metrics spanning multiple sources, split physical numerator/denominator fields by table/view and put only final ratio/display logic in the dataset row.
- If physical fields are added, include concrete `ALTER TABLE ... ADD COLUMNS (...)` DDL with type and English COMMENT. Do not put dataset-calculated ratio metrics into Hive DDL.
