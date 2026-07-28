-- Proposal only. Do not execute without owner review and platform approval.
-- Current recommendation: pure-ad show/count atoms should be added through
-- ad_dm.dm_search_delivery_ads_metrics_utc0_di_view / Fabric, not by adding
-- all flattened adload atoms to ad_dwa.dwa_search_traffic_metrics_di_utc0.
--
-- Keep this file only as a DWA fallback candidate for PVR request-level PV.
-- Use it only if business confirms local_service_PVR denominator must be
-- filtered to is_local_service_poi_strong_intent = 1 and Aeolus cannot safely
-- apply that filter to existing Search PV as a dataset dimension.
--
-- Naming follows existing request-PV style such as:
--   g_pos_0_shop_vsa_show_valid_pv
--   g_pos_0_shop_psa_show_valid_pv
--   g_pos_0_shop_lsa_show_valid_pv
--   g_pos_0_shop_ads_show_valid_pv
--   g_pos_0_ole_ads_show_valid_pv
-- Do not add physical ratio fields like *_adload_* or *_pvr.

  `is_local_service_poi_strong_intent_search_pv` BIGINT COMMENT 'Search PV of strong local-service POI intent requests',
  `is_local_service_poi_strong_intent_inner_search_pv` BIGINT COMMENT 'Inner-flow search PV of strong local-service POI intent requests',
  `is_local_service_poi_strong_intent_ad_show_valid_pv` BIGINT COMMENT 'Valid search PV with ads shown for strong local-service POI intent requests',
  `is_local_service_poi_strong_intent_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Valid search PV with ads shown excluding pseudo ads for strong local-service POI intent requests',
  `is_local_service_poi_strong_intent_g_pos_0_ad_show_valid_pv` BIGINT COMMENT 'Valid search PV with first-position ads shown for strong local-service POI intent requests',
  `is_local_service_poi_strong_intent_g_pos_0_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Valid search PV with first-position ads shown excluding pseudo ads for strong local-service POI intent requests',
  `is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_valid_pv` BIGINT COMMENT 'Valid search PV with top4-position ads shown for strong local-service POI intent requests',
  `is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads` BIGINT COMMENT 'Valid search PV with top4-position ads shown excluding pseudo ads for strong local-service POI intent requests'
