-- ********************************************************************
-- Author: xiangfeng.2025
-- CreateTime: 2025-01-23 08:03:11
-- Description:
-- Update: Task Update Description
-- ********************************************************************

INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
--内流部分
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,sum(search_result_show_cnt)                                                                        AS search_result_show_cnt
        ,sum(ecom_content_show_cnt)                                                                         AS ecom_content_show_cnt
        ,count(if(ecom_content_show_cnt > 0, ecom.search_id, NULL))                                         AS ecom_content_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND dim_session.is_local_service_poi_strong_intent = 1, ecom.search_id, NULL)) AS is_local_service_poi_strong_intent_ecom_content_show_pv
        ,sum(normal_loose_gmv)                                                                              AS normal_loose_gmv
        ,sum(normal_loose_live_gmv)                                                                         AS normal_loose_live_gmv
        ,sum(normal_loose_video_gmv)                                                                        AS normal_loose_video_gmv
        ,sum(normal_loose_goods_gmv)                                                                        AS normal_loose_goods_gmv
        ,count(DISTINCT device_id)                                                                          AS detection_uv
        ,sum(normal_loose_order_line_cnt)                                                                   AS normal_loose_order_line_cnt
        ,sum(normal_loose_sku_order_cnt)                                                                    AS normal_loose_sku_order_cnt
        ,sum(normal_loose_live_sku_order_cnt)                                                               AS normal_loose_live_sku_order_cnt
        ,sum(normal_loose_video_sku_order_cnt)                                                              AS normal_loose_video_sku_order_cnt
        ,sum(normal_loose_goods_sku_order_cnt)                                                              AS normal_loose_goods_sku_order_cnt
        ,sum(shop_card_ecom_content_show_cnt)                                                               AS shop_card_ecom_content_show_cnt
        ,sum(shop_card_normal_loose_gmv)                                                                    AS shop_card_normal_loose_gmv
        ,sum(shop_card_normal_loose_order_line_cnt)                                                         AS shop_card_normal_loose_order_line_cnt
        ,sum(shop_card_normal_loose_sku_order_cnt)                                                          AS shop_card_normal_loose_sku_order_cnt
        ,sum(shop_card_normal_loose_live_sku_order_cnt)                                                     AS shop_card_normal_loose_live_sku_order_cnt
        ,sum(shop_card_normal_loose_video_sku_order_cnt)                                                    AS shop_card_normal_loose_video_sku_order_cnt
        ,sum(shop_card_normal_loose_goods_sku_order_cnt)                                                    AS shop_card_normal_loose_goods_sku_order_cnt
        ,sum(shop_card_normal_loose_live_gmv)                                                               AS shop_card_normal_loose_live_gmv
        ,sum(shop_card_normal_loose_video_gmv)                                                              AS shop_card_normal_loose_video_gmv
        ,sum(shop_card_normal_loose_goods_gmv)                                                              AS shop_card_normal_loose_goods_gmv
        ,count(if(shop_card_ecom_content_show_cnt > 0, ecom.search_id, NULL))                               AS shop_card_ecom_content_pv
        ,sum(sub_ecom_content_show_cnt)                                                                     AS sub_ecom_content_show_cnt
        ,sum(pos_0_to_5_ecom_content_show_cnt)                                                              AS pos_0_to_5_ecom_content_show_cnt
        --is_authority_traffic是session粒度的，可能会多统计ecom_content_show_cnt，所以不加该字段了。PV不受影响
        -- ,sum(if(is_authority_traffic=1,ecom_content_show_cnt,0))                          as authority_ecom_content_show_cnt
        ,count(if(ecom_content_show_cnt > 0 AND is_authority_traffic = 1, ecom.search_id, NULL))            AS authority_ecom_content_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 0, ecom.search_id, NULL))               AS authority_doc_0_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 1, ecom.search_id, NULL))               AS authority_doc_1_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 2, ecom.search_id, NULL))               AS authority_doc_2_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 3, ecom.search_id, NULL))               AS authority_doc_3_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 4, ecom.search_id, NULL))               AS authority_doc_4_show_pv
        ,sum(if(is_authority_traffic = 1, pos_0_to_3_ecom_content_show_cnt, 0))                             AS pos_0_to_3_authority_ecom_content_show_cnt
        ,count(if(pos_0_to_3_ecom_content_show_cnt > 0 AND is_authority_traffic = 1, ecom.search_id, NULL)) AS pos_0_to_3_authority_ecom_content_show_pv
        ,app_id
        ,sum(goods_card_ecom_content_show_cnt)                                                              AS goods_card_ecom_content_show_cnt
        ,sum(goods_card_normal_loose_gmv)                                                                   AS goods_card_normal_loose_gmv
        ,sum(goods_card_normal_loose_order_line_cnt)                                                        AS goods_card_normal_loose_order_line_cnt
        ,sum(goods_card_normal_loose_sku_order_cnt)                                                         AS goods_card_normal_loose_sku_order_cnt
        ,count(if(goods_card_ecom_content_show_cnt > 0, ecom.search_id, NULL))                              AS goods_card_ecom_content_pv
        ,sum(video_ecom_content_show_cnt)                                                                   AS video_ecom_content_show_cnt
        ,sum(video_normal_loose_gmv)                                                                        AS video_normal_loose_gmv
        ,sum(video_normal_loose_order_line_cnt)                                                             AS video_normal_loose_order_line_cnt
        ,sum(video_normal_loose_sku_order_cnt)                                                              AS video_normal_loose_sku_order_cnt
        ,sum(live_ecom_content_show_cnt)                                                                    AS live_ecom_content_show_cnt
        ,sum(live_normal_loose_gmv)                                                                         AS live_normal_loose_gmv
        ,sum(live_normal_loose_order_line_cnt)                                                              AS live_normal_loose_order_line_cnt
        ,sum(live_normal_loose_sku_order_cnt)                                                               AS live_normal_loose_sku_order_cnt
        ,sum(if(ad_search.shop_ads_show_count>0,ecom_content_show_cnt,0))                                   as has_ad_show_pv_ecom_content_show
        ,sum(if(ad_search.shop_ads_show_count>0,pos_0_to_5_ecom_content_show_cnt,0))                        as has_ad_show_pv_pos_0_to_5_ecom_content_show_cnt
        ,sum(is_tianchi_shop_card_ecom_content_show_cnt)                                                    AS is_tianchi_shop_card_ecom_content_show_cnt
        ,count(if(is_tianchi_shop_card_ecom_content_show_cnt>0,ecom.search_id,null))                        AS is_tianchi_shop_card_ecom_content_show_pv
        ,is_standalone_toko
