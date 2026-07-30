-- ********************************************************************
-- Author: liuhaotian.leeyx
-- CreateTime: 2023-10-24 06:38:14
-- Description:
-- Update: Task Update Description
-- ********************************************************************

set spark.executor.cores=4;
set spark.vcore.boost.ratio=4;
set spark.executor.memory=30g;
--动态executor申请
set spark.dynamicAllocation.minExecutors=10;
set spark.dynamicAllocation.maxExecutors=2000;

-- -- 动态shuffle
-- SET spark.sql.adaptive.enabled = TRUE;
-- set spark.sql.adaptive.maxNumPostShufflePartitions=4000;
-- -- set spark.shuffle.highlyCompressedMapStatusThreshold=20000;

-- set spark.sql.fragPartition.compactEnabled=true;
-- set spark.sql.fragPartition.expectedBytes=134217728;
-- set spark.sql.fragPartition.maxFileNumPerTask=16;

WITH request_log AS (
    SELECT  DISTINCT search_id
    FROM    ad_dwi.dwi_overseas_search_adengine_request_log_hourly
    WHERE   p_date = '${date}'
)
,main_tb AS (
    SELECT   main_tb.search_id
            --20250731toko的search_tab写为toko_mall，当前均为tiktok_mall(待上游修复)
            ,CASE WHEN app_id IN (573733, 921108) THEN 'toko_mall' ELSE search_tab END AS search_tab
            ,search_new_source
            ,max(app_id)                                                               AS app_id
            ,max(country_code)                                                         AS country_code
            ,max(if(request_log.search_id IS NOT NULL, 1, 0))                          AS is_valid_request
            ,max(user_id)                                                              AS user_id
            ,max(ad_id)                                                                AS ad_id
            ,max(is_user_search)                                                       AS is_user_search
            ,sum(search_result_show_cnt)                                               AS search_result_show_cnt
            ,sum(search_result_click_cnt)                                              AS search_result_click_cnt
            ,sum(search_result_show_num)                                               AS search_result_show_num
            ,sum(send_count)                                                           AS send_count
            ,sum(show_count)                                                           AS show_count
            ,sum(click_count)                                                          AS click_count
            ,sum(convert_count)                                                        AS convert_count
            ,sum(dollar_cost)                                                          AS dollar_cost
            ,sum(ad_request_pv)                                                        AS ad_request_pv
            ,sum(show_num)                                                             AS show_num
            ,sum(g_pos_0_dollar_cost)                                                  AS g_pos_0_dollar_cost
            ,sum(g_pos_1_dollar_cost)                                                  AS g_pos_1_dollar_cost
            ,sum(g_pos_2_dollar_cost)                                                  AS g_pos_2_dollar_cost
            ,sum(g_pos_3_dollar_cost)                                                  AS g_pos_3_dollar_cost
            ,sum(g_pos_4_dollar_cost)                                                  AS g_pos_4_dollar_cost
            ,sum(g_pos_5_dollar_cost)                                                  AS g_pos_5_dollar_cost
            ,sum(g_pos_0_to_3_dollar_cost)                                             AS g_pos_0_to_3_dollar_cost
            ,sum(g_pos_4_to_9_dollar_cost)                                             AS g_pos_4_to_9_dollar_cost
            ,sum(g_pos_10_plus_dollar_cost)                                            AS g_pos_10_plus_dollar_cost
            ,sum(g_pos_0_dollar_cost_without_promote)                                  AS g_pos_0_dollar_cost_without_promote
            ,sum(g_pos_1_dollar_cost_without_promote)                                  AS g_pos_1_dollar_cost_without_promote
            ,sum(g_pos_2_dollar_cost_without_promote)                                  AS g_pos_2_dollar_cost_without_promote
            ,sum(g_pos_3_dollar_cost_without_promote)                                  AS g_pos_3_dollar_cost_without_promote
            ,sum(g_pos_4_dollar_cost_without_promote)                                  AS g_pos_4_dollar_cost_without_promote
            ,sum(g_pos_5_dollar_cost_without_promote)                                  AS g_pos_5_dollar_cost_without_promote
            ,sum(g_pos_0_to_3_dollar_cost_without_promote)                             AS g_pos_0_to_3_dollar_cost_without_promote
            ,sum(g_pos_4_to_9_dollar_cost_without_promote)                             AS g_pos_4_to_9_dollar_cost_without_promote
            ,sum(g_pos_10_plus_dollar_cost_without_promote)                            AS g_pos_10_plus_dollar_cost_without_promote
            ,sum(g_pos_0_ad_show_count)                                                AS g_pos_0_ad_show_count
            ,sum(g_pos_1_ad_show_count)                                                AS g_pos_1_ad_show_count
            ,sum(g_pos_2_ad_show_count)                                                AS g_pos_2_ad_show_count
            ,sum(g_pos_3_ad_show_count)                                                AS g_pos_3_ad_show_count
            ,sum(g_pos_4_ad_show_count)                                                AS g_pos_4_ad_show_count
            ,sum(g_pos_5_ad_show_count)                                                AS g_pos_5_ad_show_count
            ,sum(g_pos_0_to_3_ad_show_count)                                           AS g_pos_0_to_3_ad_show_count
            ,sum(g_pos_4_to_9_ad_show_count)                                           AS g_pos_4_to_9_ad_show_count
            ,sum(g_pos_10_plus_ad_show_count)                                          AS g_pos_10_plus_ad_show_count
            ,sum(g_pos_0_ad_show_count_without_promote)                                AS g_pos_0_ad_show_count_without_promote
            ,sum(g_pos_1_ad_show_count_without_promote)                                AS g_pos_1_ad_show_count_without_promote
            ,sum(g_pos_2_ad_show_count_without_promote)                                AS g_pos_2_ad_show_count_without_promote
            ,sum(g_pos_3_ad_show_count_without_promote)                                AS g_pos_3_ad_show_count_without_promote
            ,sum(g_pos_4_ad_show_count_without_promote)                                AS g_pos_4_ad_show_count_without_promote
            ,sum(g_pos_5_ad_show_count_without_promote)                                AS g_pos_5_ad_show_count_without_promote
            ,sum(g_pos_0_to_3_ad_show_count_without_promote)                           AS g_pos_0_to_3_ad_show_count_without_promote
            ,sum(g_pos_4_to_9_ad_show_count_without_promote)                           AS g_pos_4_to_9_ad_show_count_without_promote
            ,sum(g_pos_10_plus_ad_show_count_without_promote)                          AS g_pos_10_plus_ad_show_count_without_promote
            ,sum(shop_vsa_show_count)                                                  AS shop_vsa_show_count
            ,sum(shop_psa_show_count)                                                  AS shop_psa_show_count
            ,sum(shop_lsa_show_count)                                                  AS shop_lsa_show_count
            ,sum(shop_vsa_dollar_cost)                                                 AS shop_vsa_dollar_cost
            ,sum(shop_psa_dollar_cost)                                                 AS shop_psa_dollar_cost
            ,sum(shop_lsa_dollar_cost)                                                 AS shop_lsa_dollar_cost
            ,sum(g_pos_0_shop_vsa_dollar_cost)                                         AS g_pos_0_shop_vsa_dollar_cost
            ,sum(g_pos_0_shop_psa_dollar_cost)                                         AS g_pos_0_shop_psa_dollar_cost
            ,sum(g_pos_0_shop_lsa_dollar_cost)                                         AS g_pos_0_shop_lsa_dollar_cost
            ,sum(g_pos_0_shop_vsa_show_count)                                          AS g_pos_0_shop_vsa_show_count
            ,sum(g_pos_0_shop_psa_show_count)                                          AS g_pos_0_shop_psa_show_count
            ,sum(g_pos_0_shop_lsa_show_count)                                          AS g_pos_0_shop_lsa_show_count
            ,sum(g_pos_0_to_3_shop_vsa_dollar_cost)                                    AS g_pos_0_to_3_shop_vsa_dollar_cost
            ,sum(g_pos_0_to_3_shop_psa_dollar_cost)                                    AS g_pos_0_to_3_shop_psa_dollar_cost
            ,sum(g_pos_0_to_3_shop_lsa_dollar_cost)                                    AS g_pos_0_to_3_shop_lsa_dollar_cost
            ,sum(g_pos_0_to_3_shop_vsa_show_count)                                     AS g_pos_0_to_3_shop_vsa_show_count
            ,sum(g_pos_0_to_3_shop_psa_show_count)                                     AS g_pos_0_to_3_shop_psa_show_count
            ,sum(g_pos_0_to_3_shop_lsa_show_count)                                     AS g_pos_0_to_3_shop_lsa_show_count
            ,sum(g_pos_0_to_5_ad_show_count)                                           AS g_pos_0_to_5_ad_show_count
            ,sum(g_pos_0_to_5_dollar_cost)                                             AS g_pos_0_to_5_dollar_cost
            ,sum(pseudo_ads_show_count)                                                AS pseudo_ads_show_count
            ,sum(pseudo_ads_click_count)                                               AS pseudo_ads_click_count
            ,sum(pseudo_ads_convert_count)                                             AS pseudo_ads_convert_count
            ,sum(pseudo_ads_dollar_cost)                                               AS pseudo_ads_dollar_cost
            ,sum(g_pos_0_pseudo_ads_show_count)                                        AS g_pos_0_pseudo_ads_show_count
            ,sum(g_pos_0_pseudo_ads_dollar_cost)                                       AS g_pos_0_pseudo_ads_dollar_cost
            ,sum(g_pos_0_to_3_pseudo_ads_show_count)                                   AS g_pos_0_to_3_pseudo_ads_show_count
            ,sum(g_pos_0_to_3_pseudo_ads_dollar_cost)                                  AS g_pos_0_to_3_pseudo_ads_dollar_cost
            ,sum(g_pos_0_to_5_pseudo_ads_show_count)                                   AS g_pos_0_to_5_pseudo_ads_show_count
            ,sum(g_pos_0_to_5_pseudo_ads_dollar_cost)                                  AS g_pos_0_to_5_pseudo_ads_dollar_cost
            ,sum(pseudo_ads_show_count_no_lift1)                                       AS pseudo_ads_show_count_no_lift1
            ,sum(pseudo_ads_click_count_no_lift1)                                      AS pseudo_ads_click_count_no_lift1
            ,sum(pseudo_ads_convert_count_no_lift1)                                    AS pseudo_ads_convert_count_no_lift1
            ,sum(pseudo_ads_dollar_cost_no_lift1)                                      AS pseudo_ads_dollar_cost_no_lift1
            ,sum(g_pos_0_pseudo_ads_show_count_no_lift1)                               AS g_pos_0_pseudo_ads_show_count_no_lift1
            ,sum(g_pos_0_pseudo_ads_dollar_cost_no_lift1)                              AS g_pos_0_pseudo_ads_dollar_cost_no_lift1
            ,sum(g_pos_0_to_3_pseudo_ads_show_count_no_lift1)                          AS g_pos_0_to_3_pseudo_ads_show_count_no_lift1
            ,sum(g_pos_0_to_3_pseudo_ads_dollar_cost_no_lift1)                         AS g_pos_0_to_3_pseudo_ads_dollar_cost_no_lift1
            ,sum(g_pos_0_to_5_pseudo_ads_show_count_no_lift1)                          AS g_pos_0_to_5_pseudo_ads_show_count_no_lift1
            ,sum(g_pos_0_to_5_pseudo_ads_dollar_cost_no_lift1)                         AS g_pos_0_to_5_pseudo_ads_dollar_cost_no_lift1
            ,sum(roi2_ads_show_count)                                                  AS roi2_ads_show_count
            ,sum(roi2_disturbance_up_show)                                             AS roi2_disturbance_up_show
            ,sum(roi2_disturbance_down_show)                                           AS roi2_disturbance_down_show
            ,sum(roi2_disturbance_unchanged_show)                                      AS roi2_disturbance_unchanged_show
            ,sum(direct_onsite_shopping_value_usd)                                     AS direct_onsite_shopping_value_usd
            ,sum(total_onsite_shopping_value_usd)                                      AS total_onsite_shopping_value_usd
            ,sum(shop_card_ads_show_count)                                             AS shop_card_ads_show_count
            ,sum(shop_card_ads_dollar_cost)                                            AS shop_card_ads_dollar_cost
            ,sum(shop_card_search_result_show_cnt)                                     AS shop_card_search_result_show_cnt
            ,sum(g_pos_0_to_5_shop_soft_ads_show_count)                                AS g_pos_0_to_5_shop_soft_ads_show_count
            ,sum(g_pos_0_to_5_shop_ads_show_count)                                     AS g_pos_0_to_5_shop_ads_show_count
            ,sum(shop_soft_ads_show_count)                                             AS shop_soft_ads_show_count
            ,sum(shop_soft_ads_click_count)                                            AS shop_soft_ads_click_count
            ,sum(shop_soft_ads_convert_count)                                          AS shop_soft_ads_convert_count
            ,sum(shop_soft_ads_dollar_cost)                                            AS shop_soft_ads_dollar_cost
            ,sum(authority_shop_ads_dollar_cost)                                       AS authority_shop_ads_dollar_cost
            ,sum(authority_shop_ads_show_count)                                        AS authority_shop_ads_show_count
            ,sum(authority_doc_0_shop_ads_show_count)                                  AS authority_doc_0_shop_ads_show_count
            ,sum(authority_doc_1_shop_ads_show_count)                                  AS authority_doc_1_shop_ads_show_count
            ,sum(authority_doc_2_shop_ads_show_count)                                  AS authority_doc_2_shop_ads_show_count
            ,sum(authority_doc_3_shop_ads_show_count)                                  AS authority_doc_3_shop_ads_show_count
            ,sum(authority_doc_4_shop_ads_show_count)                                  AS authority_doc_4_shop_ads_show_count
            ,sum(g_pos_0_to_3_authority_shop_ads_show_count)                           AS g_pos_0_to_3_authority_shop_ads_show_count
            ,sum(shop_product_card_ads_show_count)                                     AS shop_product_card_ads_show_count
            ,sum(shop_video_ads_show_count)                                            AS shop_video_ads_show_count
            ,sum(shop_live_ads_show_count)                                             AS shop_live_ads_show_count
            ,sum(shop_product_card_ads_show_count_without_pseudo)                      AS shop_product_card_ads_show_count_without_pseudo
            ,sum(shop_video_ads_show_count_without_pseudo)                             AS shop_video_ads_show_count_without_pseudo
            ,sum(shop_live_ads_show_count_without_pseudo)                              AS shop_live_ads_show_count_without_pseudo
            ,sum(shop_ads_show_count)                                                  AS shop_ads_show_count
            ,sum(shop_card_ads_show_count_without_pseudo)                              AS shop_card_ads_show_count_without_pseudo
            ,sum(shop_ads_show_num)                                                    AS shop_ads_show_num
            ,sum(pseudo_ads_show_num)                                                  AS pseudo_ads_show_num
            ,sum(g_pos_0_brand_ads_show_count)                                         AS g_pos_0_brand_ads_show_count
            ,sum(ole_ads_show_count)                                                   AS ole_ads_show_count
            ,sum(g_pos_0_ole_ads_show_count)                                           AS g_pos_0_ole_ads_show_count
            ,sum(g_pos_0_to_3_ole_ads_show_count)                                      AS g_pos_0_to_3_ole_ads_show_count
            ,sum(g_pos_4_to_9_ole_ads_show_count)                                      AS g_pos_4_to_9_ole_ads_show_count
            ,sum(g_pos_10_plus_ole_ads_show_count)                                     AS g_pos_10_plus_ole_ads_show_count
            ,sum(ole_catalog_ads_show_count)                                           AS ole_catalog_ads_show_count
            ,sum(g_pos_0_ole_catalog_ads_show_count)                                   AS g_pos_0_ole_catalog_ads_show_count
            ,sum(g_pos_0_to_3_ole_catalog_ads_show_count)                              AS g_pos_0_to_3_ole_catalog_ads_show_count
            ,sum(g_pos_4_to_9_ole_catalog_ads_show_count)                              AS g_pos_4_to_9_ole_catalog_ads_show_count
            ,sum(g_pos_10_plus_ole_catalog_ads_show_count)                             AS g_pos_10_plus_ole_catalog_ads_show_count
            ,sum(ole_non_catalog_ads_show_count)                                       AS ole_non_catalog_ads_show_count
            ,sum(g_pos_0_ole_non_catalog_ads_show_count)                               AS g_pos_0_ole_non_catalog_ads_show_count
            ,sum(g_pos_0_to_3_ole_non_catalog_ads_show_count)                          AS g_pos_0_to_3_ole_non_catalog_ads_show_count
            ,sum(g_pos_4_to_9_ole_non_catalog_ads_show_count)                          AS g_pos_4_to_9_ole_non_catalog_ads_show_count
            ,sum(g_pos_10_plus_ole_non_catalog_ads_show_count)                         AS g_pos_10_plus_ole_non_catalog_ads_show_count
            ,sum(ole_video_ads_show_count)                                             AS ole_video_ads_show_count
            ,sum(g_pos_0_ole_video_ads_show_count)                                     AS g_pos_0_ole_video_ads_show_count
            ,sum(g_pos_0_to_3_ole_video_ads_show_count)                                AS g_pos_0_to_3_ole_video_ads_show_count
            ,sum(g_pos_4_to_9_ole_video_ads_show_count)                                AS g_pos_4_to_9_ole_video_ads_show_count
            ,sum(g_pos_10_plus_ole_video_ads_show_count)                               AS g_pos_10_plus_ole_video_ads_show_count
            ,sum(ole_carousel_ads_show_count)                                          AS ole_carousel_ads_show_count
            ,sum(g_pos_0_ole_carousel_ads_show_count)                                  AS g_pos_0_ole_carousel_ads_show_count
            ,sum(g_pos_0_to_3_ole_carousel_ads_show_count)                             AS g_pos_0_to_3_ole_carousel_ads_show_count
            ,sum(g_pos_4_to_9_ole_carousel_ads_show_count)                             AS g_pos_4_to_9_ole_carousel_ads_show_count
            ,sum(g_pos_10_plus_ole_carousel_ads_show_count)                            AS g_pos_10_plus_ole_carousel_ads_show_count
            ,sum(ole_ads_dollar_cost)                                                  AS ole_ads_dollar_cost
            ,sum(g_pos_0_ole_ads_dollar_cost)                                          AS g_pos_0_ole_ads_dollar_cost
            ,sum(g_pos_0_to_3_ole_ads_dollar_cost)                                     AS g_pos_0_to_3_ole_ads_dollar_cost
            ,sum(g_pos_4_to_9_ole_ads_dollar_cost)                                     AS g_pos_4_to_9_ole_ads_dollar_cost
            ,sum(g_pos_10_plus_ole_ads_dollar_cost)                                    AS g_pos_10_plus_ole_ads_dollar_cost
            ,sum(ole_catalog_ads_dollar_cost)                                          AS ole_catalog_ads_dollar_cost
            ,sum(g_pos_0_ole_catalog_ads_dollar_cost)                                  AS g_pos_0_ole_catalog_ads_dollar_cost
            ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_cost)                             AS g_pos_0_to_3_ole_catalog_ads_dollar_cost
            ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_cost)                             AS g_pos_4_to_9_ole_catalog_ads_dollar_cost
            ,sum(g_pos_10_plus_ole_catalog_ads_dollar_cost)                            AS g_pos_10_plus_ole_catalog_ads_dollar_cost
            ,sum(ole_non_catalog_ads_dollar_cost)                                      AS ole_non_catalog_ads_dollar_cost
            ,sum(g_pos_0_ole_non_catalog_ads_dollar_cost)                              AS g_pos_0_ole_non_catalog_ads_dollar_cost
            ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_cost)                         AS g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
            ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_cost)                         AS g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
            ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_cost)                        AS g_pos_10_plus_ole_non_catalog_ads_dollar_cost
            ,sum(ole_video_ads_dollar_cost)                                            AS ole_video_ads_dollar_cost
            ,sum(g_pos_0_ole_video_ads_dollar_cost)                                    AS g_pos_0_ole_video_ads_dollar_cost
            ,sum(g_pos_0_to_3_ole_video_ads_dollar_cost)                               AS g_pos_0_to_3_ole_video_ads_dollar_cost
            ,sum(g_pos_4_to_9_ole_video_ads_dollar_cost)                               AS g_pos_4_to_9_ole_video_ads_dollar_cost
            ,sum(g_pos_10_plus_ole_video_ads_dollar_cost)                              AS g_pos_10_plus_ole_video_ads_dollar_cost
            ,sum(ole_carousel_ads_dollar_cost)                                         AS ole_carousel_ads_dollar_cost
            ,sum(g_pos_0_ole_carousel_ads_dollar_cost)                                 AS g_pos_0_ole_carousel_ads_dollar_cost
            ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_cost)                            AS g_pos_0_to_3_ole_carousel_ads_dollar_cost
            ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_cost)                            AS g_pos_4_to_9_ole_carousel_ads_dollar_cost
            ,sum(g_pos_10_plus_ole_carousel_ads_dollar_cost)                           AS g_pos_10_plus_ole_carousel_ads_dollar_cost
            ,max(if_duplicate_spu_id)                                                  AS if_duplicate_spu_id
            ,max(if_g_pos_0_to_11_duplicate_spu_id)                                    AS if_g_pos_0_to_11_duplicate_spu_id
            ,max(if_g_pos_0_to_35_duplicate_spu_id)                                    AS if_g_pos_0_to_35_duplicate_spu_id
            ,max(if_duplicate_ad_id)                                                   AS if_duplicate_ad_id
            ,max(if_g_pos_0_to_11_duplicate_ad_id)                                     AS if_g_pos_0_to_11_duplicate_ad_id
            ,max(if_g_pos_0_to_35_duplicate_ad_id)                                     AS if_g_pos_0_to_35_duplicate_ad_id
            ,max(if_duplicate_creative_id)                                             AS if_duplicate_creative_id
            ,max(if_g_pos_0_to_11_duplicate_creative_id)                               AS if_g_pos_0_to_11_duplicate_creative_id
            ,max(if_g_pos_0_to_35_duplicate_creative_id)                               AS if_g_pos_0_to_35_duplicate_creative_id
            ,max(if_duplicate_creative_video_material_id)                              AS if_duplicate_creative_video_material_id
            ,max(if_g_pos_0_to_11_duplicate_creative_video_material_id)                AS if_g_pos_0_to_11_duplicate_creative_video_material_id
            ,max(if_g_pos_0_to_35_duplicate_creative_video_material_id)                AS if_g_pos_0_to_35_duplicate_creative_video_material_id
            ,max(if_duplicate_room_id)                                                 AS if_duplicate_room_id
            ,max(if_g_pos_0_to_11_duplicate_room_id)                                   AS if_g_pos_0_to_11_duplicate_room_id
            ,max(if_g_pos_0_to_35_duplicate_room_id)                                   AS if_g_pos_0_to_35_duplicate_room_id
            ,max(if_duplicate_dup_id)                                                  AS if_duplicate_dup_id
            ,max(if_g_pos_0_to_11_duplicate_dup_id)                                    AS if_g_pos_0_to_11_duplicate_dup_id
            ,max(if_g_pos_0_to_35_duplicate_dup_id)                                    AS if_g_pos_0_to_35_duplicate_dup_id
            ,max(if_duplicate_cover_sim_id)                                            AS if_duplicate_cover_sim_id
            ,max(if_g_pos_0_to_11_duplicate_cover_sim_id)                              AS if_g_pos_0_to_11_duplicate_cover_sim_id
            ,max(if_g_pos_0_to_35_duplicate_cover_sim_id)                              AS if_g_pos_0_to_35_duplicate_cover_sim_id
            ,max(if_enter_inner_flow)                                                  AS if_enter_inner_flow
            ,sum(ad_show_count_without_pseudo_pac_shop_card)                           AS ad_show_count_without_pseudo_pac_shop_card
            ,sum(g_pos_0_ad_show_count_without_pseudo_pac_shop_card)                   AS g_pos_0_ad_show_count_without_pseudo_pac_shop_card
            ,sum(g_pos_0_to_3_ad_show_count_without_pseudo_pac_shop_card)              AS g_pos_0_to_3_ad_show_count_without_pseudo_pac_shop_card
            --top4&top4+
            ,sum(user_side_g_pos_0_to_3_ads_show_count)                                AS user_side_g_pos_0_to_3_ads_show_count
            ,sum(user_side_g_pos_4_plus_ads_show_count)                                AS user_side_g_pos_4_plus_ads_show_count
            ,sum(position_0_to_3_search_result_show_cnt)                               AS position_0_to_3_search_result_show_cnt
            ,sum(position_4_plus_search_result_show_cnt)                               AS position_4_plus_search_result_show_cnt
            --新增loca_serveice 和电商意图show/search_result_show
            ,sum(if(is_local_service_poi_strong_intent=1,show_count,0))                             as is_local_service_poi_strong_intent_show_count
            ,sum(if(is_local_service_poi_strong_intent=1,show_count-pseudo_ads_show_count,0))        as is_local_service_poi_strong_intent_show_count_without_pseudo_ads
            ,sum(if(is_local_service_poi_strong_intent=1,search_result_show_cnt,0))                 as is_local_service_poi_strong_intent_search_result_show_cnt
            ,sum(if(is_local_service_poi_strong_intent=1,show_num,0))                               as is_local_service_poi_strong_intent_show_num
            ,sum(if(is_local_service_poi_strong_intent=1,show_num-pseudo_ads_show_num,0))            as is_local_service_poi_strong_intent_show_num_without_pseudo_ads
            ,sum(if(is_local_service_poi_strong_intent=1,search_result_show_num,0))                 as is_local_service_poi_strong_intent_search_result_show_num
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND sum(show_count)>0 AND max(if(request_log.search_id IS NOT NULL,1,0))=1,1,0) as is_local_service_poi_strong_intent_show_valid_pv
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND max(is_user_search)=1 AND CASE WHEN app_id IN (573733, 921108) THEN 'toko_mall' ELSE search_tab END='inner_flow_video',1,0) as is_local_service_poi_strong_intent_inner_search_pv
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND max(is_user_search)=1,1,0) as is_local_service_poi_strong_intent_search_pv
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND sum(show_count)>0 AND CASE WHEN app_id IN (573733, 921108) THEN 'toko_mall' ELSE search_tab END='inner_flow_video' AND max(if(request_log.search_id IS NOT NULL,1,0))=1,1,0) as is_local_service_poi_strong_intent_inner_ad_show_pv
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND sum(show_count)-sum(pseudo_ads_show_count)>0 AND max(if(request_log.search_id IS NOT NULL,1,0))=1,1,0) as is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads
            ,sum(if(is_local_service_poi_strong_intent=1,g_pos_0_ad_show_count,0))                  as is_local_service_poi_strong_intent_g_pos_0_ad_show_count
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND sum(g_pos_0_ad_show_count)>0 AND max(if(request_log.search_id IS NOT NULL,1,0))=1,1,0) as is_local_service_poi_strong_intent_g_pos_0_ad_show_pv
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND sum(g_pos_0_ad_show_count)-sum(g_pos_0_pseudo_ads_show_count)>0 AND max(if(request_log.search_id IS NOT NULL,1,0))=1,1,0) as is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads
            ,sum(if(is_local_service_poi_strong_intent=1,g_pos_0_to_3_ad_show_count,0))             as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_count
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND sum(g_pos_0_to_3_ad_show_count)>0 AND max(if(request_log.search_id IS NOT NULL,1,0))=1,1,0) as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv
            ,if(max(if(search_session.is_local_service_poi_strong_intent=1,1,0))=1 AND sum(g_pos_0_to_3_ad_show_count)-sum(g_pos_0_to_3_pseudo_ads_show_count)>0 AND max(if(request_log.search_id IS NOT NULL,1,0))=1,1,0) as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads
            ,sum(if(ecom_intent_cate is not null,show_count,0))                                     as has_ecom_intent_show_count
            ,sum(if(ecom_intent_cate is not null,search_result_show_cnt,0))                         as has_ecom_intent_search_result_show_cnt
            ,sum(if(ecom_intent_cate is not null,g_pos_0_ad_show_count,0))                          as has_ecom_intent_g_pos_0_ad_show_count
            ,sum(if(ecom_intent_cate is not null,g_pos_0_to_3_ad_show_count,0))                     as has_ecom_intent_g_pos_0_to_3_ad_show_count
            ,max(is_standalone_toko) as is_standalone_toko



    FROM    ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0 main_tb
    LEFT JOIN
            request_log
    ON      main_tb.search_id = request_log.search_id
    LEFT JOIN
            (
                SELECT   search_id
                        ,if_duplicate_spu_id
                        ,if_g_pos_0_to_11_duplicate_spu_id
                        ,if_g_pos_0_to_35_duplicate_spu_id
                        ,if_duplicate_ad_id
                        ,if_g_pos_0_to_11_duplicate_ad_id
                        ,if_g_pos_0_to_35_duplicate_ad_id
                        ,if_duplicate_creative_id
                        ,if_g_pos_0_to_11_duplicate_creative_id
                        ,if_g_pos_0_to_35_duplicate_creative_id
                        ,if_duplicate_creative_video_material_id
                        ,if_g_pos_0_to_11_duplicate_creative_video_material_id
                        ,if_g_pos_0_to_35_duplicate_creative_video_material_id
                        ,if_duplicate_room_id
                        ,if_g_pos_0_to_11_duplicate_room_id
                        ,if_g_pos_0_to_35_duplicate_room_id
                        ,if_duplicate_dup_id
                        ,if_g_pos_0_to_11_duplicate_dup_id
                        ,if_g_pos_0_to_35_duplicate_dup_id
                        ,if_duplicate_cover_sim_id
                        ,if_g_pos_0_to_11_duplicate_cover_sim_id
                        ,if_g_pos_0_to_35_duplicate_cover_sim_id
                FROM    ad_dwa.dwa_search_session_ad_profile_di_utc0
                WHERE   p_date = '${date}'
            ) session_ad_profile
    ON      main_tb.search_id = session_ad_profile.search_id
    LEFT JOIN
            (
                SELECT   search_id
                        ,ecom_intent_cate
                        ,is_local_service_poi_strong_intent
                FROM    ad_dim.dim_search_session_info_di_utc0
                WHERE   p_date = '${date}'
            ) search_session
    ON      main_tb.search_id = search_session.search_id
    WHERE   p_date = '${date}'
    AND     zone = '{{zone}}'
    GROUP BY
            main_tb.search_id
            ,CASE WHEN app_id IN (573733, 921108) THEN 'toko_mall' ELSE search_tab END
            ,search_new_source
)
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_metrics_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,NULL                                                                AS rit
        ,NULL                                                                AS label_level1
        ,NULL                                                                AS label_level2
        ,NULL                                                                AS label_level3
        ,sum(search_pv)                                                      AS search_pv
        ,sum(inner_search_pv)                                                AS inner_search_pv
        ,sum(search_result_show_cnt)                                         AS search_result_show_cnt
        ,sum(search_result_click_cnt)                                        AS search_result_click_cnt
        ,sum(search_result_show_num)                                         AS search_result_show_num
        ,sum(send_count)                                                     AS send_count
        ,sum(show_count)                                                     AS show_count
        ,sum(click_count)                                                    AS click_count
        ,sum(convert_count)                                                  AS convert_count
        ,sum(dollar_cost)                                                    AS dollar_cost
        ,sum(ad_request_pv)                                                  AS ad_request_pv
        ,sum(show_num)                                                       AS show_num
        ,sum(search_result_show_pv)                                          AS search_result_show_pv
        ,sum(inner_search_result_show_pv)                                    AS inner_search_result_show_pv
        ,sum(ad_show_pv)                                                     AS ad_show_pv
        ,sum(inner_ad_show_pv)                                               AS inner_ad_show_pv
        ,min(detection_uv)                                                   AS detection_uv
        ,sum(ad_show_twice_more_pv)                                          AS ad_show_twice_more_pv
        ,sum(inner_ad_show_twice_more_pv)                                    AS inner_ad_show_twice_more_pv
        ,sum(g_pos_0_ad_show_pv)                                             AS g_pos_0_ad_show_pv
        ,sum(g_pos_0_dollar_cost)                                            AS g_pos_0_dollar_cost
        ,sum(g_pos_1_ad_show_pv)                                             AS g_pos_1_ad_show_pv
        ,sum(g_pos_1_dollar_cost)                                            AS g_pos_1_dollar_cost
        ,sum(g_pos_2_ad_show_pv)                                             AS g_pos_2_ad_show_pv
        ,sum(g_pos_2_dollar_cost)                                            AS g_pos_2_dollar_cost
        ,sum(g_pos_3_ad_show_pv)                                             AS g_pos_3_ad_show_pv
        ,sum(g_pos_3_dollar_cost)                                            AS g_pos_3_dollar_cost
        ,sum(g_pos_4_ad_show_pv)                                             AS g_pos_4_ad_show_pv
        ,sum(g_pos_4_dollar_cost)                                            AS g_pos_4_dollar_cost
        ,sum(g_pos_5_ad_show_pv)                                             AS g_pos_5_ad_show_pv
        ,sum(g_pos_5_dollar_cost)                                            AS g_pos_5_dollar_cost
        ,sum(g_pos_0_to_3_ad_show_pv)                                        AS g_pos_0_to_3_ad_show_pv
        ,sum(g_pos_0_to_3_dollar_cost)                                       AS g_pos_0_to_3_dollar_cost
        ,sum(g_pos_4_to_9_ad_show_pv)                                        AS g_pos_4_to_9_ad_show_pv
        ,sum(g_pos_4_to_9_dollar_cost)                                       AS g_pos_4_to_9_dollar_cost
        ,sum(g_pos_10_plus_ad_show_pv)                                       AS g_pos_10_plus_ad_show_pv
        ,sum(g_pos_10_plus_dollar_cost)                                      AS g_pos_10_plus_dollar_cost
        ,sum(g_pos_0_ad_show_pv_without_promote)                             AS g_pos_0_ad_show_pv_without_promote
        ,sum(g_pos_0_dollar_cost_without_promote)                            AS g_pos_0_dollar_cost_without_promote
        ,sum(g_pos_1_ad_show_pv_without_promote)                             AS g_pos_1_ad_show_pv_without_promote
        ,sum(g_pos_1_dollar_cost_without_promote)                            AS g_pos_1_dollar_cost_without_promote
        ,sum(g_pos_2_ad_show_pv_without_promote)                             AS g_pos_2_ad_show_pv_without_promote
        ,sum(g_pos_2_dollar_cost_without_promote)                            AS g_pos_2_dollar_cost_without_promote
        ,sum(g_pos_3_ad_show_pv_without_promote)                             AS g_pos_3_ad_show_pv_without_promote
        ,sum(g_pos_3_dollar_cost_without_promote)                            AS g_pos_3_dollar_cost_without_promote
        ,sum(g_pos_4_ad_show_pv_without_promote)                             AS g_pos_4_ad_show_pv_without_promote
        ,sum(g_pos_4_dollar_cost_without_promote)                            AS g_pos_4_dollar_cost_without_promote
        ,sum(g_pos_5_ad_show_pv_without_promote)                             AS g_pos_5_ad_show_pv_without_promote
        ,sum(g_pos_5_dollar_cost_without_promote)                            AS g_pos_5_dollar_cost_without_promote
        ,sum(g_pos_0_to_3_ad_show_pv_without_promote)                        AS g_pos_0_to_3_ad_show_pv_without_promote
        ,sum(g_pos_0_to_3_dollar_cost_without_promote)                       AS g_pos_0_to_3_dollar_cost_without_promote
        ,sum(g_pos_4_to_9_ad_show_pv_without_promote)                        AS g_pos_4_to_9_ad_show_pv_without_promote
        ,sum(g_pos_4_to_9_dollar_cost_without_promote)                       AS g_pos_4_to_9_dollar_cost_without_promote
        ,sum(g_pos_10_plus_ad_show_pv_without_promote)                       AS g_pos_10_plus_ad_show_pv_without_promote
        ,sum(g_pos_10_plus_dollar_cost_without_promote)                      AS g_pos_10_plus_dollar_cost_without_promote
        ,sum(shop_vsa_show_valid_pv)                                         AS shop_vsa_show_valid_pv
        ,sum(shop_psa_show_valid_pv)                                         AS shop_psa_show_valid_pv
        ,sum(shop_lsa_show_valid_pv)                                         AS shop_lsa_show_valid_pv
        ,sum(shop_ads_show_valid_pv)                                         AS shop_ads_show_valid_pv
        ,sum(shop_vsa_show_count)                                            AS shop_vsa_show_count
        ,sum(shop_psa_show_count)                                            AS shop_psa_show_count
        ,sum(shop_lsa_show_count)                                            AS shop_lsa_show_count
        ,sum(shop_ads_show_count)                                            AS shop_ads_show_count
        ,sum(shop_vsa_dollar_cost)                                           AS shop_vsa_dollar_cost
        ,sum(shop_psa_dollar_cost)                                           AS shop_psa_dollar_cost
        ,sum(shop_lsa_dollar_cost)                                           AS shop_lsa_dollar_cost
        ,sum(g_pos_0_shop_vsa_dollar_cost)                                   AS g_pos_0_shop_vsa_dollar_cost
        ,sum(g_pos_0_shop_psa_dollar_cost)                                   AS g_pos_0_shop_psa_dollar_cost
        ,sum(g_pos_0_shop_lsa_dollar_cost)                                   AS g_pos_0_shop_lsa_dollar_cost
        ,sum(g_pos_0_shop_vsa_show_count)                                    AS g_pos_0_shop_vsa_show_count
        ,sum(g_pos_0_shop_psa_show_count)                                    AS g_pos_0_shop_psa_show_count
        ,sum(g_pos_0_shop_lsa_show_count)                                    AS g_pos_0_shop_lsa_show_count
        ,sum(g_pos_0_shop_vsa_show_valid_pv)                                 AS g_pos_0_shop_vsa_show_valid_pv
        ,sum(g_pos_0_shop_psa_show_valid_pv)                                 AS g_pos_0_shop_psa_show_valid_pv
        ,sum(g_pos_0_shop_lsa_show_valid_pv)                                 AS g_pos_0_shop_lsa_show_valid_pv
        ,sum(g_pos_0_shop_ads_show_valid_pv)                                 AS g_pos_0_shop_ads_show_valid_pv
        ,sum(g_pos_0_to_3_shop_vsa_dollar_cost)                              AS g_pos_0_to_3_shop_vsa_dollar_cost
        ,sum(g_pos_0_to_3_shop_psa_dollar_cost)                              AS g_pos_0_to_3_shop_psa_dollar_cost
        ,sum(g_pos_0_to_3_shop_lsa_dollar_cost)                              AS g_pos_0_to_3_shop_lsa_dollar_cost
        ,sum(g_pos_0_to_3_shop_vsa_show_count)                               AS g_pos_0_to_3_shop_vsa_show_count
        ,sum(g_pos_0_to_3_shop_psa_show_count)                               AS g_pos_0_to_3_shop_psa_show_count
        ,sum(g_pos_0_to_3_shop_lsa_show_count)                               AS g_pos_0_to_3_shop_lsa_show_count
        ,sum(g_pos_0_to_3shop_vsa_show_valid_pv)                             AS g_pos_0_to_3shop_vsa_show_valid_pv
        ,sum(g_pos_0_to_3shop_psa_show_valid_pv)                             AS g_pos_0_to_3shop_psa_show_valid_pv
        ,sum(g_pos_0_to_3shop_lsa_show_valid_pv)                             AS g_pos_0_to_3shop_lsa_show_valid_pv
        ,sum(g_pos_0_to_3shop_ads_show_valid_pv)                             AS g_pos_0_to_3shop_ads_show_valid_pv
        ,sum(g_pos_0_to_5_ad_show_count)                                     AS g_pos_0_to_5_ad_show_count
        ,sum(g_pos_0_to_5_dollar_cost)                                       AS g_pos_0_to_5_dollar_cost
        ,sum(pseudo_ads_show_count)                                          AS pseudo_ads_show_count
        ,sum(pseudo_ads_click_count)                                         AS pseudo_ads_click_count
        ,sum(pseudo_ads_convert_count)                                       AS pseudo_ads_convert_count
        ,sum(pseudo_ads_dollar_cost)                                         AS pseudo_ads_dollar_cost
        ,sum(g_pos_0_pseudo_ads_show_count)                                  AS g_pos_0_pseudo_ads_show_count
        ,sum(g_pos_0_pseudo_ads_dollar_cost)                                 AS g_pos_0_pseudo_ads_dollar_cost
        ,sum(g_pos_0_to_3_pseudo_ads_show_count)                             AS g_pos_0_to_3_pseudo_ads_show_count
        ,sum(g_pos_0_to_3_pseudo_ads_dollar_cost)                            AS g_pos_0_to_3_pseudo_ads_dollar_cost
        ,sum(g_pos_0_to_5_pseudo_ads_show_count)                             AS g_pos_0_to_5_pseudo_ads_show_count
        ,sum(g_pos_0_to_5_pseudo_ads_dollar_cost)                            AS g_pos_0_to_5_pseudo_ads_dollar_cost
        ,sum(pseudo_ads_show_count_no_lift1)                                 AS pseudo_ads_show_count_no_lift1
        ,sum(pseudo_ads_click_count_no_lift1)                                AS pseudo_ads_click_count_no_lift1
        ,sum(pseudo_ads_convert_count_no_lift1)                              AS pseudo_ads_convert_count_no_lift1
        ,sum(pseudo_ads_dollar_cost_no_lift1)                                AS pseudo_ads_dollar_cost_no_lift1
        ,sum(g_pos_0_pseudo_ads_show_count_no_lift1)                         AS g_pos_0_pseudo_ads_show_count_no_lift1
        ,sum(g_pos_0_pseudo_ads_dollar_cost_no_lift1)                        AS g_pos_0_pseudo_ads_dollar_cost_no_lift1
        ,sum(g_pos_0_to_3_pseudo_ads_show_count_no_lift1)                    AS g_pos_0_to_3_pseudo_ads_show_count_no_lift1
        ,sum(g_pos_0_to_3_pseudo_ads_dollar_cost_no_lift1)                   AS g_pos_0_to_3_pseudo_ads_dollar_cost_no_lift1
        ,sum(g_pos_0_to_5_pseudo_ads_show_count_no_lift1)                    AS g_pos_0_to_5_pseudo_ads_show_count_no_lift1
        ,sum(g_pos_0_to_5_pseudo_ads_dollar_cost_no_lift1)                   AS g_pos_0_to_5_pseudo_ads_dollar_cost_no_lift1
        ,sum(ad_show_pv_without_pseudo_ads)                                  AS ad_show_pv_without_pseudo_ads
        ,sum(g_pos_0_ad_show_pv_without_pseudo_ads)                          AS g_pos_0_ad_show_pv_without_pseudo_ads
        ,sum(g_pos_0_to_3_ad_show_pv_without_pseudo_ads)                     AS g_pos_0_to_3_ad_show_pv_without_pseudo_ads
        ,sum(g_pos_0_to_5_ad_show_pv_without_pseudo_ads)                     AS g_pos_0_to_5_ad_show_pv_without_pseudo_ads
        ,sum(ad_show_pv_without_pseudo_ads_no_lift1)                         AS ad_show_pv_without_pseudo_ads_no_lift1
        ,sum(g_pos_0_ad_show_pv_without_pseudo_ads_no_lift1)                 AS g_pos_0_ad_show_pv_without_pseudo_ads_no_lift1
        ,sum(g_pos_0_to_3_ad_show_pv_without_pseudo_ads_no_lift1)            AS g_pos_0_to_3_ad_show_pv_without_pseudo_ads_no_lift1
        ,sum(g_pos_0_to_5_ad_show_pv_without_pseudo_ads_no_lift1)            AS g_pos_0_to_5_ad_show_pv_without_pseudo_ads_no_lift1
        ,sum(roi2_ads_show_count)                                            AS roi2_ads_show_count
        ,sum(ad_show_pv_with_pseduo_ads_lift1)                               AS ad_show_pv_with_pseduo_ads_lift1
        ,sum(ad_show_pv_with_roi2_ads_lift1)                                 AS ad_show_pv_with_roi2_ads_lift1
        ,sum(ad_show_pv_with_shop_ads_lift1)                                 AS ad_show_pv_with_shop_ads_lift1
        ,sum(ad_show_pv_with_roi2_disturbance_up_show)                       AS ad_show_pv_with_roi2_disturbance_up_show
        ,sum(ad_show_pv_with_roi2_disturbance_down_show)                     AS ad_show_pv_with_roi2_disturbance_down_show
        ,sum(ad_show_pv_with_roi2_disturbance_unchanged_show)                AS ad_show_pv_with_roi2_disturbance_unchanged_show
        ,sum(ad_show_pv_with_roi2_disturbance_show)                          AS ad_show_pv_with_roi2_disturbance_show
        ,sum(roi2_disturbance_up_show)                                       AS roi2_disturbance_up_show
        ,sum(roi2_disturbance_down_show)                                     AS roi2_disturbance_down_show
        ,sum(roi2_disturbance_unchanged_show)                                AS roi2_disturbance_unchanged_show
        ,sum(g_pos_0_to_5_ad_show_pv)                                        AS g_pos_0_to_5_ad_show_pv
        ,sum(direct_onsite_shopping_value_usd)                               AS direct_onsite_shopping_value_usd
        ,sum(total_onsite_shopping_value_usd)                                AS total_onsite_shopping_value_usd
        ,sum(shop_card_ads_show_valid_pv)                                    AS shop_card_show_valid_pv
        ,sum(shop_card_ads_dollar_cost)                                      AS shop_card_ads_dollar_cost
        ,sum(shop_card_show_pv)                                              AS shop_card_show_pv
        ,sum(g_pos_0_to_5_shop_soft_ads_show_count)                          AS g_pos_0_to_5_shop_soft_ads_show_count
        ,sum(g_pos_0_to_5_shop_ads_show_count)                               AS g_pos_0_to_5_shop_ads_show_count
        ,sum(shop_soft_ads_show_count)                                       AS shop_soft_ads_show_count
        ,sum(shop_soft_ads_click_count)                                      AS shop_soft_ads_click_count
        ,sum(shop_soft_ads_convert_count)                                    AS shop_soft_ads_convert_count
        ,sum(shop_soft_ads_dollar_cost)                                      AS shop_soft_ads_dollar_cost
        ,sum(authority_shop_ads_dollar_cost)                                 AS authority_shop_ads_dollar_cost
        ,sum(authority_shop_ads_show_count)                                  AS authority_shop_ads_show_count
        ,sum(authority_shop_ads_show_pv)                                     AS authority_shop_ads_show_pv
        ,sum(authority_doc_0_shop_ads_show_pv)                               AS authority_doc_0_shop_ads_show_pv
        ,sum(authority_doc_1_shop_ads_show_pv)                               AS authority_doc_1_shop_ads_show_pv
        ,sum(authority_doc_2_shop_ads_show_pv)                               AS authority_doc_2_shop_ads_show_pv
        ,sum(authority_doc_3_shop_ads_show_pv)                               AS authority_doc_3_shop_ads_show_pv
        ,sum(authority_doc_4_shop_ads_show_pv)                               AS authority_doc_4_shop_ads_show_pv
        ,sum(g_pos_0_to_3_authority_shop_ads_show_count)                     AS g_pos_0_to_3_authority_shop_ads_show_count
        ,sum(g_pos_0_to_3_authority_shop_ads_show_pv)                        AS g_pos_0_to_3_authority_shop_ads_show_pv
        ,app_id
        ,sum(shop_product_card_ads_show_count)                               AS shop_product_card_ads_show_count
        ,sum(shop_video_ads_show_count)                                      AS shop_video_ads_show_count
        ,sum(shop_live_ads_show_count)                                       AS shop_live_ads_show_count
        ,sum(shop_product_card_ads_show_count_without_pseudo)                AS shop_product_card_ads_show_count_without_pseudo
        ,sum(shop_video_ads_show_count_without_pseudo)                       AS shop_video_ads_show_count_without_pseudo
        ,sum(shop_live_ads_show_count_without_pseudo)                        AS shop_live_ads_show_count_without_pseudo
        ,sum(shop_card_ads_show_count_without_pseudo)                        AS shop_card_ads_show_count_without_pseudo
        ,sum(shop_card_ads_show_count)                                       AS shop_card_ads_show_count
        ,sum(shop_product_card_ads_show_valid_pv)                            AS shop_product_card_ads_show_valid_pv
        ,sum(single_ad_show_pv)                                              AS single_ad_show_pv
        ,sum(single_ad_show_pv_shop_pseudo)                                  AS single_ad_show_pv_shop_pseudo
        ,sum(single_ad_show_pv_shop_normal)                                  AS single_ad_show_pv_shop_normal
        ,sum(pseudo_ads_show_num)                                            AS pseudo_ads_show_num
        ,sum(g_pos_0_ad_show_pv_without_brand_ads)                           AS g_pos_0_ad_show_pv_without_brand_ads
        ,sum(g_pos_0_ad_show_pv_without_brand_promote_ads)                   AS g_pos_0_ad_show_pv_without_brand_promote_ads
        ,sum(ole_ads_show_valid_pv)                                          AS ole_ads_show_valid_pv
        ,sum(g_pos_0_ole_ads_show_valid_pv)                                  AS g_pos_0_ole_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_ads_show_valid_pv)                             AS g_pos_0_to_3_ole_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_ads_show_valid_pv)                             AS g_pos_4_to_9_ole_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_ads_show_valid_pv)                            AS g_pos_10_plus_ole_ads_show_valid_pv
        ,sum(ole_catalog_ads_show_valid_pv)                                  AS ole_catalog_ads_show_valid_pv
        ,sum(g_pos_0_ole_catalog_ads_show_valid_pv)                          AS g_pos_0_ole_catalog_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_catalog_ads_show_valid_pv)                     AS g_pos_0_to_3_ole_catalog_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_catalog_ads_show_valid_pv)                     AS g_pos_4_to_9_ole_catalog_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_catalog_ads_show_valid_pv)                    AS g_pos_10_plus_ole_catalog_ads_show_valid_pv
        ,sum(ole_non_catalog_ads_show_valid_pv)                              AS ole_non_catalog_ads_show_valid_pv
        ,sum(g_pos_0_ole_non_catalog_ads_show_valid_pv)                      AS g_pos_0_ole_non_catalog_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv)                 AS g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv)                 AS g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_non_catalog_ads_show_valid_pv)                AS g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
        ,sum(ole_video_ads_show_valid_pv)                                    AS ole_video_ads_show_valid_pv
        ,sum(g_pos_0_ole_video_ads_show_valid_pv)                            AS g_pos_0_ole_video_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_video_ads_show_valid_pv)                       AS g_pos_0_to_3_ole_video_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_video_ads_show_valid_pv)                       AS g_pos_4_to_9_ole_video_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_video_ads_show_valid_pv)                      AS g_pos_10_plus_ole_video_ads_show_valid_pv
        ,sum(ole_carousel_ads_show_valid_pv)                                 AS ole_carousel_ads_show_valid_pv
        ,sum(g_pos_0_ole_carousel_ads_show_valid_pv)                         AS g_pos_0_ole_carousel_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_carousel_ads_show_valid_pv)                    AS g_pos_0_to_3_ole_carousel_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_carousel_ads_show_valid_pv)                    AS g_pos_4_to_9_ole_carousel_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_carousel_ads_show_valid_pv)                   AS g_pos_10_plus_ole_carousel_ads_show_valid_pv
        ,sum(ole_ads_show_count)                                             AS ole_ads_show_count
        ,sum(g_pos_0_ole_ads_show_count)                                     AS g_pos_0_ole_ads_show_count
        ,sum(g_pos_0_to_3_ole_ads_show_count)                                AS g_pos_0_to_3_ole_ads_show_count
        ,sum(g_pos_4_to_9_ole_ads_show_count)                                AS g_pos_4_to_9_ole_ads_show_count
        ,sum(g_pos_10_plus_ole_ads_show_count)                               AS g_pos_10_plus_ole_ads_show_count
        ,sum(ole_catalog_ads_show_count)                                     AS ole_catalog_ads_show_count
        ,sum(g_pos_0_ole_catalog_ads_show_count)                             AS g_pos_0_ole_catalog_ads_show_count
        ,sum(g_pos_0_to_3_ole_catalog_ads_show_count)                        AS g_pos_0_to_3_ole_catalog_ads_show_count
        ,sum(g_pos_4_to_9_ole_catalog_ads_show_count)                        AS g_pos_4_to_9_ole_catalog_ads_show_count
        ,sum(g_pos_10_plus_ole_catalog_ads_show_count)                       AS g_pos_10_plus_ole_catalog_ads_show_count
        ,sum(ole_non_catalog_ads_show_count)                                 AS ole_non_catalog_ads_show_count
        ,sum(g_pos_0_ole_non_catalog_ads_show_count)                         AS g_pos_0_ole_non_catalog_ads_show_count
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_show_count)                    AS g_pos_0_to_3_ole_non_catalog_ads_show_count
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_show_count)                    AS g_pos_4_to_9_ole_non_catalog_ads_show_count
        ,sum(g_pos_10_plus_ole_non_catalog_ads_show_count)                   AS g_pos_10_plus_ole_non_catalog_ads_show_count
        ,sum(ole_video_ads_show_count)                                       AS ole_video_ads_show_count
        ,sum(g_pos_0_ole_video_ads_show_count)                               AS g_pos_0_ole_video_ads_show_count
        ,sum(g_pos_0_to_3_ole_video_ads_show_count)                          AS g_pos_0_to_3_ole_video_ads_show_count
        ,sum(g_pos_4_to_9_ole_video_ads_show_count)                          AS g_pos_4_to_9_ole_video_ads_show_count
        ,sum(g_pos_10_plus_ole_video_ads_show_count)                         AS g_pos_10_plus_ole_video_ads_show_count
        ,sum(ole_carousel_ads_show_count)                                    AS ole_carousel_ads_show_count
        ,sum(g_pos_0_ole_carousel_ads_show_count)                            AS g_pos_0_ole_carousel_ads_show_count
        ,sum(g_pos_0_to_3_ole_carousel_ads_show_count)                       AS g_pos_0_to_3_ole_carousel_ads_show_count
        ,sum(g_pos_4_to_9_ole_carousel_ads_show_count)                       AS g_pos_4_to_9_ole_carousel_ads_show_count
        ,sum(g_pos_10_plus_ole_carousel_ads_show_count)                      AS g_pos_10_plus_ole_carousel_ads_show_count
        ,sum(ole_ads_dollar_cost)                                            AS ole_ads_dollar_cost
        ,sum(g_pos_0_ole_ads_dollar_cost)                                    AS g_pos_0_ole_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_ads_dollar_cost)                               AS g_pos_0_to_3_ole_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_ads_dollar_cost)                               AS g_pos_4_to_9_ole_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_ads_dollar_cost)                              AS g_pos_10_plus_ole_ads_dollar_cost
        ,sum(ole_catalog_ads_dollar_cost)                                    AS ole_catalog_ads_dollar_cost
        ,sum(g_pos_0_ole_catalog_ads_dollar_cost)                            AS g_pos_0_ole_catalog_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_cost)                       AS g_pos_0_to_3_ole_catalog_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_cost)                       AS g_pos_4_to_9_ole_catalog_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_catalog_ads_dollar_cost)                      AS g_pos_10_plus_ole_catalog_ads_dollar_cost
        ,sum(ole_non_catalog_ads_dollar_cost)                                AS ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_0_ole_non_catalog_ads_dollar_cost)                        AS g_pos_0_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_cost)                   AS g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_cost)                   AS g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_cost)                  AS g_pos_10_plus_ole_non_catalog_ads_dollar_cost
        ,sum(ole_video_ads_dollar_cost)                                      AS ole_video_ads_dollar_cost
        ,sum(g_pos_0_ole_video_ads_dollar_cost)                              AS g_pos_0_ole_video_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_video_ads_dollar_cost)                         AS g_pos_0_to_3_ole_video_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_video_ads_dollar_cost)                         AS g_pos_4_to_9_ole_video_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_video_ads_dollar_cost)                        AS g_pos_10_plus_ole_video_ads_dollar_cost
        ,sum(ole_carousel_ads_dollar_cost)                                   AS ole_carousel_ads_dollar_cost
        ,sum(g_pos_0_ole_carousel_ads_dollar_cost)                           AS g_pos_0_ole_carousel_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_cost)                      AS g_pos_0_to_3_ole_carousel_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_cost)                      AS g_pos_4_to_9_ole_carousel_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_carousel_ads_dollar_cost)                     AS g_pos_10_plus_ole_carousel_ads_dollar_cost
        ,sum(duplicate_spu_id_ads_show_pv)                                   AS duplicate_spu_id_ads_show_pv
        ,sum(g_pos_0_to_11_duplicate_spu_id_ads_show_pv)                     AS g_pos_0_to_11_duplicate_spu_id_ads_show_pv
        ,sum(g_pos_0_to_35_duplicate_spu_id_ads_show_pv)                     AS g_pos_0_to_35_duplicate_spu_id_ads_show_pv
        ,sum(duplicate_ad_id_ads_show_pv)                                    AS duplicate_ad_id_ads_show_pv
        ,sum(g_pos_0_to_11_duplicate_ad_id_ads_show_pv)                      AS g_pos_0_to_11_duplicate_ad_id_ads_show_pv
        ,sum(g_pos_0_to_35_duplicate_ad_id_ads_show_pv)                      AS g_pos_0_to_35_duplicate_ad_id_ads_show_pv
        ,sum(duplicate_creative_id_ads_show_pv)                              AS duplicate_creative_id_ads_show_pv
        ,sum(g_pos_0_to_11_duplicate_creative_id_ads_show_pv)                AS g_pos_0_to_11_duplicate_creative_id_ads_show_pv
        ,sum(g_pos_0_to_35_duplicate_creative_id_ads_show_pv)                AS g_pos_0_to_35_duplicate_creative_id_ads_show_pv
        ,sum(duplicate_creative_video_material_id_ads_show_pv)               AS duplicate_creative_video_material_id_ads_show_pv
        ,sum(g_pos_0_to_11_duplicate_creative_video_material_id_ads_show_pv) AS g_pos_0_to_11_duplicate_creative_video_material_id_ads_show_pv
        ,sum(g_pos_0_to_35_duplicate_creative_video_material_id_ads_show_pv) AS g_pos_0_to_35_duplicate_creative_video_material_id_ads_show_pv
        ,sum(duplicate_room_id_ads_show_pv)                                  AS duplicate_room_id_ads_show_pv
        ,sum(g_pos_0_to_11_duplicate_room_id_ads_show_pv)                    AS g_pos_0_to_11_duplicate_room_id_ads_show_pv
        ,sum(g_pos_0_to_35_duplicate_room_id_ads_show_pv)                    AS g_pos_0_to_35_duplicate_room_id_ads_show_pv
        ,sum(duplicate_dup_id_ads_show_pv)                                   AS duplicate_dup_id_ads_show_pv
        ,sum(g_pos_0_to_11_duplicate_dup_id_ads_show_pv)                     AS g_pos_0_to_11_duplicate_dup_id_ads_show_pv
        ,sum(g_pos_0_to_35_duplicate_dup_id_ads_show_pv)                     AS g_pos_0_to_35_duplicate_dup_id_ads_show_pv
        ,sum(duplicate_cover_sim_id_ads_show_pv)                             AS duplicate_cover_sim_id_ads_show_pv
        ,sum(g_pos_0_to_11_duplicate_cover_sim_id_ads_show_pv)               AS g_pos_0_to_11_duplicate_cover_sim_id_ads_show_pv
        ,sum(g_pos_0_to_35_duplicate_cover_sim_id_ads_show_pv)               AS g_pos_0_to_35_duplicate_cover_sim_id_ads_show_pv
        ,sum(enter_inner_flow_pv)                                            AS enter_inner_flow_pv
        ,sum(ad_show_pv_without_pseudo_pac_shop_card)                        AS ad_show_pv_without_pseudo_pac_shop_card
        ,sum(g_pos_0_without_pseudo_pac_shop_card_ads_show_pv)               AS g_pos_0_without_pseudo_pac_shop_card_ads_show_pv
        ,sum(g_pos_0_to_3_without_pseudo_pac_shop_card_ads_show_pv)          AS g_pos_0_to_3_without_pseudo_pac_shop_card_ads_show_pv
        --top4&top4+
        ,sum(user_side_g_pos_0_to_3_ads_show_count)                          AS user_side_g_pos_0_to_3_ads_show_count
        ,sum(user_side_g_pos_4_plus_ads_show_count)                          AS user_side_g_pos_4_plus_ads_show_count
        ,sum(position_0_to_3_search_result_show_cnt)                         AS position_0_to_3_search_result_show_cnt
        ,sum(position_4_plus_search_result_show_cnt)                         AS position_4_plus_search_result_show_cnt
        ,sum(is_local_service_poi_strong_intent_show_count)                  as is_local_service_poi_strong_intent_show_count
        ,sum(is_local_service_poi_strong_intent_search_result_show_cnt)      as is_local_service_poi_strong_intent_search_result_show_cnt
        ,sum(is_local_service_poi_strong_intent_g_pos_0_ad_show_count)       as is_local_service_poi_strong_intent_g_pos_0_ad_show_count
        ,sum(is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_count)  as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_count
        ,sum(has_ecom_intent_show_count)                                     as has_ecom_intent_show_count
        ,sum(has_ecom_intent_search_result_show_cnt)                         as has_ecom_intent_search_result_show_cnt
        ,sum(has_ecom_intent_g_pos_0_ad_show_count)                          as has_ecom_intent_g_pos_0_ad_show_count
        ,sum(has_ecom_intent_g_pos_0_to_3_ad_show_count)                     as has_ecom_intent_g_pos_0_to_3_ad_show_count
        ,is_standalone_toko
        ,sum(is_local_service_poi_strong_intent_show_count_without_pseudo_ads) as is_local_service_poi_strong_intent_show_count_without_pseudo_ads
        ,sum(is_local_service_poi_strong_intent_show_num)                    as is_local_service_poi_strong_intent_show_num
        ,sum(is_local_service_poi_strong_intent_show_num_without_pseudo_ads) as is_local_service_poi_strong_intent_show_num_without_pseudo_ads
        ,sum(is_local_service_poi_strong_intent_search_result_show_num)      as is_local_service_poi_strong_intent_search_result_show_num
        ,sum(is_local_service_poi_strong_intent_show_valid_pv)               as is_local_service_poi_strong_intent_show_valid_pv
        ,sum(is_local_service_poi_strong_intent_inner_search_pv)             as is_local_service_poi_strong_intent_inner_search_pv
        ,sum(is_local_service_poi_strong_intent_search_pv)                   as is_local_service_poi_strong_intent_search_pv
        ,sum(is_local_service_poi_strong_intent_inner_ad_show_pv)            as is_local_service_poi_strong_intent_inner_ad_show_pv
        ,sum(is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads) as is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads
        ,sum(is_local_service_poi_strong_intent_g_pos_0_ad_show_pv)          as is_local_service_poi_strong_intent_g_pos_0_ad_show_pv
        ,sum(is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads) as is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads
        ,sum(is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv)     as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv
        ,sum(is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads) as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads
