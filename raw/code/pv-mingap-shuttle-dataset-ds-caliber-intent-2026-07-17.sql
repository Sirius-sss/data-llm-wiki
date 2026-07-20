-- source_url: https://bytedance.sg.larkoffice.com/docx/ICKadGOzlokK9yxdRfolu6Aqg6e
-- source_type: ds_doc_caliber_rewrite
-- derived_at: 2026-07-17 16:45:00 +0800
-- derived_reason: Rewrite Shuttle SQL based on DS-provided pv mingap caliber, and add is_ecom_intent / is_local_service_poi_strong_intent dimensions.
-- note:
-- 1. This version follows the DS pv mingap logic: per search PV, take min(ad_gap - 1) after excluding pseudo/soft ads.
-- 2. Search channel is not derived from search_tab. It follows DS caliber: PV universe uses is_inner on dwm_flow_mt_merge_search_core_doc_sum_1d; ad-exposure branch is scoped by general-search RITs.
-- 3. Final business output keeps only the PRD-required dimensions plus search_pv; detection_uv is retained only for Shuttle compliance.
-- 4. This version uses ${date}. If you wire it into a Libra-style T-1 report directly, change date filters to ${date-1}.

SET spark.driver.memory=60G;
SET spark.driver.cores=8;
SET spark.executor.memory=60g;
SET tqs.pbo.overwrite.enabled=false;
SET spark.executor.memoryOverhead=8192;
SET spark.executor.cores=4;
SET spark.dynamicAllocation.maxExecutors=500;

WITH search_base AS (
    SELECT
        date AS p_date,
        search_id,
        max(user_id) AS uv_key,
        max(country) AS country_code,
        max(app_id) AS app_code,
        CASE
            WHEN is_inner = 1 THEN '综搜内流'
            WHEN is_inner = 0 THEN '综搜外流'
        END AS search_channel
    FROM dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
    WHERE date = '${date}'
      AND channel IN ('musically_general', 'tiktok_general')
      AND user_id > 0
    GROUP BY
        date,
        search_id,
        CASE
            WHEN is_inner = 1 THEN '综搜内流'
            WHEN is_inner = 0 THEN '综搜外流'
        END
),

search_intent AS (
    SELECT
        search_id,
        max(CASE WHEN ecom_intent_cate IS NOT NULL THEN 1 ELSE 0 END) AS is_ecom_intent,
        max(coalesce(is_local_service_poi_strong_intent, 0)) AS is_local_service_poi_strong_intent
    FROM ad_dim.dim_search_session_info_di_utc0
    WHERE p_date = '${date}'
    GROUP BY
        search_id
),

ad_pos_base AS (
    SELECT
        search_id,
        CASE
            WHEN rit IN (11180531, 11233531) THEN '综搜外流'
            WHEN rit IN (11180530, 11233530) THEN '综搜内流'
        END AS search_channel,
        IF(
            coalesce(cast(dimension_data['search_format_type'] AS bigint), search_format_type) = 5,
            g_pos - 1,
            g_pos
        ) AS norm_g_pos
    FROM ad_dwd.dwd_overseas_search_stats_hourly
    WHERE p_date = '${date}'
      AND label = 'show'
      AND show_count > 0
      AND (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
      AND system_origin NOT IN ('51')
      AND is_soft_ad = 0
      AND user_id > 0
      AND rit IN (11180530, 11233530, 11180531, 11233531)
    GROUP BY
        search_id,
        CASE
            WHEN rit IN (11180531, 11233531) THEN '综搜外流'
            WHEN rit IN (11180530, 11233530) THEN '综搜内流'
        END,
        IF(
            coalesce(cast(dimension_data['search_format_type'] AS bigint), search_format_type) = 5,
            g_pos - 1,
            g_pos
        )
),

search_gap_raw AS (
    SELECT
        search_id,
        search_channel,
        norm_g_pos,
        norm_g_pos - lag(norm_g_pos) OVER (
            PARTITION BY search_id, search_channel
            ORDER BY norm_g_pos
        ) AS pos_gap
    FROM ad_pos_base
),

search_ad_cnt AS (
    SELECT
        search_id,
        search_channel,
        count(DISTINCT norm_g_pos) AS ad_cnt
    FROM ad_pos_base
    GROUP BY
        search_id,
        search_channel
),

search_mingap AS (
    SELECT
        search_id,
        search_channel,
        min(pos_gap - 1) AS pv_min_gap_value
    FROM search_gap_raw
    WHERE pos_gap IS NOT NULL
      AND pos_gap != 0
    GROUP BY
        search_id,
        search_channel
),

final_detail AS (
    SELECT
        base.p_date,
        base.country_code,
        base.app_code,
        base.search_channel,
        coalesce(intent.is_ecom_intent, 0) AS is_ecom_intent,
        coalesce(intent.is_local_service_poi_strong_intent, 0) AS is_local_service_poi_strong_intent,
        CASE
            WHEN coalesce(cnt.ad_cnt, 0) = 0 THEN '无广'
            WHEN cnt.ad_cnt = 1 THEN '仅1条广告'
            WHEN gap.pv_min_gap_value >= 10 THEN '10+'
            ELSE cast(gap.pv_min_gap_value AS string)
        END AS pv_min_gap,
        base.search_id,
        base.uv_key
    FROM search_base base
    LEFT JOIN search_intent intent
        ON base.search_id = intent.search_id
    LEFT JOIN search_ad_cnt cnt
        ON base.search_id = cnt.search_id
       AND base.search_channel = cnt.search_channel
    LEFT JOIN search_mingap gap
        ON base.search_id = gap.search_id
       AND base.search_channel = gap.search_channel
)

SELECT
    p_date,
    country_code,
    app_code,
    search_channel,
    is_ecom_intent,
    is_local_service_poi_strong_intent,
    pv_min_gap,
    count(DISTINCT search_id) AS search_pv,
    count(DISTINCT uv_key) AS detection_uv
FROM final_detail
GROUP BY
    p_date,
    country_code,
    app_code,
    search_channel,
    is_ecom_intent,
    is_local_service_poi_strong_intent,
    pv_min_gap
HAVING count(DISTINCT uv_key) > 1000
ORDER BY
    p_date,
    country_code,
    app_code,
    search_channel,
    is_ecom_intent,
    is_local_service_poi_strong_intent,
    CASE
        WHEN pv_min_gap = '无广' THEN -2
        WHEN pv_min_gap = '仅1条广告' THEN -1
        WHEN pv_min_gap = '10+' THEN 10
        ELSE cast(pv_min_gap AS bigint)
    END;
