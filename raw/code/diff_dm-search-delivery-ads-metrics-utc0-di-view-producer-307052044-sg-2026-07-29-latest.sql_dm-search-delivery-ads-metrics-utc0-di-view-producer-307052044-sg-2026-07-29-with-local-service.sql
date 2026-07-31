-- ********************************************************************
-- Author: lizhuorui.7716
-- CreateTime: 2026-06-26 03:00:15
-- Description:
-- Update: Task Update Description
-- ********************************************************************

set spark.driver.memory=20g;
set spark.driver.cores=3;
set spark.driver.memoryOverhead=2G;
set spark.executor.memory=25G;
set spark.executor.memoryOverhead=2G;

CREATE OR REPLACE VIEW `ad_dm`.`dm_search_delivery_ads_metrics_utc0_di_view` 
AS
SELECT   country_code
        ,search_new_source
        ,CASE WHEN app_code IN (573733, 921108) THEN 'toko_mall' ELSE search_tab END                                                                                       AS search_tab
        ,CASE WHEN data_center IN ('useast2a', 'ie', 'no1a') THEN 'eu'
              WHEN data_center IN ('sg1', 'maliva') THEN 'row'
              WHEN data_center IN ('useast5', 'useast8') THEN 'us'
              ELSE 'Not Known'
         END                                                                                                                                                               AS zone
        ,app_code
        ,shop_monetization_ads_format
        ,if(if(rit IN (11180530, 11233530, 10259530) AND g_pos > 0, g_pos - 1, g_pos) < 10, if(rit IN (11180530, 11233530, 10259530) AND g_pos > 0, g_pos - 1, g_pos), 10) AS g_pos_fold
        ,external_type
        ,roi2_ad_type
        ,is_enable_catalog
        ,reporting_tag_l1
        ,reporting_tag_l2
        ,reporting_tag_l3
        ,is_local_service_poi_strong_intent
        ,sum(send_count)                                                                                                                                                   AS send_count
        ,sum(show_count)                                                                                                                                                   AS show_count
        ,sum(click_count)                                                                                                                                                  AS click_count
        ,sum(convert_count)                                                                                                                                                AS convert_count
        ,sum(dollar_cost)                                                                                                                                                  AS dollar_cost
        ,sum(direct_onsite_shopping_value_usd)                                                                                                                             AS direct_onsite_shopping_value_usd
        ,sum(total_onsite_shopping_value_usd)                                                                                                                              AS total_onsite_shopping_value_usd
        ,p_date
FROM    ad_dm.dm_search_delivery_adengine_stats_di_utc0
GROUP BY
        country_code
        ,search_new_source
        ,CASE WHEN app_code IN (573733, 921108) THEN 'toko_mall' ELSE search_tab END
        ,CASE WHEN data_center IN ('useast2a', 'ie', 'no1a') THEN 'eu'
              WHEN data_center IN ('sg1', 'maliva') THEN 'row'
              WHEN data_center IN ('useast5', 'useast8') THEN 'us'
              ELSE 'Not Known'
         END
        ,app_code
        ,shop_monetization_ads_format
        ,if(if(rit IN (11180530, 11233530, 10259530) AND g_pos > 0, g_pos - 1, g_pos) < 10, if(rit IN (11180530, 11233530, 10259530) AND g_pos > 0, g_pos - 1, g_pos), 10)
        ,external_type
        ,roi2_ad_type
        ,is_enable_catalog
        ,reporting_tag_l1
        ,reporting_tag_l2
        ,reporting_tag_l3
        ,is_local_service_poi_strong_intent
        ,p_date
