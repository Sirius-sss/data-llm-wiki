-- source_task_id: 304619927
-- source_table: ad_dwa.dwa_search_traffic_adgap_di_utc0
-- source_region: sg
-- base_version: 20
-- derived_at: 2026-07-15
-- note: proposed SQL for is_ecom_intent + is_local_service_poi_strong_intent
-- ********************************************************************
-- Author: liuhaotian.leeyx
-- CreateTime: 2023-10-20 04:03:16
-- Description:
-- Update: Task Update Description
-- ********************************************************************
set spark.executor.cores=2;
set spark.sql.files.maxPartitionBytes=536870912;
set tqs.pbo.overwrite.enabled=false;
set spark.executor.memory=60g;
set spark.driver.memory=30g;
--动态executor申请
set spark.dynamicAllocation.minExecutors=10;
set spark.dynamicAllocation.maxExecutors=2000;
set spark.sql.adaptive.maxNumPostShufflePartitions=4000;

WITH main AS (
    SELECT   g_pos
            ,stats.search_id
            ,inner_search_id
            ,search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,at
            ,show_count
            ,send_count
            ,click_count
            ,convert_count
            ,skan_convert_count
            ,dollar_cost
            ,dimension_data
            ,stats.ad_id
            ,is_soft_ad
            ,detection_uv
            ,roi2_ad_type
            ,ecom_card_type
            ,external_type
            ,ecom_intent_cate
            ,nvl(dim_session.is_local_service_poi_strong_intent, 0) AS is_local_service_poi_strong_intent
    FROM    ad_dwd.dwd_overseas_search_stats_hourly stats
    -- 关联意图字段
    LEFT JOIN
            (
                SELECT   search_id
                        ,ecom_intent_cate
                        ,is_local_service_poi_strong_intent
                FROM    ad_dim.dim_search_session_info_di_utc0
                WHERE   p_date = '${date}'
            ) dim_session
    ON      stats.search_id = dim_session.search_id
    LEFT JOIN
            (
                SELECT   ad_id
                        ,detection_uv
                FROM    ad_dim.dim_overseas_ad
                WHERE   p_date = '${date}'
            -- AND     (case when '{{zone}}'='row' then 1001 else detection_uv end ) > 1000
            ) dim
    ON      stats.ad_id = dim.ad_id
    --ROW数据不需要关联维表
    AND     '{{zone}}' IN ('us', 'eu')
    WHERE   p_date = '${date}'
    AND     label = 'show'
    AND     (CASE WHEN '{{zone}}' IN ('us', 'eu') THEN dim.detection_uv ELSE 1001 END) > 1000
)
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_adgap_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
-- adgap part
-- all = roi1+roi2（total流量）
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        --对于横滑卡，gpos需要减1，因为横滑卡占两格，当前只有右边的会出广告
        ,if(search_format_type = 5, g_pos - 1, g_pos)                                                                AS g_pos
        ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap
        ,sum(show_count)                                                                                             AS show_count
        ,count(DISTINCT search_id)                                                                                   AS search_pv
        ,NULL                                                                                                        AS start_position
        ,sum(dollar_cost)                                                                                            AS dollar_cost
        ,min(detection_uv)                                                                                           AS detection_uv
        ,1                                                                                                           AS is_contain_pseudo
        ,'ALL'                                                                                                       AS tag
        ,NULL                                                                                                        AS product_card_start_position
        ,NULL                                                                                                        AS video_start_position
        ,NULL                                                                                                        AS live_start_position
        ,NULL                                                                                                        AS shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,NULL AS pv_min_gap
