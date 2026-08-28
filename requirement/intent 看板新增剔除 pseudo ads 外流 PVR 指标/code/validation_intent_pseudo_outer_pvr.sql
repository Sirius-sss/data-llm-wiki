-- G4 input SQL draft. Read-only validation after table fields are produced.
--
-- Replace ${date} with a partition date that exists after deployment.
-- Run for both zone values when applicable: row and us.

WITH base AS (
    SELECT
        p_date,
        zone,
        SUM(search_pv) AS search_pv,
        SUM(outer_show_valid_pv) AS outer_show_valid_pv,
        SUM(g_pos_0_to_3_outer_ad_show_valid_pv) AS g_pos_0_to_3_outer_ad_show_valid_pv,
        SUM(g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads) AS g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads,
        SUM(outer_ad_show_valid_pv_without_pseudo_ads) AS outer_ad_show_valid_pv_without_pseudo_ads,
        SUM(g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads) AS g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads
    FROM ad_dm.dm_search_traffic_intent_metrics_di_utc0
    WHERE p_date = '${date}'
      AND zone IN ('row', 'us')
    GROUP BY p_date, zone
)
SELECT
    p_date,
    zone,
    search_pv,
    outer_show_valid_pv,
    outer_ad_show_valid_pv_without_pseudo_ads,
    g_pos_0_to_3_outer_ad_show_valid_pv,
    g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads,
    g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads,
    CASE
        WHEN search_pv > 0 THEN CAST(outer_ad_show_valid_pv_without_pseudo_ads AS DOUBLE) / search_pv
        ELSE NULL
    END AS pvr_excluding_pseudo_ads_outer_flow,
    CASE
        WHEN search_pv > 0 THEN CAST(g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads AS DOUBLE) / search_pv
        ELSE NULL
    END AS top4_position_pvr_excluding_pseudo_ads_outer_flow,
    CASE
        WHEN outer_ad_show_valid_pv_without_pseudo_ads <= outer_show_valid_pv THEN 'PASS'
        ELSE 'FAIL'
    END AS check_outer_without_pseudo_not_gt_outer,
    CASE
        WHEN g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads <= g_pos_0_to_3_outer_ad_show_valid_pv THEN 'PASS'
        ELSE 'FAIL'
    END AS check_top4_without_pseudo_not_gt_top4_outer,
    CASE
        WHEN g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads <= outer_ad_show_valid_pv_without_pseudo_ads THEN 'PASS'
        ELSE 'FAIL'
    END AS check_top4_subset_of_outer,
    CASE
        WHEN g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads <= g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads THEN 'PASS'
        ELSE 'FAIL'
    END AS check_first_position_subset_of_top4
FROM base
ORDER BY p_date, zone;

-- Historical coverage smoke check for the PRD backfill range.
-- This should be run after the field is deployed and any backfill completes.
SELECT
    MIN(p_date) AS min_p_date,
    MAX(p_date) AS max_p_date,
    COUNT(DISTINCT p_date) AS partition_days,
    SUM(CASE WHEN outer_ad_show_valid_pv_without_pseudo_ads IS NOT NULL THEN 1 ELSE 0 END) AS rows_with_outer_numerator,
    SUM(CASE WHEN g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads IS NOT NULL THEN 1 ELSE 0 END) AS rows_with_top4_numerator
FROM ad_dm.dm_search_traffic_intent_metrics_di_utc0
WHERE p_date >= '20250101';
