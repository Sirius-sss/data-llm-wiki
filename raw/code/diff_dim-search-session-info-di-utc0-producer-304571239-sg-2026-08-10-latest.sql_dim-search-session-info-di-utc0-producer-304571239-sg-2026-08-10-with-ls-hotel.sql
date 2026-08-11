-- ********************************************************************
-- Author: liuhaotian.leeyx
-- CreateTime: 2024-04-29 06:30:42
-- Description: 
-- Update: Task Update Description
-- ********************************************************************

insert overwrite table ad_dim.dim_search_session_info_di_utc0 partition (p_date = '${date}', zone = '{{zone}}')
select   session_tb.search_id
        ,app_id                                                as app_code
        ,is_active_search
        ,label_level1
        ,label_level2
        ,label_level3
        ,if(brand_name is not null and brand_name <> '', 1, 0) as has_brand_intent
        ,lvl1_cate_name
        ,lvl2_cate_name
        ,lvl3_cate_name
        ,ecom_intent_cate
        ,session_tb.query
        ,search_tab
        ,country_code
        ,user_id
        ,label_level4
        ,label_level5
        ,query_lang
        ,ip_country_name
        ,ip_subdivision_name
        ,ip_city_name
        ,is_experience_intent 
        ,authority_doc_cnt
        ,is_local_service_poi_strong_intent
        ,is_time_sensitive_intent
        ,search_new_source
        --query电商类目Info，需要再解析。类目参考https://bytedance.larkoffice.com/sheets/HQlssVjbPhFiumtB52BcrdJynse?sheet=WZHo7v
        ,query_category_list
        ,query_category_list_3level
        ,query_category_list_7level
        ,get_json_object(query_category_list,'$.root_ctg_name')     as query_category_list_level1_name --对应一级类目
        ,get_json_object(query_category_list,'$.second_ctg_name')   as query_category_list_level2_name--对应二级类目
        ,get_json_object(query_category_list,'$.leaf_ctg_name')     as query_category_list_level3_name --对应三级类目
        ,nvl(is_textnet_travel, 0)                                  as is_textnet_travel
        ,device_id
        ,nvl(is_ls_hotel_query, 0)                                  as is_ls_hotel_query
from    (
            select   search_id
                    ,query
                    ,channel                             as search_tab
                    ,is_active_search
                    ,app_id
                    ,split(query_category_full, '>>')[0] as label_level1 --1级分类
                    ,split(query_category_full, '>>')[1] as label_level2 --2级分类
                    ,split(query_category_full, '>>')[2] as label_level3 --3级分类
                    ,split(query_category_full, '>>')[3] as label_level4 --4级分类
                    ,split(query_category_full, '>>')[4] as label_level5 --5级分类
                    ,case when query_intent_v2 like '%shop%'  then 'shop_intent'
                          when query_intent_v2 like '%addr%' then 'addr_intent'
                          when query_intent_v2 like '%ecom2%' then 'strong_intent'
                          when query_intent_v2 like '%ecom%' then 'weak_intent'
                          else null
                     end                                 as ecom_intent_cate
                    ,country as country_code
                    ,user_id
                    ,query_lang
                    ,ip_country_name
                    ,ip_subdivision_name
                    ,ip_city_name
                    ,case when nvl(experience_intent_strength,0) > 0.6 then 1 else 0 end as is_experience_intent
                    ,new_source as search_new_source
                    ,device_id
            from    dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d
            where   date = '${date}'
            and     is_spam_user = 0
        ) session_tb
left join
        (
            select   search_id
                    ,get_json_object(get_json_object(search_extra, '$.query_brand'), '$.brand_name') as brand_name
                    -- 把 array 转成字符串，-- 正则提取最后的数字N，need_authority_for_ad_cnt_N，参考文档：https://bytedance.sg.larkoffice.com/docx/Y2A3dycLRobtQbxoParlzm6ygDe
                    ,regexp_extract(concat_ws(',',extra_flags),'#need_authority_for_ad_cnt_(\\d+)',1) as authority_doc_cnt 
                    ,get_json_object(get_json_object(search_extra, '$.extra'), '$.query_category_list')         as query_category_list -- 三级类目
                    ,get_json_object(get_json_object(search_extra, '$.extra'), '$.query_category_list_3level')  as query_category_list_3level -- 七级类目截断的三级类目，目前仅TTP生效
                    ,get_json_object(get_json_object(search_extra, '$.extra'), '$.query_category_list_7level')  as query_category_list_7level-- 七级类目，目前仅TTP生效
            from    dw_ies_search.dim_mt_tiktok_search_session_info_di
            where   date = '${date}'
        ) dim_session
on      session_tb.search_id = dim_session.search_id
left join
        (
            select   query
                    ,max(lvl1_cate_name) as lvl1_cate_name
                    ,max(lvl2_cate_name) as lvl2_cate_name
                    ,max(lvl3_cate_name) as lvl3_cate_name
            from    ecom.dwm_flw_search_query_category_info_di
            where   date = '${date}'
            group by
                    query
        ) query_cate
on      session_tb.query = query_cate.query
left join 
        (
            select
                search_id
            , max(is_local_service_poi_strong_intent) as is_local_service_poi_strong_intent -- 生服意图 
            , max(is_time_sensitive_intent)  as  is_time_sensitive_intent                   -- 热点意图
            , max(case when is_spam_user = 0 and is_realizable_search = 1 and local_service_intent = 'strong' and local_service_todo_model in ('Accommodation', 'Travel') then 1 else 0 end) as is_textnet_travel
            , max(case when is_spam_user = 0 and is_realizable_search = 1 and local_service_intent = 'strong' and local_service_todo_model = 'Accommodation' then 1 else 0 end) as is_ls_hotel_query
            from dw_ies_search.dwm_log_cons_query_intents_di
            where date = '${date}'
            group by search_id 
        ) query_intents
on      session_tb.search_id = query_intents.search_id