FROM    (
            SELECT   search_id
                    ,'inner_flow_video'                              AS search_tab
                    ,max(device_id)                                  AS device_id
                    ,max(new_source)                                 AS search_new_source
                    ,max(country_code)                               AS country_code
                    ,max(app_id)                                     AS app_id
                    ,sum(search_result_show_cnt)                     AS search_result_show_cnt
                    ,sum(ecom_content_show_cnt)                      AS ecom_content_show_cnt
                    ,sum(normal_loose_gmv)                           AS normal_loose_gmv
                    ,sum(normal_loose_live_gmv)                      AS normal_loose_live_gmv
                    ,sum(normal_loose_video_gmv)                     AS normal_loose_video_gmv
                    ,sum(normal_loose_goods_gmv)                     AS normal_loose_goods_gmv
                    ,sum(normal_loose_order_line_cnt)                AS normal_loose_order_line_cnt
                    ,sum(normal_loose_sku_order_cnt)                 AS normal_loose_sku_order_cnt
                    ,sum(normal_loose_live_sku_order_cnt)            AS normal_loose_live_sku_order_cnt
                    ,sum(normal_loose_video_sku_order_cnt)           AS normal_loose_video_sku_order_cnt
                    ,sum(normal_loose_goods_sku_order_cnt)           AS normal_loose_goods_sku_order_cnt
                    ,sum(shop_card_ecom_content_show_cnt)            AS shop_card_ecom_content_show_cnt
                    ,sum(shop_card_normal_loose_gmv)                 AS shop_card_normal_loose_gmv
                    ,sum(shop_card_normal_loose_order_line_cnt)      AS shop_card_normal_loose_order_line_cnt
                    ,sum(shop_card_normal_loose_sku_order_cnt)       AS shop_card_normal_loose_sku_order_cnt
                    ,sum(shop_card_normal_loose_live_sku_order_cnt)  AS shop_card_normal_loose_live_sku_order_cnt
                    ,sum(shop_card_normal_loose_video_sku_order_cnt) AS shop_card_normal_loose_video_sku_order_cnt
                    ,sum(shop_card_normal_loose_goods_sku_order_cnt) AS shop_card_normal_loose_goods_sku_order_cnt
                    ,sum(shop_card_normal_loose_live_gmv)            AS shop_card_normal_loose_live_gmv
                    ,sum(shop_card_normal_loose_video_gmv)           AS shop_card_normal_loose_video_gmv
                    ,sum(shop_card_normal_loose_goods_gmv)           AS shop_card_normal_loose_goods_gmv
                    ,sum(sub_ecom_content_show_cnt)                  AS sub_ecom_content_show_cnt
                    ,sum(pos_0_to_5_ecom_content_show_cnt)           AS pos_0_to_5_ecom_content_show_cnt
                    ,sum(pos_0_to_3_ecom_content_show_cnt)           AS pos_0_to_3_ecom_content_show_cnt
                    ,sum(goods_card_ecom_content_show_cnt)           AS goods_card_ecom_content_show_cnt
                    ,sum(goods_card_normal_loose_gmv)                AS goods_card_normal_loose_gmv
                    ,sum(goods_card_normal_loose_order_line_cnt)     AS goods_card_normal_loose_order_line_cnt
                    ,sum(goods_card_normal_loose_sku_order_cnt)      AS goods_card_normal_loose_sku_order_cnt
                    ,sum(video_ecom_content_show_cnt)                AS video_ecom_content_show_cnt
                    ,sum(video_normal_loose_gmv)                     AS video_normal_loose_gmv
                    ,sum(video_normal_loose_order_line_cnt)          AS video_normal_loose_order_line_cnt
                    ,sum(video_normal_loose_sku_order_cnt)           AS video_normal_loose_sku_order_cnt
                    ,sum(live_ecom_content_show_cnt)                 AS live_ecom_content_show_cnt
                    ,sum(live_normal_loose_gmv)                      AS live_normal_loose_gmv
                    ,sum(live_normal_loose_order_line_cnt)           AS live_normal_loose_order_line_cnt
                    ,sum(live_normal_loose_sku_order_cnt)            AS live_normal_loose_sku_order_cnt
                    ,sum(is_tianchi_shop_card_ecom_content_show_cnt) AS is_tianchi_shop_card_ecom_content_show_cnt
                    ,max(is_standalone_toko)                         as is_standalone_toko
            FROM    ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0
            WHERE   p_date = '${date}'
            AND     (inner_search_id <> '' AND inner_search_id IS NOT NULL)
            GROUP BY
                    search_id
        ) ecom
