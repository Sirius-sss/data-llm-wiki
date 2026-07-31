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
        END AS search_new_source
    FROM dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
    WHERE date BETWEEN '${date-7}' AND '${date-1}'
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
        p_date,
        search_id,
        max(CASE WHEN ecom_intent_cate IS NOT NULL THEN 1 ELSE 0 END) AS is_ecom_intent,
        max(coalesce(is_local_service_poi_strong_intent, 0)) AS is_local_service_poi_strong_intent
    FROM ad_dim.dim_search_session_info_di_utc0
    WHERE p_date BETWEEN '${date-7}' AND '${date-1}'
    GROUP BY
        p_date,
        search_id
),

ad_pos_base AS (
    SELECT
        p_date,
        search_id,
        search_tab,
        rit,
        inner_search_id,
        CASE
            WHEN rit IN (11180531, 11233531, 10259531) THEN '综搜外流'
            WHEN rit IN (11180530, 11233530, 10259530) THEN '综搜内流'
        END AS search_new_source,
        IF(
            coalesce(cast(dimension_data['search_format_type'] AS bigint), search_format_type) = 5,
            g_pos - 1,
            g_pos
        ) AS norm_g_pos
    FROM ad_dwd.dwd_overseas_search_stats_hourly
    WHERE p_date BETWEEN '${date-7}' AND '${date-1}'
      AND label = 'show'
      AND show_count > 0
      AND (roi2_ad_type != 2 OR roi2_ad_type IS NULL)
      AND system_origin NOT IN ('51')
      AND is_soft_ad = 0
      AND user_id > 0
      AND rit IN (11180530, 11233530, 10259530, 11180531, 11233531, 10259531)
    GROUP BY
        p_date,
        search_id,
        search_tab,
        rit,
        inner_search_id,
        CASE
            WHEN rit IN (11180531, 11233531, 10259531) THEN '综搜外流'
            WHEN rit IN (11180530, 11233530, 10259530) THEN '综搜内流'
        END,
        IF(
            coalesce(cast(dimension_data['search_format_type'] AS bigint), search_format_type) = 5,
            g_pos - 1,
            g_pos
        )
),

search_gap_raw AS (
    SELECT
        p_date,
        search_id,
        search_new_source,
        search_tab,
        rit,
        inner_search_id,
        norm_g_pos,
        norm_g_pos - lag(norm_g_pos) OVER (
            PARTITION BY
                p_date,
                search_id,
                search_tab,
                rit,
                inner_search_id
            ORDER BY
                norm_g_pos
        ) AS pos_gap
    FROM ad_pos_base
),

search_ad_cnt AS (
    SELECT
        p_date,
        search_id,
        search_new_source,
        count(DISTINCT norm_g_pos) AS ad_cnt
    FROM ad_pos_base
    GROUP BY
        p_date,
        search_id,
        search_new_source
),

search_mingap AS (
    SELECT
        p_date,
        search_id,
        search_new_source,
        min(pos_gap - 1) AS pv_min_gap_value
    FROM search_gap_raw
    WHERE pos_gap IS NOT NULL
      AND pos_gap != 0
    GROUP BY
        p_date,
        search_id,
        search_new_source
),

final_detail AS (
    SELECT
        base.p_date,
        base.country_code,
        base.app_code,
        base.search_new_source,
        coalesce(intent.is_ecom_intent, 0) AS is_ecom_intent,
        coalesce(intent.is_local_service_poi_strong_intent, 0) AS is_local_service_poi_strong_intent,

        CASE
            WHEN coalesce(cnt.ad_cnt, 0) = 0 THEN '无广'
            WHEN cnt.ad_cnt = 1 THEN '仅1条广告'
            WHEN gap.pv_min_gap_value >= 10 THEN '10+'
            ELSE cast(gap.pv_min_gap_value AS string)
        END AS pv_min_gap,

        CASE
            WHEN coalesce(cnt.ad_cnt, 0) = 0 THEN -2
            WHEN cnt.ad_cnt = 1 THEN -1
            WHEN gap.pv_min_gap_value >= 10 THEN 10
            ELSE cast(gap.pv_min_gap_value AS bigint)
        END AS pv_min_gap_sort_key,

        base.search_id,
        base.uv_key
    FROM search_base base
    LEFT JOIN search_intent intent
        ON base.p_date = intent.p_date
       AND base.search_id = intent.search_id
    LEFT JOIN search_ad_cnt cnt
        ON base.p_date = cnt.p_date
       AND base.search_id = cnt.search_id
       AND base.search_new_source = cnt.search_new_source
    LEFT JOIN search_mingap gap
        ON base.p_date = gap.p_date
       AND base.search_id = gap.search_id
       AND base.search_new_source = gap.search_new_source
)

SELECT
    country_code,
    app_code,
    search_new_source,
    is_ecom_intent,
    is_local_service_poi_strong_intent,
    pv_min_gap,
    count(DISTINCT concat(cast(p_date AS string), '_', cast(search_id AS string))) AS search_pv,
    count(DISTINCT uv_key) AS detection_uv
FROM final_detail
GROUP BY
    country_code,
    app_code,
    search_new_source,
    is_ecom_intent,
    is_local_service_poi_strong_intent,
    pv_min_gap,
    pv_min_gap_sort_key
HAVING count(DISTINCT uv_key) > 1000
ORDER BY
    country_code,
    app_code,
    search_new_source,
    is_ecom_intent,
    is_local_service_poi_strong_intent,
    pv_min_gap_sort_key;
