-- source: BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node code get --node-id zkWTwT3r --region sg
-- captured_at: 2026-07-15
-- purpose: verify current SG draft SQL direct-read upstream tables for ad_dwa.dwa_search_traffic_adgap_di_utc0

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
    FROM    ad_dwd.dwd_overseas_search_stats_hourly stats
    LEFT JOIN
            (
                SELECT   search_id
                        ,ecom_intent_cate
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
)
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_adgap_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
