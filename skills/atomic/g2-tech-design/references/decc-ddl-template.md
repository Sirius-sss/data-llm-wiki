# DECC-DDL Template

Use this template when a Tech Design needs a copy-ready DDL payload for a DECC / schema field-change ticket. Keep one physical table or view per DDL block. Dataset-calculated metrics, ratios, display aliases, and consumption-layer-only fields must stay in the dataset / DataPi / downstream-interface config section, not in Hive DDL.

## 工单基础信息

| Item | Value |
| - | - |
| Ticket Title | <db.table_or_view> add <business purpose> fields |
| Scope | <data center / region / db.table_or_view / sync target> |
| Change Type | <ADD COLUMNS / MODIFY COLUMN / DROP COLUMN / N/A> |
| Related Tech Design | <Tech Design link> |
| Related Producer Task | <Dorado / Oceanus task link or N/A> |
| Related Sync / DECC Link | <existing outbound / cross-region / DECC data link / N/A> |
| Owner | <owner> |
| Rollout Order | Schema approval -> producer SQL change -> sync target check -> data validation -> downstream exposure |

## 字段变更清单

| Field | Type | Comment | Source | Logic / Notes |
| - | - | - | - | - |
| `<field_name>` | <TYPE> | <English field comment> | <source field / formula> | <business logic, filter, partition/freshness note> |
| `<field_name_2>` | <TYPE> | <English field comment> | <source field / formula> | <business logic, filter, partition/freshness note> |

## ADD COLUMNS DDL

```sql
-- Ticket title: <db.table_or_view> add <business purpose> fields
-- Scope: <data center / region / db.table_or_view>
-- Change type: ADD COLUMNS
-- Related producer task: <Dorado / Oceanus task link or N/A>
-- Related sync / DECC link: <existing outbound / cross-region / DECC data link / N/A>
ALTER TABLE `<db>`.`<table_or_view>` ADD COLUMNS (
  `<field_name>` <TYPE> COMMENT '<English field comment>',
  `<field_name_2>` <TYPE> COMMENT '<English field comment>'
);
```

## MODIFY COLUMN / COMMENT DDL

Use this section only when the existing physical field type or comment must change. If only the dataset display name changes, do not submit Hive DDL.

```sql
-- Ticket title: <db.table_or_view> modify <field_name> comment/type
-- Scope: <data center / region / db.table_or_view>
-- Change type: MODIFY COLUMN
ALTER TABLE `<db>`.`<table_or_view>` CHANGE COLUMN
  `<field_name>` `<field_name>` <TYPE> COMMENT '<English field comment>';
```

## Multi-Region / Sync Notes

| Target | Required Action | Evidence / Link | Status |
| - | - | - | - |
| <source table> | Submit schema ticket before producer SQL change | <ticket / platform link> | <TBD / pending / approved> |
| <sync target> | Confirm target schema receives the new fields | <outbound / cross-region / DECC link> | <TBD / pending / done> |
| <downstream dataset> | Expose dataset fields or formulas after table validation | <dataset link> | <TBD / pending / done> |

## Validation SQL

```sql
-- 1. Confirm the new fields exist in the target schema.
DESCRIBE `<db>`.`<table_or_view>`;

-- 2. Validate non-null / value range / reconciliation after producer release.
SELECT
  COUNT(1) AS row_cnt,
  SUM(CASE WHEN `<field_name>` IS NOT NULL THEN 1 ELSE 0 END) AS field_not_null_cnt,
  MIN(`<field_name>`) AS field_min,
  MAX(`<field_name>`) AS field_max
FROM `<db>`.`<table_or_view>`
WHERE `<partition_field>` = '${date}';
```

## Caveats

- One DDL block should cover exactly one physical table or view.
- Keep field names aligned with the existing table naming style.
- Include type and English `COMMENT` for every field.
- Do not add dataset-calculated ratio metrics, aliases, or consumption-layer-only fields to Hive DDL.
- For outbound / cross-region / replica chains, preserve existing DECC / sync links and state whether a separate schema ticket is still required.
- If no DECC / sync link is found, write the checked evidence source and why it is `N/A` instead of leaving it blank.
