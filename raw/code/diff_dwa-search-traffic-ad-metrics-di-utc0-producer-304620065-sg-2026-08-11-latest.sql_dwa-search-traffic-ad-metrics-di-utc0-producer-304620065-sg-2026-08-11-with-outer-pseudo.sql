-- ********************************************************************
-- Author: liuhaotian.leeyx
-- CreateTime: 2024-06-05 03:17:52
-- Description:
-- Update: Task Update Description
-- ********************************************************************
set spark.dynamicAllocation.minExecutors=10;
set spark.dynamicAllocation.maxExecutors=500;
set spark.network.timeout=300;
set spark.sql.adaptive.enabled=true;
set spark.sql.fragPartition.compactEnabled=true;
set spark.sql.fragPartition.expectedBytes=134217728;
set spark.sql.fragPartition.maxFileNumPerTask=16;
set spark.sql.adaptive.maxNumPostShufflePartitions=20000;
set spark.shuffle.highlyCompressedMapStatusThreshold=20000;
set spark.sql.files.maxPartitionBytes=67108864;

INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_ad_metrics_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
SELECT   country_code
        ,search_tab
        ,is_active_search
        ,app_code
        ,label_level1
        ,label_level2
        ,label_level3
        ,ecom_intent_cate
        ,has_brand_intent
        ,lvl1_cate_name
        ,lvl2_cate_name
        ,lvl3_cate_name
        ,min(detection_uv)                                                                                                                                               AS detection_uv
        ,sum(dollar_cost)                                                                                                                                                AS dollar_cost
        ,sum(bpm_dollar_cost)                                                                                                                                            AS bpm_dollar_cost
        ,sum(bpm_dollar_credit_cost)                                                                                                                                     AS bpm_dollar_credit_cost
        ,sum(bpm_dollar_grant_cost)                                                                                                                                      AS bpm_dollar_grant_cost
        ,sum(bpm_dollar_prepay_cost)                                                                                                                                     AS bpm_dollar_prepay_cost
        ,sum(bpm_dollar_rebate_cost)                                                                                                                                     AS bpm_dollar_rebate_cost
        ,sum(send_count)                                                                                                                                                 AS send_count
        ,sum(show_count)                                                                                                                                                 AS show_count
        ,sum(click_count)                                                                                                                                                AS click_count
        ,sum(convert_count)                                                                                                                                              AS convert_count
        ,sum(ads_direct_gmv)                                                                                                                                             AS ads_direct_gmv
        ,sum(ads_gmv)                                                                                                                                                    AS ads_gmv
        ,sum(inner_dollar_cost)                                                                                                                                          AS inner_dollar_cost
        ,sum(inner_bpm_dollar_cost)                                                                                                                                      AS inner_bpm_dollar_cost
        ,sum(inner_bpm_dollar_credit_cost)                                                                                                                               AS inner_bpm_dollar_credit_cost
        ,sum(inner_bpm_dollar_grant_cost)                                                                                                                                AS inner_bpm_dollar_grant_cost
        ,sum(inner_bpm_dollar_prepay_cost)                                                                                                                               AS inner_bpm_dollar_prepay_cost
        ,sum(inner_bpm_dollar_rebate_cost)                                                                                                                               AS inner_bpm_dollar_rebate_cost
        ,sum(inner_send_count)                                                                                                                                           AS inner_send_count
        ,sum(inner_show_count)                                                                                                                                           AS inner_show_count
        ,sum(inner_click_count)                                                                                                                                          AS inner_click_count
        ,sum(inner_convert_count)                                                                                                                                        AS inner_convert_count
        ,sum(inner_ads_direct_gmv)                                                                                                                                       AS inner_ads_direct_gmv
        ,sum(inner_ads_gmv)                                                                                                                                              AS inner_ads_gmv
        ,count(if(show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                             AS show_valid_pv
        ,count(if(inner_show_count > 0, search_id, NULL))                                                                                                                AS inner_show_valid_pv
        ,sum(shop_vsa_bpm_dollar_cost)                                                                                                                                   AS shop_vsa_bpm_dollar_cost
        ,sum(shop_psa_bpm_dollar_cost)                                                                                                                                   AS shop_psa_bpm_dollar_cost
        ,sum(shop_lsa_bpm_dollar_cost)                                                                                                                                   AS shop_lsa_bpm_dollar_cost
        ,sum(shop_vsa_bpm_dollar_grant_cost)                                                                                                                             AS shop_vsa_bpm_dollar_grant_cost
        ,sum(shop_psa_bpm_dollar_grant_cost)                                                                                                                             AS shop_psa_bpm_dollar_grant_cost
        ,sum(shop_lsa_bpm_dollar_grant_cost)                                                                                                                             AS shop_lsa_bpm_dollar_grant_cost
        ,sum(shop_vsa_send_count)                                                                                                                                        AS shop_vsa_send_count
        ,sum(shop_psa_send_count)                                                                                                                                        AS shop_psa_send_count
        ,sum(shop_lsa_send_count)                                                                                                                                        AS shop_lsa_send_count
        ,sum(shop_vsa_show_count)                                                                                                                                        AS shop_vsa_show_count
        ,sum(shop_psa_show_count)                                                                                                                                        AS shop_psa_show_count
        ,sum(shop_lsa_show_count)                                                                                                                                        AS shop_lsa_show_count
        ,sum(shop_vsa_click_count)                                                                                                                                       AS shop_vsa_click_count
        ,sum(shop_psa_click_count)                                                                                                                                       AS shop_psa_click_count
        ,sum(shop_lsa_click_count)                                                                                                                                       AS shop_lsa_click_count
        ,sum(shop_vsa_convert_count)                                                                                                                                     AS shop_vsa_convert_count
        ,sum(shop_psa_convert_count)                                                                                                                                     AS shop_psa_convert_count
        ,sum(shop_lsa_convert_count)                                                                                                                                     AS shop_lsa_convert_count
        ,count(if(shop_vsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                    AS shop_vsa_show_valid_pv
        ,count(if(shop_psa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                    AS shop_psa_show_valid_pv
        ,count(if(shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                    AS shop_lsa_show_valid_pv
        ,count(if(shop_vsa_show_count + shop_psa_show_count + shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                        AS shop_ads_show_valid_pv
        ,sum(g_pos_0_send_count)                                                                                                                                         AS g_pos_0_send_count
        ,sum(g_pos_0_show_count)                                                                                                                                         AS g_pos_0_show_count
        ,sum(g_pos_0_click_count)                                                                                                                                        AS g_pos_0_click_count
        ,sum(g_pos_0_convert_count)                                                                                                                                      AS g_pos_0_convert_count
        ,sum(g_pos_0_bpm_dollar_cost)                                                                                                                                    AS g_pos_0_bpm_dollar_cost
        ,sum(g_pos_0_bpm_dollar_grant_cost)                                                                                                                              AS g_pos_0_bpm_dollar_grant_cost
        ,count(if(g_pos_0_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                     AS g_pos_0_ad_show_valid_pv
        ,sum(g_pos_0_to_3_send_count)                                                                                                                                    AS g_pos_0_to_3_send_count
        ,sum(g_pos_0_to_3_show_count)                                                                                                                                    AS g_pos_0_to_3_show_count
        ,sum(g_pos_0_to_3_click_count)                                                                                                                                   AS g_pos_0_to_3_click_count
        ,sum(g_pos_0_to_3_convert_count)                                                                                                                                 AS g_pos_0_to_3_convert_count
        ,sum(g_pos_0_to_3_bpm_dollar_cost)                                                                                                                               AS g_pos_0_to_3_bpm_dollar_cost
        ,sum(g_pos_0_to_3_bpm_dollar_grant_cost)                                                                                                                         AS g_pos_0_to_3_bpm_dollar_grant_cost
        ,count(if(g_pos_0_to_3_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                AS g_pos_0_to_3_ad_show_valid_pv
        ,sum(g_pos_0_shop_vsa_bpm_dollar_cost)                                                                                                                           AS g_pos_0_shop_vsa_bpm_dollar_cost
        ,sum(g_pos_0_shop_psa_bpm_dollar_cost)                                                                                                                           AS g_pos_0_shop_psa_bpm_dollar_cost
        ,sum(g_pos_0_shop_lsa_bpm_dollar_cost)                                                                                                                           AS g_pos_0_shop_lsa_bpm_dollar_cost
        ,sum(g_pos_0_shop_vsa_bpm_dollar_grant_cost)                                                                                                                     AS g_pos_0_shop_vsa_bpm_dollar_grant_cost
        ,sum(g_pos_0_shop_psa_bpm_dollar_grant_cost)                                                                                                                     AS g_pos_0_shop_psa_bpm_dollar_grant_cost
        ,sum(g_pos_0_shop_lsa_bpm_dollar_grant_cost)                                                                                                                     AS g_pos_0_shop_lsa_bpm_dollar_grant_cost
        ,sum(g_pos_0_shop_vsa_send_count)                                                                                                                                AS g_pos_0_shop_vsa_send_count
        ,sum(g_pos_0_shop_psa_send_count)                                                                                                                                AS g_pos_0_shop_psa_send_count
        ,sum(g_pos_0_shop_lsa_send_count)                                                                                                                                AS g_pos_0_shop_lsa_send_count
        ,sum(g_pos_0_shop_vsa_show_count)                                                                                                                                AS g_pos_0_shop_vsa_show_count
        ,sum(g_pos_0_shop_psa_show_count)                                                                                                                                AS g_pos_0_shop_psa_show_count
        ,sum(g_pos_0_shop_lsa_show_count)                                                                                                                                AS g_pos_0_shop_lsa_show_count
        ,sum(g_pos_0_shop_vsa_click_count)                                                                                                                               AS g_pos_0_shop_vsa_click_count
        ,sum(g_pos_0_shop_psa_click_count)                                                                                                                               AS g_pos_0_shop_psa_click_count
        ,sum(g_pos_0_shop_lsa_click_count)                                                                                                                               AS g_pos_0_shop_lsa_click_count
        ,sum(g_pos_0_shop_vsa_convert_count)                                                                                                                             AS g_pos_0_shop_vsa_convert_count
        ,sum(g_pos_0_shop_psa_convert_count)                                                                                                                             AS g_pos_0_shop_psa_convert_count
        ,sum(g_pos_0_shop_lsa_convert_count)                                                                                                                             AS g_pos_0_shop_lsa_convert_count
        ,count(if(g_pos_0_shop_vsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                            AS g_pos_0_shop_vsa_show_valid_pv
        ,count(if(g_pos_0_shop_psa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                            AS g_pos_0_shop_psa_show_valid_pv
        ,count(if(g_pos_0_shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                            AS g_pos_0_shop_lsa_show_valid_pv
        ,count(if(g_pos_0_shop_vsa_show_count + g_pos_0_shop_psa_show_count + g_pos_0_shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                AS g_pos_0_shop_ads_show_valid_pv
        ,sum(g_pos_0_to_3_shop_vsa_bpm_dollar_cost)                                                                                                                      AS g_pos_0_to_3_shop_vsa_bpm_dollar_cost
        ,sum(g_pos_0_to_3_shop_psa_bpm_dollar_cost)                                                                                                                      AS g_pos_0_to_3_shop_psa_bpm_dollar_cost
        ,sum(g_pos_0_to_3_shop_lsa_bpm_dollar_cost)                                                                                                                      AS g_pos_0_to_3_shop_lsa_bpm_dollar_cost
        ,sum(g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost)                                                                                                                AS g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost
        ,sum(g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost)                                                                                                                AS g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost
        ,sum(g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost)                                                                                                                AS g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost
        ,sum(g_pos_0_to_3_shop_vsa_send_count)                                                                                                                           AS g_pos_0_to_3_shop_vsa_send_count
        ,sum(g_pos_0_to_3_shop_psa_send_count)                                                                                                                           AS g_pos_0_to_3_shop_psa_send_count
        ,sum(g_pos_0_to_3_shop_lsa_send_count)                                                                                                                           AS g_pos_0_to_3_shop_lsa_send_count
        ,sum(g_pos_0_to_3_shop_vsa_show_count)                                                                                                                           AS g_pos_0_to_3_shop_vsa_show_count
        ,sum(g_pos_0_to_3_shop_psa_show_count)                                                                                                                           AS g_pos_0_to_3_shop_psa_show_count
        ,sum(g_pos_0_to_3_shop_lsa_show_count)                                                                                                                           AS g_pos_0_to_3_shop_lsa_show_count
        ,sum(g_pos_0_to_3_shop_vsa_click_count)                                                                                                                          AS g_pos_0_to_3_shop_vsa_click_count
        ,sum(g_pos_0_to_3_shop_psa_click_count)                                                                                                                          AS g_pos_0_to_3_shop_psa_click_count
        ,sum(g_pos_0_to_3_shop_lsa_click_count)                                                                                                                          AS g_pos_0_to_3_shop_lsa_click_count
        ,sum(g_pos_0_to_3_shop_vsa_convert_count)                                                                                                                        AS g_pos_0_to_3_shop_vsa_convert_count
        ,sum(g_pos_0_to_3_shop_psa_convert_count)                                                                                                                        AS g_pos_0_to_3_shop_psa_convert_count
        ,sum(g_pos_0_to_3_shop_lsa_convert_count)                                                                                                                        AS g_pos_0_to_3_shop_lsa_convert_count
        ,count(if(g_pos_0_to_3_shop_vsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                       AS g_pos_0_to_3_shop_vsa_show_valid_pv
        ,count(if(g_pos_0_to_3_shop_psa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                       AS g_pos_0_to_3_shop_psa_show_valid_pv
        ,count(if(g_pos_0_to_3_shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                       AS g_pos_0_to_3_shop_lsa_show_valid_pv
        ,count(if(g_pos_0_to_3_shop_vsa_show_count + g_pos_0_to_3_shop_psa_show_count + g_pos_0_to_3_shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL)) AS g_pos_0_to_3_shop_ads_show_valid_pv
        ,count(if(show_count - shop_vsa_show_count - shop_psa_show_count - shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))                           AS non_shop_ads_show_valid_pv
        ,count(
             if(
                 g_pos_0_to_3_show_count - g_pos_0_to_3_shop_vsa_show_count - g_pos_0_to_3_shop_psa_show_count - g_pos_0_to_3_shop_lsa_show_count > 0 AND is_valid_request = 1
                 ,search_id
                 ,NULL
             )
         )                                                                                                                                                               AS g_pos_0_to_3_non_shop_ads_show_valid_pv
        ,sum(app_ads_bpm_dollar_cost)                                                                                                                                    AS app_ads_bpm_dollar_cost
        ,sum(app_ads_bpm_dollar_grant_cost)                                                                                                                              AS app_ads_bpm_dollar_grant_cost
        ,sum(app_ads_send_count)                                                                                                                                         AS app_ads_send_count
        ,sum(app_ads_show_count)                                                                                                                                         AS app_ads_show_count
        ,sum(app_ads_click_count)                                                                                                                                        AS app_ads_click_count
        ,sum(app_ads_convert_count)                                                                                                                                      AS app_ads_convert_count
        ,count(if(app_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                     AS app_ads_show_valid_pv
        ,sum(web_ads_bpm_dollar_cost)                                                                                                                                    AS web_ads_bpm_dollar_cost
        ,sum(web_ads_bpm_dollar_grant_cost)                                                                                                                              AS web_ads_bpm_dollar_grant_cost
        ,sum(web_ads_send_count)                                                                                                                                         AS web_ads_send_count
        ,sum(web_ads_show_count)                                                                                                                                         AS web_ads_show_count
        ,sum(web_ads_click_count)                                                                                                                                        AS web_ads_click_count
        ,sum(web_ads_convert_count)                                                                                                                                      AS web_ads_convert_count
        ,count(if(web_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                     AS web_ads_show_valid_pv
        ,sum(lead_ads_bpm_dollar_cost)                                                                                                                                   AS lead_ads_bpm_dollar_cost
        ,sum(lead_ads_bpm_dollar_grant_cost)                                                                                                                             AS lead_ads_bpm_dollar_grant_cost
        ,sum(lead_ads_send_count)                                                                                                                                        AS lead_ads_send_count
        ,sum(lead_ads_show_count)                                                                                                                                        AS lead_ads_show_count
        ,sum(lead_ads_click_count)                                                                                                                                       AS lead_ads_click_count
        ,sum(lead_ads_convert_count)                                                                                                                                     AS lead_ads_convert_count
        ,count(if(lead_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                    AS lead_ads_show_valid_pv
        ,sum(pseudo_ads_show_count)                                                                                                                                      AS pseudo_ads_show_count
        ,sum(pseudo_ads_click_count)                                                                                                                                     AS pseudo_ads_click_count
        ,sum(pseudo_ads_convert_count)                                                                                                                                   AS pseudo_ads_convert_count
        ,sum(pseudo_ads_bpm_dollar_cost)                                                                                                                                 AS pseudo_ads_bpm_dollar_cost
        ,sum(pseudo_ads_bpm_dollar_grant_cost)                                                                                                                           AS pseudo_ads_bpm_dollar_grant_cost
        ,count(if(show_count - pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                     AS ad_show_pv_without_pseudo_ads
        ,count(if(shop_vsa_show_count + shop_psa_show_count + shop_lsa_show_count - pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                AS shop_ads_show_pv_without_pseudo_ads
        --20240725
        ,sum(pseudo_ads_show_count_no_lift1)                                                                                                                             AS pseudo_ads_show_count_no_lift1
        ,sum(pseudo_ads_click_count_no_lift1)                                                                                                                            AS pseudo_ads_click_count_no_lift1
        ,sum(pseudo_ads_convert_count_no_lift1)                                                                                                                          AS pseudo_ads_convert_count_no_lift1
        ,sum(pseudo_ads_bpm_dollar_cost_no_lift1)                                                                                                                        AS pseudo_ads_bpm_dollar_cost_no_lift1
        ,sum(pseudo_ads_bpm_dollar_grant_cost_no_lift1)                                                                                                                  AS pseudo_ads_bpm_dollar_grant_cost_no_lift1
        ,count(if(show_count - pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, search_id, NULL))                                                            AS ad_show_pv_without_pseudo_ads_no_lift1
        ,count(if(shop_vsa_show_count + shop_psa_show_count + shop_lsa_show_count - pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, search_id, NULL))       AS shop_ads_show_pv_without_pseudo_ads_no_lift1
        ,sum(g_pos_0_pseudo_ads_show_count)                                                                                                                              AS g_pos_0_pseudo_ads_show_count
        ,sum(g_pos_0_pseudo_ads_click_count)                                                                                                                             AS g_pos_0_pseudo_ads_click_count
        ,sum(g_pos_0_pseudo_ads_convert_count)                                                                                                                           AS g_pos_0_pseudo_ads_convert_count
        ,sum(g_pos_0_pseudo_ads_bpm_dollar_cost)                                                                                                                         AS g_pos_0_pseudo_ads_bpm_dollar_cost
        ,sum(g_pos_0_pseudo_ads_bpm_dollar_grant_cost)                                                                                                                   AS g_pos_0_pseudo_ads_bpm_dollar_grant_cost
        ,count(if(g_pos_0_show_count - g_pos_0_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                     AS g_pos_0_ad_show_valid_pv_without_pseudo_ads
        ,sum(g_pos_0_pseudo_ads_show_count_no_lift1)                                                                                                                     AS g_pos_0_pseudo_ads_show_count_no_lift1
        ,sum(g_pos_0_pseudo_ads_click_count_no_lift1)                                                                                                                    AS g_pos_0_pseudo_ads_click_count_no_lift1
        ,sum(g_pos_0_pseudo_ads_convert_count_no_lift1)                                                                                                                  AS g_pos_0_pseudo_ads_convert_count_no_lift1
        ,sum(g_pos_0_pseudo_ads_bpm_dollar_cost_no_lift1)                                                                                                                AS g_pos_0_pseudo_ads_bpm_dollar_cost_no_lift1
        ,sum(g_pos_0_pseudo_ads_bpm_dollar_grant_cost_no_lift1)                                                                                                          AS g_pos_0_pseudo_ads_bpm_dollar_grant_cost_no_lift1
        ,count(if(g_pos_0_show_count - g_pos_0_pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, search_id, NULL))                                            AS g_pos_0_ad_show_valid_pv_without_pseudo_ads_no_lift1
        ,sum(g_pos_0_to_3_pseudo_ads_show_count)                                                                                                                         AS g_pos_0_to_3_pseudo_ads_show_count
        ,sum(g_pos_0_to_3_pseudo_ads_click_count)                                                                                                                        AS g_pos_0_to_3_pseudo_ads_click_count
        ,sum(g_pos_0_to_3_pseudo_ads_convert_count)                                                                                                                      AS g_pos_0_to_3_pseudo_ads_convert_count
        ,sum(g_pos_0_to_3_pseudo_ads_bpm_dollar_cost)                                                                                                                    AS g_pos_0_to_3_pseudo_ads_bpm_dollar_cost
        ,sum(g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost)                                                                                                              AS g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost
        ,count(if(g_pos_0_to_3_show_count - g_pos_0_to_3_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                           AS g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads
        ,sum(g_pos_0_to_3_pseudo_ads_show_count_no_lift1)                                                                                                                AS g_pos_0_to_3_pseudo_ads_show_count_no_lift1
        ,sum(g_pos_0_to_3_pseudo_ads_click_count_no_lift1)                                                                                                               AS g_pos_0_to_3_pseudo_ads_click_count_no_lift1
        ,sum(g_pos_0_to_3_pseudo_ads_convert_count_no_lift1)                                                                                                             AS g_pos_0_to_3_pseudo_ads_convert_count_no_lift1
        ,sum(g_pos_0_to_3_pseudo_ads_bpm_dollar_cost_no_lift1)                                                                                                           AS g_pos_0_to_3_pseudo_ads_bpm_dollar_cost_no_lift1
        ,sum(g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost_no_lift1)                                                                                                     AS g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost_no_lift1
        ,count(if(g_pos_0_to_3_show_count - g_pos_0_to_3_pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, search_id, NULL))                                  AS g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads_no_lift1
        ,sum(g_pos_0_to_5_ad_send_count)                                                                                                                                 AS g_pos_0_to_5_ad_send_count
        ,sum(g_pos_0_to_5_ad_show_count)                                                                                                                                 AS g_pos_0_to_5_ad_show_count
        ,sum(g_pos_0_to_5_ad_click_count)                                                                                                                                AS g_pos_0_to_5_ad_click_count
        ,sum(g_pos_0_to_5_ad_convert_count)                                                                                                                              AS g_pos_0_to_5_ad_convert_count
        ,sum(g_pos_0_to_5_bpm_dollar_cost)                                                                                                                               AS g_pos_0_to_5_bpm_dollar_cost
        ,sum(g_pos_0_to_5_bpm_dollar_grant_cost)                                                                                                                         AS g_pos_0_to_5_bpm_dollar_grant_cost
        ,count(if(g_pos_0_to_5_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                             AS g_pos_0_to_5_show_valid_pv
        ,sum(g_pos_0_to_5_pseudo_ads_show_count)                                                                                                                         AS g_pos_0_to_5_pseudo_ads_show_count
        ,sum(g_pos_0_to_5_pseudo_ads_click_count)                                                                                                                        AS g_pos_0_to_5_pseudo_ads_click_count
        ,sum(g_pos_0_to_5_pseudo_ads_convert_count)                                                                                                                      AS g_pos_0_to_5_pseudo_ads_convert_count
        ,sum(g_pos_0_to_5_pseudo_ads_bpm_dollar_cost)                                                                                                                    AS g_pos_0_to_5_pseudo_ads_bpm_dollar_cost
        ,sum(g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost)                                                                                                              AS g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost
        ,count(if(g_pos_0_to_5_ad_show_count - g_pos_0_to_5_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                        AS g_pos_0_to_5_ad_show_valid_pv_without_pseudo_ads
        ,sum(g_pos_0_to_5_pseudo_ads_show_count_no_lift1)                                                                                                                AS g_pos_0_to_5_pseudo_ads_show_count_no_lift1
        ,sum(g_pos_0_to_5_pseudo_ads_click_count_no_lift1)                                                                                                               AS g_pos_0_to_5_pseudo_ads_click_count_no_lift1
        ,sum(g_pos_0_to_5_pseudo_ads_convert_count_no_lift1)                                                                                                             AS g_pos_0_to_5_pseudo_ads_convert_count_no_lift1
        ,sum(g_pos_0_to_5_pseudo_ads_bpm_dollar_cost_no_lift1)                                                                                                           AS g_pos_0_to_5_pseudo_ads_bpm_dollar_cost_no_lift1
        ,sum(g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost_no_lift1)                                                                                                     AS g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost_no_lift1
        ,count(if(g_pos_0_to_5_ad_show_count - g_pos_0_to_5_pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, search_id, NULL))                               AS g_pos_0_to_5_ad_show_valid_pv_without_pseudo_ads_no_lift1
        ,sum(promote_send_count)                                                                                                                                         AS promote_send_count
        ,sum(promote_show_count)                                                                                                                                         AS promote_show_count
        ,sum(promote_click_count)                                                                                                                                        AS promote_click_count
        ,sum(promote_convert_count)                                                                                                                                      AS promote_convert_count
        ,sum(promote_bpm_dollar_cost)                                                                                                                                    AS promote_bpm_dollar_cost
        ,sum(promote_bpm_dollar_grant_cost)                                                                                                                              AS promote_bpm_dollar_grant_cost
        ,count(if(show_count - promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS show_valid_pv_without_promote
        ,count(if(show_count - promote_show_count - pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                AS show_valid_pv_without_promote_and_pseudo_ads
        ,sum(shop_vsa_direct_gmv)                                                                                                                                        AS shop_vsa_direct_gmv
        ,NULL                                                                                                                                                            AS shop_vsa_sub_order_count
        ,NULL                                                                                                                                                            AS shop_vsa_sku_main_order_count
        ,sum(shop_psa_direct_gmv)                                                                                                                                        AS shop_psa_direct_gmv
        ,NULL                                                                                                                                                            AS shop_psa_sub_order_count
        ,NULL                                                                                                                                                            AS shop_psa_sku_main_order_count
        ,sum(shop_lsa_direct_gmv)                                                                                                                                        AS shop_lsa_direct_gmv
        ,NULL                                                                                                                                                            AS shop_lsa_sub_order_count
        ,NULL                                                                                                                                                            AS shop_lsa_sku_main_order_count
        ,NULL                                                                                                                                                            AS sub_order_count
        ,NULL                                                                                                                                                            AS sku_main_order_count
        ,count(if(g_pos_0_shop_ads_show_count_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                         AS g_pos_0_shop_ads_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_to_3_shop_ads_show_count_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                    AS g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_to_5_shop_ads_show_count_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                    AS g_pos_0_to_5_shop_ads_show_valid_pv_without_pseudo_ads
        ,sum(shop_vsa_pseudo_ads_bpm_dollar_cost)                                                                                                                        AS shop_vsa_pseudo_ads_bpm_dollar_cost
        ,sum(shop_vsa_pseudo_ads_bpm_dollar_grant_cost)                                                                                                                  AS shop_vsa_pseudo_ads_bpm_dollar_grant_cost
        ,sum(shop_psa_pseudo_ads_bpm_dollar_cost)                                                                                                                        AS shop_psa_pseudo_ads_bpm_dollar_cost
        ,sum(shop_psa_pseudo_ads_bpm_dollar_grant_cost)                                                                                                                  AS shop_psa_pseudo_ads_bpm_dollar_grant_cost
        ,sum(shop_lsa_pseudo_ads_bpm_dollar_cost)                                                                                                                        AS shop_lsa_pseudo_ads_bpm_dollar_cost
        ,sum(shop_lsa_pseudo_ads_bpm_dollar_grant_cost)                                                                                                                  AS shop_lsa_pseudo_ads_bpm_dollar_grant_cost
        --20240818
        ,sum(shop_vsa_pseudo_ads_show_count)                                                                                                                             AS shop_vsa_pseudo_ads_show_count
        ,sum(shop_psa_pseudo_ads_show_count)                                                                                                                             AS shop_psa_pseudo_ads_show_count
        ,sum(shop_lsa_pseudo_ads_show_count)                                                                                                                             AS shop_lsa_pseudo_ads_show_count
        ,count(if(shop_vsa_show_count - shop_vsa_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                   AS shop_vsa_show_valid_pv_without_pseudo_ads
        ,count(if(shop_psa_show_count - shop_psa_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                   AS shop_psa_show_valid_pv_without_pseudo_ads
        ,count(if(shop_lsa_show_count - shop_lsa_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                   AS shop_lsa_show_valid_pv_without_pseudo_ads
        ,sum(goods_collect_ad_show_num_without_pseudo_ads)                                                                                                               AS goods_collect_ad_show_num_without_pseudo_ads
        ,sum(double_goods_collect_ad_show_num_without_pseudo_ads)                                                                                                        AS double_goods_collect_ad_show_num_without_pseudo_ads
        ,sum(2_2_double_goods_collect_ad_show_num_without_pseudo_ads)                                                                                                    AS 2_2_double_goods_collect_ad_show_num_without_pseudo_ads
        ,count(if(goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                           AS goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(double_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                    AS double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                          AS 2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,sum(goods_collect_ad_bpm_dollar_cost_without_pseudo_ads)                                                                                                        AS goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
        ,sum(double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads)                                                                                                 AS double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
        ,sum(2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads)                                                                                             AS 2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
        ,sum(goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads)                                                                                                  AS goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
        ,sum(double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads)                                                                                           AS double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
        ,sum(2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads)                                                                                       AS 2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
        ,is_high_monetization_value
        -- 外流pv
        ,count(if(outer_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                       AS outer_show_valid_pv
        ,count(if(outer_show_count - outer_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                            AS outer_show_valid_pv_without_promote
        ,count(if(outer_show_count - outer_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                         AS outer_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_to_3_outer_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                          AS g_pos_0_to_3_outer_ad_show_valid_pv
        ,count(if(g_pos_0_to_3_outer_show_count - g_pos_0_to_3_outer_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                  AS g_pos_0_to_3_outer_ad_show_valid_pv_without_promote
        ,count(if(g_pos_0_to_3_outer_show_count - g_pos_0_to_3_outer_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                AS g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_outer_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                               AS g_pos_0_outer_ad_show_valid_pv
        ,count(if(g_pos_0_outer_show_count - g_pos_0_outer_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                            AS g_pos_0_outer_ad_show_valid_pv_without_promote
        -- 内流pv
        ,count(if(inner_show_count - inner_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                            AS inner_show_valid_pv_without_promote
        ,count(if(g_pos_0_to_3_inner_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                          AS g_pos_0_to_3_inner_ad_show_valid_pv
        ,count(if(g_pos_0_to_3_inner_show_count - g_pos_0_to_3_inner_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                  AS g_pos_0_to_3_inner_ad_show_valid_pv_without_promote
        --20250107 新增PAC相关指标（PV/Show Cnt）
        ,sum(goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                               AS goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(double_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                        AS double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                              AS 2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(all_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                           AS all_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(roi2_pseudo_all_goods_collect_ad_show_cnt)                                                                                                                  AS roi2_pseudo_all_goods_collect_ad_show_cnt
        ,sum(roi2_normal_all_goods_collect_ad_show_cnt)                                                                                                                  AS roi2_normal_all_goods_collect_ad_show_cnt
        ,sum(g_pos_0_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                       AS g_pos_0_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(g_pos_0_double_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                AS g_pos_0_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(g_pos_0_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                      AS g_pos_0_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(g_pos_0_all_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                   AS g_pos_0_all_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(g_pos_1_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                       AS g_pos_1_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(g_pos_1_double_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                AS g_pos_1_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(g_pos_1_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                      AS g_pos_1_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(g_pos_1_all_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                                   AS g_pos_1_all_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(double_and_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads)                                                                                   AS double_and_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,sum(2_and_2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads)                                                                                 AS 2_and_2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
        ,sum(2_and_2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads)                                                                                       AS 2_and_2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
        ,count(if(2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                          AS 2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(all_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                       AS all_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(roi2_pseudo_all_goods_collect_ad_show_cnt > 0 AND is_valid_request = 1, search_id, NULL))                                                              AS roi2_pseudo_all_goods_collect_ad_show_valid_pv
        ,count(if(roi2_normal_all_goods_collect_ad_show_cnt > 0 AND is_valid_request = 1, search_id, NULL))                                                              AS roi2_normal_all_goods_collect_ad_show_valid_pv
        ,count(if(g_pos_0_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                   AS g_pos_0_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_double_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                            AS g_pos_0_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                  AS g_pos_0_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_all_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                               AS g_pos_0_all_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_1_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                   AS g_pos_1_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_1_double_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                            AS g_pos_1_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_1_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                  AS g_pos_1_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_1_all_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                               AS g_pos_1_all_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,count(if(double_and_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                               AS double_and_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        -- 新增行业广告pv 及相应指标
        ,count(if(ole_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                                               AS ole_show_valid_pv_without_promote
        ,count(if(travel_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS travel_ent_show_valid_pv_without_promote
        ,count(if(lead_services_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                                     AS lead_services_show_valid_pv_without_promote
        ,count(if(app_gaming_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS app_gaming_show_valid_pv_without_promote
        ,count(if(travel_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                                            AS travel_show_valid_pv_without_promote
        ,count(if(ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                                               AS ent_show_valid_pv_without_promote
        ,count(if(lead_auto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                                         AS lead_auto_show_valid_pv_without_promote
        ,count(if(lead_unauto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                                       AS lead_unauto_show_valid_pv_without_promote
        ,count(if(shop_card_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                               AS shop_card_ads_show_valid_pv
        ,sum(ole_show_without_promote)                                                                                                                                   AS ole_show_without_promote
        ,sum(travel_ent_show_without_promote)                                                                                                                            AS travel_ent_show_without_promote
        ,sum(lead_services_show_without_promote)                                                                                                                         AS lead_services_show_without_promote
        ,sum(app_gaming_show_without_promote)                                                                                                                            AS app_gaming_show_without_promote
        ,sum(travel_show_without_promote)                                                                                                                                AS travel_show_without_promote
        ,sum(ent_show_without_promote)                                                                                                                                   AS ent_show_without_promote
        ,sum(lead_auto_show_without_promote)                                                                                                                             AS lead_auto_show_without_promote
        ,sum(lead_unauto_show_without_promote)                                                                                                                           AS lead_unauto_show_without_promote
        ,sum(shop_card_ads_show_count)                                                                                                                                   AS shop_card_ads_show_count
        ,sum(shop_card_ads_dollar_cost)                                                                                                                                  AS shop_card_ads_dollar_cost
        ,sum(shop_card_ads_dollar_grant_cost)                                                                                                                            AS shop_card_ads_dollar_grant_cost
        -- 20250505 新增行业convert及dollar_cost
        ,sum(ole_bpm_dollar_cost_without_promote)                                                                                                                        AS ole_bpm_dollar_cost_without_promote
        ,sum(travel_ent_bpm_dollar_cost_without_promote)                                                                                                                 AS travel_ent_bpm_dollar_cost_without_promote
        ,sum(lead_services_bpm_dollar_cost_without_promote)                                                                                                              AS lead_services_bpm_dollar_cost_without_promote
        ,sum(app_gaming_bpm_dollar_cost_without_promote)                                                                                                                 AS app_gaming_bpm_dollar_cost_without_promote
        ,sum(travel_bpm_dollar_cost_without_promote)                                                                                                                     AS travel_bpm_dollar_cost_without_promote
        ,sum(ent_bpm_dollar_cost_without_promote)                                                                                                                        AS ent_bpm_dollar_cost_without_promote
        ,sum(lead_auto_bpm_dollar_cost_without_promote)                                                                                                                  AS lead_auto_bpm_dollar_cost_without_promote
        ,sum(lead_unauto_bpm_dollar_cost_without_promote)                                                                                                                AS lead_unauto_bpm_dollar_cost_without_promote
        ,sum(ole_bpm_dollar_grant_cost_without_promote)                                                                                                                  AS ole_bpm_dollar_grant_cost_without_promote
        ,sum(travel_ent_bpm_dollar_grant_cost_without_promote)                                                                                                           AS travel_ent_bpm_dollar_grant_cost_without_promote
        ,sum(lead_services_bpm_dollar_grant_cost_without_promote)                                                                                                        AS lead_services_bpm_dollar_grant_cost_without_promote
        ,sum(app_gaming_bpm_dollar_grant_cost_without_promote)                                                                                                           AS app_gaming_bpm_dollar_grant_cost_without_promote
        ,sum(travel_bpm_dollar_grant_cost_without_promote)                                                                                                               AS travel_bpm_dollar_grant_cost_without_promote
        ,sum(ent_bpm_dollar_grant_cost_without_promote)                                                                                                                  AS ent_bpm_dollar_grant_cost_without_promote
        ,sum(lead_auto_bpm_dollar_grant_cost_without_promote)                                                                                                            AS lead_auto_bpm_dollar_grant_cost_without_promote
        ,sum(lead_unauto_bpm_dollar_grant_cost_without_promote)                                                                                                          AS lead_unauto_bpm_dollar_grant_cost_without_promote
        ,sum(ole_convert_count_without_promote)                                                                                                                          AS ole_convert_count_without_promote
        ,sum(travel_ent_convert_count_without_promote)                                                                                                                   AS travel_ent_convert_count_without_promote
        ,sum(lead_services_convert_count_without_promote)                                                                                                                AS lead_services_convert_count_without_promote
        ,sum(app_gaming_convert_count_without_promote)                                                                                                                   AS app_gaming_convert_count_without_promote
        ,sum(travel_convert_count_without_promote)                                                                                                                       AS travel_convert_count_without_promote
        ,sum(ent_convert_count_without_promote)                                                                                                                          AS ent_convert_count_without_promote
        ,sum(lead_auto_convert_count_without_promote)                                                                                                                    AS lead_auto_convert_count_without_promote
        ,sum(lead_unauto_convert_count_without_promote)                                                                                                                  AS lead_unauto_convert_count_without_promote
        -- 20250508 IAC（Image aggregated card ads）相关字段，参考文档：https://bytedance.larkoffice.com/wiki/NaW6wgxXniIWCIkIFkDcct9gnzq
        --IAC Show Count
        ,count(if(vsa_iac_format_17_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS vsa_iac_format_17_ad_show_pv
        ,count(if(psa_iac_format_17_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS psa_iac_format_17_ad_show_pv
        ,count(if(vsa_iac_format_18_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS vsa_iac_format_18_ad_show_pv
        ,count(if(psa_iac_format_18_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS psa_iac_format_18_ad_show_pv
        ,count(if(vsa_iac_format_19_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS vsa_iac_format_19_ad_show_pv
        ,count(if(psa_iac_format_19_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS psa_iac_format_19_ad_show_pv
        ,count(if(iac_format_17_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                            AS iac_format_17_ad_show_pv
        ,count(if(iac_format_18_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                            AS iac_format_18_ad_show_pv
        ,count(if(iac_format_19_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                            AS iac_format_19_ad_show_pv
        ,count(if(vsa_iac_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                  AS vsa_iac_ad_show_pv
        ,count(if(psa_iac_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                  AS psa_iac_ad_show_pv
        ,count(if(iac_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                      AS iac_ad_show_pv
        ,sum(vsa_iac_format_17_ad_show_count)                                                                                                                            AS vsa_iac_format_17_ad_show_count
        ,sum(psa_iac_format_17_ad_show_count)                                                                                                                            AS psa_iac_format_17_ad_show_count
        ,sum(vsa_iac_format_18_ad_show_count)                                                                                                                            AS vsa_iac_format_18_ad_show_count
        ,sum(psa_iac_format_18_ad_show_count)                                                                                                                            AS psa_iac_format_18_ad_show_count
        ,sum(vsa_iac_format_19_ad_show_count)                                                                                                                            AS vsa_iac_format_19_ad_show_count
        ,sum(psa_iac_format_19_ad_show_count)                                                                                                                            AS psa_iac_format_19_ad_show_count
        ,sum(iac_format_17_ad_show_count)                                                                                                                                AS iac_format_17_ad_show_count
        ,sum(iac_format_18_ad_show_count)                                                                                                                                AS iac_format_18_ad_show_count
        ,sum(iac_format_19_ad_show_count)                                                                                                                                AS iac_format_19_ad_show_count
        ,sum(vsa_iac_ad_show_count)                                                                                                                                      AS vsa_iac_ad_show_count
        ,sum(psa_iac_ad_show_count)                                                                                                                                      AS psa_iac_ad_show_count
        ,sum(iac_ad_show_count)                                                                                                                                          AS iac_ad_show_count
        ,sum(vsa_iac_format_17_ad_bpm_dollar_cost)                                                                                                                       AS vsa_iac_format_17_ad_bpm_dollar_cost
        ,sum(psa_iac_format_17_ad_bpm_dollar_cost)                                                                                                                       AS psa_iac_format_17_ad_bpm_dollar_cost
        ,sum(vsa_iac_format_18_ad_bpm_dollar_cost)                                                                                                                       AS vsa_iac_format_18_ad_bpm_dollar_cost
        ,sum(psa_iac_format_18_ad_bpm_dollar_cost)                                                                                                                       AS psa_iac_format_18_ad_bpm_dollar_cost
        ,sum(vsa_iac_format_19_ad_bpm_dollar_cost)                                                                                                                       AS vsa_iac_format_19_ad_bpm_dollar_cost
        ,sum(psa_iac_format_19_ad_bpm_dollar_cost)                                                                                                                       AS psa_iac_format_19_ad_bpm_dollar_cost
        ,sum(vsa_iac_format_17_ad_bpm_dollar_grant_cost)                                                                                                                 AS vsa_iac_format_17_ad_bpm_dollar_grant_cost
        ,sum(psa_iac_format_17_ad_bpm_dollar_grant_cost)                                                                                                                 AS psa_iac_format_17_ad_bpm_dollar_grant_cost
        ,sum(vsa_iac_format_18_ad_bpm_dollar_grant_cost)                                                                                                                 AS vsa_iac_format_18_ad_bpm_dollar_grant_cost
        ,sum(psa_iac_format_18_ad_bpm_dollar_grant_cost)                                                                                                                 AS psa_iac_format_18_ad_bpm_dollar_grant_cost
        ,sum(vsa_iac_format_19_ad_bpm_dollar_grant_cost)                                                                                                                 AS vsa_iac_format_19_ad_bpm_dollar_grant_cost
        ,sum(psa_iac_format_19_ad_bpm_dollar_grant_cost)                                                                                                                 AS psa_iac_format_19_ad_bpm_dollar_grant_cost
        ,NULL                                                                                                                                                            AS travel_intent
        ,NULL                                                                                                                                                            AS travel_tag
        ,NULL                                                                                                                                                            AS ent_intent
        ,NULL                                                                                                                                                            AS ent_tag
        ,NULL                                                                                                                                                            AS gaming_intent
        ,NULL                                                                                                                                                            AS gaming_tag
        ,NULL                                                                                                                                                            AS auto_intent
        ,NULL                                                                                                                                                            AS auto_tag
        ,NULL                                                                                                                                                            AS ole_intent
        ,NULL                                                                                                                                                            AS ole_tag
        ,is_experience_intent
        ,is_local_service_poi_strong_intent
        ,count(if(ole_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                                     AS ole_ads_show_valid_pv
        ,count(if(g_pos_0_ole_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                             AS g_pos_0_ole_ads_show_valid_pv
        ,count(if(g_pos_0_to_3_ole_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS g_pos_0_to_3_ole_ads_show_valid_pv
        ,count(if(g_pos_4_to_9_ole_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                        AS g_pos_4_to_9_ole_ads_show_valid_pv
        ,count(if(g_pos_10_plus_ole_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                       AS g_pos_10_plus_ole_ads_show_valid_pv
        ,count(if(ole_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                             AS ole_catalog_ads_show_valid_pv
        ,count(if(g_pos_0_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                     AS g_pos_0_ole_catalog_ads_show_valid_pv
        ,count(if(g_pos_0_to_3_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                AS g_pos_0_to_3_ole_catalog_ads_show_valid_pv
        ,count(if(g_pos_4_to_9_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                AS g_pos_4_to_9_ole_catalog_ads_show_valid_pv
        ,count(if(g_pos_10_plus_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                               AS g_pos_10_plus_ole_catalog_ads_show_valid_pv
        ,count(if(ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                         AS ole_non_catalog_ads_show_valid_pv
        ,count(if(g_pos_0_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                 AS g_pos_0_ole_non_catalog_ads_show_valid_pv
        ,count(if(g_pos_0_to_3_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                            AS g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
        ,count(if(g_pos_4_to_9_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                            AS g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
        ,count(if(g_pos_10_plus_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                           AS g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
        ,count(if(ole_video_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                               AS ole_video_ads_show_valid_pv
        ,count(if(g_pos_0_ole_video_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                       AS g_pos_0_ole_video_ads_show_valid_pv
        ,count(if(g_pos_0_to_3_ole_video_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                  AS g_pos_0_to_3_ole_video_ads_show_valid_pv
        ,count(if(g_pos_4_to_9_ole_video_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                  AS g_pos_4_to_9_ole_video_ads_show_valid_pv
        ,count(if(g_pos_10_plus_ole_video_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                 AS g_pos_10_plus_ole_video_ads_show_valid_pv
        ,count(if(ole_carousel_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                            AS ole_carousel_ads_show_valid_pv
        ,count(if(g_pos_0_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                    AS g_pos_0_ole_carousel_ads_show_valid_pv
        ,count(if(g_pos_0_to_3_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                               AS g_pos_0_to_3_ole_carousel_ads_show_valid_pv
        ,count(if(g_pos_4_to_9_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                               AS g_pos_4_to_9_ole_carousel_ads_show_valid_pv
        ,count(if(g_pos_10_plus_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                              AS g_pos_10_plus_ole_carousel_ads_show_valid_pv
        ,sum(ole_ads_show_count)                                                                                                                                         AS ole_ads_show_count
        ,sum(g_pos_0_ole_ads_show_count)                                                                                                                                 AS g_pos_0_ole_ads_show_count
        ,sum(g_pos_0_to_3_ole_ads_show_count)                                                                                                                            AS g_pos_0_to_3_ole_ads_show_count
        ,sum(g_pos_4_to_9_ole_ads_show_count)                                                                                                                            AS g_pos_4_to_9_ole_ads_show_count
        ,sum(g_pos_10_plus_ole_ads_show_count)                                                                                                                           AS g_pos_10_plus_ole_ads_show_count
        ,sum(ole_catalog_ads_show_count)                                                                                                                                 AS ole_catalog_ads_show_count
        ,sum(g_pos_0_ole_catalog_ads_show_count)                                                                                                                         AS g_pos_0_ole_catalog_ads_show_count
        ,sum(g_pos_0_to_3_ole_catalog_ads_show_count)                                                                                                                    AS g_pos_0_to_3_ole_catalog_ads_show_count
        ,sum(g_pos_4_to_9_ole_catalog_ads_show_count)                                                                                                                    AS g_pos_4_to_9_ole_catalog_ads_show_count
        ,sum(g_pos_10_plus_ole_catalog_ads_show_count)                                                                                                                   AS g_pos_10_plus_ole_catalog_ads_show_count
        ,sum(ole_non_catalog_ads_show_count)                                                                                                                             AS ole_non_catalog_ads_show_count
        ,sum(g_pos_0_ole_non_catalog_ads_show_count)                                                                                                                     AS g_pos_0_ole_non_catalog_ads_show_count
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_show_count)                                                                                                                AS g_pos_0_to_3_ole_non_catalog_ads_show_count
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_show_count)                                                                                                                AS g_pos_4_to_9_ole_non_catalog_ads_show_count
        ,sum(g_pos_10_plus_ole_non_catalog_ads_show_count)                                                                                                               AS g_pos_10_plus_ole_non_catalog_ads_show_count
        ,sum(ole_video_ads_show_count)                                                                                                                                   AS ole_video_ads_show_count
        ,sum(g_pos_0_ole_video_ads_show_count)                                                                                                                           AS g_pos_0_ole_video_ads_show_count
        ,sum(g_pos_0_to_3_ole_video_ads_show_count)                                                                                                                      AS g_pos_0_to_3_ole_video_ads_show_count
        ,sum(g_pos_4_to_9_ole_video_ads_show_count)                                                                                                                      AS g_pos_4_to_9_ole_video_ads_show_count
        ,sum(g_pos_10_plus_ole_video_ads_show_count)                                                                                                                     AS g_pos_10_plus_ole_video_ads_show_count
        ,sum(ole_carousel_ads_show_count)                                                                                                                                AS ole_carousel_ads_show_count
        ,sum(g_pos_0_ole_carousel_ads_show_count)                                                                                                                        AS g_pos_0_ole_carousel_ads_show_count
        ,sum(g_pos_0_to_3_ole_carousel_ads_show_count)                                                                                                                   AS g_pos_0_to_3_ole_carousel_ads_show_count
        ,sum(g_pos_4_to_9_ole_carousel_ads_show_count)                                                                                                                   AS g_pos_4_to_9_ole_carousel_ads_show_count
        ,sum(g_pos_10_plus_ole_carousel_ads_show_count)                                                                                                                  AS g_pos_10_plus_ole_carousel_ads_show_count
        ,sum(ole_ads_dollar_cost)                                                                                                                                        AS ole_ads_dollar_cost
        ,sum(g_pos_0_ole_ads_dollar_cost)                                                                                                                                AS g_pos_0_ole_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_ads_dollar_cost)                                                                                                                           AS g_pos_0_to_3_ole_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_ads_dollar_cost)                                                                                                                           AS g_pos_4_to_9_ole_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_ads_dollar_cost)                                                                                                                          AS g_pos_10_plus_ole_ads_dollar_cost
        ,sum(ole_catalog_ads_dollar_cost)                                                                                                                                AS ole_catalog_ads_dollar_cost
        ,sum(g_pos_0_ole_catalog_ads_dollar_cost)                                                                                                                        AS g_pos_0_ole_catalog_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_cost)                                                                                                                   AS g_pos_0_to_3_ole_catalog_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_cost)                                                                                                                   AS g_pos_4_to_9_ole_catalog_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_catalog_ads_dollar_cost)                                                                                                                  AS g_pos_10_plus_ole_catalog_ads_dollar_cost
        ,sum(ole_non_catalog_ads_dollar_cost)                                                                                                                            AS ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_0_ole_non_catalog_ads_dollar_cost)                                                                                                                    AS g_pos_0_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_cost)                                                                                                               AS g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_cost)                                                                                                               AS g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_cost)                                                                                                              AS g_pos_10_plus_ole_non_catalog_ads_dollar_cost
        ,sum(ole_video_ads_dollar_cost)                                                                                                                                  AS ole_video_ads_dollar_cost
        ,sum(g_pos_0_ole_video_ads_dollar_cost)                                                                                                                          AS g_pos_0_ole_video_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_video_ads_dollar_cost)                                                                                                                     AS g_pos_0_to_3_ole_video_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_video_ads_dollar_cost)                                                                                                                     AS g_pos_4_to_9_ole_video_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_video_ads_dollar_cost)                                                                                                                    AS g_pos_10_plus_ole_video_ads_dollar_cost
        ,sum(ole_carousel_ads_dollar_cost)                                                                                                                               AS ole_carousel_ads_dollar_cost
        ,sum(g_pos_0_ole_carousel_ads_dollar_cost)                                                                                                                       AS g_pos_0_ole_carousel_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_cost)                                                                                                                  AS g_pos_0_to_3_ole_carousel_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_cost)                                                                                                                  AS g_pos_4_to_9_ole_carousel_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_carousel_ads_dollar_cost)                                                                                                                 AS g_pos_10_plus_ole_carousel_ads_dollar_cost
        ,sum(ole_ads_dollar_revenue)                                                                                                                                     AS ole_ads_dollar_revenue
        ,sum(g_pos_0_ole_ads_dollar_revenue)                                                                                                                             AS g_pos_0_ole_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_ads_dollar_revenue)                                                                                                                        AS g_pos_0_to_3_ole_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_ads_dollar_revenue)                                                                                                                        AS g_pos_4_to_9_ole_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_ads_dollar_revenue)                                                                                                                       AS g_pos_10_plus_ole_ads_dollar_revenue
        ,sum(ole_catalog_ads_dollar_revenue)                                                                                                                             AS ole_catalog_ads_dollar_revenue
        ,sum(g_pos_0_ole_catalog_ads_dollar_revenue)                                                                                                                     AS g_pos_0_ole_catalog_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_revenue)                                                                                                                AS g_pos_0_to_3_ole_catalog_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_revenue)                                                                                                                AS g_pos_4_to_9_ole_catalog_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_catalog_ads_dollar_revenue)                                                                                                               AS g_pos_10_plus_ole_catalog_ads_dollar_revenue
        ,sum(ole_non_catalog_ads_dollar_revenue)                                                                                                                         AS ole_non_catalog_ads_dollar_revenue
        ,sum(g_pos_0_ole_non_catalog_ads_dollar_revenue)                                                                                                                 AS g_pos_0_ole_non_catalog_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue)                                                                                                            AS g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue)                                                                                                            AS g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_revenue)                                                                                                           AS g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
        ,sum(ole_video_ads_dollar_revenue)                                                                                                                               AS ole_video_ads_dollar_revenue
        ,sum(g_pos_0_ole_video_ads_dollar_revenue)                                                                                                                       AS g_pos_0_ole_video_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_video_ads_dollar_revenue)                                                                                                                  AS g_pos_0_to_3_ole_video_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_video_ads_dollar_revenue)                                                                                                                  AS g_pos_4_to_9_ole_video_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_video_ads_dollar_revenue)                                                                                                                 AS g_pos_10_plus_ole_video_ads_dollar_revenue
        ,sum(ole_carousel_ads_dollar_revenue)                                                                                                                            AS ole_carousel_ads_dollar_revenue
        ,sum(g_pos_0_ole_carousel_ads_dollar_revenue)                                                                                                                    AS g_pos_0_ole_carousel_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_revenue)                                                                                                               AS g_pos_0_to_3_ole_carousel_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_revenue)                                                                                                               AS g_pos_4_to_9_ole_carousel_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_carousel_ads_dollar_revenue)                                                                                                              AS g_pos_10_plus_ole_carousel_ads_dollar_revenue
        ,sum(agg_pos_0_pac_ads_show_cnt_without_pseudo_ads)                                                              as agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
        ,sum(agg_pos_1_pac_ads_show_cnt_without_pseudo_ads)                                                              as agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
        ,sum(agg_pos_2_pac_ads_show_cnt_without_pseudo_ads)                                                              as agg_pos_2_pac_ads_show_cnt_without_pseudo_ads
        ,sum(agg_pos_3_pac_ads_show_cnt_without_pseudo_ads)                                                              as agg_pos_3_pac_ads_show_cnt_without_pseudo_ads
        ,count(if(agg_pos_0_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null ))               as agg_pos_0_pac_ads_show_pv_without_pseudo_ads
        ,count(if(agg_pos_1_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null ))               as agg_pos_1_pac_ads_show_pv_without_pseudo_ads
        ,count(if(agg_pos_2_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null ))               as agg_pos_2_pac_ads_show_pv_without_pseudo_ads
        ,count(if(agg_pos_3_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null ))               as agg_pos_3_pac_ads_show_pv_without_pseudo_ads
        ,sum(format_5_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads)                                                     as format_5_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
        ,sum(format_5_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads)                                                     as format_5_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
        ,sum(format_12_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads)                                                    as format_12_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
        ,sum(format_12_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads)                                                    as format_12_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
        ,sum(format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads)                                                    as format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
        ,sum(format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads)                                                    as format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
        ,sum(format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads)                                                    as format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads
        ,sum(format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads)                                                    as format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads
        ,count(if(format_5_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))       as format_5_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
        ,count(if(format_5_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))       as format_5_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
        ,count(if(format_12_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))      as format_12_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
        ,count(if(format_12_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))      as format_12_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))      as format_13_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))      as format_13_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))      as format_13_agg_pos_2_pac_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))      as format_13_agg_pos_3_pac_ads_show_pv_without_pseudo_ads
        ,sum(format_5_agg_pos_0_pac_ads_gmv_without_pseudo_ads)                                                          as format_5_agg_pos_0_pac_ads_gmv_without_pseudo_ads
        ,sum(format_5_agg_pos_1_pac_ads_gmv_without_pseudo_ads)                                                          as format_5_agg_pos_1_pac_ads_gmv_without_pseudo_ads
        ,sum(format_12_agg_pos_0_pac_ads_gmv_without_pseudo_ads)                                                         as format_12_agg_pos_0_pac_ads_gmv_without_pseudo_ads
        ,sum(format_12_agg_pos_1_pac_ads_gmv_without_pseudo_ads)                                                         as format_12_agg_pos_1_pac_ads_gmv_without_pseudo_ads
        ,sum(format_13_agg_pos_0_pac_ads_gmv_without_pseudo_ads)                                                         as format_13_agg_pos_0_pac_ads_gmv_without_pseudo_ads
        ,sum(format_13_agg_pos_1_pac_ads_gmv_without_pseudo_ads)                                                         as format_13_agg_pos_1_pac_ads_gmv_without_pseudo_ads
        ,sum(format_13_agg_pos_2_pac_ads_gmv_without_pseudo_ads)                                                         as format_13_agg_pos_2_pac_ads_gmv_without_pseudo_ads
        ,sum(format_13_agg_pos_3_pac_ads_gmv_without_pseudo_ads)                                                         as format_13_agg_pos_3_pac_ads_gmv_without_pseudo_ads
        ,sum(vsa_pac_ads_show_cnt_without_pseudo_ads)                                                                    as vsa_pac_ads_show_cnt_without_pseudo_ads
        ,sum(psa_pac_ads_show_cnt_without_pseudo_ads)                                                                    as psa_pac_ads_show_cnt_without_pseudo_ads
        ,sum(lsa_pac_ads_show_cnt_without_pseudo_ads)                                                                    as lsa_pac_ads_show_cnt_without_pseudo_ads
        ,count(if(vsa_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))                      as vsa_pac_ads_show_pv_without_pseudo_ads
        ,count(if(psa_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))                      as psa_pac_ads_show_pv_without_pseudo_ads
        ,count(if(lsa_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))                      as lsa_pac_ads_show_pv_without_pseudo_ads
        ,sum(vsa_pac_ads_gmv_without_pseudo_ads)                                                                         as vsa_pac_ads_gmv_without_pseudo_ads
        ,sum(psa_pac_ads_gmv_without_pseudo_ads)                                                                         as psa_pac_ads_gmv_without_pseudo_ads
        ,sum(lsa_pac_ads_gmv_without_pseudo_ads)                                                                         as lsa_pac_ads_gmv_without_pseudo_ads
        ,sum(pac_ads_gmv_without_pseudo_ads)                                                                             as pac_ads_gmv_without_pseudo_ads
        ,count(if(format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads>0 and format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))    as format_13_agg_pos_0_and_1_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads>0 and format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))    as format_13_agg_pos_0_and_2_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads>0 and format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))    as format_13_agg_pos_0_and_3_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads>0 and format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))    as format_13_agg_pos_1_and_2_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads>0 and format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))    as format_13_agg_pos_1_and_3_ads_show_pv_without_pseudo_ads
        ,count(if(format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads>0 and format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads>0 and is_valid_request=1,search_id,null))    as format_13_agg_pos_2_and_3_ads_show_pv_without_pseudo_ads
        --新增区分内外流的指标
        ,count(if(g_pos_0_inner_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                               AS g_pos_0_inner_ad_show_valid_pv
        ,count(if( g_pos_0_to_3_outer_shop_ads_show_count> 0 AND is_valid_request = 1, search_id, NULL))                                                                 AS g_pos_0_to_3_outer_shop_ads_show_valid_pv
        ,count(if( g_pos_0_to_3_inner_shop_ads_show_count> 0 AND is_valid_request = 1, search_id, NULL))                                                                 AS g_pos_0_to_3_inner_shop_ads_show_valid_pv
        ,count(if( g_pos_0_outer_shop_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                     AS g_pos_0_outer_shop_ads_show_valid_pv
        ,count(if( g_pos_0_inner_shop_ads_show_count> 0 AND is_valid_request = 1, search_id, NULL))                                                                      AS g_pos_0_inner_shop_ads_show_valid_pv
        ,count(if(g_pos_0_outer_show_count - g_pos_0_outer_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                         AS g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_inner_show_count - g_pos_0_inner_pseudo_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                         AS g_pos_0_inner_ad_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_inner_show_count - g_pos_0_inner_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                            AS g_pos_0_inner_ad_show_valid_pv_without_promote
        ,count(if(g_pos_0_to_5_outer_shop_ads_show_count_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                              AS g_pos_0_to_5_outer_shop_ads_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_to_5_inner_shop_ads_show_count_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                              AS g_pos_0_to_5_inner_shop_ads_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_outer_shop_ads_show_count_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                   AS g_pos_0_outer_shop_ads_show_valid_pv_without_pseudo_ads
        ,count(if(g_pos_0_inner_shop_ads_show_count_without_pseudo_ads > 0 AND is_valid_request = 1, search_id, NULL))                                                   AS g_pos_0_inner_shop_ads_show_valid_pv_without_pseudo_ads


FROM    (
            SELECT   search_id
                    ,is_active_search
                    ,country_code
                    ,is_valid_request
                    ,app_code
                    ,label_level1
                    ,label_level2
                    ,label_level3
                    ,ecom_intent_cate
                    ,has_brand_intent
                    ,lvl1_cate_name
                    ,Null as lvl2_cate_name
                    ,Null as lvl3_cate_name
                    ,max(if(search_tab = 'inner_flow_video', outer_search_tab, search_tab))                                                                                                           AS search_tab
                    ,min(detection_uv)                                                                                                                                                                AS detection_uv
                    ,sum(dollar_cost)                                                                                                                                                                 AS dollar_cost
                    ,sum(bpm_dollar_cost)                                                                                                                                                             AS bpm_dollar_cost
                    ,sum(bpm_dollar_credit_cost)                                                                                                                                                      AS bpm_dollar_credit_cost
                    ,sum(bpm_dollar_grant_cost)                                                                                                                                                       AS bpm_dollar_grant_cost
                    ,sum(bpm_dollar_prepay_cost)                                                                                                                                                      AS bpm_dollar_prepay_cost
                    ,sum(bpm_dollar_rebate_cost)                                                                                                                                                      AS bpm_dollar_rebate_cost
                    ,sum(send_count)                                                                                                                                                                  AS send_count
                    ,sum(show_count)                                                                                                                                                                  AS show_count
                    ,sum(click_count)                                                                                                                                                                 AS click_count
                    ,sum(convert_count)                                                                                                                                                               AS convert_count
                    ,sum(ads_direct_gmv)                                                                                                                                                              AS ads_direct_gmv
                    ,sum(ads_gmv)                                                                                                                                                                     AS ads_gmv
                    ,sum(if(search_tab = 'inner_flow_video', dollar_cost, 0))                                                                                                                         AS inner_dollar_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_cost, 0))                                                                                                                     AS inner_bpm_dollar_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_credit_cost, 0))                                                                                                              AS inner_bpm_dollar_credit_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_grant_cost, 0))                                                                                                               AS inner_bpm_dollar_grant_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_prepay_cost, 0))                                                                                                              AS inner_bpm_dollar_prepay_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_rebate_cost, 0))                                                                                                              AS inner_bpm_dollar_rebate_cost
                    ,sum(if(search_tab = 'inner_flow_video', send_count, 0))                                                                                                                          AS inner_send_count
                    ,sum(if(search_tab = 'inner_flow_video', show_count, 0))                                                                                                                          AS inner_show_count
                    ,sum(if(search_tab = 'inner_flow_video', click_count, 0))                                                                                                                         AS inner_click_count
                    ,sum(if(search_tab = 'inner_flow_video', convert_count, 0))                                                                                                                       AS inner_convert_count
                    ,sum(if(search_tab = 'inner_flow_video', ads_direct_gmv, 0))                                                                                                                      AS inner_ads_direct_gmv
                    ,sum(if(search_tab = 'inner_flow_video', ads_gmv, 0))                                                                                                                             AS inner_ads_gmv
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', bpm_dollar_cost, 0))                                                                                                         AS shop_vsa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA', bpm_dollar_cost, 0))                                                                                                                AS shop_psa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', bpm_dollar_cost, 0))                                                                                                         AS shop_lsa_bpm_dollar_cost
                    ,sum(if(product_level3 = 'Shop Monetization', bpm_dollar_cost, 0))                                                                                                                AS shop_ads_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', bpm_dollar_grant_cost, 0))                                                                                                   AS shop_vsa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA', bpm_dollar_grant_cost, 0))                                                                                                          AS shop_psa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', bpm_dollar_grant_cost, 0))                                                                                                   AS shop_lsa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', send_count, 0))                                                                                                              AS shop_vsa_send_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', send_count, 0))                                                                                                                     AS shop_psa_send_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', send_count, 0))                                                                                                              AS shop_lsa_send_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', show_count, 0))                                                                                                              AS shop_vsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', show_count, 0))                                                                                                                     AS shop_psa_show_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', show_count, 0))                                                                                                              AS shop_lsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', click_count, 0))                                                                                                             AS shop_vsa_click_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', click_count, 0))                                                                                                                    AS shop_psa_click_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', click_count, 0))                                                                                                             AS shop_lsa_click_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', convert_count, 0))                                                                                                           AS shop_vsa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', convert_count, 0))                                                                                                                  AS shop_psa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', convert_count, 0))                                                                                                           AS shop_lsa_convert_count
                    ,sum(if(g_pos = 0, send_count, 0))                                                                                                                                                AS g_pos_0_send_count
                    ,sum(if(g_pos = 0, show_count, 0))                                                                                                                                                AS g_pos_0_show_count
                    ,sum(if(g_pos = 0, click_count, 0))                                                                                                                                               AS g_pos_0_click_count
                    ,sum(if(g_pos = 0, convert_count, 0))                                                                                                                                             AS g_pos_0_convert_count
                    ,sum(if(g_pos = 0, bpm_dollar_cost, 0))                                                                                                                                           AS g_pos_0_bpm_dollar_cost
                    ,sum(if(g_pos = 0, bpm_dollar_grant_cost, 0))                                                                                                                                     AS g_pos_0_bpm_dollar_grant_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, send_count, 0))                                                                                                                                AS g_pos_0_to_3_send_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                                                                AS g_pos_0_to_3_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, click_count, 0))                                                                                                                               AS g_pos_0_to_3_click_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, convert_count, 0))                                                                                                                             AS g_pos_0_to_3_convert_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, bpm_dollar_cost, 0))                                                                                                                           AS g_pos_0_to_3_bpm_dollar_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, bpm_dollar_grant_cost, 0))                                                                                                                     AS g_pos_0_to_3_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos = 0, bpm_dollar_cost, 0))                                                                                           AS g_pos_0_shop_vsa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos = 0, bpm_dollar_cost, 0))                                                                                                  AS g_pos_0_shop_psa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos = 0, bpm_dollar_cost, 0))                                                                                           AS g_pos_0_shop_lsa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos = 0, bpm_dollar_grant_cost, 0))                                                                                     AS g_pos_0_shop_vsa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos = 0, bpm_dollar_grant_cost, 0))                                                                                            AS g_pos_0_shop_psa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos = 0, bpm_dollar_grant_cost, 0))                                                                                     AS g_pos_0_shop_lsa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos = 0, send_count, 0))                                                                                                AS g_pos_0_shop_vsa_send_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos = 0, send_count, 0))                                                                                                       AS g_pos_0_shop_psa_send_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos = 0, send_count, 0))                                                                                                AS g_pos_0_shop_lsa_send_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos = 0, show_count, 0))                                                                                                AS g_pos_0_shop_vsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos = 0, show_count, 0))                                                                                                       AS g_pos_0_shop_psa_show_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos = 0, show_count, 0))                                                                                                AS g_pos_0_shop_lsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos = 0, click_count, 0))                                                                                               AS g_pos_0_shop_vsa_click_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos = 0, click_count, 0))                                                                                                      AS g_pos_0_shop_psa_click_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos = 0, click_count, 0))                                                                                               AS g_pos_0_shop_lsa_click_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos = 0, convert_count, 0))                                                                                             AS g_pos_0_shop_vsa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos = 0, convert_count, 0))                                                                                                    AS g_pos_0_shop_psa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos = 0, convert_count, 0))                                                                                             AS g_pos_0_shop_lsa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos >= 0 AND g_pos <= 3, bpm_dollar_cost, 0))                                                                           AS g_pos_0_to_3_shop_vsa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos >= 0 AND g_pos <= 3, bpm_dollar_cost, 0))                                                                                  AS g_pos_0_to_3_shop_psa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos >= 0 AND g_pos <= 3, bpm_dollar_cost, 0))                                                                           AS g_pos_0_to_3_shop_lsa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos >= 0 AND g_pos <= 3, bpm_dollar_grant_cost, 0))                                                                     AS g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos >= 0 AND g_pos <= 3, bpm_dollar_grant_cost, 0))                                                                            AS g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos >= 0 AND g_pos <= 3, bpm_dollar_grant_cost, 0))                                                                     AS g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos >= 0 AND g_pos <= 3, send_count, 0))                                                                                AS g_pos_0_to_3_shop_vsa_send_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos >= 0 AND g_pos <= 3, send_count, 0))                                                                                       AS g_pos_0_to_3_shop_psa_send_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos >= 0 AND g_pos <= 3, send_count, 0))                                                                                AS g_pos_0_to_3_shop_lsa_send_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                AS g_pos_0_to_3_shop_vsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                       AS g_pos_0_to_3_shop_psa_show_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                AS g_pos_0_to_3_shop_lsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos >= 0 AND g_pos <= 3, click_count, 0))                                                                               AS g_pos_0_to_3_shop_vsa_click_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos >= 0 AND g_pos <= 3, click_count, 0))                                                                                      AS g_pos_0_to_3_shop_psa_click_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos >= 0 AND g_pos <= 3, click_count, 0))                                                                               AS g_pos_0_to_3_shop_lsa_click_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos >= 0 AND g_pos <= 3, convert_count, 0))                                                                             AS g_pos_0_to_3_shop_vsa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos >= 0 AND g_pos <= 3, convert_count, 0))                                                                                    AS g_pos_0_to_3_shop_psa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos >= 0 AND g_pos <= 3, convert_count, 0))                                                                             AS g_pos_0_to_3_shop_lsa_convert_count
                    ,sum(if(product_level3 = 'App Ads & Gaming', bpm_dollar_cost, 0))                                                                                                                 AS app_ads_bpm_dollar_cost
                    ,sum(if(product_level3 = 'App Ads & Gaming', bpm_dollar_grant_cost, 0))                                                                                                           AS app_ads_bpm_dollar_grant_cost
                    ,sum(if(product_level3 = 'App Ads & Gaming', send_count, 0))                                                                                                                      AS app_ads_send_count
                    ,sum(if(product_level3 = 'App Ads & Gaming', show_count, 0))                                                                                                                      AS app_ads_show_count
                    ,sum(if(product_level3 = 'App Ads & Gaming', click_count, 0))                                                                                                                     AS app_ads_click_count
                    ,sum(if(product_level3 = 'App Ads & Gaming', convert_count, 0))                                                                                                                   AS app_ads_convert_count
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', bpm_dollar_cost, 0))                                                                                                   AS web_ads_bpm_dollar_cost
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', bpm_dollar_grant_cost, 0))                                                                                             AS web_ads_bpm_dollar_grant_cost
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', send_count, 0))                                                                                                        AS web_ads_send_count
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', show_count, 0))                                                                                                        AS web_ads_show_count
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', click_count, 0))                                                                                                       AS web_ads_click_count
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', convert_count, 0))                                                                                                     AS web_ads_convert_count
                    ,sum(if(product_level3 = 'Lead Ads', bpm_dollar_cost, 0))                                                                                                                         AS lead_ads_bpm_dollar_cost
                    ,sum(if(product_level3 = 'Lead Ads', bpm_dollar_grant_cost, 0))                                                                                                                   AS lead_ads_bpm_dollar_grant_cost
                    ,sum(if(product_level3 = 'Lead Ads', send_count, 0))                                                                                                                              AS lead_ads_send_count
                    ,sum(if(product_level3 = 'Lead Ads', show_count, 0))                                                                                                                              AS lead_ads_show_count
                    ,sum(if(product_level3 = 'Lead Ads', click_count, 0))                                                                                                                             AS lead_ads_click_count
                    ,sum(if(product_level3 = 'Lead Ads', convert_count, 0))                                                                                                                           AS lead_ads_convert_count
                    ,sum(if(roi2_ad_type = 2, show_count, 0))                                                                                                                                         AS pseudo_ads_show_count
                    ,sum(if(roi2_ad_type = 2, click_count, 0))                                                                                                                                        AS pseudo_ads_click_count
                    ,sum(if(roi2_ad_type = 2, convert_count, 0))                                                                                                                                      AS pseudo_ads_convert_count
                    ,sum(if(roi2_ad_type = 2, bpm_dollar_cost, 0))                                                                                                                                    AS pseudo_ads_bpm_dollar_cost
                    ,sum(if(roi2_ad_type = 2, bpm_dollar_grant_cost, 0))                                                                                                                              AS pseudo_ads_bpm_dollar_grant_cost
                    ,sum(if(no_roi2_send = 1, show_count, 0))                                                                                                                                         AS pseudo_ads_show_count_no_lift1
                    ,sum(if(no_roi2_send = 1, click_count, 0))                                                                                                                                        AS pseudo_ads_click_count_no_lift1
                    ,sum(if(no_roi2_send = 1, convert_count, 0))                                                                                                                                      AS pseudo_ads_convert_count_no_lift1
                    ,sum(if(no_roi2_send = 1, bpm_dollar_cost, 0))                                                                                                                                    AS pseudo_ads_bpm_dollar_cost_no_lift1
                    ,sum(if(no_roi2_send = 1, bpm_dollar_grant_cost, 0))                                                                                                                              AS pseudo_ads_bpm_dollar_grant_cost_no_lift1
                    ,sum(if(g_pos = 0 AND roi2_ad_type = 2, show_count, 0))                                                                                                                           AS g_pos_0_pseudo_ads_show_count
                    ,sum(if(g_pos = 0 AND roi2_ad_type = 2, click_count, 0))                                                                                                                          AS g_pos_0_pseudo_ads_click_count
                    ,sum(if(g_pos = 0 AND roi2_ad_type = 2, convert_count, 0))                                                                                                                        AS g_pos_0_pseudo_ads_convert_count
                    ,sum(if(g_pos = 0 AND roi2_ad_type = 2, bpm_dollar_cost, 0))                                                                                                                      AS g_pos_0_pseudo_ads_bpm_dollar_cost
                    ,sum(if(g_pos = 0 AND roi2_ad_type = 2, bpm_dollar_grant_cost, 0))                                                                                                                AS g_pos_0_pseudo_ads_bpm_dollar_grant_cost
                    ,sum(if(g_pos = 0 AND no_roi2_send = 1, show_count, 0))                                                                                                                           AS g_pos_0_pseudo_ads_show_count_no_lift1
                    ,sum(if(g_pos = 0 AND no_roi2_send = 1, click_count, 0))                                                                                                                          AS g_pos_0_pseudo_ads_click_count_no_lift1
                    ,sum(if(g_pos = 0 AND no_roi2_send = 1, convert_count, 0))                                                                                                                        AS g_pos_0_pseudo_ads_convert_count_no_lift1
                    ,sum(if(g_pos = 0 AND no_roi2_send = 1, bpm_dollar_cost, 0))                                                                                                                      AS g_pos_0_pseudo_ads_bpm_dollar_cost_no_lift1
                    ,sum(if(g_pos = 0 AND no_roi2_send = 1, bpm_dollar_grant_cost, 0))                                                                                                                AS g_pos_0_pseudo_ads_bpm_dollar_grant_cost_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND roi2_ad_type = 2, show_count, 0))                                                                                                           AS g_pos_0_to_3_pseudo_ads_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND roi2_ad_type = 2, click_count, 0))                                                                                                          AS g_pos_0_to_3_pseudo_ads_click_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND roi2_ad_type = 2, convert_count, 0))                                                                                                        AS g_pos_0_to_3_pseudo_ads_convert_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND roi2_ad_type = 2, bpm_dollar_cost, 0))                                                                                                      AS g_pos_0_to_3_pseudo_ads_bpm_dollar_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND roi2_ad_type = 2, bpm_dollar_grant_cost, 0))                                                                                                AS g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND no_roi2_send = 1, show_count, 0))                                                                                                           AS g_pos_0_to_3_pseudo_ads_show_count_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND no_roi2_send = 1, click_count, 0))                                                                                                          AS g_pos_0_to_3_pseudo_ads_click_count_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND no_roi2_send = 1, convert_count, 0))                                                                                                        AS g_pos_0_to_3_pseudo_ads_convert_count_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND no_roi2_send = 1, bpm_dollar_cost, 0))                                                                                                      AS g_pos_0_to_3_pseudo_ads_bpm_dollar_cost_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND no_roi2_send = 1, bpm_dollar_grant_cost, 0))                                                                                                AS g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, send_count, 0))                                                                                                                                AS g_pos_0_to_5_ad_send_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, show_count, 0))                                                                                                                                AS g_pos_0_to_5_ad_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, click_count, 0))                                                                                                                               AS g_pos_0_to_5_ad_click_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, convert_count, 0))                                                                                                                             AS g_pos_0_to_5_ad_convert_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, bpm_dollar_cost, 0))                                                                                                                           AS g_pos_0_to_5_bpm_dollar_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, bpm_dollar_grant_cost, 0))                                                                                                                     AS g_pos_0_to_5_bpm_dollar_grant_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND roi2_ad_type = 2, show_count, 0))                                                                                                           AS g_pos_0_to_5_pseudo_ads_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND roi2_ad_type = 2, click_count, 0))                                                                                                          AS g_pos_0_to_5_pseudo_ads_click_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND roi2_ad_type = 2, convert_count, 0))                                                                                                        AS g_pos_0_to_5_pseudo_ads_convert_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND roi2_ad_type = 2, bpm_dollar_cost, 0))                                                                                                      AS g_pos_0_to_5_pseudo_ads_bpm_dollar_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND roi2_ad_type = 2, bpm_dollar_grant_cost, 0))                                                                                                AS g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND no_roi2_send = 1, show_count, 0))                                                                                                           AS g_pos_0_to_5_pseudo_ads_show_count_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND no_roi2_send = 1, click_count, 0))                                                                                                          AS g_pos_0_to_5_pseudo_ads_click_count_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND no_roi2_send = 1, convert_count, 0))                                                                                                        AS g_pos_0_to_5_pseudo_ads_convert_count_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND no_roi2_send = 1, bpm_dollar_cost, 0))                                                                                                      AS g_pos_0_to_5_pseudo_ads_bpm_dollar_cost_no_lift1
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND no_roi2_send = 1, bpm_dollar_grant_cost, 0))                                                                                                AS g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost_no_lift1
                    --内广
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), send_count, 0))                                                                                                                   AS promote_send_count
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                                                                                   AS promote_show_count
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), click_count, 0))                                                                                                                  AS promote_click_count
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), convert_count, 0))                                                                                                                AS promote_convert_count
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), bpm_dollar_cost, 0))                                                                                                              AS promote_bpm_dollar_cost
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), bpm_dollar_grant_cost, 0))                                                                                                        AS promote_bpm_dollar_grant_cost
                    --gmv/订单
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', ads_direct_gmv, 0))                                                                                                          AS shop_vsa_direct_gmv
                    -- ,sum(if(shop_monetization_ads_format = 'VSA (shop)', sub_order_count, 0))                                     as shop_vsa_sub_order_count
                    -- ,sum(if(shop_monetization_ads_format = 'VSA (shop)', sku_main_order_count, 0))                                 as shop_vsa_sku_main_order_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', ads_direct_gmv, 0))                                                                                                                 AS shop_psa_direct_gmv
                    -- ,sum(if(shop_monetization_ads_format = 'VSA (shop)', sub_order_count, 0))                                     as shop_vsa_sub_order_count
                    -- ,sum(if(shop_monetization_ads_format = 'VSA (shop)', sku_main_order_count, 0))                                 as shop_vsa_sku_main_order_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', ads_direct_gmv, 0))                                                                                                          AS shop_lsa_direct_gmv
                    -- ,sum(if(shop_monetization_ads_format = 'VSA (shop)', sub_order_count, 0))                                     as shop_vsa_sub_order_count
                    -- ,sum(if(shop_monetization_ads_format = 'VSA (shop)', sku_main_order_count, 0))                                 as shop_vsa_sku_main_order_count
                    -- ,sum(sub_order_count)                                                                                          as sub_order_count
                    -- ,sum(sku_main_order_count)                                                                                     as sku_main_order_count
                    ,sum(if(g_pos = 0 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                       AS g_pos_0_shop_ads_show_count_without_pseudo_ads
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                       AS g_pos_0_to_3_shop_ads_show_count_without_pseudo_ads
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                       AS g_pos_0_to_5_shop_ads_show_count_without_pseudo_ads
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND roi2_ad_type = 2, bpm_dollar_cost, 0))                                                                                    AS shop_vsa_pseudo_ads_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND roi2_ad_type = 2, bpm_dollar_grant_cost, 0))                                                                              AS shop_vsa_pseudo_ads_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND roi2_ad_type = 2, bpm_dollar_cost, 0))                                                                                           AS shop_psa_pseudo_ads_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND roi2_ad_type = 2, bpm_dollar_grant_cost, 0))                                                                                     AS shop_psa_pseudo_ads_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND roi2_ad_type = 2, bpm_dollar_cost, 0))                                                                                    AS shop_lsa_pseudo_ads_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND roi2_ad_type = 2, bpm_dollar_grant_cost, 0))                                                                              AS shop_lsa_pseudo_ads_bpm_dollar_grant_cost
                    --20240821
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND roi2_ad_type = 2, show_count, 0))                                                                                         AS shop_vsa_pseudo_ads_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND roi2_ad_type = 2, show_count, 0))                                                                                                AS shop_psa_pseudo_ads_show_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND roi2_ad_type = 2, show_count, 0))                                                                                         AS shop_lsa_pseudo_ads_show_count
                    ,count(DISTINCT if(search_format_type = 5 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL) AND show_count > 0, creative_id, NULL))                                                 AS goods_collect_ad_show_num_without_pseudo_ads
                    ,count(DISTINCT if(search_format_type = 12 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL) AND show_count > 0, creative_id, NULL))                                                AS double_goods_collect_ad_show_num_without_pseudo_ads
                    ,count(DISTINCT if(search_format_type = 13 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL) AND show_count > 0, creative_id, NULL))                                                AS 2_2_double_goods_collect_ad_show_num_without_pseudo_ads
                    ,sum(if(search_format_type = 5 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), bpm_dollar_cost, 0))                                                                              AS goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
                    ,sum(if(search_format_type = 12 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), bpm_dollar_cost, 0))                                                                             AS double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
                    ,sum(if(search_format_type = 13 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), bpm_dollar_cost, 0))                                                                             AS 2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
                    ,sum(if(search_format_type = 5 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), bpm_dollar_grant_cost, 0))                                                                        AS goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
                    ,sum(if(search_format_type = 12 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), bpm_dollar_grant_cost, 0))                                                                       AS double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
                    ,sum(if(search_format_type = 13 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), bpm_dollar_grant_cost, 0))                                                                       AS 2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
                    ,null                                                                                                                                                                             AS is_high_monetization_value
                    ---外流指标
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general'), show_count, 0))                                                                                                    AS outer_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                         AS outer_promote_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                      AS g_pos_0_to_3_outer_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND g_pos >= 0 AND g_pos <= 3 AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                           AS g_pos_0_to_3_outer_promote_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND g_pos = 0, show_count, 0))                                                                                      AS g_pos_0_outer_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND g_pos = 0 AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                           AS g_pos_0_outer_promote_show_count
                    --内流指标
                    ,sum(if(search_tab = 'inner_flow_video' AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                                               AS inner_promote_show_count
                    ,sum(if(search_tab = 'inner_flow_video' AND g_pos = 0, show_count, 0))                                                                                                            AS g_pos_0_inner_show_count
                    ,sum(if(search_tab = 'inner_flow_video' AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                            AS g_pos_0_to_3_inner_show_count
                    ,sum(if(search_tab = 'inner_flow_video' AND g_pos >= 0 AND g_pos <= 3 AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                 AS g_pos_0_to_3_inner_promote_show_count
                    ,sum(if(search_tab = 'inner_flow_video'  AND g_pos = 0 AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                                AS g_pos_0_inner_promote_show_count

                    --20250107 新增PAC相关指标
                    ,sum(if(search_format_type = 5 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                                   AS goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(search_format_type = 12 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                                  AS double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(search_format_type = 13 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                                  AS 2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(search_format_type IN (5, 12, 13) AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                        AS all_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(search_format_type IN (5, 12, 13) AND coalesce(roi2_ad_type, 0) = 2, show_count, 0))                                                                                      AS roi2_pseudo_all_goods_collect_ad_show_cnt
                    ,sum(if(search_format_type IN (5, 12, 13) AND coalesce(roi2_ad_type, 0) = 1, show_count, 0))                                                                                      AS roi2_normal_all_goods_collect_ad_show_cnt
                    ,sum(if(g_pos = 0 AND search_format_type = 5 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                     AS g_pos_0_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(g_pos = 0 AND search_format_type = 12 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                    AS g_pos_0_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(g_pos = 0 AND search_format_type = 13 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                    AS g_pos_0_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(g_pos = 0 AND search_format_type IN (5, 12, 13) AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                          AS g_pos_0_all_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(g_pos = 1 AND search_format_type = 5 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                     AS g_pos_1_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(g_pos = 1 AND search_format_type = 12 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                    AS g_pos_1_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(g_pos = 1 AND search_format_type = 13 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                    AS g_pos_1_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(g_pos = 1 AND search_format_type IN (5, 12, 13) AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                          AS g_pos_1_all_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,sum(if(search_format_type IN (12, 13) AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                                           AS double_and_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    --下述指标主要是重命名，对齐用户侧指标的命名（用户侧：2.0和2.2行的PAC卡合并；广告侧：search_format_type=13）
                    ,sum(if(search_format_type = 13 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), bpm_dollar_grant_cost, 0))                                                                       AS 2_and_2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
                    ,sum(if(search_format_type = 13 AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), bpm_dollar_cost, 0))                                                                             AS 2_and_2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
                    -- 20250305 新增行业pv 及店铺卡show
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop', show_count, 0))                                                                 AS ole_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment', show_count, 0))                                                    AS travel_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services', show_count, 0))                                                           AS lead_services_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming', show_count, 0))                                                              AS app_gaming_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND l2_vertical_tag = 'Travel', show_count, 0))                     AS travel_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND l2_vertical_tag = 'Entertainment & Media', show_count, 0))      AS ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND l2_vertical_tag = 'Auto', show_count, 0))                              AS lead_auto_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND l2_vertical_tag <> 'Auto', show_count, 0))                             AS lead_unauto_show_without_promote
                    ,sum(shop_card_ads_show_count)                                                                                                                                                    AS shop_card_ads_show_count
                    ,sum(shop_card_ads_dollar_cost)                                                                                                                                                   AS shop_card_ads_dollar_cost
                    ,sum(shop_card_ads_dollar_grant_cost)                                                                                                                                             AS shop_card_ads_dollar_grant_cost
                    -- 20250505 新增行业convert及dollar_cost
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop', bpm_dollar_cost, 0))                                                            AS ole_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment', bpm_dollar_cost, 0))                                               AS travel_ent_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services', bpm_dollar_cost, 0))                                                      AS lead_services_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming', bpm_dollar_cost, 0))                                                         AS app_gaming_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND l2_vertical_tag = 'Travel', bpm_dollar_cost, 0))                AS travel_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND l2_vertical_tag = 'Entertainment & Media', bpm_dollar_cost, 0)) AS ent_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND l2_vertical_tag = 'Auto', bpm_dollar_cost, 0))                         AS lead_auto_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND l2_vertical_tag <> 'Auto', bpm_dollar_cost, 0))                        AS lead_unauto_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop', bpm_dollar_grant_cost, 0))                                                      AS ole_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment', bpm_dollar_grant_cost, 0))                                         AS travel_ent_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services', bpm_dollar_grant_cost, 0))                                                AS lead_services_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming', bpm_dollar_grant_cost, 0))                                                   AS app_gaming_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND l2_vertical_tag = 'Travel', bpm_dollar_grant_cost, 0))          AS travel_bpm_dollar_grant_cost_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND l2_vertical_tag = 'Entertainment & Media'
                             ,bpm_dollar_grant_cost
                             ,0
                         )
                     )                                                                                                                                                                                AS ent_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND l2_vertical_tag = 'Auto', bpm_dollar_grant_cost, 0))                   AS lead_auto_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND l2_vertical_tag <> 'Auto', bpm_dollar_grant_cost, 0))                  AS lead_unauto_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop', convert_count, 0))                                                              AS ole_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment', convert_count, 0))                                                 AS travel_ent_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services', convert_count, 0))                                                        AS lead_services_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming', convert_count, 0))                                                           AS app_gaming_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND l2_vertical_tag = 'Travel', convert_count, 0))                  AS travel_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND l2_vertical_tag = 'Entertainment & Media', convert_count, 0))   AS ent_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND l2_vertical_tag = 'Auto', convert_count, 0))                           AS lead_auto_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND l2_vertical_tag <> 'Auto', convert_count, 0))                          AS lead_unauto_convert_count_without_promote
                    -- 20250508 IAC（Image aggregated card ads）相关字段，参考文档：https://bytedance.larkoffice.com/wiki/NaW6wgxXniIWCIkIFkDcct9gnzq
                    --IAC Show Count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 17, show_count, 0))                                                                                  AS vsa_iac_format_17_ad_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 17, show_count, 0))                                                                                         AS psa_iac_format_17_ad_show_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 18, show_count, 0))                                                                                  AS vsa_iac_format_18_ad_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 18, show_count, 0))                                                                                         AS psa_iac_format_18_ad_show_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 19, show_count, 0))                                                                                  AS vsa_iac_format_19_ad_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 19, show_count, 0))                                                                                         AS psa_iac_format_19_ad_show_count
                    ,sum(if(search_format_type = 17, show_count, 0))                                                                                                                                  AS iac_format_17_ad_show_count
                    ,sum(if(search_format_type = 18, show_count, 0))                                                                                                                                  AS iac_format_18_ad_show_count
                    ,sum(if(search_format_type = 19, show_count, 0))                                                                                                                                  AS iac_format_19_ad_show_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type IN (17, 18, 19), show_count, 0))                                                                       AS vsa_iac_ad_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type IN (17, 18, 19), show_count, 0))                                                                              AS psa_iac_ad_show_count
                    ,sum(if(search_format_type IN (17, 18, 19), show_count, 0))                                                                                                                       AS iac_ad_show_count
                    --IAC Dollar Cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 17, bpm_dollar_cost, 0))                                                                             AS vsa_iac_format_17_ad_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 17, bpm_dollar_cost, 0))                                                                                    AS psa_iac_format_17_ad_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 18, bpm_dollar_cost, 0))                                                                             AS vsa_iac_format_18_ad_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 18, bpm_dollar_cost, 0))                                                                                    AS psa_iac_format_18_ad_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 19, bpm_dollar_cost, 0))                                                                             AS vsa_iac_format_19_ad_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 19, bpm_dollar_cost, 0))                                                                                    AS psa_iac_format_19_ad_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 17, bpm_dollar_grant_cost, 0))                                                                       AS vsa_iac_format_17_ad_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 17, bpm_dollar_grant_cost, 0))                                                                              AS psa_iac_format_17_ad_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 18, bpm_dollar_grant_cost, 0))                                                                       AS vsa_iac_format_18_ad_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 18, bpm_dollar_grant_cost, 0))                                                                              AS psa_iac_format_18_ad_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND search_format_type = 19, bpm_dollar_grant_cost, 0))                                                                       AS vsa_iac_format_19_ad_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND search_format_type = 19, bpm_dollar_grant_cost, 0))                                                                              AS psa_iac_format_19_ad_bpm_dollar_grant_cost
                    -- 经验决策 和生服意图
                    ,is_experience_intent
                    ,is_local_service_poi_strong_intent
                    --20251106 新增OLE指标
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop'), show_count, 0))                                                                                                             AS ole_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0, show_count, 0))                                                                                               AS g_pos_0_ole_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                               AS g_pos_0_to_3_ole_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9, show_count, 0))                                                                               AS g_pos_4_to_9_ole_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10, show_count, 0))                                                                                             AS g_pos_10_plus_ole_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND is_enable_catalog = 1, show_count, 0))                                                                                   AS ole_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND is_enable_catalog = 1, show_count, 0))                                                                     AS g_pos_0_ole_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND is_enable_catalog = 1, show_count, 0))                                                     AS g_pos_0_to_3_ole_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND is_enable_catalog = 1, show_count, 0))                                                     AS g_pos_4_to_9_ole_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND is_enable_catalog = 1, show_count, 0))                                                                   AS g_pos_10_plus_ole_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND coalesce(is_enable_catalog, 0) <> 1, show_count, 0))                                                                     AS ole_non_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND coalesce(is_enable_catalog, 0) <> 1, show_count, 0))                                                       AS g_pos_0_ole_non_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND coalesce(is_enable_catalog, 0) <> 1, show_count, 0))                                       AS g_pos_0_to_3_ole_non_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND coalesce(is_enable_catalog, 0) <> 1, show_count, 0))                                       AS g_pos_4_to_9_ole_non_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND coalesce(is_enable_catalog, 0) <> 1, show_count, 0))                                                     AS g_pos_10_plus_ole_non_catalog_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND image_mode IN (5, 15, 50), show_count, 0))                                                                               AS ole_video_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND image_mode IN (5, 15, 50), show_count, 0))                                                                 AS g_pos_0_ole_video_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND image_mode IN (5, 15, 50), show_count, 0))                                                 AS g_pos_0_to_3_ole_video_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND image_mode IN (5, 15, 50), show_count, 0))                                                 AS g_pos_4_to_9_ole_video_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND image_mode IN (5, 15, 50), show_count, 0))                                                               AS g_pos_10_plus_ole_video_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND image_mode = 1004, show_count, 0))                                                                                       AS ole_carousel_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND image_mode = 1004, show_count, 0))                                                                         AS g_pos_0_ole_carousel_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND image_mode = 1004, show_count, 0))                                                         AS g_pos_0_to_3_ole_carousel_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND image_mode = 1004, show_count, 0))                                                         AS g_pos_4_to_9_ole_carousel_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND image_mode = 1004, show_count, 0))                                                                       AS g_pos_10_plus_ole_carousel_ads_show_count
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop'), bpm_dollar_cost, 0))                                                                                                        AS ole_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0, bpm_dollar_cost, 0))                                                                                          AS g_pos_0_ole_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3, bpm_dollar_cost, 0))                                                                          AS g_pos_0_to_3_ole_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9, bpm_dollar_cost, 0))                                                                          AS g_pos_4_to_9_ole_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10, bpm_dollar_cost, 0))                                                                                        AS g_pos_10_plus_ole_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND is_enable_catalog = 1, bpm_dollar_cost, 0))                                                                              AS ole_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND is_enable_catalog = 1, bpm_dollar_cost, 0))                                                                AS g_pos_0_ole_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND is_enable_catalog = 1, bpm_dollar_cost, 0))                                                AS g_pos_0_to_3_ole_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND is_enable_catalog = 1, bpm_dollar_cost, 0))                                                AS g_pos_4_to_9_ole_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND is_enable_catalog = 1, bpm_dollar_cost, 0))                                                              AS g_pos_10_plus_ole_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_cost, 0))                                                                AS ole_non_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_cost, 0))                                                  AS g_pos_0_ole_non_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_cost, 0))                                  AS g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_cost, 0))                                  AS g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_cost, 0))                                                AS g_pos_10_plus_ole_non_catalog_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND image_mode IN (5, 15, 50), bpm_dollar_cost, 0))                                                                          AS ole_video_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND image_mode IN (5, 15, 50), bpm_dollar_cost, 0))                                                            AS g_pos_0_ole_video_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND image_mode IN (5, 15, 50), bpm_dollar_cost, 0))                                            AS g_pos_0_to_3_ole_video_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND image_mode IN (5, 15, 50), bpm_dollar_cost, 0))                                            AS g_pos_4_to_9_ole_video_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND image_mode IN (5, 15, 50), bpm_dollar_cost, 0))                                                          AS g_pos_10_plus_ole_video_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND image_mode = 1004, bpm_dollar_cost, 0))                                                                                  AS ole_carousel_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND image_mode = 1004, bpm_dollar_cost, 0))                                                                    AS g_pos_0_ole_carousel_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND image_mode = 1004, bpm_dollar_cost, 0))                                                    AS g_pos_0_to_3_ole_carousel_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND image_mode = 1004, bpm_dollar_cost, 0))                                                    AS g_pos_4_to_9_ole_carousel_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND image_mode = 1004, bpm_dollar_cost, 0))                                                                  AS g_pos_10_plus_ole_carousel_ads_dollar_cost
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop'), bpm_dollar_revenue, 0))                                                                                                     AS ole_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0, bpm_dollar_revenue, 0))                                                                                       AS g_pos_0_ole_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3, bpm_dollar_revenue, 0))                                                                       AS g_pos_0_to_3_ole_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9, bpm_dollar_revenue, 0))                                                                       AS g_pos_4_to_9_ole_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10, bpm_dollar_revenue, 0))                                                                                     AS g_pos_10_plus_ole_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND is_enable_catalog = 1, bpm_dollar_revenue, 0))                                                                           AS ole_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND is_enable_catalog = 1, bpm_dollar_revenue, 0))                                                             AS g_pos_0_ole_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND is_enable_catalog = 1, bpm_dollar_revenue, 0))                                             AS g_pos_0_to_3_ole_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND is_enable_catalog = 1, bpm_dollar_revenue, 0))                                             AS g_pos_4_to_9_ole_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND is_enable_catalog = 1, bpm_dollar_revenue, 0))                                                           AS g_pos_10_plus_ole_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_revenue, 0))                                                             AS ole_non_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_revenue, 0))                                               AS g_pos_0_ole_non_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_revenue, 0))                               AS g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_revenue, 0))                               AS g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_revenue, 0))                                             AS g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND image_mode IN (5, 15, 50), bpm_dollar_revenue, 0))                                                                       AS ole_video_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND image_mode IN (5, 15, 50), bpm_dollar_revenue, 0))                                                         AS g_pos_0_ole_video_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND image_mode IN (5, 15, 50), bpm_dollar_revenue, 0))                                         AS g_pos_0_to_3_ole_video_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND image_mode IN (5, 15, 50), bpm_dollar_revenue, 0))                                         AS g_pos_4_to_9_ole_video_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND image_mode IN (5, 15, 50), bpm_dollar_revenue, 0))                                                       AS g_pos_10_plus_ole_video_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND image_mode = 1004, bpm_dollar_revenue, 0))                                                                               AS ole_carousel_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos = 0 AND image_mode = 1004, bpm_dollar_revenue, 0))                                                                 AS g_pos_0_ole_carousel_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 0 AND g_pos <= 3 AND image_mode = 1004, bpm_dollar_revenue, 0))                                                 AS g_pos_0_to_3_ole_carousel_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 4 AND g_pos <= 9 AND image_mode = 1004, bpm_dollar_revenue, 0))                                                 AS g_pos_4_to_9_ole_carousel_ads_dollar_revenue
                    ,sum(if(reporting_tag_l3_historical IN ('Open-Loop') AND g_pos >= 10 AND image_mode = 1004, bpm_dollar_revenue, 0))                                                               AS g_pos_10_plus_ole_carousel_ads_dollar_revenue
                    --20251120 新增PAC打平指标.aggregate_ad_pos为卡内相对位置
                    ,sum(if(aggregate_ad_pos=0 and search_format_type in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                   as  agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=1 and search_format_type in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                   as  agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=2 and search_format_type in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                   as  agg_pos_2_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=3 and search_format_type in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                   as  agg_pos_3_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=0 and search_format_type =5 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                             as  format_5_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=1 and search_format_type =5 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                             as  format_5_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=0 and search_format_type =12 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                            as  format_12_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=1 and search_format_type =12 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                            as  format_12_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=0 and search_format_type =13 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                            as  format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=1 and search_format_type =13 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                            as  format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=2 and search_format_type =13 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                            as  format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=3 and search_format_type =13 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))                                            as  format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=0 and search_format_type =5 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                                as  format_5_agg_pos_0_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=1 and search_format_type =5 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                                as  format_5_agg_pos_1_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=0 and search_format_type =12 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                               as  format_12_agg_pos_0_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=1 and search_format_type =12 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                               as  format_12_agg_pos_1_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=0 and search_format_type =13 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                               as  format_13_agg_pos_0_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=1 and search_format_type =13 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                               as  format_13_agg_pos_1_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=2 and search_format_type =13 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                               as  format_13_agg_pos_2_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(aggregate_ad_pos=3 and search_format_type =13 and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                               as  format_13_agg_pos_3_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' and search_format_type  in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))         as  vsa_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(shop_monetization_ads_format = 'PSA'        AND search_format_type  in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))         as  psa_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' and  search_format_type in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),show_count,0))         as  lsa_pac_ads_show_cnt_without_pseudo_ads
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' and search_format_type  in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))            as  vsa_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(shop_monetization_ads_format = 'PSA'        AND search_format_type  in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))            as  psa_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' and  search_format_type in (5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))            as  lsa_pac_ads_gmv_without_pseudo_ads
                    ,sum(if(search_format_type in(5,12,13) and (roi2_ad_type <> 2 OR roi2_ad_type IS NULL),ads_gmv,0))                                                              as  pac_ads_gmv_without_pseudo_ads
                    --新增内外流show count，计算PV
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND product_level3 = 'Shop Monetization' AND  search_tab IN ('musically_general', 'tiktok_general'), show_count, 0))    AS g_pos_0_to_3_outer_shop_ads_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND product_level3 = 'Shop Monetization' AND  search_tab = 'inner_flow_video', show_count, 0))                          AS g_pos_0_to_3_inner_shop_ads_show_count
                    ,sum(if(g_pos = 0 AND product_level3 = 'Shop Monetization'  and search_tab IN ('musically_general', 'tiktok_general'), show_count, 0))    AS g_pos_0_outer_shop_ads_show_count
                    ,sum(if(g_pos = 0 AND product_level3 = 'Shop Monetization'  and search_tab = 'inner_flow_video', show_count, 0))                          AS g_pos_0_inner_shop_ads_show_count
                    ,sum(if(roi2_ad_type = 2 and search_tab IN ('musically_general', 'tiktok_general'), show_count, 0))                                                               AS outer_pseudo_ads_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND roi2_ad_type = 2 and search_tab IN ('musically_general', 'tiktok_general'), show_count, 0))                                    AS g_pos_0_to_3_outer_pseudo_ads_show_count
                    ,sum(if(g_pos = 0 AND roi2_ad_type = 2 and search_tab IN ('musically_general', 'tiktok_general'), show_count, 0))                                                                        AS g_pos_0_outer_pseudo_ads_show_count
                    ,sum(if(g_pos = 0 AND roi2_ad_type = 2 and search_tab = 'inner_flow_video', show_count, 0))                                                                                              AS g_pos_0_inner_pseudo_ads_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL and search_tab IN ('musically_general', 'tiktok_general')), show_count, 0))                                       AS g_pos_0_to_5_outer_shop_ads_show_count_without_pseudo_ads
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL and search_tab = 'inner_flow_video'), show_count, 0))                                                             AS g_pos_0_to_5_inner_shop_ads_show_count_without_pseudo_ads
                    ,sum(if(g_pos = 0 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL and search_tab IN ('musically_general', 'tiktok_general')), show_count, 0))                                                       AS g_pos_0_outer_shop_ads_show_count_without_pseudo_ads
                    ,sum(if(g_pos = 0 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL and search_tab = 'inner_flow_video'), show_count, 0))                                                                             AS g_pos_0_inner_shop_ads_show_count_without_pseudo_ads


            FROM    (
                        SELECT   search_id
                                ,query
                                ,search_tab
                                ,search_new_source
                                ,creative_id
                                ,ad_id
                                ,campaign_id
                                ,advertiser_id
                                ,country_code
                                ,app_code
                                ,rit
                                ,if(rit in (11180530, 11233530, 10259530) and g_pos > 0, g_pos - 1, g_pos) as g_pos
                                ,dedicate_type
                                ,ad_type
                                ,pricing_type
                                ,classify
                                ,image_mode
                                ,objective_type
                                ,account_id
                                ,account_name
                                ,label_level1
                                ,label_level2
                                ,label_level3
                                ,product_level3
                                ,product_level4
                                ,product_level5
                                ,search_delivery_type
                                ,has_brand_intent
                                ,lvl1_cate_name
                                ,lvl2_cate_name
                                ,lvl3_cate_name
                                ,is_valid_request
                                ,ecom_intent_cate
                                ,dollar_cost
                                ,bpm_dollar_cost
                                ,bpm_dollar_credit_cost
                                ,bpm_dollar_grant_cost
                                ,bpm_dollar_prepay_cost
                                ,bpm_dollar_rebate_cost
                                ,send_count
                                ,show_count
                                ,click_count
                                ,convert_count
                                ,ads_direct_gmv
                                ,ads_gmv
                                ,detection_uv
                                ,outer_search_tab
                                ,is_active_search
                                ,shop_monetization_ads_format
                                ,no_roi2_send
                                ,search_format_type
                                ,product_level1
                                ,product_level2
                                ,system_origin
                                ,l1_vertical_tag
                                ,l2_vertical_tag
                                ,l3_vertical_tag
                                ,l4_vertical_tag
                                ,reporting_tag_l1_historical
                                ,reporting_tag_l2_historical
                                ,reporting_tag_l3_historical
                                ,shop_card_ads_show_count
                                ,shop_card_ads_dollar_cost
                                ,shop_card_ads_dollar_grant_cost
                                ,sub_ad_position
                                ,roi2_ad_type
                                ,shop_automation_type
                                ,is_experience_intent
                                ,is_local_service_poi_strong_intent
                                ,bpm_dollar_cost - bpm_dollar_grant_cost AS bpm_dollar_revenue
                                ,is_enable_catalog
                                ,aggregate_ad_pos 
                                ,search_outflow_addon_format_type
                        FROM    ad_dwd.dwd_search_traffic_ad_stats_di_utc0
                        WHERE   p_date = '${date}'
                        and     (case when zone='row' then 1001 else detection_uv end ) > 1000
                    ) ad_stats
            GROUP BY
                    search_id
                    ,is_active_search
                    ,country_code
                    ,is_valid_request
                    ,app_code
                    ,label_level1
                    ,label_level2
                    ,label_level3
                    ,ecom_intent_cate
                    ,has_brand_intent
                    ,lvl1_cate_name
                    -- ,lvl2_cate_name
                    -- ,lvl3_cate_name
                    ,is_experience_intent
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        country_code
        ,search_tab
        ,is_active_search
        ,app_code
        ,label_level1
        ,label_level2
        ,label_level3
        ,ecom_intent_cate
        ,has_brand_intent
        ,lvl1_cate_name
        ,lvl2_cate_name
        ,lvl3_cate_name
        ,is_high_monetization_value
        ,is_experience_intent
        ,is_local_service_poi_strong_intent