LEFT JOIN
        (
            SELECT   search_id
                    ,authority_doc_cnt
                    ,if(authority_doc_cnt IN ('0', '1', '2', '3', '4'), 1, 0) AS is_authority_traffic
                    ,is_local_service_poi_strong_intent
            FROM    ad_dim.dim_search_session_info_di_utc0
            WHERE   p_date = '${date}'
        ) dim_session
ON      ecom.search_id = dim_session.search_id
--电商Search id关联广告的Search id，判断该Search id是否有广告show。
LEFT JOIN
        (
            select  search_id,
                    sum(shop_ads_show_count)as shop_ads_show_count,
                    sum(shop_ads_show_count-pseudo_ads_show_count)as shop_ads_show_count_without_pseudo
            FROM    ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0
            WHERE   p_date = '${date}' and search_tab = 'inner_flow_video'
            GROUP BY
                    search_id
        ) ad_search
ON      ecom.search_id = ad_search.search_id
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,app_id
        ,is_standalone_toko
HAVING  if('{{zone}}' = 'row', 1001, detection_uv) > 1000
UNION ALL
--外流部分
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,sum(search_result_show_cnt)                                                                        AS search_result_show_cnt
        ,sum(ecom_content_show_cnt)                                                                         AS ecom_content_show_cnt
        ,count(if(ecom_content_show_cnt > 0, ecom.search_id, NULL))                                         AS ecom_content_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND dim_session.is_local_service_poi_strong_intent = 1, ecom.search_id, NULL)) AS is_local_service_poi_strong_intent_ecom_content_show_pv
        ,sum(normal_loose_gmv)                                                                              AS normal_loose_gmv
        ,sum(normal_loose_live_gmv)                                                                         AS normal_loose_live_gmv
        ,sum(normal_loose_video_gmv)                                                                        AS normal_loose_video_gmv
        ,sum(normal_loose_goods_gmv)                                                                        AS normal_loose_goods_gmv
        ,count(DISTINCT device_id)                                                                          AS detection_uv
        ,sum(normal_loose_order_line_cnt)                                                                   AS normal_loose_order_line_cnt
        ,sum(normal_loose_sku_order_cnt)                                                                    AS normal_loose_sku_order_cnt
        ,sum(normal_loose_live_sku_order_cnt)                                                               AS normal_loose_live_sku_order_cnt
        ,sum(normal_loose_video_sku_order_cnt)                                                              AS normal_loose_video_sku_order_cnt
        ,sum(normal_loose_goods_sku_order_cnt)                                                              AS normal_loose_goods_sku_order_cnt
        ,sum(shop_card_ecom_content_show_cnt)                                                               AS shop_card_ecom_content_show_cnt
        ,sum(shop_card_normal_loose_gmv)                                                                    AS shop_card_normal_loose_gmv
        ,sum(shop_card_normal_loose_order_line_cnt)                                                         AS shop_card_normal_loose_order_line_cnt
        ,sum(shop_card_normal_loose_sku_order_cnt)                                                          AS shop_card_normal_loose_sku_order_cnt
        ,sum(shop_card_normal_loose_live_sku_order_cnt)                                                     AS shop_card_normal_loose_live_sku_order_cnt
        ,sum(shop_card_normal_loose_video_sku_order_cnt)                                                    AS shop_card_normal_loose_video_sku_order_cnt
        ,sum(shop_card_normal_loose_goods_sku_order_cnt)                                                    AS shop_card_normal_loose_goods_sku_order_cnt
        ,sum(shop_card_normal_loose_live_gmv)                                                               AS shop_card_normal_loose_live_gmv
        ,sum(shop_card_normal_loose_video_gmv)                                                              AS shop_card_normal_loose_video_gmv
        ,sum(shop_card_normal_loose_goods_gmv)                                                              AS shop_card_normal_loose_goods_gmv
        ,count(if(shop_card_ecom_content_show_cnt > 0, ecom.search_id, NULL))                               AS shop_card_ecom_content_pv
        ,sum(sub_ecom_content_show_cnt)                                                                     AS sub_ecom_content_show_cnt
        ,sum(pos_0_to_5_ecom_content_show_cnt)                                                              AS pos_0_to_5_ecom_content_show_cnt
        ,count(if(ecom_content_show_cnt > 0 AND is_authority_traffic = 1, ecom.search_id, NULL))            AS authority_ecom_content_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 0, ecom.search_id, NULL))               AS authority_doc_0_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 1, ecom.search_id, NULL))               AS authority_doc_1_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 2, ecom.search_id, NULL))               AS authority_doc_2_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 3, ecom.search_id, NULL))               AS authority_doc_3_show_pv
        ,count(if(ecom_content_show_cnt > 0 AND authority_doc_cnt = 4, ecom.search_id, NULL))               AS authority_doc_4_show_pv
        ,sum(if(is_authority_traffic = 1, pos_0_to_3_ecom_content_show_cnt, 0))                             AS pos_0_to_3_authority_ecom_content_show_cnt
        ,count(if(pos_0_to_3_ecom_content_show_cnt > 0 AND is_authority_traffic = 1, ecom.search_id, NULL)) AS pos_0_to_3_authority_ecom_content_show_pv
        ,app_id
        ,sum(goods_card_ecom_content_show_cnt)                                                              AS goods_card_ecom_content_show_cnt
        ,sum(goods_card_normal_loose_gmv)                                                                   AS goods_card_normal_loose_gmv
        ,sum(goods_card_normal_loose_order_line_cnt)                                                        AS goods_card_normal_loose_order_line_cnt
        ,sum(goods_card_normal_loose_sku_order_cnt)                                                         AS goods_card_normal_loose_sku_order_cnt
        ,count(if(goods_card_ecom_content_show_cnt > 0, ecom.search_id, NULL))                              AS goods_card_ecom_content_pv
        ,sum(video_ecom_content_show_cnt)                                                                   AS video_ecom_content_show_cnt
        ,sum(video_normal_loose_gmv)                                                                        AS video_normal_loose_gmv
        ,sum(video_normal_loose_order_line_cnt)                                                             AS video_normal_loose_order_line_cnt
        ,sum(video_normal_loose_sku_order_cnt)                                                              AS video_normal_loose_sku_order_cnt
        ,sum(live_ecom_content_show_cnt)                                                                    AS live_ecom_content_show_cnt
        ,sum(live_normal_loose_gmv)                                                                         AS live_normal_loose_gmv
        ,sum(live_normal_loose_order_line_cnt)                                                              AS live_normal_loose_order_line_cnt
        ,sum(live_normal_loose_sku_order_cnt)                                                               AS live_normal_loose_sku_order_cnt
        ,sum(if(ad_search.shop_ads_show_count>0,ecom_content_show_cnt,0))                                   as has_ad_show_pv_ecom_content_show
        ,sum(if(ad_search.shop_ads_show_count>0,pos_0_to_5_ecom_content_show_cnt,0))                        as has_ad_show_pv_pos_0_to_5_ecom_content_show_cnt
        ,sum(is_tianchi_shop_card_ecom_content_show_cnt)                                                    AS is_tianchi_shop_card_ecom_content_show_cnt
        ,count(if(is_tianchi_shop_card_ecom_content_show_cnt>0,ecom.search_id,null))                        AS is_tianchi_shop_card_ecom_content_show_pv
        ,is_standalone_toko
