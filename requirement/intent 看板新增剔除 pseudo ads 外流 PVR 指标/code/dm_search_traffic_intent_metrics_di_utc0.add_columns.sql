-- G3 local candidate only. Do not run without owner review.
--
-- Target table:
--   ad_dm.dm_search_traffic_intent_metrics_di_utc0
--
-- This ALTER appends the new non-partition columns to the end of the table
-- schema. The Dorado INSERT SELECT must therefore emit the two new values
-- immediately before the dynamic partition fields p_date and zone.

ALTER TABLE ad_dm.dm_search_traffic_intent_metrics_di_utc0 ADD COLUMNS (
  `outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Outer flow ad valid show PV excluding pseudo ads',
  `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Top4 outer flow ad valid show PV excluding pseudo ads'
);

