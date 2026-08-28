-- ********************************************************************
-- Author: gezhipeng
-- CreateTime: 2025-08-21 08:07:20
-- Description:
-- Update: Task Update Description
-- ********************************************************************

WITH ai_search AS (
    SELECT  search_id
    FROM    dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
    WHERE   date = '${date}'
    AND     doc_type IN ('mt_fusion', 'mt_fusion_online')
    AND     position = 0 --首位
    AND     search_result_show_cnt > 0
    GROUP BY
            search_id
)
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 PARTITION (p_date = '${date}', zone)
SELECT   t1.query
        ,t1.search_tab
        ,t1.is_active_search
        ,t1.country_code
        ,t1.app_code
        ,t1.query_lang
        ,t1.search_pv
        ,t1.ad_request_pv
        ,t1.show_valid_pv
        ,t1.bpm_dollar_cost
        ,t1.bpm_dollar_grant_cost
        ,t1.send_count
        ,t1.show_count
        ,t1.click_count
        ,t1.convert_count
        ,NULL AS is_brand
        ,NULL AS is_offensive
        ,NULL AS brand_name
        ,NULL AS parent_brand_name
        ,t1.detection_uv
        ,t1.ads_direct_gmv
        ,t1.ads_gmv
        ,t1.g_pos_0_show_count
        ,t1.g_pos_0_bpm_dollar_cost
        ,t1.g_pos_0_bpm_dollar_grant_cost
        ,t1.g_pos_0_click_count
        ,t1.g_pos_0_shop_ads_show_count
        ,t1.g_pos_0_shop_ads_bpm_dollar_cost
        ,t1.g_pos_0_shop_ads_bpm_dollar_grant_cost
        ,t1.g_pos_0_shop_ads_click_count
        ,t1.g_pos_0_non_shop_ads_show_count
        ,t1.g_pos_0_non_shop_ads_bpm_dollar_cost
        ,t1.g_pos_0_non_shop_ads_bpm_dollar_grant_cost
        ,t1.g_pos_0_non_shop_ads_click_count
        ,t1.g_pos_0_brand_ads_show_count
        ,t1.g_pos_0_brand_ads_bpm_dollar_cost
        ,t1.g_pos_0_brand_ads_bpm_dollar_grant_cost
        ,t1.g_pos_0_brand_ads_click_count
        ,t1.g_pos_0_show_valid_pv
        ,t1.g_pos_0_shop_ads_show_valid_pv
        ,t1.g_pos_0_non_shop_ads_show_valid_pv
        ,t1.g_pos_0_brand_ads_show_valid_pv
        ,t1.ole_ads_show_valid_pv
        ,t1.g_pos_0_ole_ads_show_valid_pv
        ,t1.g_pos_0_to_3_ole_ads_show_valid_pv
        ,t1.g_pos_4_to_9_ole_ads_show_valid_pv
        ,t1.g_pos_10_plus_ole_ads_show_valid_pv
        ,t1.ole_catalog_ads_show_valid_pv
        ,t1.g_pos_0_ole_catalog_ads_show_valid_pv
        ,t1.g_pos_0_to_3_ole_catalog_ads_show_valid_pv
        ,t1.g_pos_4_to_9_ole_catalog_ads_show_valid_pv
        ,t1.g_pos_10_plus_ole_catalog_ads_show_valid_pv
        ,t1.ole_non_catalog_ads_show_valid_pv
        ,t1.g_pos_0_ole_non_catalog_ads_show_valid_pv
        ,t1.g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
        ,t1.g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
        ,t1.g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
        ,t1.ole_video_ads_show_valid_pv
        ,t1.g_pos_0_ole_video_ads_show_valid_pv
        ,t1.g_pos_0_to_3_ole_video_ads_show_valid_pv
        ,t1.g_pos_4_to_9_ole_video_ads_show_valid_pv
        ,t1.g_pos_10_plus_ole_video_ads_show_valid_pv
        ,t1.ole_carousel_ads_show_valid_pv
        ,t1.g_pos_0_ole_carousel_ads_show_valid_pv
        ,t1.g_pos_0_to_3_ole_carousel_ads_show_valid_pv
        ,t1.g_pos_4_to_9_ole_carousel_ads_show_valid_pv
        ,t1.g_pos_10_plus_ole_carousel_ads_show_valid_pv
        ,t1.ole_ads_show_count
        ,t1.g_pos_0_ole_ads_show_count
        ,t1.g_pos_0_to_3_ole_ads_show_count
        ,t1.g_pos_4_to_9_ole_ads_show_count
        ,t1.g_pos_10_plus_ole_ads_show_count
        ,t1.ole_catalog_ads_show_count
        ,t1.g_pos_0_ole_catalog_ads_show_count
        ,t1.g_pos_0_to_3_ole_catalog_ads_show_count
        ,t1.g_pos_4_to_9_ole_catalog_ads_show_count
        ,t1.g_pos_10_plus_ole_catalog_ads_show_count
        ,t1.ole_non_catalog_ads_show_count
        ,t1.g_pos_0_ole_non_catalog_ads_show_count
        ,t1.g_pos_0_to_3_ole_non_catalog_ads_show_count
        ,t1.g_pos_4_to_9_ole_non_catalog_ads_show_count
        ,t1.g_pos_10_plus_ole_non_catalog_ads_show_count
        ,t1.ole_video_ads_show_count
        ,t1.g_pos_0_ole_video_ads_show_count
        ,t1.g_pos_0_to_3_ole_video_ads_show_count
        ,t1.g_pos_4_to_9_ole_video_ads_show_count
        ,t1.g_pos_10_plus_ole_video_ads_show_count
        ,t1.ole_carousel_ads_show_count
        ,t1.g_pos_0_ole_carousel_ads_show_count
        ,t1.g_pos_0_to_3_ole_carousel_ads_show_count
        ,t1.g_pos_4_to_9_ole_carousel_ads_show_count
        ,t1.g_pos_10_plus_ole_carousel_ads_show_count
        ,t1.ole_ads_dollar_cost
        ,t1.g_pos_0_ole_ads_dollar_cost
        ,t1.g_pos_0_to_3_ole_ads_dollar_cost
        ,t1.g_pos_4_to_9_ole_ads_dollar_cost
        ,t1.g_pos_10_plus_ole_ads_dollar_cost
        ,t1.ole_catalog_ads_dollar_cost
        ,t1.g_pos_0_ole_catalog_ads_dollar_cost
        ,t1.g_pos_0_to_3_ole_catalog_ads_dollar_cost
        ,t1.g_pos_4_to_9_ole_catalog_ads_dollar_cost
        ,t1.g_pos_10_plus_ole_catalog_ads_dollar_cost
        ,t1.ole_non_catalog_ads_dollar_cost
        ,t1.g_pos_0_ole_non_catalog_ads_dollar_cost
        ,t1.g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
        ,t1.g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
        ,t1.g_pos_10_plus_ole_non_catalog_ads_dollar_cost
        ,t1.ole_video_ads_dollar_cost
        ,t1.g_pos_0_ole_video_ads_dollar_cost
        ,t1.g_pos_0_to_3_ole_video_ads_dollar_cost
        ,t1.g_pos_4_to_9_ole_video_ads_dollar_cost
        ,t1.g_pos_10_plus_ole_video_ads_dollar_cost
        ,t1.ole_carousel_ads_dollar_cost
        ,t1.g_pos_0_ole_carousel_ads_dollar_cost
        ,t1.g_pos_0_to_3_ole_carousel_ads_dollar_cost
        ,t1.g_pos_4_to_9_ole_carousel_ads_dollar_cost
        ,t1.g_pos_10_plus_ole_carousel_ads_dollar_cost
        ,t1.ole_ads_dollar_revenue
        ,t1.g_pos_0_ole_ads_dollar_revenue
        ,t1.g_pos_0_to_3_ole_ads_dollar_revenue
        ,t1.g_pos_4_to_9_ole_ads_dollar_revenue
        ,t1.g_pos_10_plus_ole_ads_dollar_revenue
        ,t1.ole_catalog_ads_dollar_revenue
        ,t1.g_pos_0_ole_catalog_ads_dollar_revenue
        ,t1.g_pos_0_to_3_ole_catalog_ads_dollar_revenue
        ,t1.g_pos_4_to_9_ole_catalog_ads_dollar_revenue
        ,t1.g_pos_10_plus_ole_catalog_ads_dollar_revenue
        ,t1.ole_non_catalog_ads_dollar_revenue
        ,t1.g_pos_0_ole_non_catalog_ads_dollar_revenue
        ,t1.g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
        ,t1.g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
        ,t1.g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
        ,t1.ole_video_ads_dollar_revenue
        ,t1.g_pos_0_ole_video_ads_dollar_revenue
        ,t1.g_pos_0_to_3_ole_video_ads_dollar_revenue
        ,t1.g_pos_4_to_9_ole_video_ads_dollar_revenue
        ,t1.g_pos_10_plus_ole_video_ads_dollar_revenue
        ,t1.ole_carousel_ads_dollar_revenue
        ,t1.g_pos_0_ole_carousel_ads_dollar_revenue
        ,t1.g_pos_0_to_3_ole_carousel_ads_dollar_revenue
        ,t1.g_pos_4_to_9_ole_carousel_ads_dollar_revenue
        ,t1.g_pos_10_plus_ole_carousel_ads_dollar_revenue
        ,t1.label_level1
        ,t1.label_level2
        ,t1.label_level3
        ,t1.label_level4
        ,t1.label_level5
        ,t1.ecom_intent_cate
        ,t1.is_experience_intent
        ,t1.is_high_monetization_value
        ,t1.travel_intent
        ,t1.travel_tag
        ,t1.ent_intent
        ,t1.ent_tag
        ,t1.gaming_intent
        ,t1.gaming_tag
        ,t1.auto_intent
        ,t1.auto_tag
        ,t1.ole_intent
        ,t1.ole_tag
        ,t1.fintech_intent
        ,t1.fintech_tag
        ,t1.finserv_intent
        ,t1.finserv_tag
        ,t1.edu_intent
        ,t1.edu_tag
        ,t1.query_category_list_level1_name
        ,t1.query_category_list_level2_name
        ,t1.query_category_list_level3_name
        ,t1.ios_os_search_pv
        ,t1.android_os_search_pv
        ,t1.others_os_search_pv
        ,t1.is_local_service_poi_strong_intent
        ,t1.is_time_sensitive_intent
        ,t1.ai_search_pv
        ,t1.ai_search_show_valid_pv
        ,t1.ai_search_bpm_dollar_cost
        ,t1.ai_search_bpm_dollar_grant_cost
        ,t1.pseudo_ads_show_count
        ,t1.g_pos_0_pseudo_ads_show_count
        ,t1.g_pos_0_to_3_pseudo_ads_show_count
        ,t1.g_pos_0_to_3_shop_ads_show_count
        ,t1.search_campaign_dollar_revenue
        ,t1.show_valid_pv_without_pseudo
        ,t1.g_pos_0_show_valid_pv_without_pseudo
        ,t1.g_pos_0_to_3_show_valid_pv
        ,t1.g_pos_0_to_3_show_valid_pv_without_pseudo
        ,t1.shop_ads_show_valid_pv
        ,t1.shop_ads_show_valid_pv_without_pseudo
        ,t1.g_pos_0_shop_ads_show_valid_pv_without_pseudo
        ,t1.g_pos_0_to_3_shop_ads_show_valid_pv
        ,t1.g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo

        ,t1.search_uv
        ,t1.after_feed_search_cnt
        ,t1.recom_search_cnt
        ,t1.keyword_search_cnt
        ,t1.comment_related_search_cnt
        ,t1.comment_highlighted_search_cnt
        ,t1.feedbar_search_cnt
        ,t1.rs_search_cnt
        ,t1.cs_search_cnt
        ,t1.sug_search_cnt
        ,t1.normal_and_sug_search_cnt
        ,t1.realizable_search_cnt
        ,t1.search_content_search_cnt
        ,t1.total_play_cnt
        ,t1.total_duration
        ,t1.distinct_video_played_cnt
        ,t1.enter_personal_detail_cnt
        ,t1.enter_music_detail_cnt
        ,t1.enter_tag_detail_cnt
        ,t1.enter_product_detail_cnt
        ---分区字段
        ,t1.zone
