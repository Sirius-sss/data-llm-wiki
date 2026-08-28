-- ********************************************************************
-- Author: liuhaotian.leeyx
-- CreateTime: 2024-04-17 07:17:27
-- Description: 
-- Update: Task Update Description
-- ********************************************************************



INSERT OVERWRITE TABLE ad_dwd.dwd_search_traffic_ad_stats_di_utc0 PARTITION (p_date = '${date}', zone = '{{zone}}')
SELECT   core.search_id
        ,core.query
        ,core.search_tab
        ,core.search_new_source
        ,core.creative_id
        ,core.ad_id
        ,core.campaign_id
        ,core.advertiser_id
        ,core.country_code
        ,core.app_code
        ,core.rit
        ,core.g_pos
        ,core.dedicate_type
        ,core.ad_type
        ,core.pricing_type
        ,core.classify
        ,core.image_mode
        ,core.objective_type
        ,core.account_id
        ,core.account_name
        ,label_level1
        ,label_level2
        ,label_level3
        ,dim_ad_info.product_level3
        ,dim_ad_info.product_level4
        ,dim_ad_info.product_level5
        ,dim_ad_info.search_delivery_type
        ,has_brand_intent
        ,lvl1_cate_name
        ,lvl2_cate_name
        ,lvl3_cate_name
        ,if(request_log.search_id is not null, 1, 0)  as is_vaild_request
        ,ecom_intent_cate
        ,dollar_cost
        ,bpm_dollar_cost
        ,bpm_dollar_credit_cost
        ,bpm_dollar_grant_cost
        ,bpm_dollar_prepay_cost
        ,bpm_dollar_rebate_cost
        ,send_count
        ,show_count
        ,click_count
        ,convert_count
        ,ads_direct_gmv
        ,ads_gmv
        ,detection_uv
        ,if(
             core.search_tab = 'inner_flow_video'
             ,nvl(
                 dim_session.search_tab
                 ,case  when l3_traffic_placement = 'TikTok-Main-T' then 'tiktok_general' 
                        when l3_traffic_placement = 'TikTok-Main-M' then 'musically_general' 
                 end
             )
             ,null
         )                                           as outer_search_tab
        ,nvl(
             dim_session.is_active_search
             ,if(core.search_new_source in ('normal_search', 'search_sug', 'search_history', 'voice_input','interest_point_module'), 1, 0)
         )                                           as is_active_search --优先取用户侧加工好的字段，如果取不到用广告的source进行相同逻辑加工兜底
        ,dim_ad_info.shop_monetization_ads_format
        ,no_roi2_send
        ,search_format_type
        ,dim_ad_info.product_level1
        ,dim_ad_info.product_level2
        ,dim_session.is_experience_intent 
        ,dim_ad_info.system_origin
        --- 新增行业分类
        ,dim_ad_info.l1_vertical_tag
        ,dim_ad_info.l2_vertical_tag
        ,dim_ad_info.l3_vertical_tag
        ,dim_ad_info.l4_vertical_tag
        ,ad_dwa.sdf_l1_reporting_tag_all_product_v2(
             dim_app.l1_traffic_placement
             ,dim_ad_info.l1_product_tag
             ,dim_ad_info.l2_product_tag
             ,dim_ad_info.l3_product_tag
             ,dim_ad_info.l4_product_tag
             ,dim_ad_info.industry_name_v4_level0
             ,dim_ad_info.industry_name_v4_level1
             ,dim_ad_info.industry_name_v4_level2
             ,dim_ad_info.industry_name_v4_level3
             ,dim_ad_info.industry_name_v4_level4
             ,core.classify
         )                                                                                                                                       as reporting_tag_l1_historical
        ,ad_dwa.sdf_l2_reporting_tag_all_product_v2(
             dim_app.l1_traffic_placement
             ,dim_ad_info.l1_product_tag
             ,dim_ad_info.l2_product_tag
             ,dim_ad_info.l3_product_tag
             ,dim_ad_info.l4_product_tag
             ,dim_ad_info.industry_name_v4_level0
             ,dim_ad_info.industry_name_v4_level1
             ,dim_ad_info.industry_name_v4_level2
             ,dim_ad_info.industry_name_v4_level3
             ,dim_ad_info.industry_name_v4_level4
             ,core.classify
         )                                                                                                                                       as reporting_tag_l2_historical
        ,ad_dwa.sdf_l3_reporting_tag_all_product_v2(
             dim_app.l1_traffic_placement
             ,dim_ad_info.l1_product_tag
             ,dim_ad_info.l2_product_tag
             ,dim_ad_info.l3_product_tag
             ,dim_ad_info.l4_product_tag
             ,dim_ad_info.industry_name_v4_level0
             ,dim_ad_info.industry_name_v4_level1
             ,dim_ad_info.industry_name_v4_level2
             ,dim_ad_info.industry_name_v4_level3
             ,dim_ad_info.industry_name_v4_level4
             ,core.classify
         )                                                                                                                                       as reporting_tag_l3_historical
        ,core.shop_card_ads_show_count
        ,core.shop_card_ads_dollar_cost
        ,core.shop_card_ads_dollar_grant_cost
        ,core.sub_ad_position
        ,dim_ad_info.roi2_ad_type
        ,dim_ad_info.shop_automation_type
        ,dim_session.is_local_service_poi_strong_intent
        ,dim_ad_info.l1_product_tag
        ,dim_ad_info.l2_product_tag
        ,dim_ad_info.l3_product_tag
        ,dim_ad_info.l4_product_tag
        ,dim_ad_info.is_enable_catalog
        ,dim_app.l1_traffic_placement
        ,dim_app.l2_traffic_placement
        ,dim_app.l3_traffic_placement
        ,dim_app.l4_traffic_placement
        ,aggregate_ad_pos
        ,search_outflow_addon_format_type
        ,dim_ad_info.industry_name_v4_level0
        ,dim_ad_info.industry_name_v4_level1
        ,dim_ad_info.industry_name_v4_level2
        ,dim_ad_info.industry_name_v4_level3
        ,dim_ad_info.industry_name_v4_level4
        ,nvl(dim_session.is_textnet_travel, 0) as is_textnet_travel
        ,nvl(dim_session.is_textnet_hotel, 0) as is_textnet_hotel
