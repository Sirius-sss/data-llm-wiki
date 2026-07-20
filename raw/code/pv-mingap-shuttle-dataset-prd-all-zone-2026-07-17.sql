-- source_type: derived_from_user_attachment
-- source_attachment: /Users/bytedance/.codex/attachments/f0e467d5-1781-4860-b0b6-9a8d63ecff24/pasted-text.txt
-- derived_at: 2026-07-17 15:05:00 +0800
-- derived_reason: User requested modifying the Shuttle SQL to cover all data-center partitions instead of restricting to row.
-- note: This version keeps the original PRD intent but removes row-only filtering and makes joins zone-safe.

-- PRD target:
-- 1. 观测 mingap 下的 PV 分布
-- 2. 维度包含 p_date / country_code / app_code / Search Channel / is_ecom_intent / is_local_service_poi_strong_intent / pv_min_gap
-- 3. Shuttle 合规：最终输出 detection_uv，且 > 1000
--
-- 修改说明：
-- 1. 去掉 row 限制，读取全部 zone 分区。
-- 2. 为避免跨机房 search_id 误拼接，所有中间层 join 都带上 zone。
-- 3. 最终结果不输出 zone，按 PRD 维度聚合；search_pv 用 zone + search_id 组合去重，避免跨机房碰撞。
-- 4. Search Channel 仍沿用当前看板的 search_tab 口径：inner_flow_video -> inner_flow，其余纳入列表的 tab -> outer_flow。

WITH search_base AS (
    SELECT
        stats.p_date,
        stats.zone,
        stats.search_id,
        max(coalesce(nullif(stats.user_id, ''), stats.uid)) AS uv_key,
        max(stats.country_code) AS country_code,
        max(stats.app_id) AS app_code,
        max(stats.search_tab) AS search_tab
    FROM ad_dwd.dwd_overseas_search_stats_hourly stats
    WHERE stats.p_date = '${date}'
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
        stats.zone,
        stats.search_id
),

search_intent AS (
    SELECT
        p_date,
        zone,
        search_id,
        max(CASE WHEN ecom_intent_cate IS NOT NULL THEN 1 ELSE 0 END) AS is_ecom_intent,
        max(coalesce(is_local_service_poi_strong_intent, 0)) AS is_local_service_poi_strong_intent
    FROM ad_dim.dim_search_session_info_di_utc0
    WHERE p_date = '${date}'
    GROUP BY
        p_date,
        zone,
        search_id
),

show_pos AS (
    SELECT DISTINCT
        stats.zone,
        stats.search_id,
        CASE
            WHEN coalesce(cast(stats.dimension_data['search_format_type'] AS bigint), stats.search_format_type) = 5
                THEN stats.g_pos - 1
            ELSE stats.g_pos
        END AS norm_g_pos
    FROM ad_dwd.dwd_overseas_search_stats_hourly stats
    WHERE stats.p_date = '${date}'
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
        zone,
        search_id,
        norm_g_pos,
        norm_g_pos - lag(norm_g_pos) OVER (
            PARTITION BY zone, search_id
            ORDER BY norm_g_pos
        ) AS gap_to_prev
    FROM show_pos
),

pv_min_gap_by_search AS (
    SELECT
        base.zone,
        base.search_id,
        CASE
            WHEN count(g.norm_g_pos) = 0 THEN '无广'
            WHEN count(g.norm_g_pos) = 1 THEN '首条广告'
            ELSE cast(min(CASE WHEN g.gap_to_prev IS NOT NULL THEN g.gap_to_prev END) AS string)
        END AS pv_min_gap
    FROM search_base base
    LEFT JOIN show_gap g
        ON base.zone = g.zone
       AND base.search_id = g.search_id
    GROUP BY
        base.zone,
        base.search_id
),

final_detail AS (
    SELECT
        base.p_date,
        base.zone,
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
        ON base.p_date = intent.p_date
       AND base.zone = intent.zone
       AND base.search_id = intent.search_id
    LEFT JOIN pv_min_gap_by_search gap
        ON base.zone = gap.zone
       AND base.search_id = gap.search_id
)

SELECT
    p_date,
    country_code,
    app_code,
    search_channel,
    is_ecom_intent,
    is_local_service_poi_strong_intent,
    pv_min_gap,
    count(DISTINCT concat_ws('#', zone, cast(search_id AS string))) AS search_pv,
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
