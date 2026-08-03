SET spark.driver.memory=60G;
set spark.driver.cores=8;
set spark.executor.memory=60g;
set tqs.pbo.overwrite.enabled=false;
set spark.executor.memoryOverhead=8192;
set spark.executor.cores=4;
set spark.dynamicAllocation.maxExecutors=500;

-- 先聚合到广告位置粒度，避免同一广告位置多行影响 lag 计算
with ad_pos_base as (
    select
        p_date
        , req_id
        , search_id
        , search_tab
        , inner_search_id
        , search_new_source
        , country_code
        , rit
        , case 
            when rit in (11180531,11233531,10259531) then '综搜外流' --rit有变
            when rit in (11180530,11233530,10259530) then '综搜内流' --rit有变
        end as channel
        , if(dimension_data['search_format_type'] = 5, g_pos - 1, g_pos) as g_pos
        , user_id
        , trim(lower(query)) as query
        , sum(show_count) as show_count
        , sum(send_count) as send_count
        , sum(click_count) as click_count
        , sum(convert_count) as convert_count
        , sum(skan_convert_count) as skan_convert_count
        , sum(dollar_cost) as dollar_cost
    from ad_dwd.dwd_overseas_search_stats_hourly
    where p_date between '${date-1}' AND '${date-1}' 
        and label = 'show'
        and show_count > 0
        and (roi2_ad_type!=2 or roi2_ad_type is null)
        and system_origin not in ('51')
        and is_soft_ad = 0
        and user_id > 0
        and rit in (11180530, 11233530, 11180531, 11233531,10259531,10259530)--rit有变
        --and country_code in ('ID','MY','PH','SG','TH','VN')
    group by
        p_date
        , req_id
        , search_id
        , search_tab
        , inner_search_id
        , search_new_source
        , country_code
        , rit
        , case 
            when rit in (11180531,11233531,10259531) then '综搜外流' --rit有变
            when rit in (11180530,11233530,10259530) then '综搜内流' --rit有变
        end
        , if(dimension_data['search_format_type'] = 5, g_pos - 1, g_pos)
        , user_id
        , trim(lower(query))
),

ad_gap_status as (
    select   
        p_date
        , req_id
        , search_id
        , country_code
        , channel
        , g_pos
        , g_pos - before_ad_pos as ad_gap
        , sum(show_count) as show_count
        , count(distinct search_id) as search_pv
        , null as start_position
        , sum(dollar_cost) as dollar_cost
        , 0 as detection_uv
        , 0 as is_contain_pseudo
        , user_id 
        , query
    from (
        select
            p_date
            , req_id
            , search_id
            , search_tab
            , inner_search_id
            , search_new_source
            , country_code
            , rit
            , channel
            , g_pos
            , lag(g_pos, 1) over (
                partition by search_id, search_tab, rit, inner_search_id 
                order by g_pos
            ) as before_ad_pos
            , show_count
            , send_count
            , click_count
            , convert_count
            , skan_convert_count
            , dollar_cost
            , user_id
            , query
        from ad_pos_base
    )
    group by
        p_date
        , req_id
        , search_id
        , country_code
        , channel
        , user_id
        , query
        , g_pos
        , g_pos - before_ad_pos
),

output as (
    select 
        channel as search_new_source
        ,country_code
        ,app_code
        -- , vid
        , case 
            when nvl(ad_cnt,0)=0 then '无广'
            when nvl(ad_cnt,0)=1 then '仅1条广告'
            when ad_gap_final >= 10 then '10+'
            else cast(ad_gap_final as string)
        end as pv_min_gap
        , IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent
        , is_local_service_poi_strong_intent
        , count(search_id) as search_pv
        , count(distinct user_id) as detection_uv
    from 
    (
        select 
            a.search_id 
            , a.channel 
            , a.app_code
            , a.country_code
            , ecom_intent_cate
            , is_local_service_poi_strong_intent
            , max(ad_cnt) as ad_cnt 
            , min(if(ad_gap_final=-2, null, ad_gap_final)) as ad_gap_final
            --, min(ad_gap_final) as ad_gap_final
            , max(a.query) as query 
            , max(a.user_id) as user_id 
            -- , max(vid) as vid 
            -- , sum(show_count) as show_count
        from 
        (
            select 
                search_id
                , user_id 
                , app_id AS app_code
                , country AS country_code
                , trim(lower(query)) as query 
                , case 
                    when is_inner=0 then '综搜外流' 
                    when is_inner=1 then '综搜内流' 
                    --when rit in (11180532, 11233532, 11180533, 11233533, 11180534, 11233534) then '垂搜'
                end as channel
            from dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
            where date BETWEEN '${date-1}' AND '${date-1}' 
                and channel IN ('musically_general', 'tiktok_general')
            group by 
                search_id
                , user_id
                , app_id
                , country
                , trim(lower(query))
                , case 
                    when is_inner=0 then '综搜外流' 
                    when is_inner=1 then '综搜内流' 
                end
        ) a 
        left join 
        (
            select 
                p_date
                , req_id
                , search_id
                , channel
                , country_code
                , g_pos
                , user_id
                , query
                , coalesce(ad_gap-1 , -2) as ad_gap_final
                , sum(show_count) as show_count
            from ad_gap_status
            where ad_gap != 0
            group by 
                p_date
                , req_id
                , search_id
                , channel
                , country_code
                , g_pos
                , ad_gap_final
                , user_id
                , query
        ) b 
        on a.search_id=b.search_id 
            and a.channel=b.channel 
        left join 
        (
            select
                search_id
                , channel
                , count(distinct g_pos) as ad_cnt
            from ad_gap_status
            where show_count > 0
            group by 
                search_id
                , channel
        ) c 
        on a.search_id=c.search_id 
            and a.channel=c.channel 
        left join 
        (
            select 
                search_id
                ,max(ecom_intent_cate) as ecom_intent_cate
                ,max(is_local_service_poi_strong_intent) as is_local_service_poi_strong_intent
            from ad_dim.dim_search_session_info_di_utc0
            where p_date = '${date-1}'
            group by 
                search_id
        ) intent
        on a.search_id=intent.search_id 
        group by 
            a.search_id 
            , a.channel
            , a.app_code
            , a.country_code
            , ecom_intent_cate
            , is_local_service_poi_strong_intent
    ) tt 
    group by 
        channel
        , app_code
        , country_code
        , case 
            when nvl(ad_cnt,0)=0 then '无广'
            when nvl(ad_cnt,0)=1 then '仅1条广告'
            when ad_gap_final >= 10 then '10+'
            else cast(ad_gap_final as string)
        end
        , ecom_intent_cate
        , is_local_service_poi_strong_intent
)

select 
    *
from output;