FROM    (
            SELECT   lower(main.query)                                                                                                                AS query
                    ,search_tab
                    ,if(search_new_source IN ('normal_search', 'search_sug', 'search_history', 'voice_input', 'interest_point_module'), 1, 0)         AS is_active_search
                    ,country_code
                    ,app_code
                    ,max(query_lang)                                                                                                                  AS query_lang
                    ,count(IF(is_user_search = 1, main.search_id, NULL))                                                                              AS search_pv
                    ,count(IF(is_ad_search = 1, main.search_id, NULL))                                                                                AS ad_request_pv
                    ,count(IF(is_valid_request = 1 AND show_count > 0, main.search_id, NULL))                                                         AS show_valid_pv
                    ,SUM(bpm_dollar_cost)                                                                                                             AS bpm_dollar_cost
                    ,SUM(bpm_dollar_grant_cost)                                                                                                       AS bpm_dollar_grant_cost
                    ,SUM(send_count)                                                                                                                  AS send_count
                    ,SUM(show_count)                                                                                                                  AS show_count
                    ,SUM(click_count)                                                                                                                 AS click_count
                    ,SUM(convert_count)                                                                                                               AS convert_count
                    ,count(DISTINCT uid)                                                                                                              AS detection_uv
                    ,sum(ads_direct_gmv)                                                                                                              AS ads_direct_gmv
                    ,sum(ads_gmv)                                                                                                                     AS ads_gmv
                    ,sum(g_pos_0_show_count)                                                                                                          AS g_pos_0_show_count
                    ,sum(g_pos_0_bpm_dollar_cost)                                                                                                     AS g_pos_0_bpm_dollar_cost
                    ,sum(g_pos_0_bpm_dollar_grant_cost)                                                                                               AS g_pos_0_bpm_dollar_grant_cost
                    ,sum(g_pos_0_click_count)                                                                                                         AS g_pos_0_click_count
                    ,sum(g_pos_0_shop_ads_show_count)                                                                                                 AS g_pos_0_shop_ads_show_count
                    ,sum(g_pos_0_shop_ads_bpm_dollar_cost)                                                                                            AS g_pos_0_shop_ads_bpm_dollar_cost
                    ,sum(g_pos_0_shop_ads_bpm_dollar_grant_cost)                                                                                      AS g_pos_0_shop_ads_bpm_dollar_grant_cost
                    ,sum(g_pos_0_shop_ads_click_count)                                                                                                AS g_pos_0_shop_ads_click_count
                    ,sum(g_pos_0_non_shop_ads_show_count)                                                                                             AS g_pos_0_non_shop_ads_show_count
                    ,sum(g_pos_0_non_shop_ads_bpm_dollar_cost)                                                                                        AS g_pos_0_non_shop_ads_bpm_dollar_cost
                    ,sum(g_pos_0_non_shop_ads_bpm_dollar_grant_cost)                                                                                  AS g_pos_0_non_shop_ads_bpm_dollar_grant_cost
                    ,sum(g_pos_0_non_shop_ads_click_count)                                                                                            AS g_pos_0_non_shop_ads_click_count
                    ,sum(g_pos_0_brand_ads_show_count)                                                                                                AS g_pos_0_brand_ads_show_count
                    ,sum(g_pos_0_brand_ads_bpm_dollar_cost)                                                                                           AS g_pos_0_brand_ads_bpm_dollar_cost
                    ,sum(g_pos_0_brand_ads_bpm_dollar_grant_cost)                                                                                     AS g_pos_0_brand_ads_bpm_dollar_grant_cost
                    ,sum(g_pos_0_brand_ads_click_count)                                                                                               AS g_pos_0_brand_ads_click_count
                    ,count(IF(is_valid_request = 1 AND g_pos_0_show_count > 0, main.search_id, NULL))                                                 AS g_pos_0_show_valid_pv
                    ,count(IF(is_valid_request = 1 AND g_pos_0_shop_ads_show_count > 0, main.search_id, NULL))                                        AS g_pos_0_shop_ads_show_valid_pv
                    ,count(IF(is_valid_request = 1 AND g_pos_0_non_shop_ads_show_count > 0, main.search_id, NULL))                                    AS g_pos_0_non_shop_ads_show_valid_pv
                    ,count(IF(is_valid_request = 1 AND g_pos_0_brand_ads_show_count > 0, main.search_id, NULL))                                       AS g_pos_0_brand_ads_show_valid_pv
                    ,count(if(ole_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                                 AS ole_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                         AS g_pos_0_ole_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                    AS g_pos_0_to_3_ole_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                    AS g_pos_4_to_9_ole_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                   AS g_pos_10_plus_ole_ads_show_valid_pv
                    ,count(if(ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                         AS ole_catalog_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                 AS g_pos_0_ole_catalog_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                            AS g_pos_0_to_3_ole_catalog_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                            AS g_pos_4_to_9_ole_catalog_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                           AS g_pos_10_plus_ole_catalog_ads_show_valid_pv
                    ,count(if(ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                     AS ole_non_catalog_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                             AS g_pos_0_ole_non_catalog_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                        AS g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                        AS g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                       AS g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
                    ,count(if(ole_video_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                           AS ole_video_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_video_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                   AS g_pos_0_ole_video_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_video_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                              AS g_pos_0_to_3_ole_video_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_video_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                              AS g_pos_4_to_9_ole_video_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_video_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                             AS g_pos_10_plus_ole_video_ads_show_valid_pv
                    ,count(if(ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                        AS ole_carousel_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                                AS g_pos_0_ole_carousel_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                           AS g_pos_0_to_3_ole_carousel_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                           AS g_pos_4_to_9_ole_carousel_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main.search_id, NULL))                          AS g_pos_10_plus_ole_carousel_ads_show_valid_pv
                    ,sum(ole_ads_show_count)                                                                                                          AS ole_ads_show_count
                    ,sum(g_pos_0_ole_ads_show_count)                                                                                                  AS g_pos_0_ole_ads_show_count
                    ,sum(g_pos_0_to_3_ole_ads_show_count)                                                                                             AS g_pos_0_to_3_ole_ads_show_count
                    ,sum(g_pos_4_to_9_ole_ads_show_count)                                                                                             AS g_pos_4_to_9_ole_ads_show_count
                    ,sum(g_pos_10_plus_ole_ads_show_count)                                                                                            AS g_pos_10_plus_ole_ads_show_count
                    ,sum(ole_catalog_ads_show_count)                                                                                                  AS ole_catalog_ads_show_count
                    ,sum(g_pos_0_ole_catalog_ads_show_count)                                                                                          AS g_pos_0_ole_catalog_ads_show_count
                    ,sum(g_pos_0_to_3_ole_catalog_ads_show_count)                                                                                     AS g_pos_0_to_3_ole_catalog_ads_show_count
                    ,sum(g_pos_4_to_9_ole_catalog_ads_show_count)                                                                                     AS g_pos_4_to_9_ole_catalog_ads_show_count
                    ,sum(g_pos_10_plus_ole_catalog_ads_show_count)                                                                                    AS g_pos_10_plus_ole_catalog_ads_show_count
                    ,sum(ole_non_catalog_ads_show_count)                                                                                              AS ole_non_catalog_ads_show_count
                    ,sum(g_pos_0_ole_non_catalog_ads_show_count)                                                                                      AS g_pos_0_ole_non_catalog_ads_show_count
                    ,sum(g_pos_0_to_3_ole_non_catalog_ads_show_count)                                                                                 AS g_pos_0_to_3_ole_non_catalog_ads_show_count
                    ,sum(g_pos_4_to_9_ole_non_catalog_ads_show_count)                                                                                 AS g_pos_4_to_9_ole_non_catalog_ads_show_count
                    ,sum(g_pos_10_plus_ole_non_catalog_ads_show_count)                                                                                AS g_pos_10_plus_ole_non_catalog_ads_show_count
                    ,sum(ole_video_ads_show_count)                                                                                                    AS ole_video_ads_show_count
                    ,sum(g_pos_0_ole_video_ads_show_count)                                                                                            AS g_pos_0_ole_video_ads_show_count
                    ,sum(g_pos_0_to_3_ole_video_ads_show_count)                                                                                       AS g_pos_0_to_3_ole_video_ads_show_count
                    ,sum(g_pos_4_to_9_ole_video_ads_show_count)                                                                                       AS g_pos_4_to_9_ole_video_ads_show_count
                    ,sum(g_pos_10_plus_ole_video_ads_show_count)                                                                                      AS g_pos_10_plus_ole_video_ads_show_count
                    ,sum(ole_carousel_ads_show_count)                                                                                                 AS ole_carousel_ads_show_count
                    ,sum(g_pos_0_ole_carousel_ads_show_count)                                                                                         AS g_pos_0_ole_carousel_ads_show_count
                    ,sum(g_pos_0_to_3_ole_carousel_ads_show_count)                                                                                    AS g_pos_0_to_3_ole_carousel_ads_show_count
                    ,sum(g_pos_4_to_9_ole_carousel_ads_show_count)                                                                                    AS g_pos_4_to_9_ole_carousel_ads_show_count
                    ,sum(g_pos_10_plus_ole_carousel_ads_show_count)                                                                                   AS g_pos_10_plus_ole_carousel_ads_show_count
                    ,sum(ole_ads_dollar_cost)                                                                                                         AS ole_ads_dollar_cost
                    ,sum(g_pos_0_ole_ads_dollar_cost)                                                                                                 AS g_pos_0_ole_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_ads_dollar_cost)                                                                                            AS g_pos_0_to_3_ole_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_ads_dollar_cost)                                                                                            AS g_pos_4_to_9_ole_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_ads_dollar_cost)                                                                                           AS g_pos_10_plus_ole_ads_dollar_cost
                    ,sum(ole_catalog_ads_dollar_cost)                                                                                                 AS ole_catalog_ads_dollar_cost
                    ,sum(g_pos_0_ole_catalog_ads_dollar_cost)                                                                                         AS g_pos_0_ole_catalog_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_cost)                                                                                    AS g_pos_0_to_3_ole_catalog_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_cost)                                                                                    AS g_pos_4_to_9_ole_catalog_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_catalog_ads_dollar_cost)                                                                                   AS g_pos_10_plus_ole_catalog_ads_dollar_cost
                    ,sum(ole_non_catalog_ads_dollar_cost)                                                                                             AS ole_non_catalog_ads_dollar_cost
                    ,sum(g_pos_0_ole_non_catalog_ads_dollar_cost)                                                                                     AS g_pos_0_ole_non_catalog_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_cost)                                                                                AS g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_cost)                                                                                AS g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_cost)                                                                               AS g_pos_10_plus_ole_non_catalog_ads_dollar_cost
                    ,sum(ole_video_ads_dollar_cost)                                                                                                   AS ole_video_ads_dollar_cost
                    ,sum(g_pos_0_ole_video_ads_dollar_cost)                                                                                           AS g_pos_0_ole_video_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_video_ads_dollar_cost)                                                                                      AS g_pos_0_to_3_ole_video_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_video_ads_dollar_cost)                                                                                      AS g_pos_4_to_9_ole_video_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_video_ads_dollar_cost)                                                                                     AS g_pos_10_plus_ole_video_ads_dollar_cost
                    ,sum(ole_carousel_ads_dollar_cost)                                                                                                AS ole_carousel_ads_dollar_cost
                    ,sum(g_pos_0_ole_carousel_ads_dollar_cost)                                                                                        AS g_pos_0_ole_carousel_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_cost)                                                                                   AS g_pos_0_to_3_ole_carousel_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_cost)                                                                                   AS g_pos_4_to_9_ole_carousel_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_carousel_ads_dollar_cost)                                                                                  AS g_pos_10_plus_ole_carousel_ads_dollar_cost
                    ,sum(ole_ads_dollar_revenue)                                                                                                      AS ole_ads_dollar_revenue
                    ,sum(g_pos_0_ole_ads_dollar_revenue)                                                                                              AS g_pos_0_ole_ads_dollar_revenue
                    ,sum(g_pos_0_to_3_ole_ads_dollar_revenue)                                                                                         AS g_pos_0_to_3_ole_ads_dollar_revenue
                    ,sum(g_pos_4_to_9_ole_ads_dollar_revenue)                                                                                         AS g_pos_4_to_9_ole_ads_dollar_revenue
                    ,sum(g_pos_10_plus_ole_ads_dollar_revenue)                                                                                        AS g_pos_10_plus_ole_ads_dollar_revenue
                    ,sum(ole_catalog_ads_dollar_revenue)                                                                                              AS ole_catalog_ads_dollar_revenue
                    ,sum(g_pos_0_ole_catalog_ads_dollar_revenue)                                                                                      AS g_pos_0_ole_catalog_ads_dollar_revenue
                    ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_revenue)                                                                                 AS g_pos_0_to_3_ole_catalog_ads_dollar_revenue
                    ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_revenue)                                                                                 AS g_pos_4_to_9_ole_catalog_ads_dollar_revenue
                    ,sum(g_pos_10_plus_ole_catalog_ads_dollar_revenue)                                                                                AS g_pos_10_plus_ole_catalog_ads_dollar_revenue
                    ,sum(ole_non_catalog_ads_dollar_revenue)                                                                                          AS ole_non_catalog_ads_dollar_revenue
                    ,sum(g_pos_0_ole_non_catalog_ads_dollar_revenue)                                                                                  AS g_pos_0_ole_non_catalog_ads_dollar_revenue
                    ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue)                                                                             AS g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
                    ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue)                                                                             AS g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
                    ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_revenue)                                                                            AS g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
                    ,sum(ole_video_ads_dollar_revenue)                                                                                                AS ole_video_ads_dollar_revenue
                    ,sum(g_pos_0_ole_video_ads_dollar_revenue)                                                                                        AS g_pos_0_ole_video_ads_dollar_revenue
                    ,sum(g_pos_0_to_3_ole_video_ads_dollar_revenue)                                                                                   AS g_pos_0_to_3_ole_video_ads_dollar_revenue
                    ,sum(g_pos_4_to_9_ole_video_ads_dollar_revenue)                                                                                   AS g_pos_4_to_9_ole_video_ads_dollar_revenue
                    ,sum(g_pos_10_plus_ole_video_ads_dollar_revenue)                                                                                  AS g_pos_10_plus_ole_video_ads_dollar_revenue
                    ,sum(ole_carousel_ads_dollar_revenue)                                                                                             AS ole_carousel_ads_dollar_revenue
                    ,sum(g_pos_0_ole_carousel_ads_dollar_revenue)                                                                                     AS g_pos_0_ole_carousel_ads_dollar_revenue
                    ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_revenue)                                                                                AS g_pos_0_to_3_ole_carousel_ads_dollar_revenue
                    ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_revenue)                                                                                AS g_pos_4_to_9_ole_carousel_ads_dollar_revenue
                    ,sum(g_pos_10_plus_ole_carousel_ads_dollar_revenue)                                                                               AS g_pos_10_plus_ole_carousel_ads_dollar_revenue
                    ,max(label_level1)                                                                                                                AS label_level1
                    ,max(label_level2)                                                                                                                AS label_level2
                    ,max(label_level3)                                                                                                                AS label_level3
                    ,max(label_level4)                                                                                                                AS label_level4
                    ,max(label_level5)                                                                                                                AS label_level5
                    ,max(ecom_intent_cate)                                                                                                            AS ecom_intent_cate
                    ,max(is_experience_intent)                                                                                                        AS is_experience_intent
                    ,max(is_high_monetization_value)                                                                                                  AS is_high_monetization_value
                    ,max(travel_intent)                                                                                                               AS travel_intent
                    ,max(travel_tag)                                                                                                                  AS travel_tag
                    ,max(ent_intent)                                                                                                                  AS ent_intent
                    ,max(ent_tag)                                                                                                                     AS ent_tag
                    ,max(gaming_intent)                                                                                                               AS gaming_intent
                    ,max(gaming_tag)                                                                                                                  AS gaming_tag
                    ,max(auto_intent)                                                                                                                 AS auto_intent
                    ,max(auto_tag)                                                                                                                    AS auto_tag
                    ,max(ole_intent)                                                                                                                  AS ole_intent
                    ,max(ole_tag)                                                                                                                     AS ole_tag
                    ,max(fintech_intent)                                                                                                              AS fintech_intent
                    ,max(fintech_tag)                                                                                                                 AS fintech_tag
                    ,max(finserv_intent)                                                                                                              AS finserv_intent
                    ,max(finserv_tag)                                                                                                                 AS finserv_tag
                    ,max(edu_intent)                                                                                                                  AS edu_intent
                    ,max(edu_tag)                                                                                                                     AS edu_tag
                    ,max(query_category_list_level1_name)                                                                                             AS query_category_list_level1_name
                    ,max(query_category_list_level2_name)                                                                                             AS query_category_list_level2_name
                    ,max(query_category_list_level3_name)                                                                                             AS query_category_list_level3_name
                    ,count(IF(is_user_search = 1 AND platform IN ('iphone', 'ios', 'ipad', '2', '4', '6'), main.search_id, NULL))                     AS ios_os_search_pv
                    ,count(IF(is_user_search = 1 AND platform IN ('android', '1'), main.search_id, NULL))                                             AS android_os_search_pv
                    ,count(IF(is_user_search = 1 AND platform NOT IN ('iphone', 'ios', 'ipad', '2', '4', '6', 'android', '1'), main.search_id, NULL)) AS others_os_search_pv
                    ,max(is_local_service_poi_strong_intent)                                                                                          AS is_local_service_poi_strong_intent
                    ,max(is_time_sensitive_intent)                                                                                                    AS is_time_sensitive_intent
                    ,count(IF(ai_search.search_id IS NOT NULL, main.search_id, NULL))                                                                 AS ai_search_pv
                    ,count(IF(ai_search.search_id IS NOT NULL AND is_valid_request = 1 AND show_count > 0, main.search_id, NULL))                     AS ai_search_show_valid_pv
                    ,SUM(IF(ai_search.search_id IS NOT NULL, bpm_dollar_cost, 0))                                                                     AS ai_search_bpm_dollar_cost
                    ,SUM(IF(ai_search.search_id IS NOT NULL, bpm_dollar_grant_cost, 0))                                                               AS ai_search_bpm_dollar_grant_cost
                    ,sum(pseudo_ads_show_count)                                                                                                                     as pseudo_ads_show_count
                    ,sum(g_pos_0_pseudo_ads_show_count)                                                                                                             as g_pos_0_pseudo_ads_show_count
                    ,sum(g_pos_0_to_3_pseudo_ads_show_count)                                                                                                        as g_pos_0_to_3_pseudo_ads_show_count
                    ,sum(g_pos_0_to_3_shop_ads_show_count)                                                                                                          as g_pos_0_to_3_shop_ads_show_count
                    ,sum(search_campaign_dollar_revenue)                                                                                                            as search_campaign_dollar_revenue
                    ,count(IF(is_valid_request = 1 AND show_count-pseudo_ads_show_count > 0, main.search_id, NULL))                                                 AS show_valid_pv_without_pseudo
                    ,count(IF(is_valid_request = 1 AND g_pos_0_show_count-g_pos_0_pseudo_ads_show_count > 0, main.search_id, NULL))                                 AS g_pos_0_show_valid_pv_without_pseudo
                    ,count(IF(is_valid_request = 1 AND g_pos_0_to_3_show_count > 0, main.search_id, NULL))                                                          AS g_pos_0_to_3_show_valid_pv
                    ,count(IF(is_valid_request = 1 AND g_pos_0_to_3_show_count-g_pos_0_to_3_pseudo_ads_show_count > 0, main.search_id, NULL))                       AS g_pos_0_to_3_show_valid_pv_without_pseudo
                    ,count(IF(is_valid_request = 1 AND shop_ads_show_count>0, main.search_id, NULL))                                                                AS shop_ads_show_valid_pv
                    ,count(IF(is_valid_request = 1 AND shop_ads_show_count-pseudo_ads_show_count>0, main.search_id, NULL))                                          AS shop_ads_show_valid_pv_without_pseudo
                    ,count(IF(is_valid_request = 1 AND g_pos_0_shop_ads_show_count-g_pos_0_pseudo_ads_show_count > 0, main.search_id, NULL))                        AS g_pos_0_shop_ads_show_valid_pv_without_pseudo
                    ,count(IF(is_valid_request = 1 AND g_pos_0_to_3_shop_ads_show_count>0, main.search_id, NULL))                                                   AS g_pos_0_to_3_shop_ads_show_valid_pv
                    ,count(IF(is_valid_request = 1 AND g_pos_0_to_3_shop_ads_show_count-g_pos_0_to_3_pseudo_ads_show_count>0, main.search_id, NULL))                AS g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo

                    ,count(DISTINCT IF(is_user_search = 1, main.device_id, NULL))                                                                       AS search_uv
                    ,count(IF(is_user_search = 1 AND COALESCE(is_search_after_feed, 0) = 1, main.search_id, NULL))                                      AS after_feed_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source = 'recom_search', main.search_id, NULL))                                        AS recom_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source = 'default_search_keyword', main.search_id, NULL))                              AS keyword_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source = 'comment_related_search', main.search_id, NULL))                              AS comment_related_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source = 'comment_highlighted_words', main.search_id, NULL))                           AS comment_highlighted_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source = 'related_search_anchor_v2', main.search_id, NULL))                            AS feedbar_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source = 'related_search_keyword', main.search_id, NULL))                              AS rs_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source = 'click_recom', main.search_id, NULL))                                         AS cs_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source = 'search_sug', main.search_id, NULL))                                          AS sug_search_cnt
                    ,count(IF(is_user_search = 1 AND search_new_source IN ('search_sug', 'normal_search'), main.search_id, NULL))                      AS normal_and_sug_search_cnt
                    ,count(IF(is_user_search = 1 AND COALESCE(is_realizable_search, 0) = 1, main.search_id, NULL))                                     AS realizable_search_cnt
                    ,count(IF(is_user_search = 1 AND COALESCE(is_search_person, 0) = 0, main.search_id, NULL))                                         AS search_content_search_cnt
                    ,sum(total_play_cnt)                                                                                                               AS total_play_cnt
                    ,sum(total_duration)                                                                                                               AS total_duration
                    ,sum(distinct_video_played_cnt)                                                                                                    AS distinct_video_played_cnt
                    ,sum(enter_personal_detail_cnt)                                                                                                    AS enter_personal_detail_cnt
                    ,sum(enter_music_detail_cnt)                                                                                                       AS enter_music_detail_cnt
                    ,sum(enter_tag_detail_cnt)                                                                                                         AS enter_tag_detail_cnt
                    ,sum(enter_product_detail_cnt)                                                                                                     AS enter_product_detail_cnt
                    ,'row'                                                                                                                            AS zone
            FROM    ad_dwd.dwd_overseas_search_pv_detail_daily_utc0 main
            LEFT JOIN
                    ai_search
            ON      main.search_id = ai_search.search_id
            LEFT JOIN
                    (
                        SELECT   query
                                ,label_level1
                                ,label_level2
                                ,label_level3
                                ,label_level4
                                ,label_level5
                                ,ecom_intent_cate
                                ,is_experience_intent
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
                                ,fintech_tag
                                ,finserv_intent
                                ,finserv_tag
                                ,edu_intent
                                ,edu_tag
                                ,query_category_list_level1_name
                                ,query_category_list_level2_name
                                ,query_category_list_level3_name
                                ,is_local_service_poi_strong_intent
                                ,is_time_sensitive_intent
                        FROM    ad_dwa.dwa_search_traffic_query_info_di_utc0
                        WHERE   p_date = '${date}'
                        AND     zone = 'row'
                    ) query_label
            ON      lower(main.query) = query_label.query
            WHERE   p_date = '${date}'
            GROUP BY
                    lower(main.query)
                    ,search_tab
                    ,if(search_new_source IN ('normal_search', 'search_sug', 'search_history', 'voice_input', 'interest_point_module'), 1, 0)
                    ,country_code
                    ,app_code
            UNION ALL
            SELECT   query
                    ,search_tab
                    ,is_active_search
                    ,country_code
                    ,app_code
                    ,query_lang
                    ,l200d_search_pv - l199d_search_pv                                                                                   AS search_pv
                    ,l200d_ad_request_pv - l99d_ad_request_pv                                                                            AS ad_request_pv -- 合规写错字段名了，成本太高，字段不搞频使用,就不改了。本质是l199d ad request pv
                    ,l200d_show_valid_pv - l199d_show_valid_pv                                                                           AS show_valid_pv
                    ,l200d_bpm_dollar_cost - l199d_bpm_dollar_cost                                                                       AS bpm_dollar_cost
                    ,l200d_bpm_dollar_grant_cost - l199d_bpm_dollar_grant_cost                                                           AS bpm_dollar_grant_cost
                    ,l200d_send_count - l199d_send_count                                                                                 AS send_count
                    ,l200d_show_count - l199d_show_count                                                                                 AS show_count
                    ,l200d_click_count - l199d_click_count                                                                               AS click_count
                    ,l200d_convert_count - l199d_convert_count                                                                           AS convert_count
                    ,detection_uv
                    ,l200d_ads_direct_gmv - l199d_ads_direct_gmv                                                                         AS ads_direct_gmv
                    ,l200d_ads_gmv - l199d_ads_gmv                                                                                       AS ads_gmv
                    ,l200d_g_pos_0_show_count - l199d_g_pos_0_show_count                                                                 AS g_pos_0_show_count
                    ,l200d_g_pos_0_bpm_dollar_cost - l199d_g_pos_0_bpm_dollar_cost                                                       AS g_pos_0_bpm_dollar_cost
                    ,l200d_g_pos_0_bpm_dollar_grant_cost - l199d_g_pos_0_bpm_dollar_grant_cost                                           AS g_pos_0_bpm_dollar_grant_cost
                    ,l200d_g_pos_0_click_count - l199d_g_pos_0_click_count                                                               AS g_pos_0_click_count
                    ,l200d_g_pos_0_shop_ads_show_count - l199d_g_pos_0_shop_ads_show_count                                               AS g_pos_0_shop_ads_show_count
                    ,l200d_g_pos_0_shop_ads_bpm_dollar_cost - l199d_g_pos_0_shop_ads_bpm_dollar_cost                                     AS g_pos_0_shop_ads_bpm_dollar_cost
                    ,l200d_g_pos_0_shop_ads_bpm_dollar_grant_cost - l199d_g_pos_0_shop_ads_bpm_dollar_grant_cost                         AS g_pos_0_shop_ads_bpm_dollar_grant_cost
                    ,l200d_g_pos_0_shop_ads_click_count - l199d_g_pos_0_shop_ads_click_count                                             AS g_pos_0_shop_ads_click_count
                    ,l200d_g_pos_0_non_shop_ads_show_count - l199d_g_pos_0_non_shop_ads_show_count                                       AS g_pos_0_non_shop_ads_show_count
                    ,l200d_g_pos_0_non_shop_ads_bpm_dollar_cost - l199d_g_pos_0_non_shop_ads_bpm_dollar_cost                             AS g_pos_0_non_shop_ads_bpm_dollar_cost
                    ,l200d_g_pos_0_non_shop_ads_bpm_dollar_grant_cost - l199d_g_pos_0_non_shop_ads_bpm_dollar_grant_cost                 AS g_pos_0_non_shop_ads_bpm_dollar_grant_cost
                    ,l200d_g_pos_0_non_shop_ads_click_count - l199d_g_pos_0_non_shop_ads_click_count                                     AS g_pos_0_non_shop_ads_click_count
                    ,l200d_g_pos_0_brand_ads_show_count - l199d_g_pos_0_brand_ads_show_count                                             AS g_pos_0_brand_ads_show_count
                    ,l200d_g_pos_0_brand_ads_bpm_dollar_cost - l199d_g_pos_0_brand_ads_bpm_dollar_cost                                   AS g_pos_0_brand_ads_bpm_dollar_cost
                    ,l200d_g_pos_0_brand_ads_bpm_dollar_grant_cost - l199d_g_pos_0_brand_ads_bpm_dollar_grant_cost                       AS g_pos_0_brand_ads_bpm_dollar_grant_cost
                    ,l200d_g_pos_0_brand_ads_click_count - l199d_g_pos_0_brand_ads_click_count                                           AS g_pos_0_brand_ads_click_count
                    ,l200d_g_pos_0_show_valid_pv - l199d_g_pos_0_show_valid_pv                                                           AS g_pos_0_show_valid_pv
                    ,l200d_g_pos_0_shop_ads_show_valid_pv - l199d_g_pos_0_shop_ads_show_valid_pv                                         AS g_pos_0_shop_ads_show_valid_pv
                    ,l200d_g_pos_0_non_shop_ads_show_valid_pv - l199d_g_pos_0_non_shop_ads_show_valid_pv                                 AS g_pos_0_non_shop_ads_show_valid_pv
                    ,l200d_g_pos_0_brand_ads_show_valid_pv - l199d_g_pos_0_brand_ads_show_valid_pv                                       AS g_pos_0_brand_ads_show_valid_pv
                    --新增OLE指标
                    ,l200d_ole_ads_show_valid_pv - l199d_ole_ads_show_valid_pv                                                           AS ole_ads_show_valid_pv
                    ,l200d_g_pos_0_ole_ads_show_valid_pv - l199d_g_pos_0_ole_ads_show_valid_pv                                           AS g_pos_0_ole_ads_show_valid_pv
                    ,l200d_g_pos_0_to_3_ole_ads_show_valid_pv - l199d_g_pos_0_to_3_ole_ads_show_valid_pv                                 AS g_pos_0_to_3_ole_ads_show_valid_pv
                    ,l200d_g_pos_4_to_9_ole_ads_show_valid_pv - l199d_g_pos_4_to_9_ole_ads_show_valid_pv                                 AS g_pos_4_to_9_ole_ads_show_valid_pv
                    ,l200d_g_pos_10_plus_ole_ads_show_valid_pv - l199d_g_pos_10_plus_ole_ads_show_valid_pv                               AS g_pos_10_plus_ole_ads_show_valid_pv
                    ,l200d_ole_catalog_ads_show_valid_pv - l199d_ole_catalog_ads_show_valid_pv                                           AS ole_catalog_ads_show_valid_pv
                    ,l200d_g_pos_0_ole_catalog_ads_show_valid_pv - l199d_g_pos_0_ole_catalog_ads_show_valid_pv                           AS g_pos_0_ole_catalog_ads_show_valid_pv
                    ,l200d_g_pos_0_to_3_ole_catalog_ads_show_valid_pv - l199d_g_pos_0_to_3_ole_catalog_ads_show_valid_pv                 AS g_pos_0_to_3_ole_catalog_ads_show_valid_pv
                    ,l200d_g_pos_4_to_9_ole_catalog_ads_show_valid_pv - l199d_g_pos_4_to_9_ole_catalog_ads_show_valid_pv                 AS g_pos_4_to_9_ole_catalog_ads_show_valid_pv
                    ,l200d_g_pos_10_plus_ole_catalog_ads_show_valid_pv - l199d_g_pos_10_plus_ole_catalog_ads_show_valid_pv               AS g_pos_10_plus_ole_catalog_ads_show_valid_pv
                    ,l200d_ole_non_catalog_ads_show_valid_pv - l199d_ole_non_catalog_ads_show_valid_pv                                   AS ole_non_catalog_ads_show_valid_pv
                    ,l200d_g_pos_0_ole_non_catalog_ads_show_valid_pv - l199d_g_pos_0_ole_non_catalog_ads_show_valid_pv                   AS g_pos_0_ole_non_catalog_ads_show_valid_pv
                    ,l200d_g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv - l199d_g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv         AS g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
                    ,l200d_g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv - l199d_g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv         AS g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
                    ,l200d_g_pos_10_plus_ole_non_catalog_ads_show_valid_pv - l199d_g_pos_10_plus_ole_non_catalog_ads_show_valid_pv       AS g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
                    ,l200d_ole_video_ads_show_valid_pv - l199d_ole_video_ads_show_valid_pv                                               AS ole_video_ads_show_valid_pv
                    ,l200d_g_pos_0_ole_video_ads_show_valid_pv - l199d_g_pos_0_ole_video_ads_show_valid_pv                               AS g_pos_0_ole_video_ads_show_valid_pv
                    ,l200d_g_pos_0_to_3_ole_video_ads_show_valid_pv - l199d_g_pos_0_to_3_ole_video_ads_show_valid_pv                     AS g_pos_0_to_3_ole_video_ads_show_valid_pv
                    ,l200d_g_pos_4_to_9_ole_video_ads_show_valid_pv - l199d_g_pos_4_to_9_ole_video_ads_show_valid_pv                     AS g_pos_4_to_9_ole_video_ads_show_valid_pv
                    ,l200d_g_pos_10_plus_ole_video_ads_show_valid_pv - l199d_g_pos_10_plus_ole_video_ads_show_valid_pv                   AS g_pos_10_plus_ole_video_ads_show_valid_pv
                    ,l200d_ole_carousel_ads_show_valid_pv - l199d_ole_carousel_ads_show_valid_pv                                         AS ole_carousel_ads_show_valid_pv
                    ,l200d_g_pos_0_ole_carousel_ads_show_valid_pv - l199d_g_pos_0_ole_carousel_ads_show_valid_pv                         AS g_pos_0_ole_carousel_ads_show_valid_pv
                    ,l200d_g_pos_0_to_3_ole_carousel_ads_show_valid_pv - l199d_g_pos_0_to_3_ole_carousel_ads_show_valid_pv               AS g_pos_0_to_3_ole_carousel_ads_show_valid_pv
                    ,l200d_g_pos_4_to_9_ole_carousel_ads_show_valid_pv - l199d_g_pos_4_to_9_ole_carousel_ads_show_valid_pv               AS g_pos_4_to_9_ole_carousel_ads_show_valid_pv
                    ,l200d_g_pos_10_plus_ole_carousel_ads_show_valid_pv - l199d_g_pos_10_plus_ole_carousel_ads_show_valid_pv             AS g_pos_10_plus_ole_carousel_ads_show_valid_pv
                    ,l200d_ole_ads_show_count - l199d_ole_ads_show_count                                                                 AS ole_ads_show_count
                    ,l200d_g_pos_0_ole_ads_show_count - l199d_g_pos_0_ole_ads_show_count                                                 AS g_pos_0_ole_ads_show_count
                    ,l200d_g_pos_0_to_3_ole_ads_show_count - l199d_g_pos_0_to_3_ole_ads_show_count                                       AS g_pos_0_to_3_ole_ads_show_count
                    ,l200d_g_pos_4_to_9_ole_ads_show_count - l199d_g_pos_4_to_9_ole_ads_show_count                                       AS g_pos_4_to_9_ole_ads_show_count
                    ,l200d_g_pos_10_plus_ole_ads_show_count - l199d_g_pos_10_plus_ole_ads_show_count                                     AS g_pos_10_plus_ole_ads_show_count
                    ,l200d_ole_catalog_ads_show_count - l199d_ole_catalog_ads_show_count                                                 AS ole_catalog_ads_show_count
                    ,l200d_g_pos_0_ole_catalog_ads_show_count - l199d_g_pos_0_ole_catalog_ads_show_count                                 AS g_pos_0_ole_catalog_ads_show_count
                    ,l200d_g_pos_0_to_3_ole_catalog_ads_show_count - l199d_g_pos_0_to_3_ole_catalog_ads_show_count                       AS g_pos_0_to_3_ole_catalog_ads_show_count
                    ,l200d_g_pos_4_to_9_ole_catalog_ads_show_count - l199d_g_pos_4_to_9_ole_catalog_ads_show_count                       AS g_pos_4_to_9_ole_catalog_ads_show_count
                    ,l200d_g_pos_10_plus_ole_catalog_ads_show_count - l199d_g_pos_10_plus_ole_catalog_ads_show_count                     AS g_pos_10_plus_ole_catalog_ads_show_count
                    ,l200d_ole_non_catalog_ads_show_count - l199d_ole_non_catalog_ads_show_count                                         AS ole_non_catalog_ads_show_count
                    ,l200d_g_pos_0_ole_non_catalog_ads_show_count - l199d_g_pos_0_ole_non_catalog_ads_show_count                         AS g_pos_0_ole_non_catalog_ads_show_count
                    ,l200d_g_pos_0_to_3_ole_non_catalog_ads_show_count - l199d_g_pos_0_to_3_ole_non_catalog_ads_show_count               AS g_pos_0_to_3_ole_non_catalog_ads_show_count
                    ,l200d_g_pos_4_to_9_ole_non_catalog_ads_show_count - l199d_g_pos_4_to_9_ole_non_catalog_ads_show_count               AS g_pos_4_to_9_ole_non_catalog_ads_show_count
                    ,l200d_g_pos_10_plus_ole_non_catalog_ads_show_count - l199d_g_pos_10_plus_ole_non_catalog_ads_show_count             AS g_pos_10_plus_ole_non_catalog_ads_show_count
                    ,l200d_ole_video_ads_show_count - l199d_ole_video_ads_show_count                                                     AS ole_video_ads_show_count
                    ,l200d_g_pos_0_ole_video_ads_show_count - l199d_g_pos_0_ole_video_ads_show_count                                     AS g_pos_0_ole_video_ads_show_count
                    ,l200d_g_pos_0_to_3_ole_video_ads_show_count - l199d_g_pos_0_to_3_ole_video_ads_show_count                           AS g_pos_0_to_3_ole_video_ads_show_count
                    ,l200d_g_pos_4_to_9_ole_video_ads_show_count - l199d_g_pos_4_to_9_ole_video_ads_show_count                           AS g_pos_4_to_9_ole_video_ads_show_count
                    ,l200d_g_pos_10_plus_ole_video_ads_show_count - l199d_g_pos_10_plus_ole_video_ads_show_count                         AS g_pos_10_plus_ole_video_ads_show_count
                    ,l200d_ole_carousel_ads_show_count - l199d_ole_carousel_ads_show_count                                               AS ole_carousel_ads_show_count
                    ,l200d_g_pos_0_ole_carousel_ads_show_count - l199d_g_pos_0_ole_carousel_ads_show_count                               AS g_pos_0_ole_carousel_ads_show_count
                    ,l200d_g_pos_0_to_3_ole_carousel_ads_show_count - l199d_g_pos_0_to_3_ole_carousel_ads_show_count                     AS g_pos_0_to_3_ole_carousel_ads_show_count
                    ,l200d_g_pos_4_to_9_ole_carousel_ads_show_count - l199d_g_pos_4_to_9_ole_carousel_ads_show_count                     AS g_pos_4_to_9_ole_carousel_ads_show_count
                    ,l200d_g_pos_10_plus_ole_carousel_ads_show_count - l199d_g_pos_10_plus_ole_carousel_ads_show_count                   AS g_pos_10_plus_ole_carousel_ads_show_count
                    ,l200d_ole_ads_dollar_cost - l199d_ole_ads_dollar_cost                                                               AS ole_ads_dollar_cost
                    ,l200d_g_pos_0_ole_ads_dollar_cost - l199d_g_pos_0_ole_ads_dollar_cost                                               AS g_pos_0_ole_ads_dollar_cost
                    ,l200d_g_pos_0_to_3_ole_ads_dollar_cost - l199d_g_pos_0_to_3_ole_ads_dollar_cost                                     AS g_pos_0_to_3_ole_ads_dollar_cost
                    ,l200d_g_pos_4_to_9_ole_ads_dollar_cost - l199d_g_pos_4_to_9_ole_ads_dollar_cost                                     AS g_pos_4_to_9_ole_ads_dollar_cost
                    ,l200d_g_pos_10_plus_ole_ads_dollar_cost - l199d_g_pos_10_plus_ole_ads_dollar_cost                                   AS g_pos_10_plus_ole_ads_dollar_cost
                    ,l200d_ole_catalog_ads_dollar_cost - l199d_ole_catalog_ads_dollar_cost                                               AS ole_catalog_ads_dollar_cost
                    ,l200d_g_pos_0_ole_catalog_ads_dollar_cost - l199d_g_pos_0_ole_catalog_ads_dollar_cost                               AS g_pos_0_ole_catalog_ads_dollar_cost
                    ,l200d_g_pos_0_to_3_ole_catalog_ads_dollar_cost - l199d_g_pos_0_to_3_ole_catalog_ads_dollar_cost                     AS g_pos_0_to_3_ole_catalog_ads_dollar_cost
                    ,l200d_g_pos_4_to_9_ole_catalog_ads_dollar_cost - l199d_g_pos_4_to_9_ole_catalog_ads_dollar_cost                     AS g_pos_4_to_9_ole_catalog_ads_dollar_cost
                    ,l200d_g_pos_10_plus_ole_catalog_ads_dollar_cost - l199d_g_pos_10_plus_ole_catalog_ads_dollar_cost                   AS g_pos_10_plus_ole_catalog_ads_dollar_cost
                    ,l200d_ole_non_catalog_ads_dollar_cost - l199d_ole_non_catalog_ads_dollar_cost                                       AS ole_non_catalog_ads_dollar_cost
                    ,l200d_g_pos_0_ole_non_catalog_ads_dollar_cost - l199d_g_pos_0_ole_non_catalog_ads_dollar_cost                       AS g_pos_0_ole_non_catalog_ads_dollar_cost
                    ,l200d_g_pos_0_to_3_ole_non_catalog_ads_dollar_cost - l199d_g_pos_0_to_3_ole_non_catalog_ads_dollar_cost             AS g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
                    ,l200d_g_pos_4_to_9_ole_non_catalog_ads_dollar_cost - l199d_g_pos_4_to_9_ole_non_catalog_ads_dollar_cost             AS g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
                    ,l200d_g_pos_10_plus_ole_non_catalog_ads_dollar_cost - l199d_g_pos_10_plus_ole_non_catalog_ads_dollar_cost           AS g_pos_10_plus_ole_non_catalog_ads_dollar_cost
                    ,l200d_ole_video_ads_dollar_cost - l199d_ole_video_ads_dollar_cost                                                   AS ole_video_ads_dollar_cost
                    ,l200d_g_pos_0_ole_video_ads_dollar_cost - l199d_g_pos_0_ole_video_ads_dollar_cost                                   AS g_pos_0_ole_video_ads_dollar_cost
                    ,l200d_g_pos_0_to_3_ole_video_ads_dollar_cost - l199d_g_pos_0_to_3_ole_video_ads_dollar_cost                         AS g_pos_0_to_3_ole_video_ads_dollar_cost
                    ,l200d_g_pos_4_to_9_ole_video_ads_dollar_cost - l199d_g_pos_4_to_9_ole_video_ads_dollar_cost                         AS g_pos_4_to_9_ole_video_ads_dollar_cost
                    ,l200d_g_pos_10_plus_ole_video_ads_dollar_cost - l199d_g_pos_10_plus_ole_video_ads_dollar_cost                       AS g_pos_10_plus_ole_video_ads_dollar_cost
                    ,l200d_ole_carousel_ads_dollar_cost - l199d_ole_carousel_ads_dollar_cost                                             AS ole_carousel_ads_dollar_cost
                    ,l200d_g_pos_0_ole_carousel_ads_dollar_cost - l199d_g_pos_0_ole_carousel_ads_dollar_cost                             AS g_pos_0_ole_carousel_ads_dollar_cost
                    ,l200d_g_pos_0_to_3_ole_carousel_ads_dollar_cost - l199d_g_pos_0_to_3_ole_carousel_ads_dollar_cost                   AS g_pos_0_to_3_ole_carousel_ads_dollar_cost
                    ,l200d_g_pos_4_to_9_ole_carousel_ads_dollar_cost - l199d_g_pos_4_to_9_ole_carousel_ads_dollar_cost                   AS g_pos_4_to_9_ole_carousel_ads_dollar_cost
                    ,l200d_g_pos_10_plus_ole_carousel_ads_dollar_cost - l199d_g_pos_10_plus_ole_carousel_ads_dollar_cost                 AS g_pos_10_plus_ole_carousel_ads_dollar_cost
                    ,l200d_ole_ads_dollar_revenue - l199d_ole_ads_dollar_revenue                                                         AS ole_ads_dollar_revenue
                    ,l200d_g_pos_0_ole_ads_dollar_revenue - l199d_g_pos_0_ole_ads_dollar_revenue                                         AS g_pos_0_ole_ads_dollar_revenue
                    ,l200d_g_pos_0_to_3_ole_ads_dollar_revenue - l199d_g_pos_0_to_3_ole_ads_dollar_revenue                               AS g_pos_0_to_3_ole_ads_dollar_revenue
                    ,l200d_g_pos_4_to_9_ole_ads_dollar_revenue - l199d_g_pos_4_to_9_ole_ads_dollar_revenue                               AS g_pos_4_to_9_ole_ads_dollar_revenue
                    ,l200d_g_pos_10_plus_ole_ads_dollar_revenue - l199d_g_pos_10_plus_ole_ads_dollar_revenue                             AS g_pos_10_plus_ole_ads_dollar_revenue
                    ,l200d_ole_catalog_ads_dollar_revenue - l199d_ole_catalog_ads_dollar_revenue                                         AS ole_catalog_ads_dollar_revenue
                    ,l200d_g_pos_0_ole_catalog_ads_dollar_revenue - l199d_g_pos_0_ole_catalog_ads_dollar_revenue                         AS g_pos_0_ole_catalog_ads_dollar_revenue
                    ,l200d_g_pos_0_to_3_ole_catalog_ads_dollar_revenue - l199d_g_pos_0_to_3_ole_catalog_ads_dollar_revenue               AS g_pos_0_to_3_ole_catalog_ads_dollar_revenue
                    ,l200d_g_pos_4_to_9_ole_catalog_ads_dollar_revenue - l199d_g_pos_4_to_9_ole_catalog_ads_dollar_revenue               AS g_pos_4_to_9_ole_catalog_ads_dollar_revenue
                    ,l200d_g_pos_10_plus_ole_catalog_ads_dollar_revenue - l199d_g_pos_10_plus_ole_catalog_ads_dollar_revenue             AS g_pos_10_plus_ole_catalog_ads_dollar_revenue
                    ,l200d_ole_non_catalog_ads_dollar_revenue - l199d_ole_non_catalog_ads_dollar_revenue                                 AS ole_non_catalog_ads_dollar_revenue
                    ,l200d_g_pos_0_ole_non_catalog_ads_dollar_revenue - l199d_g_pos_0_ole_non_catalog_ads_dollar_revenue                 AS g_pos_0_ole_non_catalog_ads_dollar_revenue
                    ,l200d_g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue - l199d_g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue       AS g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
                    ,l200d_g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue - l199d_g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue       AS g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
                    ,l200d_g_pos_10_plus_ole_non_catalog_ads_dollar_revenue - l199d_g_pos_10_plus_ole_non_catalog_ads_dollar_revenue     AS g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
                    ,l200d_ole_video_ads_dollar_revenue - l199d_ole_video_ads_dollar_revenue                                             AS ole_video_ads_dollar_revenue
                    ,l200d_g_pos_0_ole_video_ads_dollar_revenue - l199d_g_pos_0_ole_video_ads_dollar_revenue                             AS g_pos_0_ole_video_ads_dollar_revenue
                    ,l200d_g_pos_0_to_3_ole_video_ads_dollar_revenue - l199d_g_pos_0_to_3_ole_video_ads_dollar_revenue                   AS g_pos_0_to_3_ole_video_ads_dollar_revenue
                    ,l200d_g_pos_4_to_9_ole_video_ads_dollar_revenue - l199d_g_pos_4_to_9_ole_video_ads_dollar_revenue                   AS g_pos_4_to_9_ole_video_ads_dollar_revenue
                    ,l200d_g_pos_10_plus_ole_video_ads_dollar_revenue - l199d_g_pos_10_plus_ole_video_ads_dollar_revenue                 AS g_pos_10_plus_ole_video_ads_dollar_revenue
                    ,l200d_ole_carousel_ads_dollar_revenue - l199d_ole_carousel_ads_dollar_revenue                                       AS ole_carousel_ads_dollar_revenue
                    ,l200d_g_pos_0_ole_carousel_ads_dollar_revenue - l199d_g_pos_0_ole_carousel_ads_dollar_revenue                       AS g_pos_0_ole_carousel_ads_dollar_revenue
                    ,l200d_g_pos_0_to_3_ole_carousel_ads_dollar_revenue - l199d_g_pos_0_to_3_ole_carousel_ads_dollar_revenue             AS g_pos_0_to_3_ole_carousel_ads_dollar_revenue
                    ,l200d_g_pos_4_to_9_ole_carousel_ads_dollar_revenue - l199d_g_pos_4_to_9_ole_carousel_ads_dollar_revenue             AS g_pos_4_to_9_ole_carousel_ads_dollar_revenue
                    ,l200d_g_pos_10_plus_ole_carousel_ads_dollar_revenue - l199d_g_pos_10_plus_ole_carousel_ads_dollar_revenue           AS g_pos_10_plus_ole_carousel_ads_dollar_revenue
                    ,label_level1
                    ,label_level2
                    ,label_level3
                    ,label_level4
                    ,label_level5
                    ,ecom_intent_cate
                    ,is_experience_intent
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
                    ,fintech_tag
                    ,finserv_intent
                    ,finserv_tag
                    ,edu_intent
                    ,edu_tag
                    ,query_category_list_level1_name
                    ,query_category_list_level2_name
                    ,query_category_list_level3_name
                    ,l200d_pv_map_by_os_type['ios'] + l199d_pv_map_by_os_type['ios']                                                     AS ios_os_search_pv
                    ,l200d_pv_map_by_os_type['android'] + l199d_pv_map_by_os_type['android']                                             AS andriod_os_search_pv
                    ,l200d_pv_map_by_os_type['others'] + l199d_pv_map_by_os_type['others']                                               AS others_os_search_pv
                    ,is_local_service_poi_strong_intent
                    ,is_time_sensitive_intent
                    ,l200d_ai_search_pv - l199d_ai_search_pv                                                                             AS ai_search_pv
                    ,l200d_ai_search_show_valid_pv - l199d_ai_search_show_valid_pv                                                       AS ai_search_show_valid_pv
                    ,l200d_ai_search_bpm_dollar_cost - l199d_ai_search_bpm_dollar_cost                                                   AS ai_search_bpm_dollar_cost
                    ,l200d_ai_search_bpm_dollar_grant_cost - l199d_ai_search_bpm_dollar_grant_cost                                       AS ai_search_bpm_dollar_grant_cost
                    ,l200d_pseudo_ads_show_count - l199d_pseudo_ads_show_count                                                           AS pseudo_ads_show_count
                    ,l200d_g_pos_0_pseudo_ads_show_count - l199d_g_pos_0_pseudo_ads_show_count                                           AS g_pos_0_pseudo_ads_show_count
                    ,l200d_g_pos_0_to_3_pseudo_ads_show_count - l199d_g_pos_0_to_3_pseudo_ads_show_count                                 AS g_pos_0_to_3_pseudo_ads_show_count
                    ,l200d_g_pos_0_to_3_shop_ads_show_count - l199d_g_pos_0_to_3_shop_ads_show_count                                     AS g_pos_0_to_3_shop_ads_show_count
                    ,l200d_search_campaign_dollar_revenue - l199d_search_campaign_dollar_revenue                                         AS search_campaign_dollar_revenue
                    ,l200d_show_valid_pv_without_pseudo - l199d_show_valid_pv_without_pseudo                                             AS show_valid_pv_without_pseudo
                    ,l200d_g_pos_0_show_valid_pv_without_pseudo - l199d_g_pos_0_show_valid_pv_without_pseudo                             AS g_pos_0_show_valid_pv_without_pseudo
                    ,l200d_g_pos_0_to_3_show_valid_pv - l199d_g_pos_0_to_3_show_valid_pv                                                 AS g_pos_0_to_3_show_valid_pv
                    ,l200d_g_pos_0_to_3_show_valid_pv_without_pseudo - l199d_g_pos_0_to_3_show_valid_pv_without_pseudo                   AS g_pos_0_to_3_show_valid_pv_without_pseudo
                    ,l200d_shop_ads_show_valid_pv - l199d_shop_ads_show_valid_pv                                                         AS shop_ads_show_valid_pv
                    ,l200d_shop_ads_show_valid_pv_without_pseudo - l199d_shop_ads_show_valid_pv_without_pseudo                           AS shop_ads_show_valid_pv_without_pseudo
                    ,l200d_g_pos_0_shop_ads_show_valid_pv_without_pseudo - l199d_g_pos_0_shop_ads_show_valid_pv_without_pseudo           AS g_pos_0_shop_ads_show_valid_pv_without_pseudo
                    ,l200d_g_pos_0_to_3_shop_ads_show_valid_pv - l199d_g_pos_0_to_3_shop_ads_show_valid_pv                               AS g_pos_0_to_3_shop_ads_show_valid_pv
                    ,l200d_g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo - l199d_g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo AS g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo

                    ,l200d_search_uv - l199d_search_uv                                                                                 AS search_uv
                    ,l200d_after_feed_search_cnt - l199d_after_feed_search_cnt                                                         AS after_feed_search_cnt
                    ,l200d_recom_search_cnt - l199d_recom_search_cnt                                                                   AS recom_search_cnt
                    ,l200d_keyword_search_cnt - l199d_keyword_search_cnt                                                               AS keyword_search_cnt
                    ,l200d_comment_related_search_cnt - l199d_comment_related_search_cnt                                                AS comment_related_search_cnt
                    ,l200d_comment_highlighted_search_cnt - l199d_comment_highlighted_search_cnt                                        AS comment_highlighted_search_cnt
                    ,l200d_feedbar_search_cnt - l199d_feedbar_search_cnt                                                               AS feedbar_search_cnt
                    ,l200d_rs_search_cnt - l199d_rs_search_cnt                                                                         AS rs_search_cnt
                    ,l200d_cs_search_cnt - l199d_cs_search_cnt                                                                         AS cs_search_cnt
                    ,l200d_sug_search_cnt - l199d_sug_search_cnt                                                                       AS sug_search_cnt
                    ,l200d_normal_and_sug_search_cnt - l199d_normal_and_sug_search_cnt                                                  AS normal_and_sug_search_cnt
                    ,l200d_realizable_search_cnt - l199d_realizable_search_cnt                                                         AS realizable_search_cnt
                    ,l200d_search_content_search_cnt - l199d_search_content_search_cnt                                                  AS search_content_search_cnt
                    ,l200d_total_play_cnt - l199d_total_play_cnt                                                                       AS total_play_cnt
                    ,l200d_total_duration - l199d_total_duration                                                                       AS total_duration
                    ,l200d_distinct_video_played_cnt - l199d_distinct_video_played_cnt                                                  AS distinct_video_played_cnt
                    ,l200d_enter_personal_detail_cnt - l199d_enter_personal_detail_cnt                                                  AS enter_personal_detail_cnt
                    ,l200d_enter_music_detail_cnt - l199d_enter_music_detail_cnt                                                        AS enter_music_detail_cnt
                    ,l200d_enter_tag_detail_cnt - l199d_enter_tag_detail_cnt                                                            AS enter_tag_detail_cnt
                    ,l200d_enter_product_detail_cnt - l199d_enter_product_detail_cnt                                                    AS enter_product_detail_cnt
                    ,zone
            FROM    ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0
            WHERE   p_date = '${date}'
            AND     (l200d_search_pv - l199d_search_pv) > 0 --- 剔除当天无pv部分
        ) t1