FROM    (
            SELECT   search_id
                    ,query
                    ,search_tab
                    ,g_pos
                    ,search_new_source
                    ,creative_id
                    ,ad_id
                    ,campaign_id
                    ,advertiser_id
                    ,country_code
                    ,app_code
                    ,rit
                    ,dedicate_type
                    ,ad_type
                    ,pricing_type
                    ,classify
                    ,image_mode
                    ,objective_type
                    ,account_id
                    ,account_name
                    ,sum(dollar_cost) as dollar_cost
                    ,sum(bpm_dollar_cost) as bpm_dollar_cost
                    ,sum(bpm_dollar_credit_cost) as bpm_dollar_credit_cost
                    ,sum(bpm_dollar_grant_cost) as bpm_dollar_grant_cost
                    ,sum(bpm_dollar_prepay_cost) as bpm_dollar_prepay_cost
                    ,sum(bpm_dollar_rebate_cost) as bpm_dollar_rebate_cost
                    ,sum(send_count) as send_count
                    ,sum(show_count) as show_count
                    ,sum(click_count) as click_count
                    ,sum(convert_count) as convert_count
                    ,sum(ads_direct_gmv) as ads_direct_gmv
                    ,sum(ads_gmv) as ads_gmv
                    ,no_roi2_send
                    ,search_format_type
                    --- 店铺卡样式广告show
                    ,sum(if(search_format_type in (14,8),show_count,0)) as shop_card_ads_show_count
                    ,sum(if(search_format_type in (14,8),bpm_dollar_cost,0)) as shop_card_ads_dollar_cost
                    ,sum(if(search_format_type in (14,8),bpm_dollar_grant_cost,0)) as shop_card_ads_dollar_grant_cost     
                    ,sub_ad_position  --IAC（内流聚合卡），卡内位置（1/2/3）
                    ,aggregate_ad_pos  --PAC（内流聚合卡），卡内位置（0/1/2/3）
                    ,search_outflow_addon_format_type
            FROM    ad_dwd.dwd_overseas_search_overture_detail_daily_utc0
            WHERE   p_date = '${date}'
            group by search_id
                    ,query
                    ,search_tab
                    ,g_pos
                    ,search_new_source
                    ,creative_id
                    ,ad_id
                    ,campaign_id
                    ,advertiser_id
                    ,country_code
                    ,app_code
                    ,rit
                    ,dedicate_type
                    ,ad_type
                    ,pricing_type
                    ,classify
                    ,image_mode
                    ,objective_type
                    ,account_id
                    ,account_name
                    ,no_roi2_send
                    ,search_format_type
                    ,sub_ad_position
                    ,aggregate_ad_pos
                    ,search_outflow_addon_format_type
        ) core
LEFT JOIN
        (
            SELECT   ad_id
                    ,search_delivery_type
                    -- ,detection_uv
                    ,system_origin
                    ,roi2_ad_type
                    ,shop_automation_type
                    ,product_level1
                    ,product_level2
                    ,product_level3
                    ,product_level4
                    ,product_level5
                    ,shop_monetization_ads_format
                    ,is_enable_catalog
                    ,l1_product_tag
                    ,l2_product_tag
                    ,l3_product_tag
                    ,l4_product_tag
                    ,l1_vertical_tag
                    ,l2_vertical_tag
                    ,l3_vertical_tag
                    ,l4_vertical_tag
                    ,industry_name_v4_level0
                    ,industry_name_v4_level1
                    ,industry_name_v4_level2
                    ,industry_name_v4_level3
                    ,industry_name_v4_level4
            FROM    ad_dim.dim_search_ad_info_df_utc0
            WHERE   p_date = '${date}'
        ) dim_ad_info
ON      core.ad_id = dim_ad_info.ad_id
left join
        (
            select   search_id
                    ,label_level1
                    ,label_level2
                    ,label_level3
                    ,ecom_intent_cate
                    ,has_brand_intent
                    ,lvl1_cate_name
                    ,lvl2_cate_name
                    ,lvl3_cate_name
                    ,search_tab
                    ,is_active_search
                    ,is_experience_intent   --经验决策意图
                    ,is_local_service_poi_strong_intent -- 生服
                    ,is_textnet_travel
                    ,is_textnet_hotel
            from    ad_dim.dim_search_session_info_di_utc0
            where   p_date = '${date}'
            and     zone = '{{zone}}'
        ) dim_session
on      core.search_id = dim_session.search_id
left join
        (
                select  distinct search_id
                from    ad_dwi.dwi_overseas_search_adengine_request_log_hourly
                where   p_date = '${date}'
        )request_log
ON      core.search_id = request_log.search_id
LEFT JOIN
        (
            SELECT   app_code
                    ,l1_traffic_placement
                    ,l2_traffic_placement
                    ,l3_traffic_placement
                    ,l4_traffic_placement
            FROM    ad_dim.dim_overseas_pub_app
            WHERE   p_date = '${date}'
        ) dim_app
ON      core.app_code = dim_app.app_code
left join
        (
            select  ad_id
                    ,detection_uv
            from    ad_dim.dim_overseas_ad
            where   p_date = '${date}'
        ) dim_ad
on      core.ad_id = dim_ad.ad_id