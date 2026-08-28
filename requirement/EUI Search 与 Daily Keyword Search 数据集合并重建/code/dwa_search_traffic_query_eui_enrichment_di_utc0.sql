-- ********************************************************************
-- Description:
--   Region-local EUI/Search metric enrichment for
--   ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0.
--
-- Usage:
--   Run the same SQL in ROW/US/EU region with ${zone} = row/us/eu.
--   Each regional task reads only local dw_ies_search source tables.
--   Cross-region sync tasks are intentionally not included here.
-- ********************************************************************

WITH session_agg AS (
    SELECT   LOWER(query) AS query
            ,country_code
            ,channel AS search_tab
            ,CAST(is_active_search AS STRING) AS is_active_search
            ,CAST(app_id AS STRING) AS app_code
            ,COUNT(DISTINCT device_id) AS search_uv
            ,COUNT(DISTINCT IF(COALESCE(is_search_after_feed, 0) = 1, search_id, NULL)) AS after_feed_search_cnt
            ,COUNT(DISTINCT IF(new_source = 'recom_search', search_id, NULL)) AS recom_search_cnt
            ,COUNT(DISTINCT IF(new_source = 'default_search_keyword', search_id, NULL)) AS keyword_search_cnt
            ,COUNT(DISTINCT IF(new_source = 'comment_related_search', search_id, NULL)) AS comment_related_search_cnt
            ,COUNT(DISTINCT IF(new_source = 'comment_highlighted_words', search_id, NULL)) AS comment_highlighted_search_cnt
            ,COUNT(DISTINCT IF(new_source = 'related_search_anchor_v2', search_id, NULL)) AS feedbar_search_cnt
            ,COUNT(DISTINCT IF(new_source = 'related_search_keyword', search_id, NULL)) AS rs_search_cnt
            ,COUNT(DISTINCT IF(new_source = 'click_recom', search_id, NULL)) AS cs_search_cnt
            ,COUNT(DISTINCT IF(new_source = 'search_sug', search_id, NULL)) AS sug_search_cnt
            ,COUNT(DISTINCT IF(new_source IN ('search_sug', 'normal_search'), search_id, NULL)) AS normal_and_sug_search_cnt
            ,COUNT(DISTINCT IF(COALESCE(is_realizable_search, 0) = 1, search_id, NULL)) AS realizable_search_cnt
            ,COUNT(DISTINCT IF(COALESCE(is_search_person, 0) = 0, search_id, NULL)) AS search_content_search_cnt
    FROM    dw_ies_search.dwm_impr_mt_search_session_1d
    WHERE   date = '${date}'
    AND     query IS NOT NULL
    AND     country_code IS NOT NULL
    AND     COALESCE(is_spam_user, 0) = 0
    GROUP BY
            LOWER(query)
            ,country_code
            ,channel
            ,CAST(is_active_search AS STRING)
            ,CAST(app_id AS STRING)
)
,doc_agg AS (
    SELECT   LOWER(query) AS query
            ,country AS country_code
            ,channel AS search_tab
            ,CAST(is_active_search AS STRING) AS is_active_search
            ,CAST(app_id AS STRING) AS app_code
            ,SUM(COALESCE(video_play_cnt, 0)) AS total_play_cnt
            ,SUM(COALESCE(play_time_total, 0)) AS total_duration
            ,COUNT(DISTINCT IF(video_play_cnt > 0, doc_id, NULL)) AS distinct_video_played_cnt
            ,SUM(COALESCE(enter_personal_detail_cnt, 0)) AS enter_personal_detail_cnt
            ,SUM(COALESCE(enter_music_detail_cnt, 0)) AS enter_music_detail_cnt
            ,SUM(COALESCE(enter_tag_detail_cnt, 0)) AS enter_tag_detail_cnt
            ,SUM(COALESCE(enter_product_detail_cnt, 0)) AS enter_product_detail_cnt
    FROM    dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
    WHERE   date = '${date}'
    AND     query IS NOT NULL
    AND     country IS NOT NULL
    AND     COALESCE(is_spam_user, 0) = 0
    GROUP BY
            LOWER(query)
            ,country
            ,channel
            ,CAST(is_active_search AS STRING)
            ,CAST(app_id AS STRING)
)
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_query_eui_enrichment_di_utc0 PARTITION (p_date = '${date}', zone = '${zone}')
SELECT   COALESCE(session_agg.query, doc_agg.query) AS query
        ,COALESCE(session_agg.search_tab, doc_agg.search_tab) AS search_tab
        ,COALESCE(session_agg.is_active_search, doc_agg.is_active_search) AS is_active_search
        ,COALESCE(session_agg.country_code, doc_agg.country_code) AS country_code
        ,COALESCE(session_agg.app_code, doc_agg.app_code) AS app_code
        ,COALESCE(session_agg.search_uv, 0) AS search_uv
        ,COALESCE(session_agg.after_feed_search_cnt, 0) AS after_feed_search_cnt
        ,COALESCE(session_agg.recom_search_cnt, 0) AS recom_search_cnt
        ,COALESCE(session_agg.keyword_search_cnt, 0) AS keyword_search_cnt
        ,COALESCE(session_agg.comment_related_search_cnt, 0) AS comment_related_search_cnt
        ,COALESCE(session_agg.comment_highlighted_search_cnt, 0) AS comment_highlighted_search_cnt
        ,COALESCE(session_agg.feedbar_search_cnt, 0) AS feedbar_search_cnt
        ,COALESCE(session_agg.rs_search_cnt, 0) AS rs_search_cnt
        ,COALESCE(session_agg.cs_search_cnt, 0) AS cs_search_cnt
        ,COALESCE(session_agg.sug_search_cnt, 0) AS sug_search_cnt
        ,COALESCE(session_agg.normal_and_sug_search_cnt, 0) AS normal_and_sug_search_cnt
        ,COALESCE(session_agg.realizable_search_cnt, 0) AS realizable_search_cnt
        ,COALESCE(session_agg.search_content_search_cnt, 0) AS search_content_search_cnt
        ,COALESCE(doc_agg.total_play_cnt, 0) AS total_play_cnt
        ,COALESCE(doc_agg.total_duration, 0) AS total_duration
        ,COALESCE(doc_agg.distinct_video_played_cnt, 0) AS distinct_video_played_cnt
        ,COALESCE(doc_agg.enter_personal_detail_cnt, 0) AS enter_personal_detail_cnt
        ,COALESCE(doc_agg.enter_music_detail_cnt, 0) AS enter_music_detail_cnt
        ,COALESCE(doc_agg.enter_tag_detail_cnt, 0) AS enter_tag_detail_cnt
        ,COALESCE(doc_agg.enter_product_detail_cnt, 0) AS enter_product_detail_cnt
FROM    session_agg
FULL OUTER JOIN
        doc_agg
ON      session_agg.query = doc_agg.query
AND     session_agg.search_tab = doc_agg.search_tab
AND     session_agg.is_active_search = doc_agg.is_active_search
AND     session_agg.country_code = doc_agg.country_code
AND     session_agg.app_code = doc_agg.app_code
;
