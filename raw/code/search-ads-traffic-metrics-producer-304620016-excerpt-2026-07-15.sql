-- Source: bytedcli dorado task get -r sg 304620016
-- Imported at: 2026-07-15 16:40:00 +0800
-- Reason: preserve the minimal producer SQL evidence for Search Ads Traffic Metrics,
-- including its direct upstream table, user-side top4 fields, and pseudo-vs-soft logic.

WITH request_log AS (
    SELECT DISTINCT search_id
    FROM ad_dwi.dwi_overseas_search_adengine_request_log_hourly
    WHERE p_date = '${date}'
),
main_tb AS (
    SELECT
        main_tb.search_id,
        CASE WHEN app_id IN (573733, 921108) THEN 'toko_mall' ELSE search_tab END AS search_tab,
        search_new_source,
        sum(user_side_g_pos_0_to_3_ads_show_count) AS user_side_g_pos_0_to_3_ads_show_count,
        sum(user_side_g_pos_4_plus_ads_show_count) AS user_side_g_pos_4_plus_ads_show_count,
        sum(position_0_to_3_search_result_show_cnt) AS position_0_to_3_search_result_show_cnt,
        sum(position_4_plus_search_result_show_cnt) AS position_4_plus_search_result_show_cnt,
        sum(pseudo_ads_show_count) AS pseudo_ads_show_count,
        sum(pseudo_ads_show_count_no_lift1) AS pseudo_ads_show_count_no_lift1,
        sum(roi2_ads_show_count) AS roi2_ads_show_count,
        sum(g_pos_0_to_5_shop_soft_ads_show_count) AS g_pos_0_to_5_shop_soft_ads_show_count,
        sum(shop_soft_ads_show_count) AS shop_soft_ads_show_count,
        sum(shop_soft_ads_click_count) AS shop_soft_ads_click_count,
        sum(shop_soft_ads_convert_count) AS shop_soft_ads_convert_count,
        sum(shop_soft_ads_dollar_cost) AS shop_soft_ads_dollar_cost
    FROM ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0 main_tb
    LEFT JOIN request_log
        ON main_tb.search_id = request_log.search_id
    WHERE p_date = '${date}'
      AND zone = '{{zone}}'
    GROUP BY
        main_tb.search_id,
        CASE WHEN app_id IN (573733, 921108) THEN 'toko_mall' ELSE search_tab END,
        search_new_source
)
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_metrics_di_utc0
PARTITION (p_date = '${date}', zone = '{{zone}}')
SELECT
    sum(user_side_g_pos_0_to_3_ads_show_count) AS user_side_g_pos_0_to_3_ads_show_count,
    sum(user_side_g_pos_4_plus_ads_show_count) AS user_side_g_pos_4_plus_ads_show_count,
    sum(position_0_to_3_search_result_show_cnt) AS position_0_to_3_search_result_show_cnt,
    sum(position_4_plus_search_result_show_cnt) AS position_4_plus_search_result_show_cnt,
    nvl(count(if(show_count - pseudo_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0) AS ad_show_pv_without_pseudo_ads,
    sum(roi2_ads_show_count) AS roi2_ads_show_count,
    -- 有单独伪广告计费部分 pseudo_ads_show_count-pseudo_ads_show_count_no_lift1
    nvl(count(IF(pseudo_ads_show_count - pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0) AS ad_show_pv_with_pseduo_ads_lift1,
    -- 有roi2 下计费+ normal_ads 部分
    nvl(count(IF(roi2_ads_show_count - pseudo_ads_show_count_no_lift1 > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0) AS ad_show_pv_with_roi2_ads_lift1,
    sum(g_pos_0_to_5_shop_soft_ads_show_count) AS g_pos_0_to_5_shop_soft_ads_show_count,
    sum(shop_soft_ads_show_count) AS shop_soft_ads_show_count,
    sum(shop_soft_ads_click_count) AS shop_soft_ads_click_count,
    sum(shop_soft_ads_convert_count) AS shop_soft_ads_convert_count,
    sum(shop_soft_ads_dollar_cost) AS shop_soft_ads_dollar_cost,
    -- 1.去重后只出了一个广告
    -- 2.是shop_ads广告,且该广告是pseudo ads (pseudo ads show>0)
    -- 3.是shop_ads广告,且该广告是normal ads (pseudo ads show=0)
    nvl(count(if(show_num = 1 AND shop_ads_show_num = 1 AND pseudo_ads_show_count > 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0) AS single_ad_show_pv_shop_pseudo,
    nvl(count(if(show_num = 1 AND shop_ads_show_num = 1 AND pseudo_ads_show_count = 0 AND is_valid_request = 1, main_tb.search_id, NULL)), 0) AS single_ad_show_pv_shop_normal
FROM main_tb;