FROM    (
            SELECT   search_id
                    ,max(search_tab)                                 AS search_tab
                    ,max(device_id)                                  AS device_id
                    ,max(new_source)                                 AS search_new_source
                    ,max(country_code)                               AS country_code
                    ,max(app_id)                                     AS app_id
                    ,sum(search_result_show_cnt)                     AS search_result_show_cnt
                    ,sum(ecom_content_show_cnt)                      AS ecom_content_show_cnt
                    ,sum(normal_loose_gmv)                           AS normal_loose_gmv
                    ,sum(normal_loose_live_gmv)                      AS normal_loose_live_gmv
                    ,sum(normal_loose_video_gmv)                     AS normal_loose_video_gmv
                    ,sum(normal_loose_goods_gmv)                     AS normal_loose_goods_gmv
                    ,sum(normal_loose_order_line_cnt)                AS normal_loose_order_line_cnt
                    ,sum(normal_loose_sku_order_cnt)                 AS normal_loose_sku_order_cnt
                    ,sum(normal_loose_live_sku_order_cnt)            AS normal_loose_live_sku_order_cnt
                    ,sum(normal_loose_video_sku_order_cnt)           AS normal_loose_video_sku_order_cnt
                    ,sum(normal_loose_goods_sku_order_cnt)           AS normal_loose_goods_sku_order_cnt
                    ,sum(shop_card_ecom_content_show_cnt)            AS shop_card_ecom_content_show_cnt
                    ,sum(shop_card_normal_loose_gmv)                 AS shop_card_normal_loose_gmv
                    ,sum(shop_card_normal_loose_order_line_cnt)      AS shop_card_normal_loose_order_line_cnt
                    ,sum(shop_card_normal_loose_sku_order_cnt)       AS shop_card_normal_loose_sku_order_cnt
                    ,sum(shop_card_normal_loose_live_sku_order_cnt)  AS shop_card_normal_loose_live_sku_order_cnt
                    ,sum(shop_card_normal_loose_video_sku_order_cnt) AS shop_card_normal_loose_video_sku_order_cnt
                    ,sum(shop_card_normal_loose_goods_sku_order_cnt) AS shop_card_normal_loose_goods_sku_order_cnt
                    ,sum(shop_card_normal_loose_live_gmv)            AS shop_card_normal_loose_live_gmv
                    ,sum(shop_card_normal_loose_video_gmv)           AS shop_card_normal_loose_video_gmv
                    ,sum(shop_card_normal_loose_goods_gmv)           AS shop_card_normal_loose_goods_gmv
                    ,sum(sub_ecom_content_show_cnt)                  AS sub_ecom_content_show_cnt
                    ,sum(pos_0_to_5_ecom_content_show_cnt)           AS pos_0_to_5_ecom_content_show_cnt
                    ,sum(pos_0_to_3_ecom_content_show_cnt)           AS pos_0_to_3_ecom_content_show_cnt
                    ,sum(goods_card_ecom_content_show_cnt)           AS goods_card_ecom_content_show_cnt
                    ,sum(goods_card_normal_loose_gmv)                AS goods_card_normal_loose_gmv
                    ,sum(goods_card_normal_loose_order_line_cnt)     AS goods_card_normal_loose_order_line_cnt
                    ,sum(goods_card_normal_loose_sku_order_cnt)      AS goods_card_normal_loose_sku_order_cnt
                    ,sum(video_ecom_content_show_cnt)                AS video_ecom_content_show_cnt
                    ,sum(video_normal_loose_gmv)                     AS video_normal_loose_gmv
                    ,sum(video_normal_loose_order_line_cnt)          AS video_normal_loose_order_line_cnt
                    ,sum(video_normal_loose_sku_order_cnt)           AS video_normal_loose_sku_order_cnt
                    ,sum(live_ecom_content_show_cnt)                 AS live_ecom_content_show_cnt
                    ,sum(live_normal_loose_gmv)                      AS live_normal_loose_gmv
                    ,sum(live_normal_loose_order_line_cnt)           AS live_normal_loose_order_line_cnt
                    ,sum(live_normal_loose_sku_order_cnt)            AS live_normal_loose_sku_order_cnt
                    ,sum(is_tianchi_shop_card_ecom_content_show_cnt)                                                    AS is_tianchi_shop_card_ecom_content_show_cnt
                    ,max(is_standalone_toko) as is_standalone_toko
            FROM    ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0
            WHERE   p_date = '${date}'
            AND     (inner_search_id = '' OR inner_search_id IS NULL)
            GROUP BY
                    search_id
        ) ecom
LEFT JOIN
        (
            SELECT   search_id
                    ,authority_doc_cnt
                    ,if(authority_doc_cnt IN ('0', '1', '2', '3', '4'), 1, 0) AS is_authority_traffic
                    ,is_local_service_poi_strong_intent
            FROM    ad_dim.dim_search_session_info_di_utc0
            WHERE   p_date = '${date}'
        ) dim_session
ON      ecom.search_id = dim_session.search_id
--电商Search id关联广告的Search id，判断该Search id是否有广告show。
LEFT JOIN
        (
            select  search_id,
                    sum(shop_ads_show_count)as shop_ads_show_count,
                    sum(shop_ads_show_count-pseudo_ads_show_count)as shop_ads_show_count_without_pseudo
            FROM    ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0
            WHERE   p_date = '${date}' and search_tab <> 'inner_flow_video' and shop_ads_show_count>0
            GROUP BY
                    search_id
        ) ad_search
ON      ecom.search_id = ad_search.search_id
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,app_id
        ,is_standalone_toko
HAVING  if('{{zone}}' = 'row', 1001, detection_uv) > 1000
