-- ********************************************************************
-- Author: gezhipeng
-- CreateTime: 2025-08-18 07:45:34
-- Description:
-- Update: Task Update Description
-- ********************************************************************

INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
SELECT
    query ,
    search_tab,
    is_active_search,
    country_code,
    l200d_search_pv,
    l200d_ad_request_pv,
    l200d_show_valid_pv,
    l200d_bpm_dollar_cost,
    l200d_bpm_dollar_grant_cost,
    l200d_send_count,
    l200d_show_count,
    l200d_click_count,
    l200d_convert_count,

    l199d_search_pv,
    l199d_ad_request_pv,
    l199d_show_valid_pv,
    l199d_bpm_dollar_cost,
    l199d_bpm_dollar_grant_cost,
    l199d_send_count,
    l199d_show_count,
    l199d_click_count,
    l199d_convert_count,

    least(l199d_uid_count,l200d_uid_count) as detection_uv
from 
(
    SELECT  
            lower(query) as query,
            search_tab,
            is_active_search,
            country_code,
            -- 近200天指标计算
            COUNT(IF(is_l200d = 1 AND is_user_search = 1, search_id, NULL)) AS l200d_search_pv,
            COUNT(IF(is_l200d = 1 AND is_ad_search = 1, search_id, NULL)) AS l200d_ad_request_pv,
            COUNT(IF(is_l200d = 1 AND is_valid_request = 1 AND show_count > 0, search_id, NULL)) AS l200d_show_valid_pv,
            SUM(IF(is_l200d = 1, bpm_dollar_cost, 0)) AS l200d_bpm_dollar_cost,
            SUM(IF(is_l200d = 1, bpm_dollar_grant_cost, 0)) AS l200d_bpm_dollar_grant_cost,
            SUM(IF(is_l200d = 1, send_count, 0)) AS l200d_send_count,
            SUM(IF(is_l200d = 1, show_count, 0)) AS l200d_show_count,
            SUM(IF(is_l200d = 1, click_count, 0)) AS l200d_click_count,
            SUM(IF(is_l200d = 1, convert_count, 0)) AS l200d_convert_count,
            
            -- 近199天指标计算
            COUNT(IF(is_l199d = 1 AND is_user_search = 1, search_id, NULL)) AS l199d_search_pv,
            COUNT(IF(is_l199d = 1 AND is_ad_search = 1, search_id, NULL)) AS l199d_ad_request_pv,
            COUNT(IF(is_l199d = 1 AND is_valid_request = 1 AND show_count > 0, search_id, NULL)) AS l199d_show_valid_pv,
            SUM(IF(is_l199d = 1, bpm_dollar_cost, 0)) AS l199d_bpm_dollar_cost,
            SUM(IF(is_l199d = 1, bpm_dollar_grant_cost, 0)) AS l199d_bpm_dollar_grant_cost,
            SUM(IF(is_l199d = 1, send_count, 0)) AS l199d_send_count,
            SUM(IF(is_l199d = 1, show_count, 0)) AS l199d_show_count,
            SUM(IF(is_l199d = 1, click_count, 0)) AS l199d_click_count,
            SUM(IF(is_l199d = 1, convert_count, 0)) AS l199d_convert_count,
            
            -- 用户去重计算（预聚合层处理，减少最终计算量）
            approx_count_distinct(IF(is_l199d = 1, uid, NULL)) AS l199d_uid_count,
            approx_count_distinct(IF(is_l200d = 1, uid, NULL)) AS l200d_uid_count
        FROM (
            SELECT  
                query,
                search_tab,
                IF(search_new_source IN ('normal_search','search_sug','search_history','voice_input','interest_point_module'), 1, 0) AS is_active_search,
                country_code,
                is_user_search,
                is_ad_search,
                is_valid_request,
                show_count,
                bpm_dollar_cost,
                bpm_dollar_grant_cost,
                send_count,
                click_count,
                convert_count,
                search_id,
                uid,
                p_date,
                CASE WHEN p_date BETWEEN '${date-199}' AND '${date}' THEN 1 ELSE 0 END AS is_l200d,
                CASE WHEN p_date BETWEEN '${date-199}' AND '${date-1}' THEN 1 ELSE 0 END AS is_l199d
            FROM ad_dwd.dwd_overseas_search_pv_detail_daily_utc0
            WHERE p_date BETWEEN '${date-199}' AND '${date}'
            ) AS base_data  
        GROUP BY lower(query), search_tab, is_active_search, country_code
)t 
;




