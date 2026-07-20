-- source_task_id: 304619927
-- source_table: ad_dwa.dwa_search_traffic_adgap_di_utc0
-- source_region: sg
-- base_version: 20
-- derived_at: 2026-07-15
-- note: proposed SQL for is_ecom_intent + is_local_service_poi_strong_intent + pv_min_gap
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
            ,IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
            ,nvl(dim_session.is_local_service_poi_strong_intent, 0) AS is_local_service_poi_strong_intent
    FROM    ad_dwd.dwd_overseas_search_stats_hourly stats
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
            ) dim
    ON      stats.ad_id = dim.ad_id
    AND     '{{zone}}' IN ('us', 'eu')
    WHERE   p_date = '${date}'
    AND     label = 'show'
    AND     (CASE WHEN '{{zone}}' IN ('us', 'eu') THEN dim.detection_uv ELSE 1001 END) > 1000
),
tagged_main AS (
    SELECT   1 AS tag_order
            ,'ALL' AS tag
            ,1 AS is_contain_pseudo
            ,main.*
    FROM    main
    UNION ALL
    SELECT   2 AS tag_order
            ,'Exclude Pseudo Ads' AS tag
            ,0 AS is_contain_pseudo
            ,main.*
    FROM    main
    WHERE   (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
    UNION ALL
    SELECT   3 AS tag_order
            ,'Exclude Soft Ads' AS tag
            ,CAST(NULL AS INT) AS is_contain_pseudo
            ,main.*
    FROM    main
    WHERE   is_soft_ad = 0
    UNION ALL
    SELECT   4 AS tag_order
            ,'Exclude Pseudo&Soft Ads' AS tag
            ,CAST(NULL AS INT) AS is_contain_pseudo
            ,main.*
    FROM    main
    WHERE   (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
    AND     is_soft_ad = 0
),
ad_event AS (
    SELECT   tag_order
            ,tag
            ,is_contain_pseudo
            ,g_pos
            ,search_id
            ,inner_search_id
            ,search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,show_count
            ,dollar_cost
            ,detection_uv
            ,external_type
            ,ecom_card_type
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
            ,if(dimension_data['search_format_type'] = 5, g_pos - 1, g_pos) AS norm_g_pos
            ,lag(if(dimension_data['search_format_type'] = 5, g_pos - 1, g_pos), 1)
                OVER (PARTITION BY tag_order, search_id, search_tab, rit, inner_search_id ORDER BY g_pos) AS prev_norm_g_pos
    FROM    tagged_main
),
adgap_part AS (
    SELECT   search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,norm_g_pos AS g_pos
            ,norm_g_pos - prev_norm_g_pos AS ad_gap
            ,sum(show_count) AS show_count
            ,count(DISTINCT search_id) AS search_pv
            ,NULL AS start_position
            ,sum(dollar_cost) AS dollar_cost
            ,min(detection_uv) AS detection_uv
            ,is_contain_pseudo
            ,tag
            ,NULL AS product_card_start_position
            ,NULL AS video_start_position
            ,NULL AS live_start_position
            ,NULL AS shop_card_start_position
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
            ,NULL AS pv_min_gap
    FROM    ad_event
    GROUP BY
            search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,norm_g_pos
            ,norm_g_pos - prev_norm_g_pos
            ,is_contain_pseudo
            ,tag
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
),
start_position_base AS (
    SELECT   tag_order
            ,tag
            ,is_contain_pseudo
            ,search_id
            ,search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,sum(show_count) AS show_count
            ,sum(dollar_cost) AS dollar_cost
            ,min(g_pos) AS start_position
            ,min(detection_uv) AS detection_uv
            ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Product Card', g_pos, NULL)) AS product_card_start_position
            ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Video', g_pos, NULL)) AS video_start_position
            ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Live', g_pos, NULL)) AS live_start_position
            ,min(if(ad_dwa.sdf_shop_content_type(external_type, ecom_card_type) = 'Shop Card', g_pos, NULL)) AS shop_card_start_position
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
    FROM    ad_event
    GROUP BY
            tag_order
            ,tag
            ,is_contain_pseudo
            ,search_id
            ,search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
),
start_position_part AS (
    SELECT   search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,NULL AS g_pos
            ,NULL AS ad_gap
            ,sum(show_count) AS show_count
            ,count(DISTINCT search_id) AS search_pv
            ,start_position
            ,sum(dollar_cost) AS dollar_cost
            ,min(detection_uv) AS detection_uv
            ,is_contain_pseudo
            ,tag
            ,product_card_start_position
            ,video_start_position
            ,live_start_position
            ,shop_card_start_position
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
            ,NULL AS pv_min_gap
    FROM    start_position_base
    GROUP BY
            search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,start_position
            ,is_contain_pseudo
            ,tag
            ,product_card_start_position
            ,video_start_position
            ,live_start_position
            ,shop_card_start_position
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
),
pv_min_gap_base AS (
    -- Current source only covers PVs with at least one ad show.
    -- `无广` bucket needs a broader PV source and is not produced in this SQL version.
    SELECT   tag_order
            ,tag
            ,is_contain_pseudo
            ,search_id
            ,search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,sum(show_count) AS show_count
            ,sum(dollar_cost) AS dollar_cost
            ,min(detection_uv) AS detection_uv
            ,count(1) AS ad_cnt
            ,min(case when prev_norm_g_pos is not null then norm_g_pos - prev_norm_g_pos end) AS pv_min_gap_value
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
    FROM    ad_event
    GROUP BY
            tag_order
            ,tag
            ,is_contain_pseudo
            ,search_id
            ,search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
),
pv_min_gap_part AS (
    SELECT   search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,NULL AS g_pos
            ,NULL AS ad_gap
            ,sum(show_count) AS show_count
            ,count(DISTINCT search_id) AS search_pv
            ,NULL AS start_position
            ,sum(dollar_cost) AS dollar_cost
            ,min(detection_uv) AS detection_uv
            ,is_contain_pseudo
            ,tag
            ,NULL AS product_card_start_position
            ,NULL AS video_start_position
            ,NULL AS live_start_position
            ,NULL AS shop_card_start_position
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
            ,case
                when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
                else cast(pv_min_gap_value as string)
             end AS pv_min_gap
    FROM    pv_min_gap_base
    GROUP BY
            search_tab
            ,search_new_source
            ,country_code
            ,rit
            ,is_contain_pseudo
            ,tag
            ,ecom_intent_cate
            ,is_ecom_intent
            ,is_local_service_poi_strong_intent
            ,case
                when ad_cnt = 1 OR pv_min_gap_value is null then '首条广告'
                else cast(pv_min_gap_value as string)
             end
)
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_adgap_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,g_pos
        ,ad_gap
        ,show_count
        ,search_pv
        ,start_position
        ,dollar_cost
        ,detection_uv
        ,is_contain_pseudo
        ,tag
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,pv_min_gap
FROM    adgap_part
UNION ALL
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,g_pos
        ,ad_gap
        ,show_count
        ,search_pv
        ,start_position
        ,dollar_cost
        ,detection_uv
        ,is_contain_pseudo
        ,tag
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,pv_min_gap
FROM    start_position_part
UNION ALL
SELECT   search_tab
        ,search_new_source
        ,country_code
        ,rit
        ,g_pos
        ,ad_gap
        ,show_count
        ,search_pv
        ,start_position
        ,dollar_cost
        ,detection_uv
        ,is_contain_pseudo
        ,tag
        ,product_card_start_position
        ,video_start_position
        ,live_start_position
        ,shop_card_start_position
        ,ecom_intent_cate
        ,is_ecom_intent
        ,is_local_service_poi_strong_intent
        ,pv_min_gap
FROM    pv_min_gap_part;
