-- G3 local candidate only. Do not run without owner review.
--
-- Target Dorado task:
--   region: sg
--   task_id: 304619354
--   output: ad_dm.dm_search_traffic_intent_metrics_di_utc0
--
-- Precondition:
--   ad_dwa.dwa_search_traffic_ad_metrics_di_utc0 must expose:
--     outer_ad_show_valid_pv_without_pseudo_ads
--     g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads
--
-- Important column-order note:
--   The target DDL candidate uses ALTER TABLE ADD COLUMNS, so the two new
--   non-partition columns are appended to the table schema. Add the top-level
--   SELECT expressions immediately before p_date and zone.

-- ---------------------------------------------------------------------------
-- Patch 1: top-level INSERT SELECT output columns.
-- Insert after the current final non-partition expression:
--   ,nvl(g_pos_0_inner_shop_ads_show_valid_pv_without_pseudo_ads,0)
--      as g_pos_0_inner_shop_ads_show_valid_pv_without_pseudo_ads
-- and before:
--   --动态分区字段
-- ---------------------------------------------------------------------------
        ,nvl(outer_ad_show_valid_pv_without_pseudo_ads,0)                                          as outer_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads,0)                             as g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads

-- ---------------------------------------------------------------------------
-- Patch 2: ad_tb subquery selected columns.
-- Insert near the existing outer / top-position ad fields:
--   ,g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads
--   ,g_pos_0_inner_ad_show_valid_pv_without_pseudo_ads
-- ---------------------------------------------------------------------------
                    ,outer_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads

-- ---------------------------------------------------------------------------
-- Patch 3: source table dependency.
-- No SQL expression is added in this DM task. These two fields are direct
-- pass-throughs from:
--   ad_dwa.dwa_search_traffic_ad_metrics_di_utc0
-- after the upstream aggregation implements the exact PRD numerator semantics.
-- ---------------------------------------------------------------------------