FROM    (
            SELECT   search_tab
                    ,search_new_source
                    ,country_code
                    ,app_id
                    ,NULL                                                                                       AS label_level1
                    ,NULL                                                                                       AS label_level2
                    ,NULL                                                                                       AS label_level3
                    ,count(if(is_user_search = 1, search_id, NULL))                                             AS search_pv
                    ,count(if(is_user_search = 1 AND search_tab = 'inner_flow_video', search_id, NULL))         AS inner_search_pv
                    ,sum(search_result_show_cnt)                                                                AS search_result_show_cnt
                    ,sum(search_result_click_cnt)                                                               AS search_result_click_cnt
                    ,sum(search_result_show_num)                                                                AS search_result_show_num
                    ,0                                                                                          AS send_count
                    ,0                                                                                          AS show_count
                    ,0                                                                                          AS click_count
                    ,0                                                                                          AS convert_count
                    ,0                                                                                          AS dollar_cost
                    ,0                                                                                          AS ad_request_pv
                    ,0                                                                                          AS show_num
                    ,count(if(search_result_show_num > 0, search_id, NULL))                                     AS search_result_show_pv
                    ,count(if(search_result_show_num > 0 AND search_tab = 'inner_flow_video', search_id, NULL)) AS inner_search_result_show_pv
                    ,0                                                                                          AS ad_show_pv
                    ,0                                                                                          AS inner_ad_show_pv
                    ,count(DISTINCT user_id)                                                                    AS detection_uv
                    ,0                                                                                          AS ad_show_twice_more_pv
                    ,0                                                                                          AS inner_ad_show_twice_more_pv
                    ,0                                                                                          AS g_pos_0_ad_show_pv
                    ,0                                                                                          AS g_pos_0_dollar_cost
                    ,0                                                                                          AS g_pos_1_ad_show_pv
                    ,0                                                                                          AS g_pos_1_dollar_cost
                    ,0                                                                                          AS g_pos_2_ad_show_pv
                    ,0                                                                                          AS g_pos_2_dollar_cost
                    ,0                                                                                          AS g_pos_3_ad_show_pv
                    ,0                                                                                          AS g_pos_3_dollar_cost
                    ,0                                                                                          AS g_pos_4_ad_show_pv
                    ,0                                                                                          AS g_pos_4_dollar_cost
                    ,0                                                                                          AS g_pos_5_ad_show_pv
                    ,0                                                                                          AS g_pos_5_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_ad_show_pv
                    ,0                                                                                          AS g_pos_0_to_3_dollar_cost
                    ,0                                                                                          AS g_pos_4_to_9_ad_show_pv
                    ,0                                                                                          AS g_pos_4_to_9_dollar_cost
                    ,0                                                                                          AS g_pos_10_plus_ad_show_pv
                    ,0                                                                                          AS g_pos_10_plus_dollar_cost
                    ,0                                                                                          AS g_pos_0_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_0_dollar_cost_without_promote
                    ,0                                                                                          AS g_pos_1_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_1_dollar_cost_without_promote
                    ,0                                                                                          AS g_pos_2_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_2_dollar_cost_without_promote
                    ,0                                                                                          AS g_pos_3_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_3_dollar_cost_without_promote
                    ,0                                                                                          AS g_pos_4_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_4_dollar_cost_without_promote
                    ,0                                                                                          AS g_pos_5_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_5_dollar_cost_without_promote
                    ,0                                                                                          AS g_pos_0_to_3_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_0_to_3_dollar_cost_without_promote
                    ,0                                                                                          AS g_pos_4_to_9_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_4_to_9_dollar_cost_without_promote
                    ,0                                                                                          AS g_pos_10_plus_ad_show_pv_without_promote
                    ,0                                                                                          AS g_pos_10_plus_dollar_cost_without_promote
                    ,0                                                                                          AS shop_vsa_show_valid_pv
                    ,0                                                                                          AS shop_psa_show_valid_pv
                    ,0                                                                                          AS shop_lsa_show_valid_pv
                    ,0                                                                                          AS shop_ads_show_valid_pv
                    ,0                                                                                          AS shop_vsa_show_count
                    ,0                                                                                          AS shop_psa_show_count
                    ,0                                                                                          AS shop_lsa_show_count
                    ,0                                                                                          AS shop_ads_show_count
                    ,0                                                                                          AS shop_vsa_dollar_cost
                    ,0                                                                                          AS shop_psa_dollar_cost
                    ,0                                                                                          AS shop_lsa_dollar_cost
                    ,0                                                                                          AS g_pos_0_shop_vsa_dollar_cost
                    ,0                                                                                          AS g_pos_0_shop_psa_dollar_cost
                    ,0                                                                                          AS g_pos_0_shop_lsa_dollar_cost
                    ,0                                                                                          AS g_pos_0_shop_vsa_show_count
                    ,0                                                                                          AS g_pos_0_shop_psa_show_count
                    ,0                                                                                          AS g_pos_0_shop_lsa_show_count
                    ,0                                                                                          AS g_pos_0_shop_vsa_show_valid_pv
                    ,0                                                                                          AS g_pos_0_shop_psa_show_valid_pv
                    ,0                                                                                          AS g_pos_0_shop_lsa_show_valid_pv
                    ,0                                                                                          AS g_pos_0_shop_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3_shop_vsa_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_shop_psa_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_shop_lsa_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_shop_vsa_show_count
                    ,0                                                                                          AS g_pos_0_to_3_shop_psa_show_count
                    ,0                                                                                          AS g_pos_0_to_3_shop_lsa_show_count
                    ,0                                                                                          AS g_pos_0_to_3shop_vsa_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3shop_psa_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3shop_lsa_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3shop_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_5_ad_show_count
                    ,0                                                                                          AS g_pos_0_to_5_dollar_cost
                    ,0                                                                                          AS pseudo_ads_show_count
                    ,0                                                                                          AS pseudo_ads_click_count
                    ,0                                                                                          AS pseudo_ads_convert_count
                    ,0                                                                                          AS pseudo_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_pseudo_ads_show_count
                    ,0                                                                                          AS g_pos_0_pseudo_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_pseudo_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_3_pseudo_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_5_pseudo_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_5_pseudo_ads_dollar_cost
                    ,0                                                                                          AS pseudo_ads_show_count_no_lift1
                    ,0                                                                                          AS pseudo_ads_click_count_no_lift1
                    ,0                                                                                          AS pseudo_ads_convert_count_no_lift1
                    ,0                                                                                          AS pseudo_ads_dollar_cost_no_lift1
                    ,0                                                                                          AS g_pos_0_pseudo_ads_show_count_no_lift1
                    ,0                                                                                          AS g_pos_0_pseudo_ads_dollar_cost_no_lift1
                    ,0                                                                                          AS g_pos_0_to_3_pseudo_ads_show_count_no_lift1
                    ,0                                                                                          AS g_pos_0_to_3_pseudo_ads_dollar_cost_no_lift1
                    ,0                                                                                          AS g_pos_0_to_5_pseudo_ads_show_count_no_lift1
                    ,0                                                                                          AS g_pos_0_to_5_pseudo_ads_dollar_cost_no_lift1
                    ,0                                                                                          AS ad_show_pv_without_pseudo_ads
                    ,0                                                                                          AS g_pos_0_ad_show_pv_without_pseudo_ads
                    ,0                                                                                          AS g_pos_0_to_3_ad_show_pv_without_pseudo_ads
                    ,0                                                                                          AS g_pos_0_to_5_ad_show_pv_without_pseudo_ads
                    ,0                                                                                          AS ad_show_pv_without_pseudo_ads_no_lift1
                    ,0                                                                                          AS g_pos_0_ad_show_pv_without_pseudo_ads_no_lift1
                    ,0                                                                                          AS g_pos_0_to_3_ad_show_pv_without_pseudo_ads_no_lift1
                    ,0                                                                                          AS g_pos_0_to_5_ad_show_pv_without_pseudo_ads_no_lift1
                    ,0                                                                                          AS roi2_ads_show_count
                    ,0                                                                                          AS ad_show_pv_with_pseduo_ads_lift1
                    ,0                                                                                          AS ad_show_pv_with_roi2_ads_lift1
                    ,0                                                                                          AS ad_show_pv_with_shop_ads_lift1
                    ,0                                                                                          AS ad_show_pv_with_roi2_disturbance_up_show
                    ,0                                                                                          AS ad_show_pv_with_roi2_disturbance_down_show
                    ,0                                                                                          AS ad_show_pv_with_roi2_disturbance_unchanged_show
                    ,0                                                                                          AS ad_show_pv_with_roi2_disturbance_show
                    ,0                                                                                          AS roi2_disturbance_up_show
                    ,0                                                                                          AS roi2_disturbance_down_show
                    ,0                                                                                          AS roi2_disturbance_unchanged_show
                    ,0                                                                                          AS g_pos_0_to_5_ad_show_pv
                    ,0                                                                                          AS direct_onsite_shopping_value_usd
                    ,0                                                                                          AS total_onsite_shopping_value_usd
                    ,0                                                                                          AS shop_card_ads_show_valid_pv
                    ,0                                                                                          AS shop_card_ads_dollar_cost
                    ,count(if(is_user_search = 1 AND shop_card_search_result_show_cnt > 0, search_id, NULL))    AS shop_card_show_pv
                    ,0                                                                                          AS g_pos_0_to_5_shop_soft_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_5_shop_ads_show_count
                    ,0                                                                                          AS shop_soft_ads_show_count
                    ,0                                                                                          AS shop_soft_ads_click_count
                    ,0                                                                                          AS shop_soft_ads_convert_count
                    ,0                                                                                          AS shop_soft_ads_dollar_cost
                    ,0                                                                                          AS authority_shop_ads_dollar_cost
                    ,0                                                                                          AS authority_shop_ads_show_count
                    ,0                                                                                          AS authority_shop_ads_show_pv
                    ,0                                                                                          AS authority_doc_0_shop_ads_show_pv
                    ,0                                                                                          AS authority_doc_1_shop_ads_show_pv
                    ,0                                                                                          AS authority_doc_2_shop_ads_show_pv
                    ,0                                                                                          AS authority_doc_3_shop_ads_show_pv
                    ,0                                                                                          AS authority_doc_4_shop_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_3_authority_shop_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_3_authority_shop_ads_show_pv
                    ,0                                                                                          AS shop_product_card_ads_show_count
                    ,0                                                                                          AS shop_video_ads_show_count
                    ,0                                                                                          AS shop_live_ads_show_count
                    ,0                                                                                          AS shop_product_card_ads_show_count_without_pseudo
                    ,0                                                                                          AS shop_video_ads_show_count_without_pseudo
                    ,0                                                                                          AS shop_live_ads_show_count_without_pseudo
                    ,0                                                                                          AS shop_card_ads_show_count_without_pseudo
                    ,0                                                                                          AS shop_product_card_ads_show_valid_pv
                    ,0                                                                                          AS shop_card_ads_show_count
                    ,0                                                                                          AS single_ad_show_pv
                    ,0                                                                                          AS single_ad_show_pv_shop_pseudo
                    ,0                                                                                          AS single_ad_show_pv_shop_normal
                    ,0                                                                                          AS pseudo_ads_show_num
                    ,0                                                                                          AS g_pos_0_ad_show_pv_without_brand_ads
                    ,0                                                                                          AS g_pos_0_ad_show_pv_without_brand_promote_ads
                    ,0                                                                                          AS ole_ads_show_count
                    ,0                                                                                          AS g_pos_0_ole_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_3_ole_ads_show_count
                    ,0                                                                                          AS g_pos_4_to_9_ole_ads_show_count
                    ,0                                                                                          AS g_pos_10_plus_ole_ads_show_count
                    ,0                                                                                          AS ole_catalog_ads_show_count
                    ,0                                                                                          AS g_pos_0_ole_catalog_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_3_ole_catalog_ads_show_count
                    ,0                                                                                          AS g_pos_4_to_9_ole_catalog_ads_show_count
                    ,0                                                                                          AS g_pos_10_plus_ole_catalog_ads_show_count
                    ,0                                                                                          AS ole_non_catalog_ads_show_count
                    ,0                                                                                          AS g_pos_0_ole_non_catalog_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_3_ole_non_catalog_ads_show_count
                    ,0                                                                                          AS g_pos_4_to_9_ole_non_catalog_ads_show_count
                    ,0                                                                                          AS g_pos_10_plus_ole_non_catalog_ads_show_count
                    ,0                                                                                          AS ole_video_ads_show_count
                    ,0                                                                                          AS g_pos_0_ole_video_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_3_ole_video_ads_show_count
                    ,0                                                                                          AS g_pos_4_to_9_ole_video_ads_show_count
                    ,0                                                                                          AS g_pos_10_plus_ole_video_ads_show_count
                    ,0                                                                                          AS ole_carousel_ads_show_count
                    ,0                                                                                          AS g_pos_0_ole_carousel_ads_show_count
                    ,0                                                                                          AS g_pos_0_to_3_ole_carousel_ads_show_count
                    ,0                                                                                          AS g_pos_4_to_9_ole_carousel_ads_show_count
                    ,0                                                                                          AS g_pos_10_plus_ole_carousel_ads_show_count
                    ,0                                                                                          AS ole_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_ole_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_ole_ads_dollar_cost
                    ,0                                                                                          AS g_pos_4_to_9_ole_ads_dollar_cost
                    ,0                                                                                          AS g_pos_10_plus_ole_ads_dollar_cost
                    ,0                                                                                          AS ole_catalog_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_ole_catalog_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_ole_catalog_ads_dollar_cost
                    ,0                                                                                          AS g_pos_4_to_9_ole_catalog_ads_dollar_cost
                    ,0                                                                                          AS g_pos_10_plus_ole_catalog_ads_dollar_cost
                    ,0                                                                                          AS ole_non_catalog_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_ole_non_catalog_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
                    ,0                                                                                          AS g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
                    ,0                                                                                          AS g_pos_10_plus_ole_non_catalog_ads_dollar_cost
                    ,0                                                                                          AS ole_video_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_ole_video_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_ole_video_ads_dollar_cost
                    ,0                                                                                          AS g_pos_4_to_9_ole_video_ads_dollar_cost
                    ,0                                                                                          AS g_pos_10_plus_ole_video_ads_dollar_cost
                    ,0                                                                                          AS ole_carousel_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_ole_carousel_ads_dollar_cost
                    ,0                                                                                          AS g_pos_0_to_3_ole_carousel_ads_dollar_cost
                    ,0                                                                                          AS g_pos_4_to_9_ole_carousel_ads_dollar_cost
                    ,0                                                                                          AS g_pos_10_plus_ole_carousel_ads_dollar_cost
                    ,0                                                                                          AS ole_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_ole_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3_ole_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_4_to_9_ole_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_10_plus_ole_ads_show_valid_pv
                    ,0                                                                                          AS ole_catalog_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_ole_catalog_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3_ole_catalog_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_4_to_9_ole_catalog_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_10_plus_ole_catalog_ads_show_valid_pv
                    ,0                                                                                          AS ole_non_catalog_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_ole_non_catalog_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
                    ,0                                                                                          AS ole_video_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_ole_video_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3_ole_video_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_4_to_9_ole_video_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_10_plus_ole_video_ads_show_valid_pv
                    ,0                                                                                          AS ole_carousel_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_ole_carousel_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_0_to_3_ole_carousel_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_4_to_9_ole_carousel_ads_show_valid_pv
                    ,0                                                                                          AS g_pos_10_plus_ole_carousel_ads_show_valid_pv
                    ,0                                                                                          AS duplicate_spu_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_11_duplicate_spu_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_35_duplicate_spu_id_ads_show_pv
                    ,0                                                                                          AS duplicate_ad_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_11_duplicate_ad_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_35_duplicate_ad_id_ads_show_pv
                    ,0                                                                                          AS duplicate_creative_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_11_duplicate_creative_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_35_duplicate_creative_id_ads_show_pv
                    ,0                                                                                          AS duplicate_creative_video_material_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_11_duplicate_creative_video_material_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_35_duplicate_creative_video_material_id_ads_show_pv
                    ,0                                                                                          AS duplicate_room_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_11_duplicate_room_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_35_duplicate_room_id_ads_show_pv
                    ,0                                                                                          AS duplicate_dup_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_11_duplicate_dup_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_35_duplicate_dup_id_ads_show_pv
                    ,0                                                                                          AS duplicate_cover_sim_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_11_duplicate_cover_sim_id_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_35_duplicate_cover_sim_id_ads_show_pv
                    ,count(if(if_enter_inner_flow = 1, search_id, NULL))                                        AS enter_inner_flow_pv
                    ,0                                                                                          AS ad_show_pv_without_pseudo_pac_shop_card
                    ,0                                                                                          AS g_pos_0_without_pseudo_pac_shop_card_ads_show_pv
                    ,0                                                                                          AS g_pos_0_to_3_without_pseudo_pac_shop_card_ads_show_pv
                    --top4&top4+
                    ,0                                                                                          AS user_side_g_pos_0_to_3_ads_show_count
                    ,0                                                                                          AS user_side_g_pos_4_plus_ads_show_count
                    ,sum(position_0_to_3_search_result_show_cnt)                                                AS position_0_to_3_search_result_show_cnt
                    ,sum(position_4_plus_search_result_show_cnt)                                                AS position_4_plus_search_result_show_cnt
                    ,0                                                                                           as is_local_service_poi_strong_intent_show_count
                    ,sum(is_local_service_poi_strong_intent_search_result_show_cnt)                              as is_local_service_poi_strong_intent_search_result_show_cnt
                    ,0                                                                                           as is_local_service_poi_strong_intent_g_pos_0_ad_show_count
                    ,0                                                                                           as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_count
                    ,0                                                                                           as has_ecom_intent_show_count
                    ,sum(has_ecom_intent_search_result_show_cnt)                                                 as has_ecom_intent_search_result_show_cnt
                    ,0                                                                                           as has_ecom_intent_g_pos_0_ad_show_count
                    ,0                                                                                           as has_ecom_intent_g_pos_0_to_3_ad_show_count
                    ,is_standalone_toko
                    ,0                                                                                           as is_local_service_poi_strong_intent_show_count_without_pseudo_ads
                    ,0                                                                                           as is_local_service_poi_strong_intent_show_num
                    ,0                                                                                           as is_local_service_poi_strong_intent_show_num_without_pseudo_ads
                    ,sum(is_local_service_poi_strong_intent_search_result_show_num)                               as is_local_service_poi_strong_intent_search_result_show_num
                    ,0                                                                                           as is_local_service_poi_strong_intent_show_valid_pv
                    ,sum(is_local_service_poi_strong_intent_inner_search_pv)                                      as is_local_service_poi_strong_intent_inner_search_pv
                    ,sum(is_local_service_poi_strong_intent_search_pv)                                            as is_local_service_poi_strong_intent_search_pv
                    ,0                                                                                           as is_local_service_poi_strong_intent_inner_ad_show_pv
                    ,0                                                                                           as is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads
                    ,0                                                                                           as is_local_service_poi_strong_intent_g_pos_0_ad_show_pv
                    ,0                                                                                           as is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads
                    ,0                                                                                           as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv
                    ,0                                                                                           as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads
            FROM    main_tb
            GROUP BY
                    search_tab
                    ,search_new_source
                    ,country_code
                    ,app_id
                    ,is_standalone_toko
            HAVING  (CASE WHEN '{{zone}}' = 'row' THEN 1001 ELSE count(DISTINCT user_id) END) > 1000
            UNION ALL
            SELECT   search_tab
                    ,search_new_source
                    ,country_code
                    ,app_id
                    ,NULL                                                                                                                                                                            AS label_level1
                    ,NULL                                                                                                                                                                            AS label_level2
                    ,NULL                                                                                                                                                                            AS label_level3
                    ,0                                                                                                                                                                               AS search_pv
                    ,0                                                                                                                                                                               AS inner_search_pv
                    ,0                                                                                                                                                                               AS search_result_show_cnt
                    ,0                                                                                                                                                                               AS search_result_click_cnt
                    ,0                                                                                                                                                                               AS search_result_show_num
                    ,sum(send_count)                                                                                                                                                                 AS send_count
                    ,sum(show_count)                                                                                                                                                                 AS show_count
                    ,sum(click_count)                                                                                                                                                                AS click_count
                    ,sum(convert_count)                                                                                                                                                              AS convert_count
                    ,sum(dollar_cost)                                                                                                                                                                AS dollar_cost
                    ,sum(ad_request_pv)                                                                                                                                                              AS ad_request_pv
                    ,sum(show_num)                                                                                                                                                                   AS show_num
                    ,0                                                                                                                                                                               AS search_result_show_pv
                    ,0                                                                                                                                                                               AS inner_search_result_show_pv
                    ,count(if(show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                                     AS ad_show_pv
                    ,count(if(show_count > 0 AND search_tab = 'inner_flow_video' AND is_valid_request = 1, main_tb.search_id, NULL))                                                                 AS inner_ad_show_pv
                    ,sum(detection_uv)                                                                                                                                                               AS detection_uv
                    ,count(if(show_num > 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                                       AS ad_show_twice_more_pv
                    ,count(if(show_num > 1 AND search_tab = 'inner_flow_video' AND is_valid_request = 1, main_tb.search_id, NULL))                                                                   AS inner_ad_show_twice_more_pv
                    ,count(if(g_pos_0_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                          AS g_pos_0_ad_show_pv
                    ,sum(g_pos_0_dollar_cost)                                                                                                                                                        AS g_pos_0_dollar_cost
                    ,count(if(g_pos_1_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                          AS g_pos_1_ad_show_pv
                    ,sum(g_pos_1_dollar_cost)                                                                                                                                                        AS g_pos_1_dollar_cost
                    ,count(if(g_pos_2_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                          AS g_pos_2_ad_show_pv
                    ,sum(g_pos_2_dollar_cost)                                                                                                                                                        AS g_pos_2_dollar_cost
                    ,count(if(g_pos_3_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                          AS g_pos_3_ad_show_pv
                    ,sum(g_pos_3_dollar_cost)                                                                                                                                                        AS g_pos_3_dollar_cost
                    ,count(if(g_pos_4_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                          AS g_pos_4_ad_show_pv
                    ,sum(g_pos_4_dollar_cost)                                                                                                                                                        AS g_pos_4_dollar_cost
                    ,count(if(g_pos_5_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                          AS g_pos_5_ad_show_pv
                    ,sum(g_pos_5_dollar_cost)                                                                                                                                                        AS g_pos_5_dollar_cost
                    ,count(if(g_pos_0_to_3_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                     AS g_pos_0_to_3_ad_show_pv
                    ,sum(g_pos_0_to_3_dollar_cost)                                                                                                                                                   AS g_pos_0_to_3_dollar_cost
                    ,count(if(g_pos_4_to_9_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                     AS g_pos_4_to_9_ad_show_pv
                    ,sum(g_pos_4_to_9_dollar_cost)                                                                                                                                                   AS g_pos_4_to_9_dollar_cost
                    ,count(if(g_pos_10_plus_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                    AS g_pos_10_plus_ad_show_pv
                    ,sum(g_pos_10_plus_dollar_cost)                                                                                                                                                  AS g_pos_10_plus_dollar_cost
                    ,count(if(g_pos_0_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                          AS g_pos_0_ad_show_pv_without_promote
                    ,sum(g_pos_0_dollar_cost_without_promote)                                                                                                                                        AS g_pos_0_dollar_cost_without_promote
                    ,count(if(g_pos_1_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                          AS g_pos_1_ad_show_pv_without_promote
                    ,sum(g_pos_1_dollar_cost_without_promote)                                                                                                                                        AS g_pos_1_dollar_cost_without_promote
                    ,count(if(g_pos_2_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                          AS g_pos_2_ad_show_pv_without_promote
                    ,sum(g_pos_2_dollar_cost_without_promote)                                                                                                                                        AS g_pos_2_dollar_cost_without_promote
                    ,count(if(g_pos_3_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                          AS g_pos_3_ad_show_pv_without_promote
                    ,sum(g_pos_3_dollar_cost_without_promote)                                                                                                                                        AS g_pos_3_dollar_cost_without_promote
                    ,count(if(g_pos_4_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                          AS g_pos_4_ad_show_pv_without_promote
                    ,sum(g_pos_4_dollar_cost_without_promote)                                                                                                                                        AS g_pos_4_dollar_cost_without_promote
                    ,count(if(g_pos_5_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                          AS g_pos_5_ad_show_pv_without_promote
                    ,sum(g_pos_5_dollar_cost_without_promote)                                                                                                                                        AS g_pos_5_dollar_cost_without_promote
                    ,count(if(g_pos_0_to_3_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                     AS g_pos_0_to_3_ad_show_pv_without_promote
                    ,sum(g_pos_0_to_3_dollar_cost_without_promote)                                                                                                                                   AS g_pos_0_to_3_dollar_cost_without_promote
                    ,count(if(g_pos_4_to_9_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                     AS g_pos_4_to_9_ad_show_pv_without_promote
                    ,sum(g_pos_4_to_9_dollar_cost_without_promote)                                                                                                                                   AS g_pos_4_to_9_dollar_cost_without_promote
                    ,count(if(g_pos_10_plus_ad_show_count_without_promote > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                    AS g_pos_10_plus_ad_show_pv_without_promote
                    ,sum(g_pos_10_plus_dollar_cost_without_promote)                                                                                                                                  AS g_pos_10_plus_dollar_cost_without_promote
                    ,nvl(count(IF(shop_vsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                                    AS shop_vsa_show_valid_pv
                    ,nvl(count(IF(shop_psa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                                    AS shop_psa_show_valid_pv
                    ,nvl(count(IF(shop_lsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                                    AS shop_lsa_show_valid_pv
                    ,nvl(count(IF(shop_vsa_show_count + shop_psa_show_count + shop_lsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                        AS shop_ads_show_valid_pv
                    ,sum(shop_vsa_show_count)                                                                                                                                                        AS shop_vsa_show_count
                    ,sum(shop_psa_show_count)                                                                                                                                                        AS shop_psa_show_count
                    ,sum(shop_lsa_show_count)                                                                                                                                                        AS shop_lsa_show_count
                    ,sum(shop_ads_show_count)                                                                                                                                                        AS shop_ads_show_count
                    ,sum(shop_vsa_dollar_cost)                                                                                                                                                       AS shop_vsa_dollar_cost
                    ,sum(shop_psa_dollar_cost)                                                                                                                                                       AS shop_psa_dollar_cost
                    ,sum(shop_lsa_dollar_cost)                                                                                                                                                       AS shop_lsa_dollar_cost
                    ,sum(g_pos_0_shop_vsa_dollar_cost)                                                                                                                                               AS g_pos_0_shop_vsa_dollar_cost
                    ,sum(g_pos_0_shop_psa_dollar_cost)                                                                                                                                               AS g_pos_0_shop_psa_dollar_cost
                    ,sum(g_pos_0_shop_lsa_dollar_cost)                                                                                                                                               AS g_pos_0_shop_lsa_dollar_cost
                    ,sum(g_pos_0_shop_vsa_show_count)                                                                                                                                                AS g_pos_0_shop_vsa_show_count
                    ,sum(g_pos_0_shop_psa_show_count)                                                                                                                                                AS g_pos_0_shop_psa_show_count
                    ,sum(g_pos_0_shop_lsa_show_count)                                                                                                                                                AS g_pos_0_shop_lsa_show_count
                    ,nvl(count(IF(g_pos_0_shop_vsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                            AS g_pos_0_shop_vsa_show_valid_pv
                    ,nvl(count(IF(g_pos_0_shop_psa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                            AS g_pos_0_shop_psa_show_valid_pv
                    ,nvl(count(IF(g_pos_0_shop_lsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                            AS g_pos_0_shop_lsa_show_valid_pv
                    ,nvl(count(IF(g_pos_0_shop_vsa_show_count + g_pos_0_shop_psa_show_count + g_pos_0_shop_lsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                AS g_pos_0_shop_ads_show_valid_pv
                    ,sum(g_pos_0_to_3_shop_vsa_dollar_cost)                                                                                                                                          AS g_pos_0_to_3_shop_vsa_dollar_cost
                    ,sum(g_pos_0_to_3_shop_psa_dollar_cost)                                                                                                                                          AS g_pos_0_to_3_shop_psa_dollar_cost
                    ,sum(g_pos_0_to_3_shop_lsa_dollar_cost)                                                                                                                                          AS g_pos_0_to_3_shop_lsa_dollar_cost
                    ,sum(g_pos_0_to_3_shop_vsa_show_count)                                                                                                                                           AS g_pos_0_to_3_shop_vsa_show_count
                    ,sum(g_pos_0_to_3_shop_psa_show_count)                                                                                                                                           AS g_pos_0_to_3_shop_psa_show_count
                    ,sum(g_pos_0_to_3_shop_lsa_show_count)                                                                                                                                           AS g_pos_0_to_3_shop_lsa_show_count
                    ,nvl(count(IF(g_pos_0_to_3_shop_vsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                       AS g_pos_0_to_3_shop_vsa_show_valid_pv
                    ,nvl(count(IF(g_pos_0_to_3_shop_psa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                       AS g_pos_0_to_3_shop_psa_show_valid_pv
                    ,nvl(count(IF(g_pos_0_to_3_shop_lsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                       AS g_pos_0_to_3_shop_lsa_show_valid_pv
                    ,nvl(count(IF(g_pos_0_to_3_shop_vsa_show_count + g_pos_0_to_3_shop_psa_show_count + g_pos_0_to_3_shop_lsa_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0) AS g_pos_0_to_3_shop_ads_show_valid_pv
                    ,sum(g_pos_0_to_5_ad_show_count)                                                                                                                                                 AS g_pos_0_to_5_ad_show_count
                    ,sum(g_pos_0_to_5_dollar_cost)                                                                                                                                                   AS g_pos_0_to_5_dollar_cost
                    ,sum(pseudo_ads_show_count)                                                                                                                                                      AS pseudo_ads_show_count
                    ,sum(pseudo_ads_click_count)                                                                                                                                                     AS pseudo_ads_click_count
                    ,sum(pseudo_ads_convert_count)                                                                                                                                                   AS pseudo_ads_convert_count
                    ,sum(pseudo_ads_dollar_cost)                                                                                                                                                     AS pseudo_ads_dollar_cost
                    ,sum(g_pos_0_pseudo_ads_show_count)                                                                                                                                              AS g_pos_0_pseudo_ads_show_count
                    ,sum(g_pos_0_pseudo_ads_dollar_cost)                                                                                                                                             AS g_pos_0_pseudo_ads_dollar_cost
                    ,sum(g_pos_0_to_3_pseudo_ads_show_count)                                                                                                                                         AS g_pos_0_to_3_pseudo_ads_show_count
                    ,sum(g_pos_0_to_3_pseudo_ads_dollar_cost)                                                                                                                                        AS g_pos_0_to_3_pseudo_ads_dollar_cost
                    ,sum(g_pos_0_to_5_pseudo_ads_show_count)                                                                                                                                         AS g_pos_0_to_5_pseudo_ads_show_count
                    ,sum(g_pos_0_to_5_pseudo_ads_dollar_cost)                                                                                                                                        AS g_pos_0_to_5_pseudo_ads_dollar_cost
                    ,sum(pseudo_ads_show_count_no_lift1)                                                                                                                                             AS pseudo_ads_show_count_no_lift1
                    ,sum(pseudo_ads_click_count_no_lift1)                                                                                                                                            AS pseudo_ads_click_count_no_lift1
                    ,sum(pseudo_ads_convert_count_no_lift1)                                                                                                                                          AS pseudo_ads_convert_count_no_lift1
                    ,sum(pseudo_ads_dollar_cost_no_lift1)                                                                                                                                            AS pseudo_ads_dollar_cost_no_lift1
                    ,sum(g_pos_0_pseudo_ads_show_count_no_lift1)                                                                                                                                     AS g_pos_0_pseudo_ads_show_count_no_lift1
                    ,sum(g_pos_0_pseudo_ads_dollar_cost_no_lift1)                                                                                                                                    AS g_pos_0_pseudo_ads_dollar_cost_no_lift1
                    ,sum(g_pos_0_to_3_pseudo_ads_show_count_no_lift1)                                                                                                                                AS g_pos_0_to_3_pseudo_ads_show_count_no_lift1
                    ,sum(g_pos_0_to_3_pseudo_ads_dollar_cost_no_lift1)                                                                                                                               AS g_pos_0_to_3_pseudo_ads_dollar_cost_no_lift1
                    ,sum(g_pos_0_to_5_pseudo_ads_show_count_no_lift1)                                                                                                                                AS g_pos_0_to_5_pseudo_ads_show_count_no_lift1
                    ,sum(g_pos_0_to_5_pseudo_ads_dollar_cost_no_lift1)                                                                                                                               AS g_pos_0_to_5_pseudo_ads_dollar_cost_no_lift1
                    ,nvl(count(if(show_count - pseudo_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                     AS ad_show_pv_without_pseudo_ads
                    ,nvl(count(if(g_pos_0_ad_show_count - g_pos_0_pseudo_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                  AS g_pos_0_ad_show_pv_without_pseudo_ads
                    ,nvl(count(if(g_pos_0_to_3_ad_show_count - g_pos_0_to_3_pseudo_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                        AS g_pos_0_to_3_ad_show_pv_without_pseudo_ads
                    ,nvl(count(if(g_pos_0_to_5_ad_show_count - g_pos_0_to_5_pseudo_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                        AS g_pos_0_to_5_ad_show_pv_without_pseudo_ads
                    ,nvl(count(if(show_count - pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                            AS ad_show_pv_without_pseudo_ads_no_lift1
                    ,nvl(count(if(g_pos_0_ad_show_count - g_pos_0_pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                         AS g_pos_0_ad_show_pv_without_pseudo_ads_no_lift1
                    ,nvl(count(if(g_pos_0_to_3_ad_show_count - g_pos_0_to_3_pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                               AS g_pos_0_to_3_ad_show_pv_without_pseudo_ads_no_lift1
                    ,nvl(count(if(g_pos_0_to_5_ad_show_count - g_pos_0_to_5_pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                               AS g_pos_0_to_5_ad_show_pv_without_pseudo_ads_no_lift1
                    --- add by gezhipe 2024.08.12 新增 伪广告相关pv
                    ,sum(roi2_ads_show_count)                                                                                                                                                        AS roi2_ads_show_count
                    --- 有单独伪广告计费部分 pseudo_ads_show_count-pseudo_ads_show_count_no_lift1
                    ,nvl(count(IF(pseudo_ads_show_count - pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                 AS ad_show_pv_with_pseduo_ads_lift1
                    --- 有roi2 下计费+ normal_ads 部分
                    ,nvl(count(IF(roi2_ads_show_count - pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                   AS ad_show_pv_with_roi2_ads_lift1
                    --- 有伪广告计费部分+normal ads+roi1 部分
                    ,nvl(count(IF(shop_psa_show_count + shop_lsa_show_count + shop_vsa_show_count - pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)       AS ad_show_pv_with_shop_ads_lift1
                    ---add by gezhipeng 2024.08.30 新增roi2 扰动比例pv
                    ,nvl(count(IF(roi2_disturbance_up_show > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                               AS ad_show_pv_with_roi2_disturbance_up_show
                    ,nvl(count(IF(roi2_disturbance_down_show > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                             AS ad_show_pv_with_roi2_disturbance_down_show
                    ,nvl(count(IF(roi2_disturbance_unchanged_show > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                        AS ad_show_pv_with_roi2_disturbance_unchanged_show
                    ,nvl(count(IF(roi2_disturbance_up_show + roi2_disturbance_down_show + roi2_disturbance_unchanged_show > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                AS ad_show_pv_with_roi2_disturbance_show
                    ,sum(roi2_disturbance_up_show)                                                                                                                                                   AS roi2_disturbance_up_show
                    ,sum(roi2_disturbance_down_show)                                                                                                                                                 AS roi2_disturbance_down_show
                    ,sum(roi2_disturbance_unchanged_show)                                                                                                                                            AS roi2_disturbance_unchanged_show
                    ,nvl(count(if(g_pos_0_to_5_ad_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                             AS g_pos_0_to_5_ad_show_pv
                    ,sum(direct_onsite_shopping_value_usd)                                                                                                                                           AS direct_onsite_shopping_value_usd
                    ,sum(total_onsite_shopping_value_usd)                                                                                                                                            AS total_onsite_shopping_value_usd
                    ,nvl(count(if(shop_card_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                               AS shop_card_ads_show_valid_pv
                    ,sum(shop_card_ads_dollar_cost)                                                                                                                                                  AS shop_card_ads_dollar_cost
                    ,0                                                                                                                                                                               AS shop_card_show_pv
                    ,sum(g_pos_0_to_5_shop_soft_ads_show_count)                                                                                                                                      AS g_pos_0_to_5_shop_soft_ads_show_count
                    ,sum(g_pos_0_to_5_shop_ads_show_count)                                                                                                                                           AS g_pos_0_to_5_shop_ads_show_count
                    ,sum(shop_soft_ads_show_count)                                                                                                                                                   AS shop_soft_ads_show_count
                    ,sum(shop_soft_ads_click_count)                                                                                                                                                  AS shop_soft_ads_click_count
                    ,sum(shop_soft_ads_convert_count)                                                                                                                                                AS shop_soft_ads_convert_count
                    ,sum(shop_soft_ads_dollar_cost)                                                                                                                                                  AS shop_soft_ads_dollar_cost
                    ,sum(authority_shop_ads_dollar_cost)                                                                                                                                             AS authority_shop_ads_dollar_cost
                    ,sum(authority_shop_ads_show_count)                                                                                                                                              AS authority_shop_ads_show_count
                    ,nvl(count(if(authority_shop_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                          AS authority_shop_ads_show_pv
                    ,nvl(count(if(authority_doc_0_shop_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                    AS authority_doc_0_shop_ads_show_pv
                    ,nvl(count(if(authority_doc_1_shop_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                    AS authority_doc_1_shop_ads_show_pv
                    ,nvl(count(if(authority_doc_2_shop_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                    AS authority_doc_2_shop_ads_show_pv
                    ,nvl(count(if(authority_doc_3_shop_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                    AS authority_doc_3_shop_ads_show_pv
                    ,nvl(count(if(authority_doc_4_shop_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                    AS authority_doc_4_shop_ads_show_pv
                    ,sum(g_pos_0_to_3_authority_shop_ads_show_count)                                                                                                                                 AS g_pos_0_to_3_authority_shop_ads_show_count
                    ,nvl(count(if(g_pos_0_to_3_authority_shop_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                             AS g_pos_0_to_3_authority_shop_ads_show_pv
                    ,sum(shop_product_card_ads_show_count)                                                                                                                                           AS shop_product_card_ads_show_count
                    ,sum(shop_video_ads_show_count)                                                                                                                                                  AS shop_video_ads_show_count
                    ,sum(shop_live_ads_show_count)                                                                                                                                                   AS shop_live_ads_show_count
                    ,sum(shop_product_card_ads_show_count_without_pseudo)                                                                                                                            AS shop_product_card_ads_show_count_without_pseudo
                    ,sum(shop_video_ads_show_count_without_pseudo)                                                                                                                                   AS shop_video_ads_show_count_without_pseudo
                    ,sum(shop_live_ads_show_count_without_pseudo)                                                                                                                                    AS shop_live_ads_show_count_without_pseudo
                    ,sum(shop_card_ads_show_count_without_pseudo)                                                                                                                                    AS shop_card_ads_show_count_without_pseudo
                    ,nvl(count(if(shop_product_card_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                       AS shop_product_card_ads_show_valid_pv
                    ,sum(shop_card_ads_show_count)                                                                                                                                                   AS shop_card_ads_show_count
                    --新增只出了一个广告的PV,
                    --1.去重后只出了一个广告
                    --2.是shop_ads广告,且该广告是pseudo ads (pseudo ads show>0)
                    --3.是shop_ads广告,且该广告是normal ads (pseudo ads show=0)
                    ,nvl(count(if(show_num = 1 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                                                               AS single_ad_show_pv
                    ,nvl(count(if(show_num = 1 AND shop_ads_show_num = 1 AND pseudo_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                       AS single_ad_show_pv_shop_pseudo
                    ,nvl(count(if(show_num = 1 AND shop_ads_show_num = 1 AND pseudo_ads_show_count = 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                       AS single_ad_show_pv_shop_normal
                    ,sum(pseudo_ads_show_num)                                                                                                                                                        AS pseudo_ads_show_num
                    ,nvl(count(IF(g_pos_0_ad_show_count - g_pos_0_brand_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                                   AS g_pos_0_ad_show_pv_without_brand_ads
                    -- 首位广告非promote 同时非brand ads
                    ,nvl(count(IF(g_pos_0_ad_show_count_without_promote - g_pos_0_brand_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0)                                   AS g_pos_0_ad_show_pv_without_brand_promote_ads
                    ,sum(ole_ads_show_count)                                                                                                                                                         AS ole_ads_show_count
                    ,sum(g_pos_0_ole_ads_show_count)                                                                                                                                                 AS g_pos_0_ole_ads_show_count
                    ,sum(g_pos_0_to_3_ole_ads_show_count)                                                                                                                                            AS g_pos_0_to_3_ole_ads_show_count
                    ,sum(g_pos_4_to_9_ole_ads_show_count)                                                                                                                                            AS g_pos_4_to_9_ole_ads_show_count
                    ,sum(g_pos_10_plus_ole_ads_show_count)                                                                                                                                           AS g_pos_10_plus_ole_ads_show_count
                    ,sum(ole_catalog_ads_show_count)                                                                                                                                                 AS ole_catalog_ads_show_count
                    ,sum(g_pos_0_ole_catalog_ads_show_count)                                                                                                                                         AS g_pos_0_ole_catalog_ads_show_count
                    ,sum(g_pos_0_to_3_ole_catalog_ads_show_count)                                                                                                                                    AS g_pos_0_to_3_ole_catalog_ads_show_count
                    ,sum(g_pos_4_to_9_ole_catalog_ads_show_count)                                                                                                                                    AS g_pos_4_to_9_ole_catalog_ads_show_count
                    ,sum(g_pos_10_plus_ole_catalog_ads_show_count)                                                                                                                                   AS g_pos_10_plus_ole_catalog_ads_show_count
                    ,sum(ole_non_catalog_ads_show_count)                                                                                                                                             AS ole_non_catalog_ads_show_count
                    ,sum(g_pos_0_ole_non_catalog_ads_show_count)                                                                                                                                     AS g_pos_0_ole_non_catalog_ads_show_count
                    ,sum(g_pos_0_to_3_ole_non_catalog_ads_show_count)                                                                                                                                AS g_pos_0_to_3_ole_non_catalog_ads_show_count
                    ,sum(g_pos_4_to_9_ole_non_catalog_ads_show_count)                                                                                                                                AS g_pos_4_to_9_ole_non_catalog_ads_show_count
                    ,sum(g_pos_10_plus_ole_non_catalog_ads_show_count)                                                                                                                               AS g_pos_10_plus_ole_non_catalog_ads_show_count
                    ,sum(ole_video_ads_show_count)                                                                                                                                                   AS ole_video_ads_show_count
                    ,sum(g_pos_0_ole_video_ads_show_count)                                                                                                                                           AS g_pos_0_ole_video_ads_show_count
                    ,sum(g_pos_0_to_3_ole_video_ads_show_count)                                                                                                                                      AS g_pos_0_to_3_ole_video_ads_show_count
                    ,sum(g_pos_4_to_9_ole_video_ads_show_count)                                                                                                                                      AS g_pos_4_to_9_ole_video_ads_show_count
                    ,sum(g_pos_10_plus_ole_video_ads_show_count)                                                                                                                                     AS g_pos_10_plus_ole_video_ads_show_count
                    ,sum(ole_carousel_ads_show_count)                                                                                                                                                AS ole_carousel_ads_show_count
                    ,sum(g_pos_0_ole_carousel_ads_show_count)                                                                                                                                        AS g_pos_0_ole_carousel_ads_show_count
                    ,sum(g_pos_0_to_3_ole_carousel_ads_show_count)                                                                                                                                   AS g_pos_0_to_3_ole_carousel_ads_show_count
                    ,sum(g_pos_4_to_9_ole_carousel_ads_show_count)                                                                                                                                   AS g_pos_4_to_9_ole_carousel_ads_show_count
                    ,sum(g_pos_10_plus_ole_carousel_ads_show_count)                                                                                                                                  AS g_pos_10_plus_ole_carousel_ads_show_count
                    ,sum(ole_ads_dollar_cost)                                                                                                                                                        AS ole_ads_dollar_cost
                    ,sum(g_pos_0_ole_ads_dollar_cost)                                                                                                                                                AS g_pos_0_ole_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_ads_dollar_cost)                                                                                                                                           AS g_pos_0_to_3_ole_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_ads_dollar_cost)                                                                                                                                           AS g_pos_4_to_9_ole_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_ads_dollar_cost)                                                                                                                                          AS g_pos_10_plus_ole_ads_dollar_cost
                    ,sum(ole_catalog_ads_dollar_cost)                                                                                                                                                AS ole_catalog_ads_dollar_cost
                    ,sum(g_pos_0_ole_catalog_ads_dollar_cost)                                                                                                                                        AS g_pos_0_ole_catalog_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_cost)                                                                                                                                   AS g_pos_0_to_3_ole_catalog_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_cost)                                                                                                                                   AS g_pos_4_to_9_ole_catalog_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_catalog_ads_dollar_cost)                                                                                                                                  AS g_pos_10_plus_ole_catalog_ads_dollar_cost
                    ,sum(ole_non_catalog_ads_dollar_cost)                                                                                                                                            AS ole_non_catalog_ads_dollar_cost
                    ,sum(g_pos_0_ole_non_catalog_ads_dollar_cost)                                                                                                                                    AS g_pos_0_ole_non_catalog_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_cost)                                                                                                                               AS g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_cost)                                                                                                                               AS g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_cost)                                                                                                                              AS g_pos_10_plus_ole_non_catalog_ads_dollar_cost
                    ,sum(ole_video_ads_dollar_cost)                                                                                                                                                  AS ole_video_ads_dollar_cost
                    ,sum(g_pos_0_ole_video_ads_dollar_cost)                                                                                                                                          AS g_pos_0_ole_video_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_video_ads_dollar_cost)                                                                                                                                     AS g_pos_0_to_3_ole_video_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_video_ads_dollar_cost)                                                                                                                                     AS g_pos_4_to_9_ole_video_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_video_ads_dollar_cost)                                                                                                                                    AS g_pos_10_plus_ole_video_ads_dollar_cost
                    ,sum(ole_carousel_ads_dollar_cost)                                                                                                                                               AS ole_carousel_ads_dollar_cost
                    ,sum(g_pos_0_ole_carousel_ads_dollar_cost)                                                                                                                                       AS g_pos_0_ole_carousel_ads_dollar_cost
                    ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_cost)                                                                                                                                  AS g_pos_0_to_3_ole_carousel_ads_dollar_cost
                    ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_cost)                                                                                                                                  AS g_pos_4_to_9_ole_carousel_ads_dollar_cost
                    ,sum(g_pos_10_plus_ole_carousel_ads_dollar_cost)                                                                                                                                 AS g_pos_10_plus_ole_carousel_ads_dollar_cost
                    ,count(if(ole_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                             AS ole_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                     AS g_pos_0_ole_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                AS g_pos_0_to_3_ole_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                AS g_pos_4_to_9_ole_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                               AS g_pos_10_plus_ole_ads_show_valid_pv
                    ,count(if(ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                     AS ole_catalog_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                             AS g_pos_0_ole_catalog_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                        AS g_pos_0_to_3_ole_catalog_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                        AS g_pos_4_to_9_ole_catalog_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                       AS g_pos_10_plus_ole_catalog_ads_show_valid_pv
                    ,count(if(ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                 AS ole_non_catalog_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                         AS g_pos_0_ole_non_catalog_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                    AS g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                    AS g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_non_catalog_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                   AS g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
                    ,count(if(ole_video_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                       AS ole_video_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_video_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                               AS g_pos_0_ole_video_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_video_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                          AS g_pos_0_to_3_ole_video_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_video_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                          AS g_pos_4_to_9_ole_video_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_video_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                         AS g_pos_10_plus_ole_video_ads_show_valid_pv
                    ,count(if(ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                    AS ole_carousel_ads_show_valid_pv
                    ,count(if(g_pos_0_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                            AS g_pos_0_ole_carousel_ads_show_valid_pv
                    ,count(if(g_pos_0_to_3_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                       AS g_pos_0_to_3_ole_carousel_ads_show_valid_pv
                    ,count(if(g_pos_4_to_9_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                       AS g_pos_4_to_9_ole_carousel_ads_show_valid_pv
                    ,count(if(g_pos_10_plus_ole_carousel_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                      AS g_pos_10_plus_ole_carousel_ads_show_valid_pv
                    ,count(if(if_duplicate_spu_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                            AS duplicate_spu_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_11_duplicate_spu_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                              AS g_pos_0_to_11_duplicate_spu_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_35_duplicate_spu_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                              AS g_pos_0_to_35_duplicate_spu_id_ads_show_pv
                    ,count(if(if_duplicate_ad_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                             AS duplicate_ad_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_11_duplicate_ad_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                               AS g_pos_0_to_11_duplicate_ad_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_35_duplicate_ad_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                               AS g_pos_0_to_35_duplicate_ad_id_ads_show_pv
                    ,count(if(if_duplicate_creative_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                       AS duplicate_creative_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_11_duplicate_creative_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                         AS g_pos_0_to_11_duplicate_creative_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_35_duplicate_creative_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                         AS g_pos_0_to_35_duplicate_creative_id_ads_show_pv
                    ,count(if(if_duplicate_creative_video_material_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                        AS duplicate_creative_video_material_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_11_duplicate_creative_video_material_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                          AS g_pos_0_to_11_duplicate_creative_video_material_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_35_duplicate_creative_video_material_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                          AS g_pos_0_to_35_duplicate_creative_video_material_id_ads_show_pv
                    ,count(if(if_duplicate_room_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                           AS duplicate_room_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_11_duplicate_room_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                             AS g_pos_0_to_11_duplicate_room_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_35_duplicate_room_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                             AS g_pos_0_to_35_duplicate_room_id_ads_show_pv
                    ,count(if(if_duplicate_dup_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                            AS duplicate_dup_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_11_duplicate_dup_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                              AS g_pos_0_to_11_duplicate_dup_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_35_duplicate_dup_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                              AS g_pos_0_to_35_duplicate_dup_id_ads_show_pv
                    ,count(if(if_duplicate_cover_sim_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                                      AS duplicate_cover_sim_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_11_duplicate_cover_sim_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                        AS g_pos_0_to_11_duplicate_cover_sim_id_ads_show_pv
                    ,count(if(if_g_pos_0_to_35_duplicate_cover_sim_id = 1 AND is_valid_request = 1, main_tb.search_id, NULL))                                                                        AS g_pos_0_to_35_duplicate_cover_sim_id_ads_show_pv
                    ,0                                                                                                                                                                               AS enter_inner_flow_pv
                    ,count(if(show_count - ad_show_count_without_pseudo_pac_shop_card > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                                        AS ad_show_pv_without_pseudo_pac_shop_card
                    ,count(if(g_pos_0_ad_show_count - g_pos_0_ad_show_count_without_pseudo_pac_shop_card > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                                     AS g_pos_0_without_pseudo_pac_shop_card_ads_show_pv
                    ,count(if(g_pos_0_to_3_ad_show_count - g_pos_0_to_3_ad_show_count_without_pseudo_pac_shop_card > 0 AND is_valid_request = 1, main_tb.search_id, NULL))                           AS g_pos_0_to_3_without_pseudo_pac_shop_card_ads_show_pv
                    --top4&top4+
                    ,sum(user_side_g_pos_0_to_3_ads_show_count)                                                                                                                                      AS user_side_g_pos_0_to_3_ads_show_count
                    ,sum(user_side_g_pos_4_plus_ads_show_count)                                                                                                                                      AS user_side_g_pos_4_plus_ads_show_count
                    ,0                                                                                                                                                                               AS position_0_to_3_search_result_show_cnt
                    ,0                                                                                                                                                                               AS position_4_plus_search_result_show_cnt
                    ,sum(is_local_service_poi_strong_intent_show_count)                                                                                                                              as is_local_service_poi_strong_intent_show_count
                    ,0                                                                                                                                                                               as is_local_service_poi_strong_intent_search_result_show_cnt
                    ,sum(is_local_service_poi_strong_intent_g_pos_0_ad_show_count)                                                                                                                   as is_local_service_poi_strong_intent_g_pos_0_ad_show_count
                    ,sum(is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_count)                                                                                                              as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_count
                    ,sum(has_ecom_intent_show_count)                                                                                                                                                 as has_ecom_intent_show_count
                    ,0                                                                                                                                                                               as has_ecom_intent_search_result_show_cnt
                    ,sum(has_ecom_intent_g_pos_0_ad_show_count)                                                                                                                                      as has_ecom_intent_g_pos_0_ad_show_count
                    ,sum(has_ecom_intent_g_pos_0_to_3_ad_show_count)                                                                                                                                 as has_ecom_intent_g_pos_0_to_3_ad_show_count
                    ,is_standalone_toko
                    ,sum(is_local_service_poi_strong_intent_show_count_without_pseudo_ads)                                                                                                           as is_local_service_poi_strong_intent_show_count_without_pseudo_ads
                    ,sum(is_local_service_poi_strong_intent_show_num)                                                                                                                                as is_local_service_poi_strong_intent_show_num
                    ,sum(is_local_service_poi_strong_intent_show_num_without_pseudo_ads)                                                                                                             as is_local_service_poi_strong_intent_show_num_without_pseudo_ads
                    ,0                                                                                                                                                                               as is_local_service_poi_strong_intent_search_result_show_num
                    ,sum(is_local_service_poi_strong_intent_show_valid_pv)                                                                                                       as is_local_service_poi_strong_intent_show_valid_pv
                    ,0                                                                                                                                                                               as is_local_service_poi_strong_intent_inner_search_pv
                    ,0                                                                                                                                                                               as is_local_service_poi_strong_intent_search_pv
                    ,sum(is_local_service_poi_strong_intent_inner_ad_show_pv)                                                                                                    as is_local_service_poi_strong_intent_inner_ad_show_pv
                    ,sum(is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads)                                                                                       as is_local_service_poi_strong_intent_ad_show_pv_without_pseudo_ads
                    ,sum(is_local_service_poi_strong_intent_g_pos_0_ad_show_pv)                                                                                                  as is_local_service_poi_strong_intent_g_pos_0_ad_show_pv
                    ,sum(is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads)                                                                               as is_local_service_poi_strong_intent_g_pos_0_ad_show_pv_without_pseudo_ads
                    ,sum(is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv)                                                                                             as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv
                    ,sum(is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads)                                                                          as is_local_service_poi_strong_intent_g_pos_0_to_3_ad_show_pv_without_pseudo_ads
            FROM    main_tb
            INNER JOIN
                    (
                        SELECT   ad_id
                                ,detection_uv
                        FROM    ad_dim.dim_overseas_ad
                        WHERE   p_date = '${date}'
                        AND     (CASE WHEN '{{zone}}' = 'row' THEN 1001 ELSE detection_uv END) > 1000
                    ) dim
            ON      main_tb.ad_id = dim.ad_id
            GROUP BY
                    search_tab
                    ,search_new_source
                    ,country_code
                    ,app_id
                    ,is_standalone_toko
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,app_id
        ,is_standalone_toko
