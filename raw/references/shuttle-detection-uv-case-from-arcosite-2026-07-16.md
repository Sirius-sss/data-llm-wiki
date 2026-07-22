---
source_url: "https://aeolus.arcosite.bytedance.com/2060/lq24ijzi"
source_platform: "arcosite"
source_type: "reference"
imported_at: "2026-07-16 19:20:00 +0800"
import_reason: "User provided a Shuttle aggregated-data SQL case and requested importing it into raw references for later imitation."
---

# Shuttle Detection UV Case

## Original Case

```sql
select  sum(dollar_cost) as dollar_cost,
        sum(send_count) as send_count,
        sum(show_count) as show_count,
        min(detection_uv) as detection_uv,
        aggregate_ad_pos as gpos
from    ad_dwd.dwd_search_traffic_ad_stats_di_utc0 stats_hourly
where   stats_hourly.p_date='${date}'
and     detection_uv>1000
group by aggregate_ad_pos
```

## Direct Implication

- This case reflects the Shuttle aggregated-data pattern: the query output must keep a `detection_uv` field.
- When the source table already has an aggregated `detection_uv` column, the safe pattern is to aggregate business metrics with `sum(...)` and carry compliance via `min(detection_uv) as detection_uv`.
- The query also keeps `detection_uv > 1000` in the `where` clause, which matches the USTTP aggregated-data threshold pattern.
- Business dimensions should stay in `group by`; `detection_uv` should remain an output field instead of being dropped after aggregation.

## How To Imitate

For Shuttle SQL on an already aggregated source table, the reusable skeleton is:

```sql
select  <group_dims>,
        sum(<metric_1>) as <metric_1>,
        sum(<metric_2>) as <metric_2>,
        min(detection_uv) as detection_uv
from    <aggregated_source_table>
where   p_date='${date}'
and     detection_uv > 1000
group by <group_dims>
```

## Constraint For Current PRD

- If the PRD is later implemented as a Shuttle query, the SQL should follow this pattern and must not drop `detection_uv` from the final select.
- If the PRD is implemented by first producing a Hive table and then building an Aeolus dataset from that table, the Shuttle-specific `detection_uv` requirement applies to the Shuttle query stage, not to ordinary Aeolus dataset field definitions.
