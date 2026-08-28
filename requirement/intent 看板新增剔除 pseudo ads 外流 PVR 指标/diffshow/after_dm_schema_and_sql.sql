-- Focused after-state for diff-show. Local G3 proposal only.

ALTER TABLE ad_dwa.dwa_search_traffic_ad_metrics_di_utc0 ADD COLUMNS (
  `outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Outer flow ad valid show PV excluding pseudo ads',
  `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Top4 outer flow ad valid show PV excluding pseudo ads'
);

ALTER TABLE ad_dm.dm_search_traffic_intent_metrics_di_utc0 ADD COLUMNS (
  `outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Outer flow ad valid show PV excluding pseudo ads',
  `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Top4 outer flow ad valid show PV excluding pseudo ads'
);

-- Dorado task 304619354 focused top-level SELECT fragment.
-- Because ALTER TABLE ADD COLUMNS appends non-partition columns, the two new
-- outputs are emitted immediately before p_date and zone.
SELECT
        nvl(outer_show_valid_pv, 0)                                                               AS outer_show_valid_pv,
        nvl(outer_show_valid_pv_without_promote, 0)                                               AS outer_show_valid_pv_without_promote,
        nvl(g_pos_0_to_3_outer_ad_show_valid_pv, 0)                                               AS g_pos_0_to_3_outer_ad_show_valid_pv,
        nvl(g_pos_0_to_3_outer_ad_show_valid_pv_without_promote, 0)                               AS g_pos_0_to_3_outer_ad_show_valid_pv_without_promote,
        nvl(g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads,0)                                  AS g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads,
        nvl(outer_ad_show_valid_pv_without_pseudo_ads,0)                                          AS outer_ad_show_valid_pv_without_pseudo_ads,
        nvl(g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads,0)                             AS g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads,
        '${date}'                                                                                 AS p_date,
        nvl(ad_tb.zone, user_tb.zone)                                                             AS zone
FROM ad_tb
FULL OUTER JOIN user_tb;

-- ad_tb must pass through the two upstream fields from
-- ad_dwa.dwa_search_traffic_ad_metrics_di_utc0:
SELECT
        outer_ad_show_valid_pv_without_pseudo_ads,
        g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads
FROM ad_dwa.dwa_search_traffic_ad_metrics_di_utc0
WHERE p_date = '${date}';

-- Dataset metric draft:
--   PVR (Excluding Pseudo Ads) Outer Flow =
--     sum([outer_ad_show_valid_pv_without_pseudo_ads]) / sum([Search PV])
--   Top4 Position PVR (Excluding Pseudo Ads) Outer Flow =
--     sum([g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads]) / sum([Search PV])

