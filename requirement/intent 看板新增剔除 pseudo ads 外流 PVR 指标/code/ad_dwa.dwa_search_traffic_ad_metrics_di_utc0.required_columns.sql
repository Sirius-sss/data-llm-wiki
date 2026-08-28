-- G3 local candidate only. Do not run without owner review.
--
-- Purpose:
--   The downstream intent DM task can only pass through the two PRD numerator
--   fields after the ad-side upstream table exposes them at the same grain.
--
-- Read-only evidence from 2026-08-27:
--   ad_dwa.dwa_search_traffic_ad_metrics_di_utc0 currently has nearby fields:
--     - outer_show_valid_pv
--     - g_pos_0_to_3_outer_ad_show_valid_pv
--     - g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads
--     - g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads
--   It does not expose these exact outer + excluding pseudo ads fields:
--     - outer_ad_show_valid_pv_without_pseudo_ads
--     - g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads
--
-- Upstream contract:
--   Implement these fields from the upstream ad impression / search_id grain,
--   preserving the existing dimensions of ad_dwa.dwa_search_traffic_ad_metrics_di_utc0.
--   Do not derive them in the DM task by substituting non-outer, shop-only,
--   top6, or promote-excluding fields.

ALTER TABLE ad_dwa.dwa_search_traffic_ad_metrics_di_utc0 ADD COLUMNS (
  `outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Outer flow ad valid show PV excluding pseudo ads',
  `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Top4 outer flow ad valid show PV excluding pseudo ads'
);

