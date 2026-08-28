-- ********************************************************************
-- Author: gezhipeng
-- CreateTime: 2025-08-18 07:45:34
-- Description:
-- Update: Task Update Description
-- ********************************************************************
set spark.sql.bolt.version=latest;

INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
SELECT   query
        ,search_tab
        ,is_active_search
        ,country_code
        ,app_code
        ,max(if(p_date = '${date}', query_lang, NULL))                                                                         AS query_lang
        --- 每天的search_id基本不会重复，存在少量临界search_id，这里默认每天的search_id 不会重复, 用distinct 计算成本太高
        -- l200d
        ,SUM(search_pv)                                                                                                        AS l200d_search_pv
        ,SUM(ad_request_pv)                                                                                                    l200d_ad_request_pv
        ,SUM(show_valid_pv)                                                                                                    AS l200d_show_valid_pv
        ,SUM(bpm_dollar_cost)                                                                                                  AS l200d_bpm_dollar_cost
        ,SUM(bpm_dollar_grant_cost)                                                                                            AS l200d_bpm_dollar_grant_cost
        ,SUM(send_count)                                                                                                       AS l200d_send_count
        ,SUM(show_count)                                                                                                       AS l200d_show_count
        ,SUM(click_count)                                                                                                      AS l200d_click_count
        ,SUM(convert_count)                                                                                                    AS l200d_convert_count
        -- l199d
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', search_pv, 0))                                                   AS l199d_search_pv
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', ad_request_pv, 0))                                               AS l199d_ad_request_pv
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', show_valid_pv, 0))                                               AS l199d_show_valid_pv
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', bpm_dollar_cost, 0))                                             AS l199d_bpm_dollar_cost
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', bpm_dollar_grant_cost, 0))                                       AS l199d_bpm_dollar_grant_cost
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', send_count, 0))                                                  AS l199d_send_count
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', show_count, 0))                                                  AS l199d_show_count
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', click_count, 0))                                                 AS l199d_click_count
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', convert_count, 0))                                               AS l199d_convert_count
        ,LEAST(
             CAST(round(sketch.estimate(sketch.union_sketches(uid_sketch, 15))) AS BIGINT)
             ,CAST(round(sketch.estimate(sketch.union_sketches(IF(p_date BETWEEN '${date-199}' AND '${date-1}', uid_sketch, NULL), 15))) AS BIGINT)
         )                                                                                                                     AS detection_uv
        --- add 20250904
        ,sum(ads_direct_gmv)                                                                                                   AS l200d_ads_direct_gmv
        ,sum(ads_gmv)                                                                                                          AS l200d_ads_gmv
        ,sum(g_pos_0_show_count)                                                                                               AS l200d_g_pos_0_show_count
        ,sum(g_pos_0_bpm_dollar_cost)                                                                                          AS l200d_g_pos_0_bpm_dollar_cost
        ,sum(g_pos_0_bpm_dollar_grant_cost)                                                                                    AS l200d_g_pos_0_bpm_dollar_grant_cost
        ,sum(g_pos_0_click_count)                                                                                              AS l200d_g_pos_0_click_count
        ,sum(g_pos_0_shop_ads_show_count)                                                                                      AS l200d_g_pos_0_shop_ads_show_count
        ,sum(g_pos_0_shop_ads_bpm_dollar_cost)                                                                                 AS l200d_g_pos_0_shop_ads_bpm_dollar_cost
        ,sum(g_pos_0_shop_ads_bpm_dollar_grant_cost)                                                                           AS l200d_g_pos_0_shop_ads_bpm_dollar_grant_cost
        ,sum(g_pos_0_shop_ads_click_count)                                                                                     AS l200d_g_pos_0_shop_ads_click_count
        ,sum(g_pos_0_non_shop_ads_show_count)                                                                                  AS l200d_g_pos_0_non_shop_ads_show_count
        ,sum(g_pos_0_non_shop_ads_bpm_dollar_cost)                                                                             AS l200d_g_pos_0_non_shop_ads_bpm_dollar_cost
        ,sum(g_pos_0_non_shop_ads_bpm_dollar_grant_cost)                                                                       AS l200d_g_pos_0_non_shop_ads_bpm_dollar_grant_cost
        ,sum(g_pos_0_non_shop_ads_click_count)                                                                                 AS l200d_g_pos_0_non_shop_ads_click_count
        ,sum(g_pos_0_brand_ads_show_count)                                                                                     AS l200d_g_pos_0_brand_ads_show_count
        ,sum(g_pos_0_brand_ads_bpm_dollar_cost)                                                                                AS l200d_g_pos_0_brand_ads_bpm_dollar_cost
        ,sum(g_pos_0_brand_ads_bpm_dollar_grant_cost)                                                                          AS l200d_g_pos_0_brand_ads_bpm_dollar_grant_cost
        ,sum(g_pos_0_brand_ads_click_count)                                                                                    AS l200d_g_pos_0_brand_ads_click_count
        ,sum(g_pos_0_show_valid_pv)                                                                                            AS l200d_g_pos_0_show_valid_pv
        ,sum(g_pos_0_shop_ads_show_valid_pv)                                                                                   AS l200d_g_pos_0_shop_ads_show_valid_pv
        ,sum(g_pos_0_non_shop_ads_show_valid_pv)                                                                               AS l200d_g_pos_0_non_shop_ads_show_valid_pv
        ,sum(g_pos_0_brand_ads_show_valid_pv)                                                                                  AS l200d_g_pos_0_brand_ads_show_valid_pv
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', ads_direct_gmv, 0))                                              AS l199d_ads_direct_gmv
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', ads_gmv, 0))                                                     AS l199d_ads_gmv
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_show_count, 0))                                          AS l199d_g_pos_0_show_count
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_bpm_dollar_cost, 0))                                     AS l199d_g_pos_0_bpm_dollar_cost
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_bpm_dollar_grant_cost, 0))                               AS l199d_g_pos_0_bpm_dollar_grant_cost
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_click_count, 0))                                         AS l199d_g_pos_0_click_count
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_shop_ads_show_count, 0))                                 AS l199d_g_pos_0_shop_ads_show_count
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_shop_ads_bpm_dollar_cost, 0))                            AS l199d_g_pos_0_shop_ads_bpm_dollar_cost
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_shop_ads_bpm_dollar_grant_cost, 0))                      AS l199d_g_pos_0_shop_ads_bpm_dollar_grant_cost
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_shop_ads_click_count, 0))                                AS l199d_g_pos_0_shop_ads_click_count
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_non_shop_ads_show_count, 0))                             AS l199d_g_pos_0_non_shop_ads_show_count
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_non_shop_ads_bpm_dollar_cost, 0))                        AS l199d_g_pos_0_non_shop_ads_bpm_dollar_cost
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_non_shop_ads_bpm_dollar_grant_cost, 0))                  AS l199d_g_pos_0_non_shop_ads_bpm_dollar_grant_cost
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_non_shop_ads_click_count, 0))                            AS l199d_g_pos_0_non_shop_ads_click_count
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_brand_ads_show_count, 0))                                AS l199d_g_pos_0_brand_ads_show_count
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_brand_ads_bpm_dollar_cost, 0))                           AS l199d_g_pos_0_brand_ads_bpm_dollar_cost
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_brand_ads_bpm_dollar_grant_cost, 0))                     AS l199d_g_pos_0_brand_ads_bpm_dollar_grant_cost
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_brand_ads_click_count, 0))                               AS l199d_g_pos_0_brand_ads_click_count
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_show_valid_pv, 0))                                       AS l199d_g_pos_0_show_valid_pv
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_shop_ads_show_valid_pv, 0))                              AS l199d_g_pos_0_shop_ads_show_valid_pv
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_non_shop_ads_show_valid_pv, 0))                          AS l199d_g_pos_0_non_shop_ads_show_valid_pv
        ,sum(IF(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_brand_ads_show_valid_pv, 0))                             AS l199d_g_pos_0_brand_ads_show_valid_pv
        ,sum(ole_ads_show_valid_pv)                                                                                            AS l200d_ole_ads_show_valid_pv
        ,sum(g_pos_0_ole_ads_show_valid_pv)                                                                                    AS l200d_g_pos_0_ole_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_ads_show_valid_pv)                                                                               AS l200d_g_pos_0_to_3_ole_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_ads_show_valid_pv)                                                                               AS l200d_g_pos_4_to_9_ole_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_ads_show_valid_pv)                                                                              AS l200d_g_pos_10_plus_ole_ads_show_valid_pv
        ,sum(ole_catalog_ads_show_valid_pv)                                                                                    AS l200d_ole_catalog_ads_show_valid_pv
        ,sum(g_pos_0_ole_catalog_ads_show_valid_pv)                                                                            AS l200d_g_pos_0_ole_catalog_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_catalog_ads_show_valid_pv)                                                                       AS l200d_g_pos_0_to_3_ole_catalog_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_catalog_ads_show_valid_pv)                                                                       AS l200d_g_pos_4_to_9_ole_catalog_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_catalog_ads_show_valid_pv)                                                                      AS l200d_g_pos_10_plus_ole_catalog_ads_show_valid_pv
        ,sum(ole_non_catalog_ads_show_valid_pv)                                                                                AS l200d_ole_non_catalog_ads_show_valid_pv
        ,sum(g_pos_0_ole_non_catalog_ads_show_valid_pv)                                                                        AS l200d_g_pos_0_ole_non_catalog_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv)                                                                   AS l200d_g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv)                                                                   AS l200d_g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_non_catalog_ads_show_valid_pv)                                                                  AS l200d_g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
        ,sum(ole_video_ads_show_valid_pv)                                                                                      AS l200d_ole_video_ads_show_valid_pv
        ,sum(g_pos_0_ole_video_ads_show_valid_pv)                                                                              AS l200d_g_pos_0_ole_video_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_video_ads_show_valid_pv)                                                                         AS l200d_g_pos_0_to_3_ole_video_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_video_ads_show_valid_pv)                                                                         AS l200d_g_pos_4_to_9_ole_video_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_video_ads_show_valid_pv)                                                                        AS l200d_g_pos_10_plus_ole_video_ads_show_valid_pv
        ,sum(ole_carousel_ads_show_valid_pv)                                                                                   AS l200d_ole_carousel_ads_show_valid_pv
        ,sum(g_pos_0_ole_carousel_ads_show_valid_pv)                                                                           AS l200d_g_pos_0_ole_carousel_ads_show_valid_pv
        ,sum(g_pos_0_to_3_ole_carousel_ads_show_valid_pv)                                                                      AS l200d_g_pos_0_to_3_ole_carousel_ads_show_valid_pv
        ,sum(g_pos_4_to_9_ole_carousel_ads_show_valid_pv)                                                                      AS l200d_g_pos_4_to_9_ole_carousel_ads_show_valid_pv
        ,sum(g_pos_10_plus_ole_carousel_ads_show_valid_pv)                                                                     AS l200d_g_pos_10_plus_ole_carousel_ads_show_valid_pv
        ,sum(ole_ads_show_count)                                                                                               AS l200d_ole_ads_show_count
        ,sum(g_pos_0_ole_ads_show_count)                                                                                       AS l200d_g_pos_0_ole_ads_show_count
        ,sum(g_pos_0_to_3_ole_ads_show_count)                                                                                  AS l200d_g_pos_0_to_3_ole_ads_show_count
        ,sum(g_pos_4_to_9_ole_ads_show_count)                                                                                  AS l200d_g_pos_4_to_9_ole_ads_show_count
        ,sum(g_pos_10_plus_ole_ads_show_count)                                                                                 AS l200d_g_pos_10_plus_ole_ads_show_count
        ,sum(ole_catalog_ads_show_count)                                                                                       AS l200d_ole_catalog_ads_show_count
        ,sum(g_pos_0_ole_catalog_ads_show_count)                                                                               AS l200d_g_pos_0_ole_catalog_ads_show_count
        ,sum(g_pos_0_to_3_ole_catalog_ads_show_count)                                                                          AS l200d_g_pos_0_to_3_ole_catalog_ads_show_count
        ,sum(g_pos_4_to_9_ole_catalog_ads_show_count)                                                                          AS l200d_g_pos_4_to_9_ole_catalog_ads_show_count
        ,sum(g_pos_10_plus_ole_catalog_ads_show_count)                                                                         AS l200d_g_pos_10_plus_ole_catalog_ads_show_count
        ,sum(ole_non_catalog_ads_show_count)                                                                                   AS l200d_ole_non_catalog_ads_show_count
        ,sum(g_pos_0_ole_non_catalog_ads_show_count)                                                                           AS l200d_g_pos_0_ole_non_catalog_ads_show_count
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_show_count)                                                                      AS l200d_g_pos_0_to_3_ole_non_catalog_ads_show_count
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_show_count)                                                                      AS l200d_g_pos_4_to_9_ole_non_catalog_ads_show_count
        ,sum(g_pos_10_plus_ole_non_catalog_ads_show_count)                                                                     AS l200d_g_pos_10_plus_ole_non_catalog_ads_show_count
        ,sum(ole_video_ads_show_count)                                                                                         AS l200d_ole_video_ads_show_count
        ,sum(g_pos_0_ole_video_ads_show_count)                                                                                 AS l200d_g_pos_0_ole_video_ads_show_count
        ,sum(g_pos_0_to_3_ole_video_ads_show_count)                                                                            AS l200d_g_pos_0_to_3_ole_video_ads_show_count
        ,sum(g_pos_4_to_9_ole_video_ads_show_count)                                                                            AS l200d_g_pos_4_to_9_ole_video_ads_show_count
        ,sum(g_pos_10_plus_ole_video_ads_show_count)                                                                           AS l200d_g_pos_10_plus_ole_video_ads_show_count
        ,sum(ole_carousel_ads_show_count)                                                                                      AS l200d_ole_carousel_ads_show_count
        ,sum(g_pos_0_ole_carousel_ads_show_count)                                                                              AS l200d_g_pos_0_ole_carousel_ads_show_count
        ,sum(g_pos_0_to_3_ole_carousel_ads_show_count)                                                                         AS l200d_g_pos_0_to_3_ole_carousel_ads_show_count
        ,sum(g_pos_4_to_9_ole_carousel_ads_show_count)                                                                         AS l200d_g_pos_4_to_9_ole_carousel_ads_show_count
        ,sum(g_pos_10_plus_ole_carousel_ads_show_count)                                                                        AS l200d_g_pos_10_plus_ole_carousel_ads_show_count
        ,sum(ole_ads_dollar_cost)                                                                                              AS l200d_ole_ads_dollar_cost
        ,sum(g_pos_0_ole_ads_dollar_cost)                                                                                      AS l200d_g_pos_0_ole_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_ads_dollar_cost)                                                                                 AS l200d_g_pos_0_to_3_ole_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_ads_dollar_cost)                                                                                 AS l200d_g_pos_4_to_9_ole_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_ads_dollar_cost)                                                                                AS l200d_g_pos_10_plus_ole_ads_dollar_cost
        ,sum(ole_catalog_ads_dollar_cost)                                                                                      AS l200d_ole_catalog_ads_dollar_cost
        ,sum(g_pos_0_ole_catalog_ads_dollar_cost)                                                                              AS l200d_g_pos_0_ole_catalog_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_cost)                                                                         AS l200d_g_pos_0_to_3_ole_catalog_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_cost)                                                                         AS l200d_g_pos_4_to_9_ole_catalog_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_catalog_ads_dollar_cost)                                                                        AS l200d_g_pos_10_plus_ole_catalog_ads_dollar_cost
        ,sum(ole_non_catalog_ads_dollar_cost)                                                                                  AS l200d_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_0_ole_non_catalog_ads_dollar_cost)                                                                          AS l200d_g_pos_0_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_cost)                                                                     AS l200d_g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_cost)                                                                     AS l200d_g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_cost)                                                                    AS l200d_g_pos_10_plus_ole_non_catalog_ads_dollar_cost
        ,sum(ole_video_ads_dollar_cost)                                                                                        AS l200d_ole_video_ads_dollar_cost
        ,sum(g_pos_0_ole_video_ads_dollar_cost)                                                                                AS l200d_g_pos_0_ole_video_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_video_ads_dollar_cost)                                                                           AS l200d_g_pos_0_to_3_ole_video_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_video_ads_dollar_cost)                                                                           AS l200d_g_pos_4_to_9_ole_video_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_video_ads_dollar_cost)                                                                          AS l200d_g_pos_10_plus_ole_video_ads_dollar_cost
        ,sum(ole_carousel_ads_dollar_cost)                                                                                     AS l200d_ole_carousel_ads_dollar_cost
        ,sum(g_pos_0_ole_carousel_ads_dollar_cost)                                                                             AS l200d_g_pos_0_ole_carousel_ads_dollar_cost
        ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_cost)                                                                        AS l200d_g_pos_0_to_3_ole_carousel_ads_dollar_cost
        ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_cost)                                                                        AS l200d_g_pos_4_to_9_ole_carousel_ads_dollar_cost
        ,sum(g_pos_10_plus_ole_carousel_ads_dollar_cost)                                                                       AS l200d_g_pos_10_plus_ole_carousel_ads_dollar_cost
        ,sum(ole_ads_dollar_revenue)                                                                                           AS l200d_ole_ads_dollar_revenue
        ,sum(g_pos_0_ole_ads_dollar_revenue)                                                                                   AS l200d_g_pos_0_ole_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_ads_dollar_revenue)                                                                              AS l200d_g_pos_0_to_3_ole_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_ads_dollar_revenue)                                                                              AS l200d_g_pos_4_to_9_ole_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_ads_dollar_revenue)                                                                             AS l200d_g_pos_10_plus_ole_ads_dollar_revenue
        ,sum(ole_catalog_ads_dollar_revenue)                                                                                   AS l200d_ole_catalog_ads_dollar_revenue
        ,sum(g_pos_0_ole_catalog_ads_dollar_revenue)                                                                           AS l200d_g_pos_0_ole_catalog_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_catalog_ads_dollar_revenue)                                                                      AS l200d_g_pos_0_to_3_ole_catalog_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_catalog_ads_dollar_revenue)                                                                      AS l200d_g_pos_4_to_9_ole_catalog_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_catalog_ads_dollar_revenue)                                                                     AS l200d_g_pos_10_plus_ole_catalog_ads_dollar_revenue
        ,sum(ole_non_catalog_ads_dollar_revenue)                                                                               AS l200d_ole_non_catalog_ads_dollar_revenue
        ,sum(g_pos_0_ole_non_catalog_ads_dollar_revenue)                                                                       AS l200d_g_pos_0_ole_non_catalog_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue)                                                                  AS l200d_g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue)                                                                  AS l200d_g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_non_catalog_ads_dollar_revenue)                                                                 AS l200d_g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
        ,sum(ole_video_ads_dollar_revenue)                                                                                     AS l200d_ole_video_ads_dollar_revenue
        ,sum(g_pos_0_ole_video_ads_dollar_revenue)                                                                             AS l200d_g_pos_0_ole_video_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_video_ads_dollar_revenue)                                                                        AS l200d_g_pos_0_to_3_ole_video_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_video_ads_dollar_revenue)                                                                        AS l200d_g_pos_4_to_9_ole_video_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_video_ads_dollar_revenue)                                                                       AS l200d_g_pos_10_plus_ole_video_ads_dollar_revenue
        ,sum(ole_carousel_ads_dollar_revenue)                                                                                  AS l200d_ole_carousel_ads_dollar_revenue
        ,sum(g_pos_0_ole_carousel_ads_dollar_revenue)                                                                          AS l200d_g_pos_0_ole_carousel_ads_dollar_revenue
        ,sum(g_pos_0_to_3_ole_carousel_ads_dollar_revenue)                                                                     AS l200d_g_pos_0_to_3_ole_carousel_ads_dollar_revenue
        ,sum(g_pos_4_to_9_ole_carousel_ads_dollar_revenue)                                                                     AS l200d_g_pos_4_to_9_ole_carousel_ads_dollar_revenue
        ,sum(g_pos_10_plus_ole_carousel_ads_dollar_revenue)                                                                    AS l200d_g_pos_10_plus_ole_carousel_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_ads_show_valid_pv, 0))                                       AS l199d_ole_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_ads_show_valid_pv, 0))                               AS l199d_g_pos_0_ole_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_ads_show_valid_pv, 0))                          AS l199d_g_pos_0_to_3_ole_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_ads_show_valid_pv, 0))                          AS l199d_g_pos_4_to_9_ole_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_ads_show_valid_pv, 0))                         AS l199d_g_pos_10_plus_ole_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_catalog_ads_show_valid_pv, 0))                               AS l199d_ole_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_catalog_ads_show_valid_pv, 0))                       AS l199d_g_pos_0_ole_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_catalog_ads_show_valid_pv, 0))                  AS l199d_g_pos_0_to_3_ole_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_catalog_ads_show_valid_pv, 0))                  AS l199d_g_pos_4_to_9_ole_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_catalog_ads_show_valid_pv, 0))                 AS l199d_g_pos_10_plus_ole_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_non_catalog_ads_show_valid_pv, 0))                           AS l199d_ole_non_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_non_catalog_ads_show_valid_pv, 0))                   AS l199d_g_pos_0_ole_non_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv, 0))              AS l199d_g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv, 0))              AS l199d_g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_non_catalog_ads_show_valid_pv, 0))             AS l199d_g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_video_ads_show_valid_pv, 0))                                 AS l199d_ole_video_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_video_ads_show_valid_pv, 0))                         AS l199d_g_pos_0_ole_video_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_video_ads_show_valid_pv, 0))                    AS l199d_g_pos_0_to_3_ole_video_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_video_ads_show_valid_pv, 0))                    AS l199d_g_pos_4_to_9_ole_video_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_video_ads_show_valid_pv, 0))                   AS l199d_g_pos_10_plus_ole_video_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_carousel_ads_show_valid_pv, 0))                              AS l199d_ole_carousel_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_carousel_ads_show_valid_pv, 0))                      AS l199d_g_pos_0_ole_carousel_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_carousel_ads_show_valid_pv, 0))                 AS l199d_g_pos_0_to_3_ole_carousel_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_carousel_ads_show_valid_pv, 0))                 AS l199d_g_pos_4_to_9_ole_carousel_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_carousel_ads_show_valid_pv, 0))                AS l199d_g_pos_10_plus_ole_carousel_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_ads_show_count, 0))                                          AS l199d_ole_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_ads_show_count, 0))                                  AS l199d_g_pos_0_ole_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_ads_show_count, 0))                             AS l199d_g_pos_0_to_3_ole_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_ads_show_count, 0))                             AS l199d_g_pos_4_to_9_ole_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_ads_show_count, 0))                            AS l199d_g_pos_10_plus_ole_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_catalog_ads_show_count, 0))                                  AS l199d_ole_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_catalog_ads_show_count, 0))                          AS l199d_g_pos_0_ole_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_catalog_ads_show_count, 0))                     AS l199d_g_pos_0_to_3_ole_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_catalog_ads_show_count, 0))                     AS l199d_g_pos_4_to_9_ole_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_catalog_ads_show_count, 0))                    AS l199d_g_pos_10_plus_ole_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_non_catalog_ads_show_count, 0))                              AS l199d_ole_non_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_non_catalog_ads_show_count, 0))                      AS l199d_g_pos_0_ole_non_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_non_catalog_ads_show_count, 0))                 AS l199d_g_pos_0_to_3_ole_non_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_non_catalog_ads_show_count, 0))                 AS l199d_g_pos_4_to_9_ole_non_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_non_catalog_ads_show_count, 0))                AS l199d_g_pos_10_plus_ole_non_catalog_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_video_ads_show_count, 0))                                    AS l199d_ole_video_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_video_ads_show_count, 0))                            AS l199d_g_pos_0_ole_video_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_video_ads_show_count, 0))                       AS l199d_g_pos_0_to_3_ole_video_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_video_ads_show_count, 0))                       AS l199d_g_pos_4_to_9_ole_video_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_video_ads_show_count, 0))                      AS l199d_g_pos_10_plus_ole_video_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_carousel_ads_show_count, 0))                                 AS l199d_ole_carousel_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_carousel_ads_show_count, 0))                         AS l199d_g_pos_0_ole_carousel_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_carousel_ads_show_count, 0))                    AS l199d_g_pos_0_to_3_ole_carousel_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_carousel_ads_show_count, 0))                    AS l199d_g_pos_4_to_9_ole_carousel_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_carousel_ads_show_count, 0))                   AS l199d_g_pos_10_plus_ole_carousel_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_ads_dollar_cost, 0))                                         AS l199d_ole_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_ads_dollar_cost, 0))                                 AS l199d_g_pos_0_ole_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_ads_dollar_cost, 0))                            AS l199d_g_pos_0_to_3_ole_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_ads_dollar_cost, 0))                            AS l199d_g_pos_4_to_9_ole_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_ads_dollar_cost, 0))                           AS l199d_g_pos_10_plus_ole_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_catalog_ads_dollar_cost, 0))                                 AS l199d_ole_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_catalog_ads_dollar_cost, 0))                         AS l199d_g_pos_0_ole_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_catalog_ads_dollar_cost, 0))                    AS l199d_g_pos_0_to_3_ole_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_catalog_ads_dollar_cost, 0))                    AS l199d_g_pos_4_to_9_ole_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_catalog_ads_dollar_cost, 0))                   AS l199d_g_pos_10_plus_ole_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_non_catalog_ads_dollar_cost, 0))                             AS l199d_ole_non_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_non_catalog_ads_dollar_cost, 0))                     AS l199d_g_pos_0_ole_non_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_non_catalog_ads_dollar_cost, 0))                AS l199d_g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_non_catalog_ads_dollar_cost, 0))                AS l199d_g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_non_catalog_ads_dollar_cost, 0))               AS l199d_g_pos_10_plus_ole_non_catalog_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_video_ads_dollar_cost, 0))                                   AS l199d_ole_video_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_video_ads_dollar_cost, 0))                           AS l199d_g_pos_0_ole_video_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_video_ads_dollar_cost, 0))                      AS l199d_g_pos_0_to_3_ole_video_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_video_ads_dollar_cost, 0))                      AS l199d_g_pos_4_to_9_ole_video_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_video_ads_dollar_cost, 0))                     AS l199d_g_pos_10_plus_ole_video_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_carousel_ads_dollar_cost, 0))                                AS l199d_ole_carousel_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_carousel_ads_dollar_cost, 0))                        AS l199d_g_pos_0_ole_carousel_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_carousel_ads_dollar_cost, 0))                   AS l199d_g_pos_0_to_3_ole_carousel_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_carousel_ads_dollar_cost, 0))                   AS l199d_g_pos_4_to_9_ole_carousel_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_carousel_ads_dollar_cost, 0))                  AS l199d_g_pos_10_plus_ole_carousel_ads_dollar_cost
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_ads_dollar_revenue, 0))                                      AS l199d_ole_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_ads_dollar_revenue, 0))                              AS l199d_g_pos_0_ole_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_ads_dollar_revenue, 0))                         AS l199d_g_pos_0_to_3_ole_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_ads_dollar_revenue, 0))                         AS l199d_g_pos_4_to_9_ole_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_ads_dollar_revenue, 0))                        AS l199d_g_pos_10_plus_ole_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_catalog_ads_dollar_revenue, 0))                              AS l199d_ole_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_catalog_ads_dollar_revenue, 0))                      AS l199d_g_pos_0_ole_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_catalog_ads_dollar_revenue, 0))                 AS l199d_g_pos_0_to_3_ole_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_catalog_ads_dollar_revenue, 0))                 AS l199d_g_pos_4_to_9_ole_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_catalog_ads_dollar_revenue, 0))                AS l199d_g_pos_10_plus_ole_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_non_catalog_ads_dollar_revenue, 0))                          AS l199d_ole_non_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_non_catalog_ads_dollar_revenue, 0))                  AS l199d_g_pos_0_ole_non_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue, 0))             AS l199d_g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue, 0))             AS l199d_g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_non_catalog_ads_dollar_revenue, 0))            AS l199d_g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_video_ads_dollar_revenue, 0))                                AS l199d_ole_video_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_video_ads_dollar_revenue, 0))                        AS l199d_g_pos_0_ole_video_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_video_ads_dollar_revenue, 0))                   AS l199d_g_pos_0_to_3_ole_video_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_video_ads_dollar_revenue, 0))                   AS l199d_g_pos_4_to_9_ole_video_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_video_ads_dollar_revenue, 0))                  AS l199d_g_pos_10_plus_ole_video_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', ole_carousel_ads_dollar_revenue, 0))                             AS l199d_ole_carousel_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_ole_carousel_ads_dollar_revenue, 0))                     AS l199d_g_pos_0_ole_carousel_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_ole_carousel_ads_dollar_revenue, 0))                AS l199d_g_pos_0_to_3_ole_carousel_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_4_to_9_ole_carousel_ads_dollar_revenue, 0))                AS l199d_g_pos_4_to_9_ole_carousel_ads_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_10_plus_ole_carousel_ads_dollar_revenue, 0))               AS l199d_g_pos_10_plus_ole_carousel_ads_dollar_revenue
        ,max(if(p_date = '${date}', label_level1, NULL))                                                                       AS label_level1
        ,max(if(p_date = '${date}', label_level2, NULL))                                                                       AS label_level2
        ,max(if(p_date = '${date}', label_level3, NULL))                                                                       AS label_level3
        ,max(if(p_date = '${date}', label_level4, NULL))                                                                       AS label_level4
        ,max(if(p_date = '${date}', label_level5, NULL))                                                                       AS label_level5
        ,max(if(p_date = '${date}', ecom_intent_cate, NULL))                                                                   AS ecom_intent_cate
        ,max(if(p_date = '${date}', is_experience_intent, NULL))                                                               AS is_experience_intent
        ,max(if(p_date = '${date}', is_high_monetization_value, NULL))                                                         AS is_high_monetization_value
        ,max(if(p_date = '${date}', travel_intent, NULL))                                                                      AS travel_intent
        ,max(if(p_date = '${date}', travel_tag, NULL))                                                                         AS travel_tag
        ,max(if(p_date = '${date}', ent_intent, NULL))                                                                         AS ent_intent
        ,max(if(p_date = '${date}', ent_tag, NULL))                                                                            AS ent_tag
        ,max(if(p_date = '${date}', gaming_intent, NULL))                                                                      AS gaming_intent
        ,max(if(p_date = '${date}', gaming_tag, NULL))                                                                         AS gaming_tag
        ,max(if(p_date = '${date}', auto_intent, NULL))                                                                        AS auto_intent
        ,max(if(p_date = '${date}', auto_tag, NULL))                                                                           AS auto_tag
        ,max(if(p_date = '${date}', ole_intent, NULL))                                                                         AS ole_intent
        ,max(if(p_date = '${date}', ole_tag, NULL))                                                                            AS ole_tag
        ,max(if(p_date = '${date}', fintech_intent, NULL))                                                                     AS fintech_intent
        ,max(if(p_date = '${date}', fintech_tag, NULL))                                                                        AS fintech_tag
        ,max(if(p_date = '${date}', finserv_intent, NULL))                                                                     AS finserv_intent
        ,max(if(p_date = '${date}', finserv_tag, NULL))                                                                        AS finserv_tag
        ,max(if(p_date = '${date}', edu_intent, NULL))                                                                         AS edu_intent
        ,max(if(p_date = '${date}', edu_tag, NULL))                                                                            AS edu_tag
        ,max(if(p_date = '${date}', query_category_list_level1_name, NULL))                                                    AS query_category_list_level1_name
        ,max(if(p_date = '${date}', query_category_list_level2_name, NULL))                                                    AS query_category_list_level2_name
        ,max(if(p_date = '${date}', query_category_list_level3_name, NULL))                                                    AS query_category_list_level3_name
        --20260309
        ,aggregate_map_sum(map(coalesce(os_type, 'others'), search_pv))                                                        AS l200d_pv_map_by_os_type
        ,aggregate_map_sum(map(coalesce(os_type, 'others'), IF(p_date BETWEEN '${date-199}' AND '${date-1}', - search_pv, 0))) AS l199d_pv_map_by_os_type
        ,max(if(p_date = '${date}', is_local_service_poi_strong_intent, NULL))                                                 AS is_local_service_poi_strong_intent
        ,max(if(p_date = '${date}', is_time_sensitive_intent, NULL))                                                           AS is_time_sensitive_intent
        ,SUM(ai_search_pv)                                                                                                     AS l200d_ai_search_pv
        ,SUM(ai_search_show_valid_pv)                                                                                          AS l200d_ai_search_show_valid_pv
        ,SUM(ai_search_bpm_dollar_cost)                                                                                        AS l200d_ai_search_bpm_dollar_cost
        ,SUM(ai_search_bpm_dollar_grant_cost)                                                                                  AS l200d_ai_search_bpm_dollar_grant_cost
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', ai_search_pv, 0))                                                AS l199d_ai_search_pv
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', ai_search_show_valid_pv, 0))                                     AS l199d_ai_search_show_valid_pv
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', ai_search_bpm_dollar_cost, 0))                                   AS l199d_ai_search_bpm_dollar_cost
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', ai_search_bpm_dollar_grant_cost, 0))                             AS l199d_ai_search_bpm_dollar_grant_cost
        ,sum(pseudo_ads_show_count)                                                                                            AS l200d_pseudo_ads_show_count
        ,sum(g_pos_0_pseudo_ads_show_count)                                                                                    AS l200d_g_pos_0_pseudo_ads_show_count
        ,sum(g_pos_0_to_3_pseudo_ads_show_count)                                                                               AS l200d_g_pos_0_to_3_pseudo_ads_show_count
        ,sum(g_pos_0_to_3_shop_ads_show_count)                                                                                 AS l200d_g_pos_0_to_3_shop_ads_show_count
        ,sum(search_campaign_dollar_revenue)                                                                                   AS l200d_search_campaign_dollar_revenue
        ,sum(show_valid_pv_without_pseudo)                                                                                     AS l200d_show_valid_pv_without_pseudo
        ,sum(g_pos_0_show_valid_pv_without_pseudo)                                                                             AS l200d_g_pos_0_show_valid_pv_without_pseudo
        ,sum(g_pos_0_to_3_show_valid_pv)                                                                                       AS l200d_g_pos_0_to_3_show_valid_pv
        ,sum(g_pos_0_to_3_show_valid_pv_without_pseudo)                                                                        AS l200d_g_pos_0_to_3_show_valid_pv_without_pseudo
        ,sum(shop_ads_show_valid_pv)                                                                                           AS l200d_shop_ads_show_valid_pv
        ,sum(shop_ads_show_valid_pv_without_pseudo)                                                                            AS l200d_shop_ads_show_valid_pv_without_pseudo
        ,sum(g_pos_0_shop_ads_show_valid_pv_without_pseudo)                                                                    AS l200d_g_pos_0_shop_ads_show_valid_pv_without_pseudo
        ,sum(g_pos_0_to_3_shop_ads_show_valid_pv)                                                                              AS l200d_g_pos_0_to_3_shop_ads_show_valid_pv
        ,sum(g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo)                                                               AS l200d_g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', pseudo_ads_show_count,0))                                          AS l199d_pseudo_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_pseudo_ads_show_count,0))                                  AS l199d_g_pos_0_pseudo_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_pseudo_ads_show_count,0))                             AS l199d_g_pos_0_to_3_pseudo_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_shop_ads_show_count,0))                               AS l199d_g_pos_0_to_3_shop_ads_show_count
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', search_campaign_dollar_revenue,0))                                 AS l199d_search_campaign_dollar_revenue
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', show_valid_pv_without_pseudo,0))                                   AS l199d_show_valid_pv_without_pseudo
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_show_valid_pv_without_pseudo,0))                           AS l199d_g_pos_0_show_valid_pv_without_pseudo
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_show_valid_pv,0))                                     AS l199d_g_pos_0_to_3_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_show_valid_pv_without_pseudo,0))                      AS l199d_g_pos_0_to_3_show_valid_pv_without_pseudo
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', shop_ads_show_valid_pv,0))                                         AS l199d_shop_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', shop_ads_show_valid_pv_without_pseudo,0))                          AS l199d_shop_ads_show_valid_pv_without_pseudo
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_shop_ads_show_valid_pv_without_pseudo,0))                  AS l199d_g_pos_0_shop_ads_show_valid_pv_without_pseudo
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_shop_ads_show_valid_pv,0))                            AS l199d_g_pos_0_to_3_shop_ads_show_valid_pv
        ,sum(if(p_date BETWEEN '${date-199}' AND '${date-1}', g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo,0))             AS l199d_g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo

        ,SUM(search_uv)                                                                                                        AS l200d_search_uv
        ,SUM(after_feed_search_cnt)                                                                                            AS l200d_after_feed_search_cnt
        ,SUM(recom_search_cnt)                                                                                                 AS l200d_recom_search_cnt
        ,SUM(keyword_search_cnt)                                                                                               AS l200d_keyword_search_cnt
        ,SUM(comment_related_search_cnt)                                                                                       AS l200d_comment_related_search_cnt
        ,SUM(comment_highlighted_search_cnt)                                                                                   AS l200d_comment_highlighted_search_cnt
        ,SUM(feedbar_search_cnt)                                                                                               AS l200d_feedbar_search_cnt
        ,SUM(rs_search_cnt)                                                                                                    AS l200d_rs_search_cnt
        ,SUM(cs_search_cnt)                                                                                                    AS l200d_cs_search_cnt
        ,SUM(sug_search_cnt)                                                                                                   AS l200d_sug_search_cnt
        ,SUM(normal_and_sug_search_cnt)                                                                                        AS l200d_normal_and_sug_search_cnt
        ,SUM(realizable_search_cnt)                                                                                            AS l200d_realizable_search_cnt
        ,SUM(search_content_search_cnt)                                                                                        AS l200d_search_content_search_cnt
        ,SUM(total_play_cnt)                                                                                                   AS l200d_total_play_cnt
        ,SUM(total_duration)                                                                                                   AS l200d_total_duration
        ,SUM(distinct_video_played_cnt)                                                                                        AS l200d_distinct_video_played_cnt
        ,SUM(enter_personal_detail_cnt)                                                                                        AS l200d_enter_personal_detail_cnt
        ,SUM(enter_music_detail_cnt)                                                                                           AS l200d_enter_music_detail_cnt
        ,SUM(enter_tag_detail_cnt)                                                                                             AS l200d_enter_tag_detail_cnt
        ,SUM(enter_product_detail_cnt)                                                                                         AS l200d_enter_product_detail_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', search_uv, 0))                                                   AS l199d_search_uv
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', after_feed_search_cnt, 0))                                       AS l199d_after_feed_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', recom_search_cnt, 0))                                            AS l199d_recom_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', keyword_search_cnt, 0))                                          AS l199d_keyword_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', comment_related_search_cnt, 0))                                  AS l199d_comment_related_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', comment_highlighted_search_cnt, 0))                              AS l199d_comment_highlighted_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', feedbar_search_cnt, 0))                                          AS l199d_feedbar_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', rs_search_cnt, 0))                                               AS l199d_rs_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', cs_search_cnt, 0))                                               AS l199d_cs_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', sug_search_cnt, 0))                                              AS l199d_sug_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', normal_and_sug_search_cnt, 0))                                   AS l199d_normal_and_sug_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', realizable_search_cnt, 0))                                       AS l199d_realizable_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', search_content_search_cnt, 0))                                   AS l199d_search_content_search_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', total_play_cnt, 0))                                              AS l199d_total_play_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', total_duration, 0))                                              AS l199d_total_duration
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', distinct_video_played_cnt, 0))                                   AS l199d_distinct_video_played_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', enter_personal_detail_cnt, 0))                                   AS l199d_enter_personal_detail_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', enter_music_detail_cnt, 0))                                      AS l199d_enter_music_detail_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', enter_tag_detail_cnt, 0))                                        AS l199d_enter_tag_detail_cnt
        ,SUM(IF(p_date BETWEEN '${date-199}' AND '${date-1}', enter_product_detail_cnt, 0))                                    AS l199d_enter_product_detail_cnt
FROM    ad_dwi.dwi_search_traffic_query_stats_di_utc0 query_stats
WHERE   p_date BETWEEN '${date-199}' AND '${date}'
GROUP BY
        query
        ,search_tab
        ,is_active_search
        ,country_code
        ,app_code
