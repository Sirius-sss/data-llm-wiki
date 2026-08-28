-- Focused baseline for diff-show. Current table/task state before local G3 proposal.

-- ad_dm.dm_search_traffic_intent_metrics_di_utc0 currently exposes nearby
-- fields, but not the two exact PRD numerator fields.
CREATE TABLE ad_dm.dm_search_traffic_intent_metrics_di_utc0 (
  `outer_show_valid_pv` BIGINT COMMENT 'User search ads in general search and number of ads show',
  `outer_show_valid_pv_without_promote` BIGINT COMMENT 'User search ads in general search and number of ads show without promote',
  `g_pos_0_to_3_outer_ad_show_valid_pv` BIGINT COMMENT 'User search ads in search and number of ads show, g_pos between 0 and 3',
  `g_pos_0_to_3_outer_ad_show_valid_pv_without_promote` BIGINT COMMENT 'User search ads in search and number of ads show without promote, g_pos between 0 and 3',
  `g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'g_pos 0 outer ad valid show PV excluding pseudo ads'
)
PARTITIONED BY (`p_date` STRING, `zone` STRING);

-- Dorado task 304619354 current focused top-level SELECT fragment.
SELECT
        nvl(outer_show_valid_pv, 0)                                                               AS outer_show_valid_pv,
        nvl(outer_show_valid_pv_without_promote, 0)                                               AS outer_show_valid_pv_without_promote,
        nvl(g_pos_0_to_3_outer_ad_show_valid_pv, 0)                                               AS g_pos_0_to_3_outer_ad_show_valid_pv,
        nvl(g_pos_0_to_3_outer_ad_show_valid_pv_without_promote, 0)                               AS g_pos_0_to_3_outer_ad_show_valid_pv_without_promote,
        nvl(g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads,0)                                  AS g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads,
        '${date}'                                                                                 AS p_date,
        nvl(ad_tb.zone, user_tb.zone)                                                             AS zone
FROM ad_tb
FULL OUTER JOIN user_tb;

-- Dataset metric state:
--   PVR (Excluding Pseudo Ads) Outer Flow: not present
--   Top4 Position PVR (Excluding Pseudo Ads) Outer Flow: not present

