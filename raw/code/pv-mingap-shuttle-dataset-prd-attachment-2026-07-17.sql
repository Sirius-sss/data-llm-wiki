-- source_type: user_attachment
-- source_attachment: /Users/bytedance/.codex/attachments/f0e467d5-1781-4860-b0b6-9a8d63ecff24/pasted-text.txt
-- imported_at: 2026-07-17 15:05:00 +0800
-- import_reason: User requested importing this PRD-oriented Shuttle SQL into raw/code before further modifications.
-- note: This file preserves the original SQL pasted by the user.

-- PRD target:
-- 1. 观测 mingap 下的 PV 分布
-- 2. 维度包含 p_date / country_code / app_code / Search Channel / is_ecom_intent / is_local_service_poi_strong_intent / pv_min_gap
-- 3. Shuttle 合规：最终输出 detection_uv，且 > 1000
--
-- 审查重点：
-- 1. Search Channel 这里暂时沿用现网看板逻辑，用 search_tab 区分 inner/outer；
--    不是按 rit，因为目前没有拿到被确认过的 rit -> inner/outer 映射。
-- 2. detection_uv 这里不用 min(detection_uv)，而是直接按最终分组做 count(distinct uv_key)，
--    因为当前主来源是明细表 dwd_overseas_search_stats_hourly，不是已经聚合好的 aggregated table。
-- 3. “无广” 的定义：这个 search_id 在 dwd 中存在，但没有 label='show' 且 show_count>0 的广告曝光记录。

WITH search_base AS (
    SELECT
        stats.p_date,
        stats.search_id,
        max(coalesce(nullif(stats.user_id, ''), stats.uid)) AS uv_key,
        max(stats.country_code) AS country_code,
        max(stats.app_id) AS app_code,
        max(stats.search_tab) AS search_tab
    FROM ad_dwd.dwd_overseas_search_stats_hourly stats
    WHERE stats.p_date = '${date}'
      AND stats.zone = 'row'
      AND (
            stats.search_tab IN (
                'tiktok_general',
                'musically_general',
                'tiktok_video',
                'musically_video',
                'tiktok_mall',
                'tiktok_ecom',
                'musically_live',
                'tiktok_live',
                'tiktok_product_detail',
                'tiktok_product',
                'tiktok_store',
                'tiktok_store_tab',
                'tiktok_mall_photo_search',
                'tiktok_mall_live_tab',
                'tiktok_showcase',
                'tiktok_fashion',
                'tiktok_flash_sale',
                'tiktok_brand_diskon',
                'inner_flow_video'
            )
            OR stats.search_tab LIKE 'tiktok_ecom_%'
          )
    GROUP BY
        stats.p_date,
        stats.search_id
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

show_pos AS (
    SELECT DISTINCT
        stats.search_id,
        CASE
            WHEN coalesce(cast(stats.dimension_data['search_format_type'] AS bigint), stats.search_format_type) = 5
                THEN stats.g_pos - 1
            ELSE stats.g_pos
        END AS norm_g_pos
    FROM ad_dwd.dwd_overseas_search_stats_hourly stats
    WHERE stats.p_date = '${date}'
      AND stats.zone = 'row'
      AND stats.label = 'show'
      AND stats.show_count > 0
      AND (
            stats.search_tab IN (
                'tiktok_general',
                'musically_general',
                'tiktok_video',
                'musically_video',
                'tiktok_mall',
                'tiktok_ecom',
                'musically_live',
                'tiktok_live',
                'tiktok_product_detail',
                'tiktok_product',
                'tiktok_store',
                'tiktok_store_tab',
                'tiktok_mall_photo_search',
                'tiktok_mall_live_tab',
                'tiktok_showcase',
                'tiktok_fashion',
                'tiktok_flash_sale',
                'tiktok_brand_diskon',
                'inner_flow_video'
            )
            OR stats.search_tab LIKE 'tiktok_ecom_%'
          )
),

show_gap AS (
    SELECT
        search_id,
        norm_g_pos,
        norm_g_pos - lag(norm_g_pos) OVER (
            PARTITION BY search_id
            ORDER BY norm_g_pos
        ) AS gap_to_prev
    FROM show_pos
),

pv_min_gap_by_search AS (
    SELECT
        base.search_id,
        CASE
            WHEN count(g.norm_g_pos) = 0 THEN '无广'
            WHEN count(g.norm_g_pos) = 1 THEN '首条广告'
            ELSE cast(min(CASE WHEN g.gap_to_prev IS NOT NULL THEN g.gap_to_prev END) AS string)
        END AS pv_min_gap
    FROM search_base base
    LEFT JOIN show_gap g
        ON base.search_id = g.search_id
    GROUP BY
        base.search_id
),

final_detail AS (
    SELECT
        base.p_date,
        base.country_code,
        base.app_code,
        CASE
            WHEN base.search_tab = 'inner_flow_video' THEN 'inner_flow'
            ELSE 'outer_flow'
        END AS search_channel,
        coalesce(intent.is_ecom_intent, 0) AS is_ecom_intent,
        coalesce(intent.is_local_service_poi_strong_intent, 0) AS is_local_service_poi_strong_intent,
        gap.pv_min_gap,
        base.search_id,
        base.uv_key
    FROM search_base base
    LEFT JOIN search_intent intent
        ON base.search_id = intent.search_id
    LEFT JOIN pv_min_gap_by_search gap
        ON base.search_id = gap.search_id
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
        WHEN pv_min_gap = '首条广告' THEN -1
        ELSE cast(pv_min_gap AS bigint)
    END;