FROM    (
            SELECT   g_pos
                    ,search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,lag(g_pos, 1) OVER (PARTITION BY search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS before_ad_pos
                    ,show_count
                    ,dollar_cost
                    ,dimension_data['search_format_type']                                                         AS search_format_type
                    ,detection_uv
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    main
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,if(search_format_type = 5, g_pos - 1, g_pos)
        ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos)
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
UNION ALL
-- no_pseudo = roi1+roi2-pseudo（剔除Pseudo Ads）
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        --对于横滑卡，gpos需要减1，因为横滑卡占两格，当前只有右边的会出广告
        ,if(search_format_type = 5, g_pos - 1, g_pos)                                                                AS g_pos
        ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap
        ,sum(show_count)                                                                                             AS show_count
        ,count(DISTINCT search_id)                                                                                   AS search_pv
        ,NULL                                                                                                        AS start_position
        ,sum(dollar_cost)                                                                                            AS dollar_cost
        ,min(detection_uv)                                                                                           AS detection_uv
        ,0                                                                                                           AS is_contain_pseudo
        ,'Exclude Pseudo Ads'                                                                                        AS tag
        ,NULL                                                                                                        AS product_card_start_position
        ,NULL                                                                                                        AS video_start_position
        ,NULL                                                                                                        AS live_start_position
        ,NULL                                                                                                        AS shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,NULL AS pv_min_gap
FROM    (
            SELECT   g_pos
                    ,search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,lag(g_pos, 1) OVER (PARTITION BY search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS before_ad_pos
                    ,show_count
                    ,dollar_cost
                    ,dimension_data['search_format_type']                                                         AS search_format_type
                    ,detection_uv
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    main
            WHERE   (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,if(search_format_type = 5, g_pos - 1, g_pos)
        ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos)
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
UNION ALL
-- 剔除 软广
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        --对于横滑卡，gpos需要减1，因为横滑卡占两格，当前只有右边的会出广告
        ,if(search_format_type = 5, g_pos - 1, g_pos)                                                                AS g_pos
        ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap
        ,sum(show_count)                                                                                             AS show_count
        ,count(DISTINCT search_id)                                                                                   AS search_pv
        ,NULL                                                                                                        AS start_position
        ,sum(dollar_cost)                                                                                            AS dollar_cost
        ,min(detection_uv)                                                                                           AS detection_uv
        ,NULL                                                                                                        AS is_contain_pseudo
        ,'Exclude Soft Ads'                                                                                          AS tag
        ,NULL                                                                                                        AS product_card_start_position
        ,NULL                                                                                                        AS video_start_position
        ,NULL                                                                                                        AS live_start_position
        ,NULL                                                                                                        AS shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,NULL AS pv_min_gap
FROM    (
            SELECT   g_pos
                    ,search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,lag(g_pos, 1) OVER (PARTITION BY search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS before_ad_pos
                    ,show_count
                    ,dollar_cost
                    ,dimension_data['search_format_type']                                                         AS search_format_type
                    ,detection_uv
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    main
            WHERE   is_soft_ad = 0
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,if(search_format_type = 5, g_pos - 1, g_pos)
        ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos)
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
UNION ALL
-- 剔除Pseudo Ads 并且 剔除 软广
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        --对于横滑卡，gpos需要减1，因为横滑卡占两格，当前只有右边的会出广告
        ,if(search_format_type = 5, g_pos - 1, g_pos)                                                                AS g_pos
        ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap
        ,sum(show_count)                                                                                             AS show_count
        ,count(DISTINCT search_id)                                                                                   AS search_pv
        ,NULL                                                                                                        AS start_position
        ,sum(dollar_cost)                                                                                            AS dollar_cost
        ,min(detection_uv)                                                                                           AS detection_uv
        ,NULL                                                                                                        AS is_contain_pseudo
        ,'Exclude Pseudo&Soft Ads'                                                                                   AS tag
        ,NULL                                                                                                        AS product_card_start_position
        ,NULL                                                                                                        AS video_start_position
        ,NULL                                                                                                        AS live_start_position
        ,NULL                                                                                                        AS shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,NULL AS pv_min_gap
FROM    (
            SELECT   g_pos
                    ,search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,lag(g_pos, 1) OVER (PARTITION BY search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS before_ad_pos
                    ,show_count
                    ,dollar_cost
                    ,dimension_data['search_format_type']                                                         AS search_format_type
                    ,detection_uv
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    main
            WHERE   (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
            AND     is_soft_ad = 0
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,if(search_format_type = 5, g_pos - 1, g_pos)
        ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos)
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
UNION ALL
--start_position part
-- all = roi1+roi2（total流量）
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,NULL                      AS g_pos
        ,NULL                      AS adgap
        ,sum(show_count)           AS show_count
        ,count(DISTINCT search_id) AS search_pv
        ,start_position
        ,sum(dollar_cost)          AS dollar_cost
        ,min(detection_uv)         AS detection_uv
        ,1                         AS is_contain_pseudo
        ,'ALL'                     AS tag
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,NULL AS pv_min_gap
FROM    (
            SELECT   search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,sum(show_count)                                                                                    AS show_count
                    ,sum(dollar_cost)                                                                                   AS dollar_cost
                    ,min(g_pos)                                                                                         AS start_position
                    ,min(detection_uv)                                                                                  AS detection_uv
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Product Card', g_pos, NULL)) AS product_card_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Video', g_pos, NULL))        AS video_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Live', g_pos, NULL))         AS live_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Shop Card', g_pos, NULL))    AS shop_card_start_position
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    main
            GROUP BY
                    search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,start_position
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
UNION ALL
-- no_pseudo = roi1+roi2-pseudo（剔除Pseudo Ads）
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,NULL                      AS g_pos
        ,NULL                      AS adgap
        ,sum(show_count)           AS show_count
        ,count(DISTINCT search_id) AS search_pv
        ,start_position
        ,sum(dollar_cost)          AS dollar_cost
        ,min(detection_uv)         AS detection_uv
        ,NULL                      AS is_contain_pseudo
        ,'Exclude Pseudo Ads'      AS tag
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,NULL AS pv_min_gap
FROM    (
            SELECT   search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,sum(show_count)                                                                                    AS show_count
                    ,sum(dollar_cost)                                                                                   AS dollar_cost
                    ,min(g_pos)                                                                                         AS start_position
                    ,min(detection_uv)                                                                                  AS detection_uv
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Product Card', g_pos, NULL)) AS product_card_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Video', g_pos, NULL))        AS video_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Live', g_pos, NULL))         AS live_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Shop Card', g_pos, NULL))    AS shop_card_start_position
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    main
            WHERE   (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
            GROUP BY
                    search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,start_position
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
UNION ALL
-- 剔除软广
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,NULL                      AS g_pos
        ,NULL                      AS adgap
        ,sum(show_count)           AS show_count
        ,count(DISTINCT search_id) AS search_pv
        ,start_position
        ,sum(dollar_cost)          AS dollar_cost
        ,min(detection_uv)         AS detection_uv
        ,NULL                      AS is_contain_pseudo
        ,'Exclude Soft Ads'        AS tag
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,NULL AS pv_min_gap
FROM    (
            SELECT   search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,sum(show_count)                                                                                    AS show_count
                    ,sum(dollar_cost)                                                                                   AS dollar_cost
                    ,min(g_pos)                                                                                         AS start_position
                    ,min(detection_uv)                                                                                  AS detection_uv
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Product Card', g_pos, NULL)) AS product_card_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Video', g_pos, NULL))        AS video_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Live', g_pos, NULL))         AS live_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Shop Card', g_pos, NULL))    AS shop_card_start_position
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    main
            WHERE   is_soft_ad = 0
            GROUP BY
                    search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,start_position
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
UNION ALL
-- 剔除Pseudo Ads 并且 剔除软广
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,NULL                      AS g_pos
        ,NULL                      AS adgap
        ,sum(show_count)           AS show_count
        ,count(DISTINCT search_id) AS search_pv
        ,start_position
        ,sum(dollar_cost)          AS dollar_cost
        ,min(detection_uv)         AS detection_uv
        ,NULL                      AS is_contain_pseudo
        ,'Exclude Pseudo&Soft Ads' AS tag
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,NULL AS pv_min_gap
FROM    (
            SELECT   search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,sum(show_count)                                                                                    AS show_count
                    ,sum(dollar_cost)                                                                                   AS dollar_cost
                    ,min(g_pos)                                                                                         AS start_position
                    ,min(detection_uv)                                                                                  AS detection_uv
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Product Card', g_pos, NULL)) AS product_card_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Video', g_pos, NULL))        AS video_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Live', g_pos, NULL))         AS live_start_position
                    ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Shop Card', g_pos, NULL))    AS shop_card_start_position
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    main
            WHERE   (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
            AND     is_soft_ad = 0
            GROUP BY
                    search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,start_position
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
UNION ALL
-- pv_min_gap part
-- 当前 source 只覆盖有广告 show 的 PV，`无广` bucket 需要更宽的 PV source，本版本不产出
-- all = roi1+roi2（total流量）
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,NULL                      AS g_pos
        ,NULL                      AS adgap
        ,sum(show_count)           AS show_count
        ,count(DISTINCT search_id) AS search_pv
        ,NULL                      AS start_position
        ,sum(dollar_cost)          AS dollar_cost
        ,min(detection_uv)         AS detection_uv
        ,1                         AS is_contain_pseudo
        ,'ALL'                     AS tag
        ,NULL                      AS product_card_start_position
        ,NULL                      AS video_start_position
        ,NULL                      AS live_start_position
        ,NULL                      AS shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,case when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
              else cast(pv_min_gap_value as string)
         end                       AS pv_min_gap
FROM    (
            SELECT   search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,sum(show_count)          AS show_count
                    ,sum(dollar_cost)         AS dollar_cost
                    ,min(detection_uv)        AS detection_uv
                    ,count(1)                 AS ad_cnt
                    ,min(ad_gap_value)        AS pv_min_gap_value
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    (
                        SELECT   search_id
                                ,search_tab
                                ,search_new_source
                                ,country_code
                                ,rit
                                ,show_count
                                ,dollar_cost
                                ,detection_uv
                                ,ecom_intent_cate
                                ,is_local_service_poi_strong_intent
                                ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap_value
                        FROM    (
                                    SELECT   g_pos
                                            ,search_id
                                            ,search_tab
                                            ,search_new_source
                                            ,country_code
                                            ,rit
                                            ,lag(g_pos, 1) OVER (PARTITION BY search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS before_ad_pos
                                            ,show_count
                                            ,dollar_cost
                                            ,dimension_data['search_format_type'] AS search_format_type
                                            ,detection_uv
                                            ,ecom_intent_cate
                                            ,is_local_service_poi_strong_intent
                                    FROM    main
                                )
                    )
            GROUP BY
                    search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
        ,case when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
              else cast(pv_min_gap_value as string)
         end
UNION ALL
-- no_pseudo = roi1+roi2-pseudo（剔除Pseudo Ads）
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,NULL                      AS g_pos
        ,NULL                      AS adgap
        ,sum(show_count)           AS show_count
        ,count(DISTINCT search_id) AS search_pv
        ,NULL                      AS start_position
        ,sum(dollar_cost)          AS dollar_cost
        ,min(detection_uv)         AS detection_uv
        ,0                         AS is_contain_pseudo
        ,'Exclude Pseudo Ads'      AS tag
        ,NULL                      AS product_card_start_position
        ,NULL                      AS video_start_position
        ,NULL                      AS live_start_position
        ,NULL                      AS shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,case when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
              else cast(pv_min_gap_value as string)
         end                       AS pv_min_gap
FROM    (
            SELECT   search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,sum(show_count)          AS show_count
                    ,sum(dollar_cost)         AS dollar_cost
                    ,min(detection_uv)        AS detection_uv
                    ,count(1)                 AS ad_cnt
                    ,min(ad_gap_value)        AS pv_min_gap_value
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    (
                        SELECT   search_id
                                ,search_tab
                                ,search_new_source
                                ,country_code
                                ,rit
                                ,show_count
                                ,dollar_cost
                                ,detection_uv
                                ,ecom_intent_cate
                                ,is_local_service_poi_strong_intent
                                ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap_value
                        FROM    (
                                    SELECT   g_pos
                                            ,search_id
                                            ,search_tab
                                            ,search_new_source
                                            ,country_code
                                            ,rit
                                            ,lag(g_pos, 1) OVER (PARTITION BY search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS before_ad_pos
                                            ,show_count
                                            ,dollar_cost
                                            ,dimension_data['search_format_type'] AS search_format_type
                                            ,detection_uv
                                            ,ecom_intent_cate
                                            ,is_local_service_poi_strong_intent
                                    FROM    main
                                    WHERE   (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
                                )
                    )
            GROUP BY
                    search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
        ,case when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
              else cast(pv_min_gap_value as string)
         end
UNION ALL
-- 剔除软广
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,NULL                      AS g_pos
        ,NULL                      AS adgap
        ,sum(show_count)           AS show_count
        ,count(DISTINCT search_id) AS search_pv
        ,NULL                      AS start_position
        ,sum(dollar_cost)          AS dollar_cost
        ,min(detection_uv)         AS detection_uv
        ,NULL                      AS is_contain_pseudo
        ,'Exclude Soft Ads'        AS tag
        ,NULL                      AS product_card_start_position
        ,NULL                      AS video_start_position
        ,NULL                      AS live_start_position
        ,NULL                      AS shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,case when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
              else cast(pv_min_gap_value as string)
         end                       AS pv_min_gap
FROM    (
            SELECT   search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,sum(show_count)          AS show_count
                    ,sum(dollar_cost)         AS dollar_cost
                    ,min(detection_uv)        AS detection_uv
                    ,count(1)                 AS ad_cnt
                    ,min(ad_gap_value)        AS pv_min_gap_value
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    (
                        SELECT   search_id
                                ,search_tab
                                ,search_new_source
                                ,country_code
                                ,rit
                                ,show_count
                                ,dollar_cost
                                ,detection_uv
                                ,ecom_intent_cate
                                ,is_local_service_poi_strong_intent
                                ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap_value
                        FROM    (
                                    SELECT   g_pos
                                            ,search_id
                                            ,search_tab
                                            ,search_new_source
                                            ,country_code
                                            ,rit
                                            ,lag(g_pos, 1) OVER (PARTITION BY search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS before_ad_pos
                                            ,show_count
                                            ,dollar_cost
                                            ,dimension_data['search_format_type'] AS search_format_type
                                            ,detection_uv
                                            ,ecom_intent_cate
                                            ,is_local_service_poi_strong_intent
                                    FROM    main
                                    WHERE   is_soft_ad = 0
                                )
                    )
            GROUP BY
                    search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
        ,case when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
              else cast(pv_min_gap_value as string)
         end
UNION ALL
-- 剔除Pseudo Ads 并且 剔除软广
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,NULL                      AS g_pos
        ,NULL                      AS adgap
        ,sum(show_count)           AS show_count
        ,count(DISTINCT search_id) AS search_pv
        ,NULL                      AS start_position
        ,sum(dollar_cost)          AS dollar_cost
        ,min(detection_uv)         AS detection_uv
        ,NULL                      AS is_contain_pseudo
        ,'Exclude Pseudo&Soft Ads' AS tag
        ,NULL                      AS product_card_start_position
        ,NULL                      AS video_start_position
        ,NULL                      AS live_start_position
        ,NULL                      AS shop_card_start_position
        ,ecom_intent_cate
        ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,case when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
              else cast(pv_min_gap_value as string)
         end                       AS pv_min_gap
FROM    (
            SELECT   search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,sum(show_count)          AS show_count
                    ,sum(dollar_cost)         AS dollar_cost
                    ,min(detection_uv)        AS detection_uv
                    ,count(1)                 AS ad_cnt
                    ,min(ad_gap_value)        AS pv_min_gap_value
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
            FROM    (
                        SELECT   search_id
                                ,search_tab
                                ,search_new_source
                                ,country_code
                                ,rit
                                ,show_count
                                ,dollar_cost
                                ,detection_uv
                                ,ecom_intent_cate
                                ,is_local_service_poi_strong_intent
                                ,if(search_format_type = 5, g_pos - 1, g_pos) - if(search_format_type = 5, before_ad_pos - 1, before_ad_pos) AS ad_gap_value
                        FROM    (
                                    SELECT   g_pos
                                            ,search_id
                                            ,search_tab
                                            ,search_new_source
                                            ,country_code
                                            ,rit
                                            ,lag(g_pos, 1) OVER (PARTITION BY search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS before_ad_pos
                                            ,show_count
                                            ,dollar_cost
                                            ,dimension_data['search_format_type'] AS search_format_type
                                            ,detection_uv
                                            ,ecom_intent_cate
                                            ,is_local_service_poi_strong_intent
                                    FROM    main
                                    WHERE   (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
                                    AND     is_soft_ad = 0
                                )
                    )
            GROUP BY
                    search_id
                    ,search_tab
                    ,search_new_source
                    ,country_code
                    ,rit
                    ,ecom_intent_cate
                    ,is_local_service_poi_strong_intent
        )
GROUP BY
        search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
        ,case when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
              else cast(pv_min_gap_value as string)
         end
