-- ********************************************************************
-- Author: gezhipeng
-- CreateTime: 2025-06-30 06:26:38
-- Description:
-- Update: Task Update Description
-- ********************************************************************
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_intent_vertical_ad_metrics_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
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
        ,min(detection_uv)                                                                                                                     AS detection_uv
        ,sum(dollar_cost)                                                                                                                      AS dollar_cost
        ,sum(bpm_dollar_cost)                                                                                                                  AS bpm_dollar_cost
        ,sum(bpm_dollar_credit_cost)                                                                                                           AS bpm_dollar_credit_cost
        ,sum(bpm_dollar_grant_cost)                                                                                                            AS bpm_dollar_grant_cost
        ,sum(bpm_dollar_prepay_cost)                                                                                                           AS bpm_dollar_prepay_cost
        ,sum(bpm_dollar_rebate_cost)                                                                                                           AS bpm_dollar_rebate_cost
        ,sum(send_count)                                                                                                                       AS send_count
        ,sum(show_count)                                                                                                                       AS show_count
        ,sum(click_count)                                                                                                                      AS click_count
        ,sum(convert_count)                                                                                                                    AS convert_count
        ,sum(ads_direct_gmv)                                                                                                                   AS ads_direct_gmv
        ,sum(ads_gmv)                                                                                                                          AS ads_gmv
        ,sum(inner_dollar_cost)                                                                                                                AS inner_dollar_cost
        ,sum(inner_bpm_dollar_cost)                                                                                                            AS inner_bpm_dollar_cost
        ,sum(inner_bpm_dollar_credit_cost)                                                                                                     AS inner_bpm_dollar_credit_cost
        ,sum(inner_bpm_dollar_grant_cost)                                                                                                      AS inner_bpm_dollar_grant_cost
        ,sum(inner_bpm_dollar_prepay_cost)                                                                                                     AS inner_bpm_dollar_prepay_cost
        ,sum(inner_bpm_dollar_rebate_cost)                                                                                                     AS inner_bpm_dollar_rebate_cost
        ,sum(inner_send_count)                                                                                                                 AS inner_send_count
        ,sum(inner_show_count)                                                                                                                 AS inner_show_count
        ,sum(inner_click_count)                                                                                                                AS inner_click_count
        ,sum(inner_convert_count)                                                                                                              AS inner_convert_count
        ,sum(inner_ads_direct_gmv)                                                                                                             AS inner_ads_direct_gmv
        ,sum(inner_ads_gmv)                                                                                                                    AS inner_ads_gmv
        ,count(if(show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                                   AS show_valid_pv
        ,count(if(inner_show_count > 0, search_id, NULL))                                                                                      AS inner_show_valid_pv
        ,count(if(shop_vsa_show_count + shop_psa_show_count + shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL))              AS shop_ads_show_valid_pv
        ,sum(g_pos_0_send_count)                                                                                                               AS g_pos_0_send_count
        ,sum(g_pos_0_show_count)                                                                                                               AS g_pos_0_show_count
        ,sum(g_pos_0_click_count)                                                                                                              AS g_pos_0_click_count
        ,sum(g_pos_0_convert_count)                                                                                                            AS g_pos_0_convert_count
        ,sum(g_pos_0_bpm_dollar_cost)                                                                                                          AS g_pos_0_bpm_dollar_cost
        ,sum(g_pos_0_bpm_dollar_grant_cost)                                                                                                    AS g_pos_0_bpm_dollar_grant_cost
        ,count(if(g_pos_0_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                           AS g_pos_0_ad_show_valid_pv
        ,sum(g_pos_0_to_3_send_count)                                                                                                          AS g_pos_0_to_3_send_count
        ,sum(g_pos_0_to_3_show_count)                                                                                                          AS g_pos_0_to_3_show_count
        ,sum(g_pos_0_to_3_click_count)                                                                                                         AS g_pos_0_to_3_click_count
        ,sum(g_pos_0_to_3_convert_count)                                                                                                       AS g_pos_0_to_3_convert_count
        ,sum(g_pos_0_to_3_bpm_dollar_cost)                                                                                                     AS g_pos_0_to_3_bpm_dollar_cost
        ,sum(g_pos_0_to_3_bpm_dollar_grant_cost)                                                                                               AS g_pos_0_to_3_bpm_dollar_grant_cost
        ,count(if(g_pos_0_to_3_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                      AS g_pos_0_to_3_ad_show_valid_pv
        ,count(if(show_count - shop_vsa_show_count - shop_psa_show_count - shop_lsa_show_count > 0 AND is_valid_request = 1, search_id, NULL)) AS non_shop_ads_show_valid_pv
        ,count(
             if(
                 g_pos_0_to_3_show_count - g_pos_0_to_3_shop_vsa_show_count - g_pos_0_to_3_shop_psa_show_count - g_pos_0_to_3_shop_lsa_show_count > 0 AND is_valid_request = 1
                 ,search_id
                 ,NULL
             )
         )                                                                                                                                     AS g_pos_0_to_3_non_shop_ads_show_valid_pv
        ,sum(app_ads_bpm_dollar_cost)                                                                                                          AS app_ads_bpm_dollar_cost
        ,sum(app_ads_bpm_dollar_grant_cost)                                                                                                    AS app_ads_bpm_dollar_grant_cost
        ,sum(app_ads_send_count)                                                                                                               AS app_ads_send_count
        ,sum(app_ads_show_count)                                                                                                               AS app_ads_show_count
        ,sum(app_ads_click_count)                                                                                                              AS app_ads_click_count
        ,sum(app_ads_convert_count)                                                                                                            AS app_ads_convert_count
        ,count(if(app_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                           AS app_ads_show_valid_pv
        ,sum(web_ads_bpm_dollar_cost)                                                                                                          AS web_ads_bpm_dollar_cost
        ,sum(web_ads_bpm_dollar_grant_cost)                                                                                                    AS web_ads_bpm_dollar_grant_cost
        ,sum(web_ads_send_count)                                                                                                               AS web_ads_send_count
        ,sum(web_ads_show_count)                                                                                                               AS web_ads_show_count
        ,sum(web_ads_click_count)                                                                                                              AS web_ads_click_count
        ,sum(web_ads_convert_count)                                                                                                            AS web_ads_convert_count
        ,count(if(web_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                           AS web_ads_show_valid_pv
        ,sum(lead_ads_bpm_dollar_cost)                                                                                                         AS lead_ads_bpm_dollar_cost
        ,sum(lead_ads_bpm_dollar_grant_cost)                                                                                                   AS lead_ads_bpm_dollar_grant_cost
        ,sum(lead_ads_send_count)                                                                                                              AS lead_ads_send_count
        ,sum(lead_ads_show_count)                                                                                                              AS lead_ads_show_count
        ,sum(lead_ads_click_count)                                                                                                             AS lead_ads_click_count
        ,sum(lead_ads_convert_count)                                                                                                           AS lead_ads_convert_count
        ,count(if(lead_ads_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                          AS lead_ads_show_valid_pv
        --20240725
        ,sum(g_pos_0_to_5_ad_send_count)                                                                                                       AS g_pos_0_to_5_ad_send_count
        ,sum(g_pos_0_to_5_ad_show_count)                                                                                                       AS g_pos_0_to_5_ad_show_count
        ,sum(g_pos_0_to_5_ad_click_count)                                                                                                      AS g_pos_0_to_5_ad_click_count
        ,sum(g_pos_0_to_5_ad_convert_count)                                                                                                    AS g_pos_0_to_5_ad_convert_count
        ,sum(g_pos_0_to_5_bpm_dollar_cost)                                                                                                     AS g_pos_0_to_5_bpm_dollar_cost
        ,sum(g_pos_0_to_5_bpm_dollar_grant_cost)                                                                                               AS g_pos_0_to_5_bpm_dollar_grant_cost
        ,count(if(g_pos_0_to_5_ad_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                   AS g_pos_0_to_5_show_valid_pv
        ,sum(promote_send_count)                                                                                                               AS promote_send_count
        ,sum(promote_show_count)                                                                                                               AS promote_show_count
        ,sum(promote_click_count)                                                                                                              AS promote_click_count
        ,sum(promote_convert_count)                                                                                                            AS promote_convert_count
        ,sum(promote_bpm_dollar_cost)                                                                                                          AS promote_bpm_dollar_cost
        ,sum(promote_bpm_dollar_grant_cost)                                                                                                    AS promote_bpm_dollar_grant_cost
        ,count(if(show_count - promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                              AS show_valid_pv_without_promote
        ,is_high_monetization_value
        -- 外流pv
        ,count(if(outer_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                             AS outer_show_valid_pv
        ,count(if(outer_show_count - outer_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                  AS outer_show_valid_pv_without_promote
        ,count(if(g_pos_0_to_3_outer_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                AS g_pos_0_to_3_outer_ad_show_valid_pv
        ,count(if(g_pos_0_to_3_outer_show_count - g_pos_0_to_3_outer_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))        AS g_pos_0_to_3_outer_ad_show_valid_pv_without_promote
        ,count(if(g_pos_0_outer_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                     AS g_pos_0_outer_ad_show_valid_pv
        ,count(if(g_pos_0_outer_show_count - g_pos_0_outer_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                  AS g_pos_0_outer_ad_show_valid_pv_without_promote
        -- 内流pv
        ,count(if(inner_show_count - inner_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                  AS inner_show_valid_pv_without_promote
        ,count(if(g_pos_0_to_3_inner_show_count > 0 AND is_valid_request = 1, search_id, NULL))                                                AS g_pos_0_to_3_inner_ad_show_valid_pv
        ,count(if(g_pos_0_to_3_inner_show_count - g_pos_0_to_3_inner_promote_show_count > 0 AND is_valid_request = 1, search_id, NULL))        AS g_pos_0_to_3_inner_ad_show_valid_pv_without_promote
        -- 新增行业广告pv 及相应指标
        ,count(if(ole_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                     AS ole_show_valid_pv_without_promote
        ,count(if(travel_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                              AS travel_ent_show_valid_pv_without_promote
        ,count(if(lead_services_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                           AS lead_services_show_valid_pv_without_promote
        ,count(if(app_gaming_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                              AS app_gaming_show_valid_pv_without_promote
        ,count(if(travel_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                  AS travel_show_valid_pv_without_promote
        ,count(if(ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                     AS ent_show_valid_pv_without_promote
        ,count(if(lead_auto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                               AS lead_auto_show_valid_pv_without_promote
        ,count(if(lead_unauto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                             AS lead_unauto_show_valid_pv_without_promote
        ,sum(ole_show_without_promote)                                                                                                         AS ole_show_without_promote
        ,sum(travel_ent_show_without_promote)                                                                                                  AS travel_ent_show_without_promote
        ,sum(lead_services_show_without_promote)                                                                                               AS lead_services_show_without_promote
        ,sum(app_gaming_show_without_promote)                                                                                                  AS app_gaming_show_without_promote
        ,sum(travel_show_without_promote)                                                                                                      AS travel_show_without_promote
        ,sum(ent_show_without_promote)                                                                                                         AS ent_show_without_promote
        ,sum(lead_auto_show_without_promote)                                                                                                   AS lead_auto_show_without_promote
        ,sum(lead_unauto_show_without_promote)                                                                                                 AS lead_unauto_show_without_promote
        ,sum(ole_bpm_dollar_cost_without_promote)                                                                                              AS ole_bpm_dollar_cost_without_promote
        ,sum(travel_ent_bpm_dollar_cost_without_promote)                                                                                       AS travel_ent_bpm_dollar_cost_without_promote
        ,sum(lead_services_bpm_dollar_cost_without_promote)                                                                                    AS lead_services_bpm_dollar_cost_without_promote
        ,sum(app_gaming_bpm_dollar_cost_without_promote)                                                                                       AS app_gaming_bpm_dollar_cost_without_promote
        ,sum(travel_bpm_dollar_cost_without_promote)                                                                                           AS travel_bpm_dollar_cost_without_promote
        ,sum(ent_bpm_dollar_cost_without_promote)                                                                                              AS ent_bpm_dollar_cost_without_promote
        ,sum(lead_auto_bpm_dollar_cost_without_promote)                                                                                        AS lead_auto_bpm_dollar_cost_without_promote
        ,sum(lead_unauto_bpm_dollar_cost_without_promote)                                                                                      AS lead_unauto_bpm_dollar_cost_without_promote
        ,sum(ole_bpm_dollar_grant_cost_without_promote)                                                                                        AS ole_bpm_dollar_grant_cost_without_promote
        ,sum(travel_ent_bpm_dollar_grant_cost_without_promote)                                                                                 AS travel_ent_bpm_dollar_grant_cost_without_promote
        ,sum(lead_services_bpm_dollar_grant_cost_without_promote)                                                                              AS lead_services_bpm_dollar_grant_cost_without_promote
        ,sum(app_gaming_bpm_dollar_grant_cost_without_promote)                                                                                 AS app_gaming_bpm_dollar_grant_cost_without_promote
        ,sum(travel_bpm_dollar_grant_cost_without_promote)                                                                                     AS travel_bpm_dollar_grant_cost_without_promote
        ,sum(ent_bpm_dollar_grant_cost_without_promote)                                                                                        AS ent_bpm_dollar_grant_cost_without_promote
        ,sum(lead_auto_bpm_dollar_grant_cost_without_promote)                                                                                  AS lead_auto_bpm_dollar_grant_cost_without_promote
        ,sum(lead_unauto_bpm_dollar_grant_cost_without_promote)                                                                                AS lead_unauto_bpm_dollar_grant_cost_without_promote
        ,sum(ole_convert_count_without_promote)                                                                                                AS ole_convert_count_without_promote
        ,sum(travel_ent_convert_count_without_promote)                                                                                         AS travel_ent_convert_count_without_promote
        ,sum(lead_services_convert_count_without_promote)                                                                                      AS lead_services_convert_count_without_promote
        ,sum(app_gaming_convert_count_without_promote)                                                                                         AS app_gaming_convert_count_without_promote
        ,sum(travel_convert_count_without_promote)                                                                                             AS travel_convert_count_without_promote
        ,sum(ent_convert_count_without_promote)                                                                                                AS ent_convert_count_without_promote
        ,sum(lead_auto_convert_count_without_promote)                                                                                          AS lead_auto_convert_count_without_promote
        ,sum(lead_unauto_convert_count_without_promote)                                                                                        AS lead_unauto_convert_count_without_promote
        ,travel_intent
        ,travel_tag
        ,ent_intent
        ,ent_tag
        ,gaming_intent
        ,gaming_tag
        ,auto_intent
        ,auto_tag
        ,sum(shop_vsa_bpm_dollar_cost)                                                                                                         AS shop_vsa_bpm_dollar_cost
        ,sum(shop_psa_bpm_dollar_cost)                                                                                                         AS shop_psa_bpm_dollar_cost
        ,sum(shop_lsa_bpm_dollar_cost)                                                                                                         AS shop_lsa_bpm_dollar_cost
        ,sum(shop_vsa_bpm_dollar_grant_cost)                                                                                                   AS shop_vsa_bpm_dollar_grant_cost
        ,sum(shop_psa_bpm_dollar_grant_cost)                                                                                                   AS shop_psa_bpm_dollar_grant_cost
        ,sum(shop_lsa_bpm_dollar_grant_cost)                                                                                                   AS shop_lsa_bpm_dollar_grant_cost
        ,sum(shop_vsa_send_count)                                                                                                              AS shop_vsa_send_count
        ,sum(shop_psa_send_count)                                                                                                              AS shop_psa_send_count
        ,sum(shop_lsa_send_count)                                                                                                              AS shop_lsa_send_count
        ,sum(shop_vsa_show_count)                                                                                                              AS shop_vsa_show_count
        ,sum(shop_psa_show_count)                                                                                                              AS shop_psa_show_count
        ,sum(shop_lsa_show_count)                                                                                                              AS shop_lsa_show_count
        ,sum(shop_vsa_click_count)                                                                                                             AS shop_vsa_click_count
        ,sum(shop_psa_click_count)                                                                                                             AS shop_psa_click_count
        ,sum(shop_lsa_click_count)                                                                                                             AS shop_lsa_click_count
        ,sum(shop_vsa_convert_count)                                                                                                           AS shop_vsa_convert_count
        ,sum(shop_psa_convert_count)                                                                                                           AS shop_psa_convert_count
        ,sum(shop_lsa_convert_count)                                                                                                           AS shop_lsa_convert_count
        ,ole_intent
        ,ole_tag
        ,sum(search_campaign_ole_show_without_promote)                                                                                         AS search_campaign_ole_show_without_promote
        ,sum(search_campaign_travel_ent_show_without_promote)                                                                                  AS search_campaign_travel_ent_show_without_promote
        ,sum(search_campaign_lead_services_show_without_promote)                                                                               AS search_campaign_lead_services_show_without_promote
        ,sum(search_campaign_app_gaming_show_without_promote)                                                                                  AS search_campaign_app_gaming_show_without_promote
        ,sum(search_campaign_travel_show_without_promote)                                                                                      AS search_campaign_travel_show_without_promote
        ,sum(search_campaign_ent_show_without_promote)                                                                                         AS search_campaign_ent_show_without_promote
        ,sum(search_campaign_lead_auto_show_without_promote)                                                                                   AS search_campaign_lead_auto_show_without_promote
        ,sum(search_campaign_lead_unauto_show_without_promote)                                                                                 AS search_campaign_lead_unauto_show_without_promote
        ,sum(search_campaign_g_pos_0_ole_show_without_promote)                                                                                 AS search_campaign_g_pos_0_ole_show_without_promote
        ,sum(search_campaign_g_pos_0_travel_ent_show_without_promote)                                                                          AS search_campaign_g_pos_0_travel_ent_show_without_promote
        ,sum(search_campaign_g_pos_0_lead_services_show_without_promote)                                                                       AS search_campaign_g_pos_0_lead_services_show_without_promote
        ,sum(search_campaign_g_pos_0_app_gaming_show_without_promote)                                                                          AS search_campaign_g_pos_0_app_gaming_show_without_promote
        ,sum(search_campaign_g_pos_0_travel_show_without_promote)                                                                              AS search_campaign_g_pos_0_travel_show_without_promote
        ,sum(search_campaign_g_pos_0_ent_show_without_promote)                                                                                 AS search_campaign_g_pos_0_ent_show_without_promote
        ,sum(search_campaign_g_pos_0_lead_auto_show_without_promote)                                                                           AS search_campaign_g_pos_0_lead_auto_show_without_promote
        ,sum(search_campaign_g_pos_0_lead_unauto_show_without_promote)                                                                         AS search_campaign_g_pos_0_lead_unauto_show_without_promote
        ,sum(search_toggle_ole_show_without_promote)                                                                                           AS search_toggle_ole_show_without_promote
        ,sum(search_toggle_travel_ent_show_without_promote)                                                                                    AS search_toggle_travel_ent_show_without_promote
        ,sum(search_toggle_lead_services_show_without_promote)                                                                                 AS search_toggle_lead_services_show_without_promote
        ,sum(search_toggle_app_gaming_show_without_promote)                                                                                    AS search_toggle_app_gaming_show_without_promote
        ,sum(search_toggle_travel_show_without_promote)                                                                                        AS search_toggle_travel_show_without_promote
        ,sum(search_toggle_ent_show_without_promote)                                                                                           AS search_toggle_ent_show_without_promote
        ,sum(search_toggle_lead_auto_show_without_promote)                                                                                     AS search_toggle_lead_auto_show_without_promote
        ,sum(search_toggle_lead_unauto_show_without_promote)                                                                                   AS search_toggle_lead_unauto_show_without_promote
        ,sum(search_toggle_g_pos_0_ole_show_without_promote)                                                                                   AS search_toggle_g_pos_0_ole_show_without_promote
        ,sum(search_toggle_g_pos_0_travel_ent_show_without_promote)                                                                            AS search_toggle_g_pos_0_travel_ent_show_without_promote
        ,sum(search_toggle_g_pos_0_lead_services_show_without_promote)                                                                         AS search_toggle_g_pos_0_lead_services_show_without_promote
        ,sum(search_toggle_g_pos_0_app_gaming_show_without_promote)                                                                            AS search_toggle_g_pos_0_app_gaming_show_without_promote
        ,sum(search_toggle_g_pos_0_travel_show_without_promote)                                                                                AS search_toggle_g_pos_0_travel_show_without_promote
        ,sum(search_toggle_g_pos_0_ent_show_without_promote)                                                                                   AS search_toggle_g_pos_0_ent_show_without_promote
        ,sum(search_toggle_g_pos_0_lead_auto_show_without_promote)                                                                             AS search_toggle_g_pos_0_lead_auto_show_without_promote
        ,sum(search_toggle_g_pos_0_lead_unauto_show_without_promote)                                                                           AS search_toggle_g_pos_0_lead_unauto_show_without_promote
        ,sum(g_pos_0_ole_show_without_promote)                                                                                                 AS g_pos_0_ole_show_without_promote
        ,sum(g_pos_0_travel_ent_show_without_promote)                                                                                          AS g_pos_0_travel_ent_show_without_promote
        ,sum(g_pos_0_lead_services_show_without_promote)                                                                                       AS g_pos_0_lead_services_show_without_promote
        ,sum(g_pos_0_app_gaming_show_without_promote)                                                                                          AS g_pos_0_app_gaming_show_without_promote
        ,sum(g_pos_0_travel_show_without_promote)                                                                                              AS g_pos_0_travel_show_without_promote
        ,sum(g_pos_0_ent_show_without_promote)                                                                                                 AS g_pos_0_ent_show_without_promote
        ,sum(g_pos_0_lead_auto_show_without_promote)                                                                                           AS g_pos_0_lead_auto_show_without_promote
        ,sum(g_pos_0_lead_unauto_show_without_promote)                                                                                         AS g_pos_0_lead_unauto_show_without_promote
        ,count(if(search_campaign_ole_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                     AS search_campaign_ole_show_valid_pv_without_promote
        ,count(if(search_campaign_travel_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                              AS search_campaign_travel_ent_show_valid_pv_without_promote
        ,count(if(search_campaign_lead_services_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                           AS search_campaign_lead_services_show_valid_pv_without_promote
        ,count(if(search_campaign_app_gaming_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                              AS search_campaign_app_gaming_show_valid_pv_without_promote
        ,count(if(search_campaign_travel_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                  AS search_campaign_travel_show_valid_pv_without_promote
        ,count(if(search_campaign_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                     AS search_campaign_ent_show_valid_pv_without_promote
        ,count(if(search_campaign_lead_auto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                               AS search_campaign_lead_auto_show_valid_pv_without_promote
        ,count(if(search_campaign_lead_unauto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                             AS search_campaign_lead_unauto_show_valid_pv_without_promote
        ,count(if(search_campaign_g_pos_0_ole_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                             AS search_campaign_g_pos_0_ole_show_valid_pv_without_promote
        ,count(if(search_campaign_g_pos_0_travel_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                      AS search_campaign_g_pos_0_travel_ent_show_valid_pv_without_promote
        ,count(if(search_campaign_g_pos_0_lead_services_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                   AS search_campaign_g_pos_0_lead_services_show_valid_pv_without_promote
        ,count(if(search_campaign_g_pos_0_app_gaming_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                      AS search_campaign_g_pos_0_app_gaming_show_valid_pv_without_promote
        ,count(if(search_campaign_g_pos_0_travel_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                          AS search_campaign_g_pos_0_travel_show_valid_pv_without_promote
        ,count(if(search_campaign_g_pos_0_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                             AS search_campaign_g_pos_0_ent_show_valid_pv_without_promote
        ,count(if(search_campaign_g_pos_0_lead_auto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                       AS search_campaign_g_pos_0_lead_auto_show_valid_pv_without_promote
        ,count(if(search_campaign_g_pos_0_lead_unauto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                     AS search_campaign_g_pos_0_lead_unauto_show_valid_pv_without_promote
        ,count(if(search_toggle_ole_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                       AS search_toggle_ole_show_valid_pv_without_promote
        ,count(if(search_toggle_travel_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                AS search_toggle_travel_ent_show_valid_pv_without_promote
        ,count(if(search_toggle_lead_services_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                             AS search_toggle_lead_services_show_valid_pv_without_promote
        ,count(if(search_toggle_app_gaming_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                AS search_toggle_app_gaming_show_valid_pv_without_promote
        ,count(if(search_toggle_travel_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                    AS search_toggle_travel_show_valid_pv_without_promote
        ,count(if(search_toggle_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                       AS search_toggle_ent_show_valid_pv_without_promote
        ,count(if(search_toggle_lead_auto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                 AS search_toggle_lead_auto_show_valid_pv_without_promote
        ,count(if(search_toggle_lead_unauto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                               AS search_toggle_lead_unauto_show_valid_pv_without_promote
        ,count(if(search_toggle_g_pos_0_ole_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                               AS search_toggle_g_pos_0_ole_show_valid_pv_without_promote
        ,count(if(search_toggle_g_pos_0_travel_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                        AS search_toggle_g_pos_0_travel_ent_show_valid_pv_without_promote
        ,count(if(search_toggle_g_pos_0_lead_services_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                     AS search_toggle_g_pos_0_lead_services_show_valid_pv_without_promote
        ,count(if(search_toggle_g_pos_0_app_gaming_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                        AS search_toggle_g_pos_0_app_gaming_show_valid_pv_without_promote
        ,count(if(search_toggle_g_pos_0_travel_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                            AS search_toggle_g_pos_0_travel_show_valid_pv_without_promote
        ,count(if(search_toggle_g_pos_0_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                               AS search_toggle_g_pos_0_ent_show_valid_pv_without_promote
        ,count(if(search_toggle_g_pos_0_lead_auto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                         AS search_toggle_g_pos_0_lead_auto_show_valid_pv_without_promote
        ,count(if(search_toggle_g_pos_0_lead_unauto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                       AS search_toggle_g_pos_0_lead_unauto_show_valid_pv_without_promote
        ,count(if(g_pos_0_ole_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                             AS g_pos_0_ole_show_valid_pv_without_promote
        ,count(if(g_pos_0_travel_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                      AS g_pos_0_travel_ent_show_valid_pv_without_promote
        ,count(if(g_pos_0_lead_services_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                   AS g_pos_0_lead_services_show_valid_pv_without_promote
        ,count(if(g_pos_0_app_gaming_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                      AS g_pos_0_app_gaming_show_valid_pv_without_promote
        ,count(if(g_pos_0_travel_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                          AS g_pos_0_travel_show_valid_pv_without_promote
        ,count(if(g_pos_0_ent_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                             AS g_pos_0_ent_show_valid_pv_without_promote
        ,count(if(g_pos_0_lead_auto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                       AS g_pos_0_lead_auto_show_valid_pv_without_promote
        ,count(if(g_pos_0_lead_unauto_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                     AS g_pos_0_lead_unauto_show_valid_pv_without_promote
        ,fintech_intent
        ,finserv_intent
        ,edu_intent
        ,sum(finserv_bpm_dollar_cost_without_promote)                                                                                          AS finserv_bpm_dollar_cost_without_promote
        ,sum(fintech_bpm_dollar_cost_without_promote)                                                                                          AS fintech_bpm_dollar_cost_without_promote
        ,sum(edu_bpm_dollar_cost_without_promote)                                                                                              AS edu_bpm_dollar_cost_without_promote
        ,count(if(finserv_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                 AS finserv_show_valid_pv_without_promote
        ,count(if(fintech_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                 AS fintech_show_valid_pv_without_promote
        ,count(if(edu_show_without_promote > 0 AND is_valid_request = 1, search_id, NULL))                                                     AS edu_show_valid_pv_without_promote
        ,sum(finserv_convert_count_without_promote)                                                                                            AS finserv_convert_count_without_promote
        ,sum(fintech_convert_count_without_promote)                                                                                            AS fintech_convert_count_without_promote
        ,sum(edu_convert_count_without_promote)                                                                                                AS edu_convert_count_without_promote
        ,sum(finserv_show_without_promote)                                                                                                     AS finserv_show_without_promote
        ,sum(fintech_show_without_promote)                                                                                                     AS fintech_show_without_promote
        ,sum(edu_show_without_promote)                                                                                                         AS edu_show_without_promote
        --20250521
        ,sum(auto_bpm_dollar_cost_without_promote)                                                                                                              as auto_bpm_dollar_cost_without_promote
        ,sum(brand_and_traffic_auto_bpm_dollar_cost_without_promote)                                                                                            as brand_and_traffic_auto_bpm_dollar_cost_without_promote
        ,sum(cns_auto_bpm_dollar_cost_without_promote)                                                                                                          as cns_auto_bpm_dollar_cost_without_promote
        ,sum(auto_bpm_dollar_cost_without_promote - brand_and_traffic_auto_bpm_dollar_cost_without_promote - cns_auto_bpm_dollar_cost_without_promote)          as other_auto_bpm_dollar_cost_without_promote
        ,sum(sc_cns_auto_bpm_dollar_cost_without_promote)                                                                                                       as sc_cns_auto_bpm_dollar_cost_without_promote
        ,sum(cns_auto_bpm_dollar_cost_without_promote - sc_cns_auto_bpm_dollar_cost_without_promote)                                                            as asp_cns_auto_bpm_dollar_cost_without_promote
        ,sum(brand_and_traffic_travel_bpm_dollar_cost_without_promote)                                                                                          as brand_and_traffic_travel_bpm_dollar_cost_without_promote
        ,sum(cns_travel_bpm_dollar_cost_without_promote)                                                                                                        as cns_travel_bpm_dollar_cost_without_promote
        ,sum(travel_bpm_dollar_cost_without_promote - brand_and_traffic_travel_bpm_dollar_cost_without_promote - cns_travel_bpm_dollar_cost_without_promote)    as other_travel_bpm_dollar_cost_without_promote
        ,sum(sc_cns_travel_bpm_dollar_cost_without_promote)                                                                                                     as sc_cns_travel_bpm_dollar_cost_without_promote
        ,sum(cns_travel_bpm_dollar_cost_without_promote - sc_cns_travel_bpm_dollar_cost_without_promote)                                                        as asp_cns_travel_bpm_dollar_cost_without_promote
        ,sum(textnet_travel_bpm_dollar_cost)                                                                                                   AS textnet_travel_bpm_dollar_cost
        ,sum(textnet_travel_bpm_dollar_grant_cost)                                                                                             AS textnet_travel_bpm_dollar_grant_cost
        ,count(if(is_textnet_travel = 1 AND show_count > 0 AND is_valid_request = 1, search_id, NULL))                                         AS textnet_travel_show_valid_pv
        ,sum(textnet_hotel_bpm_dollar_cost)                                                                                                    AS textnet_hotel_bpm_dollar_cost
        ,sum(textnet_hotel_bpm_dollar_grant_cost)                                                                                              AS textnet_hotel_bpm_dollar_grant_cost
        ,count(if(is_textnet_hotel = 1 AND show_count > 0 AND is_valid_request = 1, search_id, NULL))                                          AS textnet_hotel_show_valid_pv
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
                    ,lvl2_cate_name
                    ,lvl3_cate_name
                    ,max(if(search_tab = 'inner_flow_video', outer_search_tab, search_tab))                                                                                                              AS search_tab
                    ,min(detection_uv)                                                                                                                                                                   AS detection_uv
                    ,sum(dollar_cost)                                                                                                                                                                    AS dollar_cost
                    ,sum(bpm_dollar_cost)                                                                                                                                                                AS bpm_dollar_cost
                    ,sum(bpm_dollar_credit_cost)                                                                                                                                                         AS bpm_dollar_credit_cost
                    ,sum(bpm_dollar_grant_cost)                                                                                                                                                          AS bpm_dollar_grant_cost
                    ,sum(bpm_dollar_prepay_cost)                                                                                                                                                         AS bpm_dollar_prepay_cost
                    ,sum(bpm_dollar_rebate_cost)                                                                                                                                                         AS bpm_dollar_rebate_cost
                    ,sum(send_count)                                                                                                                                                                     AS send_count
                    ,sum(show_count)                                                                                                                                                                     AS show_count
                    ,sum(click_count)                                                                                                                                                                    AS click_count
                    ,sum(convert_count)                                                                                                                                                                  AS convert_count
                    ,sum(ads_direct_gmv)                                                                                                                                                                 AS ads_direct_gmv
                    ,sum(ads_gmv)                                                                                                                                                                        AS ads_gmv
                    ,sum(if(search_tab = 'inner_flow_video', dollar_cost, 0))                                                                                                                            AS inner_dollar_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_cost, 0))                                                                                                                        AS inner_bpm_dollar_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_credit_cost, 0))                                                                                                                 AS inner_bpm_dollar_credit_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_grant_cost, 0))                                                                                                                  AS inner_bpm_dollar_grant_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_prepay_cost, 0))                                                                                                                 AS inner_bpm_dollar_prepay_cost
                    ,sum(if(search_tab = 'inner_flow_video', bpm_dollar_rebate_cost, 0))                                                                                                                 AS inner_bpm_dollar_rebate_cost
                    ,sum(if(search_tab = 'inner_flow_video', send_count, 0))                                                                                                                             AS inner_send_count
                    ,sum(if(search_tab = 'inner_flow_video', show_count, 0))                                                                                                                             AS inner_show_count
                    ,sum(if(search_tab = 'inner_flow_video', click_count, 0))                                                                                                                            AS inner_click_count
                    ,sum(if(search_tab = 'inner_flow_video', convert_count, 0))                                                                                                                          AS inner_convert_count
                    ,sum(if(search_tab = 'inner_flow_video', ads_direct_gmv, 0))                                                                                                                         AS inner_ads_direct_gmv
                    ,sum(if(search_tab = 'inner_flow_video', ads_gmv, 0))                                                                                                                                AS inner_ads_gmv
                    ,sum(if(g_pos = 0, send_count, 0))                                                                                                                                                   AS g_pos_0_send_count
                    ,sum(if(g_pos = 0, show_count, 0))                                                                                                                                                   AS g_pos_0_show_count
                    ,sum(if(g_pos = 0, click_count, 0))                                                                                                                                                  AS g_pos_0_click_count
                    ,sum(if(g_pos = 0, convert_count, 0))                                                                                                                                                AS g_pos_0_convert_count
                    ,sum(if(g_pos = 0, bpm_dollar_cost, 0))                                                                                                                                              AS g_pos_0_bpm_dollar_cost
                    ,sum(if(g_pos = 0, bpm_dollar_grant_cost, 0))                                                                                                                                        AS g_pos_0_bpm_dollar_grant_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, send_count, 0))                                                                                                                                   AS g_pos_0_to_3_send_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                                                                   AS g_pos_0_to_3_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, click_count, 0))                                                                                                                                  AS g_pos_0_to_3_click_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, convert_count, 0))                                                                                                                                AS g_pos_0_to_3_convert_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, bpm_dollar_cost, 0))                                                                                                                              AS g_pos_0_to_3_bpm_dollar_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 3, bpm_dollar_grant_cost, 0))                                                                                                                        AS g_pos_0_to_3_bpm_dollar_grant_cost
                    ,sum(if(product_level3 = 'App Ads & Gaming', bpm_dollar_cost, 0))                                                                                                                    AS app_ads_bpm_dollar_cost
                    ,sum(if(product_level3 = 'App Ads & Gaming', bpm_dollar_grant_cost, 0))                                                                                                              AS app_ads_bpm_dollar_grant_cost
                    ,sum(if(product_level3 = 'App Ads & Gaming', send_count, 0))                                                                                                                         AS app_ads_send_count
                    ,sum(if(product_level3 = 'App Ads & Gaming', show_count, 0))                                                                                                                         AS app_ads_show_count
                    ,sum(if(product_level3 = 'App Ads & Gaming', click_count, 0))                                                                                                                        AS app_ads_click_count
                    ,sum(if(product_level3 = 'App Ads & Gaming', convert_count, 0))                                                                                                                      AS app_ads_convert_count
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', bpm_dollar_cost, 0))                                                                                                      AS web_ads_bpm_dollar_cost
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', bpm_dollar_grant_cost, 0))                                                                                                AS web_ads_bpm_dollar_grant_cost
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', send_count, 0))                                                                                                           AS web_ads_send_count
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', show_count, 0))                                                                                                           AS web_ads_show_count
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', click_count, 0))                                                                                                          AS web_ads_click_count
                    ,sum(if(product_level3 = 'Web Ads & Open-Loop E-Commerce', convert_count, 0))                                                                                                        AS web_ads_convert_count
                    ,sum(if(product_level3 = 'Lead Ads', bpm_dollar_cost, 0))                                                                                                                            AS lead_ads_bpm_dollar_cost
                    ,sum(if(product_level3 = 'Lead Ads', bpm_dollar_grant_cost, 0))                                                                                                                      AS lead_ads_bpm_dollar_grant_cost
                    ,sum(if(product_level3 = 'Lead Ads', send_count, 0))                                                                                                                                 AS lead_ads_send_count
                    ,sum(if(product_level3 = 'Lead Ads', show_count, 0))                                                                                                                                 AS lead_ads_show_count
                    ,sum(if(product_level3 = 'Lead Ads', click_count, 0))                                                                                                                                AS lead_ads_click_count
                    ,sum(if(product_level3 = 'Lead Ads', convert_count, 0))                                                                                                                              AS lead_ads_convert_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                   AS g_pos_0_to_3_shop_vsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA' AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                          AS g_pos_0_to_3_shop_psa_show_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)' AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                   AS g_pos_0_to_3_shop_lsa_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, send_count, 0))                                                                                                                                   AS g_pos_0_to_5_ad_send_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, show_count, 0))                                                                                                                                   AS g_pos_0_to_5_ad_show_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, click_count, 0))                                                                                                                                  AS g_pos_0_to_5_ad_click_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, convert_count, 0))                                                                                                                                AS g_pos_0_to_5_ad_convert_count
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, bpm_dollar_cost, 0))                                                                                                                              AS g_pos_0_to_5_bpm_dollar_cost
                    ,sum(if(g_pos >= 0 AND g_pos <= 5, bpm_dollar_grant_cost, 0))                                                                                                                        AS g_pos_0_to_5_bpm_dollar_grant_cost
                    --内广
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), send_count, 0))                                                                                                                      AS promote_send_count
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                                                                                      AS promote_show_count
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), click_count, 0))                                                                                                                     AS promote_click_count
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), convert_count, 0))                                                                                                                   AS promote_convert_count
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), bpm_dollar_cost, 0))                                                                                                                 AS promote_bpm_dollar_cost
                    ,sum(if(coalesce(system_origin, 0) IN (51, 70), bpm_dollar_grant_cost, 0))                                                                                                           AS promote_bpm_dollar_grant_cost
                    ,sum(if(g_pos = 0 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                                          AS g_pos_0_shop_ads_show_count_without_pseudo_ads
                    ,sum(if(g_pos >= 0 AND g_pos <= 3 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                          AS g_pos_0_to_3_shop_ads_show_count_without_pseudo_ads
                    ,sum(if(g_pos >= 0 AND g_pos <= 5 AND product_level3 = 'Shop Monetization' AND (roi2_ad_type <> 2 OR roi2_ad_type IS NULL), show_count, 0))                                          AS g_pos_0_to_5_shop_ads_show_count_without_pseudo_ads
                    ,is_high_monetization_value                                                                                                                                                          AS is_high_monetization_value
                    ---外流指标
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general'), show_count, 0))                                                                                                       AS outer_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                            AS outer_promote_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                         AS g_pos_0_to_3_outer_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND g_pos >= 0 AND g_pos <= 3 AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                              AS g_pos_0_to_3_outer_promote_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND g_pos = 0, show_count, 0))                                                                                         AS g_pos_0_outer_show_count
                    ,sum(if(search_tab IN ('musically_general', 'tiktok_general') AND g_pos = 0 AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                              AS g_pos_0_outer_promote_show_count
                    --内流指标
                    ,sum(if(search_tab = 'inner_flow_video' AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                                                  AS inner_promote_show_count
                    ,sum(if(search_tab = 'inner_flow_video' AND g_pos >= 0 AND g_pos <= 3, show_count, 0))                                                                                               AS g_pos_0_to_3_inner_show_count
                    ,sum(if(search_tab = 'inner_flow_video' AND g_pos >= 0 AND g_pos <= 3 AND coalesce(system_origin, 0) IN (51, 70), show_count, 0))                                                    AS g_pos_0_to_3_inner_promote_show_count
                    -- 20250305 新增行业pv 及店铺卡show
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop', show_count, 0))                                                                    AS ole_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment', show_count, 0))                                                       AS travel_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services', show_count, 0))                                                              AS lead_services_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming', show_count, 0))                                                                 AS app_gaming_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Travel and Transportation', show_count, 0))                        AS travel_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media', show_count, 0))         AS ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive', show_count, 0))                                 AS lead_auto_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive', show_count, 0))                                AS lead_unauto_show_without_promote
                    -- 20250505 新增行业convert及dollar_cost
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop', bpm_dollar_cost, 0))                                                               AS ole_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment', bpm_dollar_cost, 0))                                                  AS travel_ent_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services', bpm_dollar_cost, 0))                                                         AS lead_services_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming', bpm_dollar_cost, 0))                                                            AS app_gaming_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Travel and Transportation', bpm_dollar_cost, 0))                                                   AS travel_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media', bpm_dollar_cost, 0))    AS ent_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive', bpm_dollar_cost, 0))                            AS lead_auto_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive', bpm_dollar_cost, 0))                           AS lead_unauto_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop', bpm_dollar_grant_cost, 0))                                                         AS ole_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment', bpm_dollar_grant_cost, 0))                                            AS travel_ent_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services', bpm_dollar_grant_cost, 0))                                                   AS lead_services_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming', bpm_dollar_grant_cost, 0))                                                      AS app_gaming_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Travel and Transportation', bpm_dollar_grant_cost, 0))             AS travel_bpm_dollar_grant_cost_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media'
                             ,bpm_dollar_grant_cost
                             ,0
                         )
                     )                                                                                                                                                                                   AS ent_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive', bpm_dollar_grant_cost, 0))                      AS lead_auto_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive', bpm_dollar_grant_cost, 0))                     AS lead_unauto_bpm_dollar_grant_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop', convert_count, 0))                                                                 AS ole_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment', convert_count, 0))                                                    AS travel_ent_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services', convert_count, 0))                                                           AS lead_services_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming', convert_count, 0))                                                              AS app_gaming_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Travel and Transportation', convert_count, 0))                     AS travel_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media', convert_count, 0))      AS ent_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive', convert_count, 0))                              AS lead_auto_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive', convert_count, 0))                             AS lead_unauto_convert_count_without_promote
                    ,query_vertical.travel_intent
                    ,query_vertical.travel_tag
                    ,query_vertical.ent_intent
                    ,query_vertical.ent_tag
                    ,query_vertical.gaming_intent
                    ,query_vertical.gaming_tag
                    ,query_vertical.auto_intent
                    ,query_vertical.auto_tag
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', bpm_dollar_cost, 0))                                                                                                            AS shop_vsa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA', bpm_dollar_cost, 0))                                                                                                                   AS shop_psa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', bpm_dollar_cost, 0))                                                                                                            AS shop_lsa_bpm_dollar_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', bpm_dollar_grant_cost, 0))                                                                                                      AS shop_vsa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'PSA', bpm_dollar_grant_cost, 0))                                                                                                             AS shop_psa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', bpm_dollar_grant_cost, 0))                                                                                                      AS shop_lsa_bpm_dollar_grant_cost
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', send_count, 0))                                                                                                                 AS shop_vsa_send_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', send_count, 0))                                                                                                                        AS shop_psa_send_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', send_count, 0))                                                                                                                 AS shop_lsa_send_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', show_count, 0))                                                                                                                 AS shop_vsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', show_count, 0))                                                                                                                        AS shop_psa_show_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', show_count, 0))                                                                                                                 AS shop_lsa_show_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', click_count, 0))                                                                                                                AS shop_vsa_click_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', click_count, 0))                                                                                                                       AS shop_psa_click_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', click_count, 0))                                                                                                                AS shop_lsa_click_count
                    ,sum(if(shop_monetization_ads_format = 'VSA (shop)', convert_count, 0))                                                                                                              AS shop_vsa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'PSA', convert_count, 0))                                                                                                                     AS shop_psa_convert_count
                    ,sum(if(shop_monetization_ads_format = 'LSA (shop)', convert_count, 0))                                                                                                              AS shop_lsa_convert_count
                    ,query_vertical.ole_intent
                    ,query_vertical.ole_tag
                    -- 20251218新增区分通直投行业pv
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop' AND search_delivery_type = '2', show_count, 0))                                     AS search_campaign_ole_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND search_delivery_type = '2', show_count, 0))                        AS search_campaign_travel_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND search_delivery_type = '2', show_count, 0))                               AS search_campaign_lead_services_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming' AND search_delivery_type = '2', show_count, 0))                                  AS search_campaign_app_gaming_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Travel and Transportation' AND search_delivery_type = '2'
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_campaign_travel_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media'
                             AND search_delivery_type = '2'
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_campaign_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive' AND search_delivery_type = '2', show_count, 0))  AS search_campaign_lead_auto_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive' AND search_delivery_type = '2', show_count, 0)) AS search_campaign_lead_unauto_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop' AND search_delivery_type = '2' AND g_pos = 0, show_count, 0))                       AS search_campaign_g_pos_0_ole_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND search_delivery_type = '2' AND g_pos = 0, show_count, 0))          AS search_campaign_g_pos_0_travel_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND search_delivery_type = '2' AND g_pos = 0, show_count, 0))                 AS search_campaign_g_pos_0_lead_services_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming' AND search_delivery_type = '2' AND g_pos = 0, show_count, 0))                    AS search_campaign_g_pos_0_app_gaming_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Travel and Transportation' AND search_delivery_type = '2'
                             AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_campaign_g_pos_0_travel_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media'
                             AND search_delivery_type = '2' AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_campaign_g_pos_0_ent_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive' AND search_delivery_type = '2' AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_campaign_g_pos_0_lead_auto_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive' AND search_delivery_type = '2' AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_campaign_g_pos_0_lead_unauto_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop' AND coalesce(search_delivery_type, '0') <> '2', show_count, 0))                     AS search_toggle_ole_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND coalesce(search_delivery_type, '0') <> '2', show_count, 0))        AS search_toggle_travel_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND coalesce(search_delivery_type, '0') <> '2', show_count, 0))               AS search_toggle_lead_services_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming' AND coalesce(search_delivery_type, '0') <> '2', show_count, 0))                  AS search_toggle_app_gaming_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Travel and Transportation'
                             AND coalesce(search_delivery_type, '0') <> '2'
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_travel_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media'
                             AND coalesce(search_delivery_type, '0') <> '2'
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_ent_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive' AND coalesce(search_delivery_type, '0') <> '2'
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_lead_auto_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive' AND coalesce(search_delivery_type, '0') <> '2'
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_lead_unauto_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop' AND coalesce(search_delivery_type, '0') <> '2' AND g_pos = 0, show_count, 0))       AS search_toggle_g_pos_0_ole_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND coalesce(search_delivery_type, '0') <> '2' AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_g_pos_0_travel_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND coalesce(search_delivery_type, '0') <> '2' AND g_pos = 0, show_count, 0)) AS search_toggle_g_pos_0_lead_services_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming' AND coalesce(search_delivery_type, '0') <> '2' AND g_pos = 0, show_count, 0))    AS search_toggle_g_pos_0_app_gaming_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Travel and Transportation'
                             AND coalesce(search_delivery_type, '0') <> '2' AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_g_pos_0_travel_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media'
                             AND coalesce(search_delivery_type, '0') <> '2' AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_g_pos_0_ent_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive' AND coalesce(search_delivery_type, '0') <> '2'
                             AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_g_pos_0_lead_auto_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive' AND coalesce(search_delivery_type, '0') <> '2'
                             AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS search_toggle_g_pos_0_lead_unauto_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Open-Loop' AND g_pos = 0, show_count, 0))                                                      AS g_pos_0_ole_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND g_pos = 0, show_count, 0))                                         AS g_pos_0_travel_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND g_pos = 0, show_count, 0))                                                AS g_pos_0_lead_services_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming' AND g_pos = 0, show_count, 0))                                                   AS g_pos_0_app_gaming_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Travel and Transportation' AND g_pos = 0, show_count, 0))          AS g_pos_0_travel_show_without_promote
                    ,sum(
                         if(
                             coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Travel & Entertainment' AND industry_name_v4_level1 = 'Entertainment and Media' AND g_pos = 0
                             ,show_count
                             ,0
                         )
                     )                                                                                                                                                                                   AS g_pos_0_ent_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 = 'Automotive' AND g_pos = 0, show_count, 0))                   AS g_pos_0_lead_auto_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'Lead & Services' AND industry_name_v4_level1 <> 'Automotive' AND g_pos = 0, show_count, 0))                  AS g_pos_0_lead_unauto_show_without_promote
                    ,query_vertical.fintech_intent
                    ,query_vertical.finserv_intent
                    ,query_vertical.edu_intent
                    ,max(ad_stats.is_textnet_travel)   as       is_textnet_travel
                    ,sum(if(ad_stats.is_textnet_travel = 1, bpm_dollar_cost, 0))                                                                      AS textnet_travel_bpm_dollar_cost
                    ,sum(if(ad_stats.is_textnet_travel = 1, bpm_dollar_grant_cost, 0))                                                                AS textnet_travel_bpm_dollar_grant_cost
                    ,max(ad_stats.is_textnet_hotel)                                                                                                  AS is_textnet_hotel
                    ,sum(if(ad_stats.is_textnet_hotel = 1, bpm_dollar_cost, 0))                                                                       AS textnet_hotel_bpm_dollar_cost
                    ,sum(if(ad_stats.is_textnet_hotel = 1, bpm_dollar_grant_cost, 0))                                                                 AS textnet_hotel_bpm_dollar_grant_cost
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Financial Services', bpm_dollar_cost, 0))                                                                  AS finserv_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming' AND industry_name_v4_level2 = 'Fintech', bpm_dollar_cost, 0))                            AS fintech_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Education', bpm_dollar_cost, 0))                                                                           AS edu_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Financial Services', show_count, 0))                                                                       AS finserv_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming' AND industry_name_v4_level2 = 'Fintech', show_count, 0))                                 AS fintech_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Education', show_count, 0))                                                                                AS edu_show_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Financial Services', convert_count, 0))                                                                    AS finserv_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND reporting_tag_l3_historical = 'App & Gaming' AND industry_name_v4_level2 = 'Fintech', convert_count, 0))                              AS fintech_convert_count_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Education', convert_count, 0))                                                                             AS edu_convert_count_without_promote

                    -- 20260521
                    -- auto
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Automotive', bpm_dollar_cost, 0))                                                                                                                                     as auto_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Automotive' and ad_stats.reporting_tag_l2_historical = 'Branding & Web Traffic', bpm_dollar_cost, 0))                                                                 as brand_and_traffic_auto_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Automotive' and ad_stats.reporting_tag_l2_historical = 'Performance Content & Services', bpm_dollar_cost, 0))                                                         as cns_auto_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Automotive' and ad_stats.reporting_tag_l2_historical = 'Performance Content & Services' and search_delivery_type = '2', bpm_dollar_cost, 0))                          as sc_cns_auto_bpm_dollar_cost_without_promote
                    -- travel
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Travel and Transportation' and ad_stats.reporting_tag_l2_historical = 'Branding & Web Traffic', bpm_dollar_cost, 0))                                                  as brand_and_traffic_travel_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Travel and Transportation' and ad_stats.reporting_tag_l2_historical = 'Performance Content & Services', bpm_dollar_cost, 0))                                          as cns_travel_bpm_dollar_cost_without_promote
                    ,sum(if(coalesce(system_origin, 0) NOT IN (51, 70) AND industry_name_v4_level1 = 'Travel and Transportation' and ad_stats.reporting_tag_l2_historical = 'Performance Content & Services' and search_delivery_type = '2', bpm_dollar_cost, 0))           as sc_cns_travel_bpm_dollar_cost_without_promote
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
                                ,is_experience_intent
                                ,system_origin
                                ,reporting_tag_l1_historical
                                ,reporting_tag_l2_historical
                                ,reporting_tag_l3_historical
                                ,shop_card_ads_show_count
                                ,shop_card_ads_dollar_cost
                                ,shop_card_ads_dollar_grant_cost
                                ,sub_ad_position
                                ,roi2_ad_type
                                ,shop_automation_type
                                ,industry_name_v4_level0
                                ,industry_name_v4_level1
                                ,industry_name_v4_level2
                                ,industry_name_v4_level3
                                ,industry_name_v4_level4
                                ,is_textnet_travel
                                ,is_textnet_hotel
                        FROM    ad_dwd.dwd_search_traffic_ad_stats_di_utc0
                        WHERE   p_date = '${date}'
                        AND     if('{{zone}}' = 'row', 1001, detection_uv) > 1000
                    ) ad_stats
            LEFT JOIN
                    (
                        SELECT   query
                                ,travel_intent
                                ,travel_tag
                                ,ent_intent
                                ,ent_tag
                                ,gaming_intent
                                ,gaming_tag
                                ,auto_intent
                                ,auto_tag
                                ,is_high_monetization_value
                                ,ole_intent
                                ,ole_tag
                                ,fintech_intent
                                ,finserv_intent
                                ,edu_intent
                        FROM    ad_dwa.dwa_search_traffic_query_info_di_utc0
                        WHERE   p_date = '${date}'
                        AND     zone = '{{zone}}'
                    ) query_vertical
            ON      lower(ad_stats.query) = query_vertical.query
            GROUP BY
                    ad_stats.search_id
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
                    ,lvl2_cate_name
                    ,lvl3_cate_name
                    ,is_high_monetization_value
                    ,travel_intent
                    ,travel_tag
                    ,ent_intent
                    ,ent_tag
                    ,gaming_intent
                    ,gaming_tag
                    ,auto_intent
                    ,auto_tag
                    ,ole_intent
                    ,ole_tag
                    ,fintech_intent
                    ,finserv_intent
                    ,edu_intent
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
        ,is_high_monetization_value
        ,travel_intent
        ,travel_tag
        ,ent_intent
        ,ent_tag
        ,gaming_intent
        ,gaming_tag
        ,auto_intent
        ,auto_tag
        ,ole_intent
        ,ole_tag
        ,fintech_intent
        ,finserv_intent
        ,edu_intent
