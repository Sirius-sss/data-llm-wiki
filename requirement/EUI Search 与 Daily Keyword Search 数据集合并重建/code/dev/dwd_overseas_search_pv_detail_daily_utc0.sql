set spark.executor.memory=16g;
set spark.executor.cores=4;
set spark.network.timeout=300;
set spark.sql.orc.adaptiveFileSplit=true;
set spark.sql.parquet.adaptiveFileSplit=true;
set spark.sql.files.blockLocationAgnostic=true;
set spark.sql.adaptive.maxNumPostShufflePartitions=4000;
set spark.dynamicAllocation.maxExecutors=2000;
set spark.sql.adaptive.enabled=true;
set spark.sql.fragPartition.compactEnabled=true;
set spark.sql.fragPartition.threshold=429496729;
set spark.sql.fragPartition.expectedBytes=536870912;
set spark.sql.fragPartition.maxShuffleBytes=16106127360;
set spark.sql.fragPartition.maxFileNumPerTask=16;
set spark.driver.memory=12g;

with user_search as (
    select   search_id
            ,query
            ,search_tab
            ,search_new_source
            ,app_name_en
            ,app_code
            ,app_version
            ,platform
            ,ac
            ,os_version
            ,city_name
            ,user_search_part.country_code as country_code
            ,country_name_en
            ,region_id
            ,region_name_en
            ,is_spam_user
            ,device_id
            ,'null'                        as vids
            ,uid
            ,query_lang
            ,is_search_after_feed
            ,is_realizable_search
            ,is_search_person
    from    (
                select   search_id
                        ,query
                        ,channel    as search_tab
                        ,new_source as search_new_source
                        ,app_name   as app_name_en
                        ,app_id     as app_code
                        ,app_version
                        ,os_name    as platform
                        ,'null'     as ac
                        ,os_version
                        ,city       as city_name
                        ,device_id
                        ,user_id    as uid
                        ,country    as country_code
                        ,is_spam_user
                        ,query_lang
                        ,COALESCE(is_search_after_feed, 0) AS is_search_after_feed
                        ,COALESCE(is_realizable_search, 0) AS is_realizable_search
                        ,COALESCE(is_search_person, 0)     AS is_search_person
                from    dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d
                where   date = '${date}'
            ) user_search_part
    left join
            (
                select   country_code_alpha_2 as country_code
                        ,country_name_en
                        ,ad_region_en         as region_name_en
                        ,ad_region_id         as region_id
                from    ad_dim.dim_overseas_pub_country_code_relation_utc0
                where   p_date = '${date}'
            ) dim_country
    on      user_search_part.country_code = dim_country.country_code
)
,ad_search as (
    select   stats_part.search_id
            ,query
            ,search_new_source
            ,search_tab
            ,if(req_part.search_id is not null, 1, null) as is_valid
            ,uid
            ,device_id
            ,is_brand_word
    from    (
                select  search_id
                from    ad_dwi.dwi_overseas_search_adengine_request_log_hourly
                where   p_date = '${date}'
                group by
                        search_id
            ) req_part
    right join
            (
                select   search_id
                        ,max(query)             as query
                        ,max(search_tab)        as search_tab
                        ,max(search_new_source) as search_new_source
                        ,max(uid)               as uid
                        ,max(device_id)         as device_id
                        ,max(is_brand_word)     as is_brand_word
                from    ad_dwd.dwd_overseas_search_stats_hourly
                where   p_date = '${date}'
                group by
                        search_id
            ) stats_part
    on      req_part.search_id = stats_part.search_id
)
,ad_behavior as (
    select   t1.search_id
            ,ad_type
            ,query
            ,search_tab
            ,search_new_source
            ,app_name_en
            ,app_code
            ,platform
            ,ac
            ,os_version
            ,city_name
            ,country_code
            ,country_name_en
            ,region_id
            ,region_name_en
            ,rit
            ,inventory_type
            ,bi_inventory_type
            ,send_count
            ,show_count
            ,click_count
            ,convert_count
            ,cost
            ,dollar_cost
            ,real_cost
            ,dollar_real_cost
            ,bpm_dollar_cost
            ,prepay_cost
            ,credit_cost
            ,rebate_cost
            ,grant_cost
            ,bpm_dollar_prepay_cost
            ,bpm_dollar_credit_cost
            ,bpm_dollar_rebate_cost
            ,bpm_dollar_grant_cost
            ,viewable_impression_count
            ,active_register_count
            ,active_pay_count
            ,valid_play_count
            ,active_count
            ,advertiser_id
            ,campaign_id
            ,ad_id
            ,creative_id
            ,account_id
            ,uid
            ,device_id
            ,is_brand_word
            ,objective_type
            ,ads_direct_gmv
            ,ads_gmv
            ,shop_vsa_show_count
            ,shop_psa_show_count
            ,shop_lsa_show_count
            ,shop_ads_show_count
            ,shop_vsa_bpm_dollar_cost
            ,shop_psa_bpm_dollar_cost
            ,shop_lsa_bpm_dollar_cost
            ,shop_ads_bpm_dollar_cost
            ,shop_vsa_bpm_dollar_grant_cost
            ,shop_psa_bpm_dollar_grant_cost
            ,shop_lsa_bpm_dollar_grant_cost
            ,shop_ads_bpm_dollar_grant_cost
            ,g_pos_0_shop_vsa_bpm_dollar_cost
            ,g_pos_0_shop_psa_bpm_dollar_cost
            ,g_pos_0_shop_lsa_bpm_dollar_cost
            ,g_pos_0_shop_vsa_bpm_dollar_grant_cost
            ,g_pos_0_shop_psa_bpm_dollar_grant_cost
            ,g_pos_0_shop_lsa_bpm_dollar_grant_cost
            ,g_pos_0_shop_vsa_show_count
            ,g_pos_0_shop_psa_show_count
            ,g_pos_0_shop_lsa_show_count
            ,g_pos_0_to_3_shop_vsa_bpm_dollar_cost
            ,g_pos_0_to_3_shop_psa_bpm_dollar_cost
            ,g_pos_0_to_3_shop_lsa_bpm_dollar_cost
            ,g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost
            ,g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost
            ,g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost
            ,g_pos_0_to_3_shop_vsa_show_count
            ,g_pos_0_to_3_shop_psa_show_count
            ,g_pos_0_to_3_shop_lsa_show_count
            ,g_pos_0_show_count
            ,g_pos_0_bpm_dollar_cost
            ,g_pos_0_bpm_dollar_grant_cost
            ,g_pos_0_click_count
            ,g_pos_0_shop_ads_show_count
            ,g_pos_0_shop_ads_bpm_dollar_cost
            ,g_pos_0_shop_ads_bpm_dollar_grant_cost
            ,g_pos_0_shop_ads_click_count
            ,g_pos_0_non_shop_ads_show_count
            ,g_pos_0_non_shop_ads_bpm_dollar_cost
            ,g_pos_0_non_shop_ads_bpm_dollar_grant_cost
            ,g_pos_0_non_shop_ads_click_count
            ,g_pos_0_brand_ads_show_count
            ,g_pos_0_brand_ads_bpm_dollar_cost
            ,g_pos_0_brand_ads_bpm_dollar_grant_cost
            ,g_pos_0_brand_ads_click_count
            ,ole_ads_show_count
            ,g_pos_0_ole_ads_show_count
            ,g_pos_0_to_3_ole_ads_show_count
            ,g_pos_4_to_9_ole_ads_show_count
            ,g_pos_10_plus_ole_ads_show_count
            ,ole_catalog_ads_show_count
            ,g_pos_0_ole_catalog_ads_show_count
            ,g_pos_0_to_3_ole_catalog_ads_show_count
            ,g_pos_4_to_9_ole_catalog_ads_show_count
            ,g_pos_10_plus_ole_catalog_ads_show_count
            ,ole_non_catalog_ads_show_count
            ,g_pos_0_ole_non_catalog_ads_show_count
            ,g_pos_0_to_3_ole_non_catalog_ads_show_count
            ,g_pos_4_to_9_ole_non_catalog_ads_show_count
            ,g_pos_10_plus_ole_non_catalog_ads_show_count
            ,ole_video_ads_show_count
            ,g_pos_0_ole_video_ads_show_count
            ,g_pos_0_to_3_ole_video_ads_show_count
            ,g_pos_4_to_9_ole_video_ads_show_count
            ,g_pos_10_plus_ole_video_ads_show_count
            ,ole_carousel_ads_show_count
            ,g_pos_0_ole_carousel_ads_show_count
            ,g_pos_0_to_3_ole_carousel_ads_show_count
            ,g_pos_4_to_9_ole_carousel_ads_show_count
            ,g_pos_10_plus_ole_carousel_ads_show_count
            ,ole_ads_dollar_cost
            ,g_pos_0_ole_ads_dollar_cost
            ,g_pos_0_to_3_ole_ads_dollar_cost
            ,g_pos_4_to_9_ole_ads_dollar_cost
            ,g_pos_10_plus_ole_ads_dollar_cost
            ,ole_catalog_ads_dollar_cost
            ,g_pos_0_ole_catalog_ads_dollar_cost
            ,g_pos_0_to_3_ole_catalog_ads_dollar_cost
            ,g_pos_4_to_9_ole_catalog_ads_dollar_cost
            ,g_pos_10_plus_ole_catalog_ads_dollar_cost
            ,ole_non_catalog_ads_dollar_cost
            ,g_pos_0_ole_non_catalog_ads_dollar_cost
            ,g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
            ,g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
            ,g_pos_10_plus_ole_non_catalog_ads_dollar_cost
            ,ole_video_ads_dollar_cost
            ,g_pos_0_ole_video_ads_dollar_cost
            ,g_pos_0_to_3_ole_video_ads_dollar_cost
            ,g_pos_4_to_9_ole_video_ads_dollar_cost
            ,g_pos_10_plus_ole_video_ads_dollar_cost
            ,ole_carousel_ads_dollar_cost
            ,g_pos_0_ole_carousel_ads_dollar_cost
            ,g_pos_0_to_3_ole_carousel_ads_dollar_cost
            ,g_pos_4_to_9_ole_carousel_ads_dollar_cost
            ,g_pos_10_plus_ole_carousel_ads_dollar_cost
            ,ole_ads_dollar_revenue
            ,g_pos_0_ole_ads_dollar_revenue
            ,g_pos_0_to_3_ole_ads_dollar_revenue
            ,g_pos_4_to_9_ole_ads_dollar_revenue
            ,g_pos_10_plus_ole_ads_dollar_revenue
            ,ole_catalog_ads_dollar_revenue
            ,g_pos_0_ole_catalog_ads_dollar_revenue
            ,g_pos_0_to_3_ole_catalog_ads_dollar_revenue
            ,g_pos_4_to_9_ole_catalog_ads_dollar_revenue
            ,g_pos_10_plus_ole_catalog_ads_dollar_revenue
            ,ole_non_catalog_ads_dollar_revenue
            ,g_pos_0_ole_non_catalog_ads_dollar_revenue
            ,g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
            ,g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
            ,g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
            ,ole_video_ads_dollar_revenue
            ,g_pos_0_ole_video_ads_dollar_revenue
            ,g_pos_0_to_3_ole_video_ads_dollar_revenue
            ,g_pos_4_to_9_ole_video_ads_dollar_revenue
            ,g_pos_10_plus_ole_video_ads_dollar_revenue
            ,ole_carousel_ads_dollar_revenue
            ,g_pos_0_ole_carousel_ads_dollar_revenue
            ,g_pos_0_to_3_ole_carousel_ads_dollar_revenue
            ,g_pos_4_to_9_ole_carousel_ads_dollar_revenue
            ,g_pos_10_plus_ole_carousel_ads_dollar_revenue
            ,pseudo_ads_show_count
            ,g_pos_0_pseudo_ads_show_count
            ,g_pos_0_to_3_pseudo_ads_show_count
            ,g_pos_0_to_3_shop_ads_show_count
            ,search_campaign_dollar_revenue
            ,g_pos_0_to_3_show_count
    from    (
                select   search_id
                        ,max(ad_type)                                                                                                            ad_type
                        ,max(query)                                                                                                              as query
                        ,max(search_tab)                                                                                                         as search_tab
                        ,max(search_new_source)                                                                                                  as search_new_source
                        ,max(app_name_en)                                                                                                        as app_name_en
                        ,max(app_code)                                                                                                           as app_code
                        ,max(platform)                                                                                                           as platform
                        ,max(ac)                                                                                                                 as ac
                        ,max(os_version)                                                                                                         as os_version
                        ,max(city_name)                                                                                                          as city_name
                        ,max(country_code)                                                                                                       as country_code
                        ,max(country_name_en)                                                                                                    as country_name_en
                        ,max(region_id)                                                                                                          as region_id
                        ,max(region_name_en)                                                                                                     as region_name_en
                        ,max(rit)                                                                                                                as rit
                        ,max(inventory_type)                                                                                                     as inventory_type
                        ,max(bi_inventory_type)                                                                                                  as bi_inventory_type
                        ,sum(send_count)                                                                                                         as send_count
                        ,sum(show_count)                                                                                                         as show_count
                        ,sum(click_count)                                                                                                        as click_count
                        ,sum(convert_count)                                                                                                      as convert_count
                        ,sum(cost)                                                                                                               as cost
                        ,sum(dollar_cost)                                                                                                        as dollar_cost
                        ,sum(real_cost)                                                                                                          as real_cost
                        ,sum(dollar_real_cost)                                                                                                   as dollar_real_cost
                        ,sum(bpm_dollar_cost)                                                                                                    as bpm_dollar_cost
                        ,sum(prepay_cost)                                                                                                        as prepay_cost
                        ,sum(credit_cost)                                                                                                        as credit_cost
                        ,sum(rebate_cost)                                                                                                        as rebate_cost
                        ,sum(grant_cost)                                                                                                         as grant_cost
                        ,sum(bpm_dollar_prepay_cost)                                                                                             as bpm_dollar_prepay_cost
                        ,sum(bpm_dollar_credit_cost)                                                                                             as bpm_dollar_credit_cost
                        ,sum(bpm_dollar_rebate_cost)                                                                                             as bpm_dollar_rebate_cost
                        ,sum(bpm_dollar_grant_cost)                                                                                              as bpm_dollar_grant_cost
                        ,sum(viewable_impression_count)                                                                                          as viewable_impression_count
                        ,sum(active_register_count)                                                                                              as active_register_count
                        ,sum(active_pay_count)                                                                                                   as active_pay_count
                        ,sum(valid_play_count)                                                                                                   as valid_play_count
                        ,sum(active_count)                                                                                                       as active_count
                        ,max(advertiser_id)                                                                                                      as advertiser_id
                        ,max(campaign_id)                                                                                                        as campaign_id
                        ,max(a.ad_id)                                                                                                            as ad_id
                        ,max(a.creative_id)                                                                                                      as creative_id
                        ,max(account_id)                                                                                                         as account_id
                        ,max(is_brand_word)                                                                                                      as is_brand_word
                        ,max(objective_type)                                                                                                     as objective_type
                        ,sum(ads_direct_gmv)                                                                                                     as ads_direct_gmv
                        ,sum(ads_gmv)                                                                                                            as ads_gmv
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)', show_count, 0))                                                     as shop_vsa_show_count
                        ,sum(if(shop_monetization_ads_format = 'PSA', show_count, 0))                                                            as shop_psa_show_count
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)', show_count, 0))                                                     as shop_lsa_show_count
                        ,sum(if(product_level3 = 'Shop Monetization', show_count, 0))                                                            as shop_ads_show_count
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)', bpm_dollar_cost, 0))                                                as shop_vsa_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'PSA', bpm_dollar_cost, 0))                                                       as shop_psa_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)', bpm_dollar_cost, 0))                                                as shop_lsa_bpm_dollar_cost
                        ,sum(if(product_level3 = 'Shop Monetization', bpm_dollar_cost, 0))                                                       as shop_ads_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)', bpm_dollar_grant_cost, 0))                                          as shop_vsa_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'PSA', bpm_dollar_grant_cost, 0))                                                 as shop_psa_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)', bpm_dollar_grant_cost, 0))                                          as shop_lsa_bpm_dollar_grant_cost
                        ,sum(if(product_level3 = 'Shop Monetization', bpm_dollar_grant_cost, 0))                                                 as shop_ads_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)' and g_pos = 0, bpm_dollar_cost, 0))                                  as g_pos_0_shop_vsa_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'PSA' and g_pos = 0, bpm_dollar_cost, 0))                                         as g_pos_0_shop_psa_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)' and g_pos = 0, bpm_dollar_cost, 0))                                  as g_pos_0_shop_lsa_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)' and g_pos = 0, bpm_dollar_grant_cost, 0))                            as g_pos_0_shop_vsa_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'PSA' and g_pos = 0, bpm_dollar_grant_cost, 0))                                   as g_pos_0_shop_psa_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)' and g_pos = 0, bpm_dollar_grant_cost, 0))                            as g_pos_0_shop_lsa_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)' and g_pos = 0, show_count, 0))                                       as g_pos_0_shop_vsa_show_count
                        ,sum(if(shop_monetization_ads_format = 'PSA' and g_pos = 0, show_count, 0))                                              as g_pos_0_shop_psa_show_count
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)' and g_pos = 0, show_count, 0))                                       as g_pos_0_shop_lsa_show_count
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)' and g_pos >= 0 and g_pos <= 3, bpm_dollar_cost, 0))                  as g_pos_0_to_3_shop_vsa_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'PSA' and g_pos >= 0 and g_pos <= 3, bpm_dollar_cost, 0))                         as g_pos_0_to_3_shop_psa_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)' and g_pos >= 0 and g_pos <= 3, bpm_dollar_cost, 0))                  as g_pos_0_to_3_shop_lsa_bpm_dollar_cost
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)' and g_pos >= 0 and g_pos <= 3, bpm_dollar_grant_cost, 0))            as g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'PSA' and g_pos >= 0 and g_pos <= 3, bpm_dollar_grant_cost, 0))                   as g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)' and g_pos >= 0 and g_pos <= 3, bpm_dollar_grant_cost, 0))            as g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost
                        ,sum(if(shop_monetization_ads_format = 'VSA (shop)' and g_pos >= 0 and g_pos <= 3, show_count, 0))                       as g_pos_0_to_3_shop_vsa_show_count
                        ,sum(if(shop_monetization_ads_format = 'PSA' and g_pos >= 0 and g_pos <= 3, show_count, 0))                              as g_pos_0_to_3_shop_psa_show_count
                        ,sum(if(shop_monetization_ads_format = 'LSA (shop)' and g_pos >= 0 and g_pos <= 3, show_count, 0))                       as g_pos_0_to_3_shop_lsa_show_count
                        ,sum(if(g_pos = 0, show_count, 0))                                                                                       as g_pos_0_show_count
                        ,sum(if(g_pos = 0, bpm_dollar_cost, 0))                                                                                  as g_pos_0_bpm_dollar_cost
                        ,sum(if(g_pos = 0, bpm_dollar_grant_cost, 0))                                                                            as g_pos_0_bpm_dollar_grant_cost
                        -- 20250828 new add ,首位分产品
                        ,sum(if(g_pos = 0, click_count, 0))                                                                                      as g_pos_0_click_count
                        ,sum(if(g_pos = 0 and product_level3 = 'Shop Monetization', show_count, 0))                                              as g_pos_0_shop_ads_show_count
                        ,sum(if(g_pos = 0 and product_level3 = 'Shop Monetization', bpm_dollar_cost, 0))                                         as g_pos_0_shop_ads_bpm_dollar_cost
                        ,sum(if(g_pos = 0 and product_level3 = 'Shop Monetization', bpm_dollar_grant_cost, 0))                                   as g_pos_0_shop_ads_bpm_dollar_grant_cost
                        ,sum(if(g_pos = 0 and product_level3 = 'Shop Monetization', click_count, 0))                                             as g_pos_0_shop_ads_click_count
                        ,sum(if(g_pos = 0 and product_level2 = 'Performance' and product_level3 <> 'Shop Monetization', show_count, 0))          as g_pos_0_non_shop_ads_show_count
                        ,sum(if(g_pos = 0 and product_level2 = 'Performance' and product_level3 <> 'Shop Monetization', bpm_dollar_cost, 0))     as g_pos_0_non_shop_ads_bpm_dollar_cost
                        ,sum(
                             if(g_pos = 0 and product_level2 = 'Performance' and product_level3 <> 'Shop Monetization', bpm_dollar_grant_cost, 0)
                         )                                                                                                                       as g_pos_0_non_shop_ads_bpm_dollar_grant_cost
                        ,sum(if(g_pos = 0 and product_level2 = 'Performance' and product_level3 <> 'Shop Monetization', click_count, 0))         as g_pos_0_non_shop_ads_click_count
                        ,sum(if(g_pos = 0 and product_level2 = 'Branding', show_count, 0))                                                       as g_pos_0_brand_ads_show_count
                        ,sum(if(g_pos = 0 and product_level2 = 'Branding', bpm_dollar_cost, 0))                                                  as g_pos_0_brand_ads_bpm_dollar_cost
                        ,sum(if(g_pos = 0 and product_level2 = 'Branding', bpm_dollar_grant_cost, 0))                                            as g_pos_0_brand_ads_bpm_dollar_grant_cost
                        ,sum(if(g_pos = 0 and product_level2 = 'Branding', click_count, 0))                                                      as g_pos_0_brand_ads_click_count
                        --20251106 新增OLE指标
                        ,sum(if(reporting_tag_l3 in ('Open-Loop'), show_count, 0))                                                               as ole_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0, show_count, 0))                                                 as g_pos_0_ole_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3, show_count, 0))                                 as g_pos_0_to_3_ole_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9, show_count, 0))                                 as g_pos_4_to_9_ole_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10, show_count, 0))                                               as g_pos_10_plus_ole_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and is_enable_catalog = 1, show_count, 0))                                     as ole_catalog_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and is_enable_catalog = 1, show_count, 0))                       as g_pos_0_ole_catalog_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and is_enable_catalog = 1, show_count, 0))       as g_pos_0_to_3_ole_catalog_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and is_enable_catalog = 1, show_count, 0))       as g_pos_4_to_9_ole_catalog_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and is_enable_catalog = 1, show_count, 0))                     as g_pos_10_plus_ole_catalog_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and coalesce(is_enable_catalog, 0) <> 1, show_count, 0))                       as ole_non_catalog_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and coalesce(is_enable_catalog, 0) <> 1, show_count, 0))         as g_pos_0_ole_non_catalog_ads_show_count
                        ,sum(
                             if(
                                 reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and coalesce(is_enable_catalog, 0) <> 1
                                 ,show_count
                                 ,0
                             )
                         )                                                                                                                       as g_pos_0_to_3_ole_non_catalog_ads_show_count
                        ,sum(
                             if(
                                 reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and coalesce(is_enable_catalog, 0) <> 1
                                 ,show_count
                                 ,0
                             )
                         )                                                                                                                       as g_pos_4_to_9_ole_non_catalog_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and coalesce(is_enable_catalog, 0) <> 1, show_count, 0))       as g_pos_10_plus_ole_non_catalog_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and image_mode in (5, 15, 50), show_count, 0))                                 as ole_video_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and image_mode in (5, 15, 50), show_count, 0))                   as g_pos_0_ole_video_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and image_mode in (5, 15, 50), show_count, 0))   as g_pos_0_to_3_ole_video_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and image_mode in (5, 15, 50), show_count, 0))   as g_pos_4_to_9_ole_video_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and image_mode in (5, 15, 50), show_count, 0))                 as g_pos_10_plus_ole_video_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and image_mode = 1004, show_count, 0))                                         as ole_carousel_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and image_mode = 1004, show_count, 0))                           as g_pos_0_ole_carousel_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and image_mode = 1004, show_count, 0))           as g_pos_0_to_3_ole_carousel_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and image_mode = 1004, show_count, 0))           as g_pos_4_to_9_ole_carousel_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and image_mode = 1004, show_count, 0))                         as g_pos_10_plus_ole_carousel_ads_show_count
                        ,sum(if(reporting_tag_l3 in ('Open-Loop'), dollar_cost, 0))                                                              as ole_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0, dollar_cost, 0))                                                as g_pos_0_ole_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3, dollar_cost, 0))                                as g_pos_0_to_3_ole_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9, dollar_cost, 0))                                as g_pos_4_to_9_ole_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10, dollar_cost, 0))                                              as g_pos_10_plus_ole_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and is_enable_catalog = 1, dollar_cost, 0))                                    as ole_catalog_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and is_enable_catalog = 1, dollar_cost, 0))                      as g_pos_0_ole_catalog_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and is_enable_catalog = 1, dollar_cost, 0))      as g_pos_0_to_3_ole_catalog_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and is_enable_catalog = 1, dollar_cost, 0))      as g_pos_4_to_9_ole_catalog_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and is_enable_catalog = 1, dollar_cost, 0))                    as g_pos_10_plus_ole_catalog_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and coalesce(is_enable_catalog, 0) <> 1, dollar_cost, 0))                      as ole_non_catalog_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and coalesce(is_enable_catalog, 0) <> 1, dollar_cost, 0))        as g_pos_0_ole_non_catalog_ads_dollar_cost
                        ,sum(
                             if(
                                 reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and coalesce(is_enable_catalog, 0) <> 1
                                 ,dollar_cost
                                 ,0
                             )
                         )                                                                                                                       as g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
                        ,sum(
                             if(
                                 reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and coalesce(is_enable_catalog, 0) <> 1
                                 ,dollar_cost
                                 ,0
                             )
                         )                                                                                                                       as g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and coalesce(is_enable_catalog, 0) <> 1, dollar_cost, 0))      as g_pos_10_plus_ole_non_catalog_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and image_mode in (5, 15, 50), dollar_cost, 0))                                as ole_video_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and image_mode in (5, 15, 50), dollar_cost, 0))                  as g_pos_0_ole_video_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and image_mode in (5, 15, 50), dollar_cost, 0))  as g_pos_0_to_3_ole_video_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and image_mode in (5, 15, 50), dollar_cost, 0))  as g_pos_4_to_9_ole_video_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and image_mode in (5, 15, 50), dollar_cost, 0))                as g_pos_10_plus_ole_video_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and image_mode = 1004, dollar_cost, 0))                                        as ole_carousel_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and image_mode = 1004, dollar_cost, 0))                          as g_pos_0_ole_carousel_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and image_mode = 1004, dollar_cost, 0))          as g_pos_0_to_3_ole_carousel_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and image_mode = 1004, dollar_cost, 0))          as g_pos_4_to_9_ole_carousel_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and image_mode = 1004, dollar_cost, 0))                        as g_pos_10_plus_ole_carousel_ads_dollar_cost
                        ,sum(if(reporting_tag_l3 in ('Open-Loop'), bpm_dollar_revenue, 0))                                                       as ole_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0, bpm_dollar_revenue, 0))                                         as g_pos_0_ole_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3, bpm_dollar_revenue, 0))                         as g_pos_0_to_3_ole_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9, bpm_dollar_revenue, 0))                         as g_pos_4_to_9_ole_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10, bpm_dollar_revenue, 0))                                       as g_pos_10_plus_ole_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and is_enable_catalog = 1, bpm_dollar_revenue, 0))                             as ole_catalog_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and is_enable_catalog = 1, bpm_dollar_revenue, 0))               as g_pos_0_ole_catalog_ads_dollar_revenue
                        ,sum(
                             if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and is_enable_catalog = 1, bpm_dollar_revenue, 0)
                         )                                                                                                                       as g_pos_0_to_3_ole_catalog_ads_dollar_revenue
                        ,sum(
                             if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and is_enable_catalog = 1, bpm_dollar_revenue, 0)
                         )                                                                                                                       as g_pos_4_to_9_ole_catalog_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and is_enable_catalog = 1, bpm_dollar_revenue, 0))             as g_pos_10_plus_ole_catalog_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_revenue, 0))               as ole_non_catalog_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_revenue, 0)) as g_pos_0_ole_non_catalog_ads_dollar_revenue
                        ,sum(
                             if(
                                 reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and coalesce(is_enable_catalog, 0) <> 1
                                 ,bpm_dollar_revenue
                                 ,0
                             )
                         )                                                                                                                       as g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
                        ,sum(
                             if(
                                 reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and coalesce(is_enable_catalog, 0) <> 1
                                 ,bpm_dollar_revenue
                                 ,0
                             )
                         )                                                                                                                       as g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
                        ,sum(
                             if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and coalesce(is_enable_catalog, 0) <> 1, bpm_dollar_revenue, 0)
                         )                                                                                                                       as g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and image_mode in (5, 15, 50), bpm_dollar_revenue, 0))                         as ole_video_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and image_mode in (5, 15, 50), bpm_dollar_revenue, 0))           as g_pos_0_ole_video_ads_dollar_revenue
                        ,sum(
                             if(
                                 reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and image_mode in (5, 15, 50)
                                 ,bpm_dollar_revenue
                                 ,0
                             )
                         )                                                                                                                       as g_pos_0_to_3_ole_video_ads_dollar_revenue
                        ,sum(
                             if(
                                 reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and image_mode in (5, 15, 50)
                                 ,bpm_dollar_revenue
                                 ,0
                             )
                         )                                                                                                                       as g_pos_4_to_9_ole_video_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and image_mode in (5, 15, 50), bpm_dollar_revenue, 0))         as g_pos_10_plus_ole_video_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and image_mode = 1004, bpm_dollar_revenue, 0))                                 as ole_carousel_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos = 0 and image_mode = 1004, bpm_dollar_revenue, 0))                   as g_pos_0_ole_carousel_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 0 and g_pos <= 3 and image_mode = 1004, bpm_dollar_revenue, 0))   as g_pos_0_to_3_ole_carousel_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 4 and g_pos <= 9 and image_mode = 1004, bpm_dollar_revenue, 0))   as g_pos_4_to_9_ole_carousel_ads_dollar_revenue
                        ,sum(if(reporting_tag_l3 in ('Open-Loop') and g_pos >= 10 and image_mode = 1004, bpm_dollar_revenue, 0))                 as g_pos_10_plus_ole_carousel_ads_dollar_revenue

                        ,sum(if(roi2_ad_type=2, show_count, 0))                                                                                  as pseudo_ads_show_count
                        ,sum(if(roi2_ad_type=2 and g_pos = 0, show_count, 0))                                                                    as g_pos_0_pseudo_ads_show_count
                        ,sum(if(roi2_ad_type=2 and g_pos >= 0 and g_pos <= 3, show_count, 0))                                                    as g_pos_0_to_3_pseudo_ads_show_count
                        ,sum(if(g_pos >= 0 and g_pos <= 3 and product_level3 = 'Shop Monetization', show_count, 0))                              as g_pos_0_to_3_shop_ads_show_count
                        ,sum(if(search_delivery_type=2, bpm_dollar_revenue, 0))                                                                  as search_campaign_dollar_revenue
                        ,sum(if(g_pos >= 0 and g_pos <= 3 , show_count, 0))                                                                      as g_pos_0_to_3_show_count



                from    (
                            select   search_id
                                    ,ad_type
                                    ,query
                                    ,search_tab
                                    ,search_new_source
                                    ,app_name_en
                                    ,a.app_code
                                    ,platform
                                    ,ac
                                    ,os_version
                                    ,city_name
                                    ,country_code
                                    ,country_name_en
                                    ,region_id
                                    ,region_name_en
                                    ,rit
                                    ,inventory_type
                                    ,bi_inventory_type
                                    ,send_count
                                    ,show_count
                                    ,click_count
                                    ,convert_count
                                    ,cost
                                    ,dollar_cost
                                    ,real_cost
                                    ,dollar_real_cost
                                    ,bpm_dollar_cost
                                    ,prepay_cost
                                    ,credit_cost
                                    ,rebate_cost
                                    ,grant_cost
                                    ,bpm_dollar_prepay_cost
                                    ,bpm_dollar_credit_cost
                                    ,bpm_dollar_rebate_cost
                                    ,bpm_dollar_grant_cost
                                    ,viewable_impression_count
                                    ,active_register_count
                                    ,active_pay_count
                                    ,valid_play_count
                                    ,active_count
                                    ,advertiser_id
                                    ,campaign_id
                                    ,a.ad_id
                                    ,a.creative_id
                                    ,account_id
                                    ,is_brand_word
                                    ,objective_type
                                    ,ads_direct_gmv
                                    ,ads_gmv
                                    ,if(rit in (11180530, 11233530, 10259530) and g_pos > 0, g_pos - 1, g_pos) as g_pos
                                    ,shop_monetization_ads_format
                                    ,image_mode
                                    ,product_level2
                                    ,product_level3
                                    ,is_enable_catalog
                                    ,bpm_dollar_cost - bpm_dollar_grant_cost as bpm_dollar_revenue
                                    ,ad_dwa.sdf_l1_reporting_tag_all_product(
                                         l1_traffic_placement
                                         ,l1_product_tag
                                         ,l2_product_tag
                                         ,l3_product_tag
                                         ,l4_product_tag
                                         ,l1_vertical_tag
                                         ,l2_vertical_tag
                                         ,l3_vertical_tag
                                     )                                       as reporting_tag_l1
                                    ,ad_dwa.sdf_l2_reporting_tag_all_product(
                                         l1_traffic_placement
                                         ,l1_product_tag
                                         ,l2_product_tag
                                         ,l3_product_tag
                                         ,l4_product_tag
                                         ,l1_vertical_tag
                                         ,l2_vertical_tag
                                         ,l3_vertical_tag
                                     )                                       as reporting_tag_l2
                                    ,ad_dwa.sdf_l3_reporting_tag_all_product(
                                         l1_traffic_placement
                                         ,l1_product_tag
                                         ,l2_product_tag
                                         ,l3_product_tag
                                         ,l4_product_tag
                                         ,l1_vertical_tag
                                         ,l2_vertical_tag
                                         ,l3_vertical_tag
                                     )                                       as reporting_tag_l3
                                     ,roi2_ad_type
                                     ,search_delivery_type
                            from    ad_dwd.dwd_overseas_search_overture_detail_daily_utc0 a
                            left join
                                    (
                                        select   ad_id
                                                ,product_level2
                                                ,product_level3
                                                ,shop_monetization_ads_format
                                                ,l1_product_tag
                                                ,l2_product_tag
                                                ,l3_product_tag
                                                ,l4_product_tag
                                                ,is_enable_catalog
                                                ,l1_vertical_tag
                                                ,l2_vertical_tag
                                                ,l3_vertical_tag
                                                ,l4_vertical_tag
                                                ,roi2_ad_type
                                                ,search_delivery_type
                                        from    ad_dim.dim_search_ad_info_df_utc0
                                        where   p_date = '${date}'
                                    ) dim_ad
                            on      a.ad_id = dim_ad.ad_id
                            left join
                                    (
                                        select   app_code
                                                ,l1_traffic_placement
                                        from    ad_dim.dim_overseas_pub_app
                                        where   p_date = '${date}'
                                    ) dim_app
                            on      a.app_code = dim_app.app_code
                            where   p_date = '${date}'
                            and     zone = '{{zone}}'
                            and     (
                                        send_count > 0 or show_count > 0 or click_count > 0 or convert_count > 0
                                        or cost > 0 or dollar_cost > 0 or real_cost > 0 or dollar_real_cost > 0
                                        or bpm_dollar_cost > 0 or prepay_cost > 0 or credit_cost > 0 or rebate_cost > 0
                                        or grant_cost > 0 or bpm_dollar_prepay_cost > 0 or bpm_dollar_credit_cost > 0
                                        or bpm_dollar_rebate_cost > 0 or bpm_dollar_grant_cost > 0
                                        or viewable_impression_count > 0 or active_register_count > 0
                                        or active_pay_count > 0 or valid_play_count > 0 or active_count > 0
                                    )
                        ) a
                group by
                        search_id
            ) t1
    left outer join
            (
                select   search_id
                        ,max(uid)       as uid
                        ,max(device_id) as device_id
                from    ad_dwd.dwd_overseas_search_stats_hourly
                where   p_date = '${date}'
                and     zone = '{{zone}}'
                group by
                        search_id
            ) t2
    on      t1.search_id = t2.search_id
)
,doc_eui_metrics AS (
    SELECT   search_id
            ,SUM(COALESCE(video_play_cnt, 0)) AS total_play_cnt
            ,SUM(COALESCE(play_time_total, 0)) AS total_duration
            ,COUNT(DISTINCT IF(video_play_cnt > 0, doc_id, NULL)) AS distinct_video_played_cnt
            ,SUM(COALESCE(enter_personal_detail_cnt, 0)) AS enter_personal_detail_cnt
            ,SUM(COALESCE(enter_music_detail_cnt, 0)) AS enter_music_detail_cnt
            ,SUM(COALESCE(enter_tag_detail_cnt, 0)) AS enter_tag_detail_cnt
            ,SUM(COALESCE(enter_product_detail_cnt, 0)) AS enter_product_detail_cnt
    FROM    dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
    WHERE   date = '${date}'
    GROUP BY
            search_id
)
insert overwrite table ad_dwd.dwd_overseas_search_pv_detail_daily_utc0 partition (p_date = '${date}', zone = '{{zone}}')
select   nvl(user_ad_search.is_spam_user, 0)                                  is_spam_user
        ,nvl(user_ad_search.search_new_source, ad_behavior.search_new_source) search_new_source
        ,nvl(user_ad_search.search_tab, ad_behavior.search_tab)               search_tab
        ,if(user_ad_search.is_user_search is not null, is_user_search, 0)     as is_user_search
        ,if(user_ad_search.is_ad_search is not null, is_ad_search, 0)         as is_ad_search
        ,if(ad_behavior.search_id is not null, 1, 0)                          as is_behavior_search
        ,coalesce(user_ad_search.search_id, ad_behavior.search_id)            search_id
        ,coalesce(user_ad_search.query, ad_behavior.query)                    query
        ,nvl(user_ad_search.app_name_en, ad_behavior.app_name_en)             app_name_en
        ,nvl(user_ad_search.app_code, ad_behavior.app_code)                   app_code
        ,nvl(user_ad_search.platform, ad_behavior.platform)                   platform
        ,nvl(user_ad_search.ac, ad_behavior.ac)                               ac
        ,nvl(user_ad_search.os_version, ad_behavior.os_version)               os_version
        ,nvl(user_ad_search.city_name, ad_behavior.city_name)                 city_name
        ,nvl(user_ad_search.country_code, ad_behavior.country_code)           country_code
        ,nvl(user_ad_search.country_name_en, ad_behavior.country_name_en)     country_name_en
        ,nvl(user_ad_search.region_id, ad_behavior.region_id)                 region_id
        ,nvl(user_ad_search.region_name_en, ad_behavior.region_name_en)       region_name_en
        ,rit
        ,inventory_type
        ,bi_inventory_type
        ,vids
        ,account_id
        ,null                                                                 as customer_id
        ,advertiser_id
        ,campaign_id
        ,ad_id
        ,creative_id
        ,nvl(real_cost, 0)                                                    real_cost
        ,nvl(dollar_cost, 0)                                                  dollar_cost
        ,nvl(dollar_real_cost, 0)                                             dollar_real_cost
        ,nvl(prepay_cost, 0)                                                  prepay_cost
        ,nvl(credit_cost, 0)                                                  credit_cost
        ,nvl(rebate_cost, 0)                                                  rebate_cost
        ,nvl(grant_cost, 0)                                                   grant_cost
        ,nvl(bpm_dollar_cost, 0)                                              bpm_dollar_cost
        ,nvl(bpm_dollar_credit_cost, 0)                                       bpm_dollar_credit_cost
        ,nvl(bpm_dollar_grant_cost, 0)                                        bpm_dollar_grant_cost
        ,nvl(bpm_dollar_prepay_cost, 0)                                       bpm_dollar_prepay_cost
        ,nvl(bpm_dollar_rebate_cost, 0)                                       bpm_dollar_rebate_cost
        ,nvl(send_count, 0)                                                   send_count
        ,nvl(show_count, 0)                                                   show_count
        ,nvl(click_count, 0)                                                  click_count
        ,nvl(convert_count, 0)                                                convert_count
        ,nvl(viewable_impression_count, 0)                                    viewable_impression_count
        ,nvl(active_register_count, 0)                                        active_register_count
        ,nvl(active_pay_count, 0)                                             active_pay_count
        ,nvl(valid_play_count, 0)                                             valid_play_count
        ,nvl(active_count, 0)                                                 active_count
        ,nvl(cost, 0)                                                         cost
        ,ad_type
        ,nvl(is_valid_request, 0)                                             is_valid_request
        ,user_ad_search.uid
        ,user_ad_search.device_id
        ,req_uid
        ,req_device_id
        ,ad_behavior.uid                                                      as ad_uid
        ,ad_behavior.device_id                                                as ad_device_id
        ,nvl(ad_behavior.is_brand_word, user_ad_search.is_brand_word)         as is_brand_word
        ,ad_behavior.objective_type
        ,ad_behavior.ads_direct_gmv                                           as ads_direct_gmv
        ,ad_behavior.ads_gmv                                                  as ads_gmv
        ,nvl(shop_vsa_show_count, 0)                                          as shop_vsa_show_count
        ,nvl(shop_psa_show_count, 0)                                          as shop_psa_show_count
        ,nvl(shop_lsa_show_count, 0)                                          as shop_lsa_show_count
        ,nvl(shop_ads_show_count, 0)                                          as shop_ads_show_count
        ,nvl(shop_vsa_bpm_dollar_cost, 0)                                     as shop_vsa_bpm_dollar_cost
        ,nvl(shop_psa_bpm_dollar_cost, 0)                                     as shop_psa_bpm_dollar_cost
        ,nvl(shop_lsa_bpm_dollar_cost, 0)                                     as shop_lsa_bpm_dollar_cost
        ,nvl(shop_ads_bpm_dollar_cost, 0)                                     as shop_ads_bpm_dollar_cost
        ,nvl(shop_vsa_bpm_dollar_grant_cost, 0)                               as shop_vsa_bpm_dollar_grant_cost
        ,nvl(shop_psa_bpm_dollar_grant_cost, 0)                               as shop_psa_bpm_dollar_grant_cost
        ,nvl(shop_lsa_bpm_dollar_grant_cost, 0)                               as shop_lsa_bpm_dollar_grant_cost
        ,nvl(shop_ads_bpm_dollar_grant_cost, 0)                               as shop_ads_bpm_dollar_grant_cost
        ,nvl(g_pos_0_shop_vsa_bpm_dollar_cost, 0)                             as g_pos_0_shop_vsa_bpm_dollar_cost
        ,nvl(g_pos_0_shop_psa_bpm_dollar_cost, 0)                             as g_pos_0_shop_psa_bpm_dollar_cost
        ,nvl(g_pos_0_shop_lsa_bpm_dollar_cost, 0)                             as g_pos_0_shop_lsa_bpm_dollar_cost
        ,nvl(g_pos_0_shop_vsa_bpm_dollar_grant_cost, 0)                       as g_pos_0_shop_vsa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_shop_psa_bpm_dollar_grant_cost, 0)                       as g_pos_0_shop_psa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_shop_lsa_bpm_dollar_grant_cost, 0)                       as g_pos_0_shop_lsa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_shop_vsa_show_count, 0)                                  as g_pos_0_shop_vsa_show_count
        ,nvl(g_pos_0_shop_psa_show_count, 0)                                  as g_pos_0_shop_psa_show_count
        ,nvl(g_pos_0_shop_lsa_show_count, 0)                                  as g_pos_0_shop_lsa_show_count
        ,nvl(g_pos_0_to_3_shop_vsa_bpm_dollar_cost, 0)                        as g_pos_0_to_3_shop_vsa_bpm_dollar_cost
        ,nvl(g_pos_0_to_3_shop_psa_bpm_dollar_cost, 0)                        as g_pos_0_to_3_shop_psa_bpm_dollar_cost
        ,nvl(g_pos_0_to_3_shop_lsa_bpm_dollar_cost, 0)                        as g_pos_0_to_3_shop_lsa_bpm_dollar_cost
        ,nvl(g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost, 0)                  as g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost, 0)                  as g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost, 0)                  as g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_3_shop_vsa_show_count, 0)                             as g_pos_0_to_3_shop_vsa_show_count
        ,nvl(g_pos_0_to_3_shop_psa_show_count, 0)                             as g_pos_0_to_3_shop_psa_show_count
        ,nvl(g_pos_0_to_3_shop_lsa_show_count, 0)                             as g_pos_0_to_3_shop_lsa_show_count
        ,nvl(g_pos_0_show_count, 0)                                           as g_pos_0_show_count
        ,nvl(g_pos_0_bpm_dollar_cost, 0)                                      as g_pos_0_bpm_dollar_cost
        ,nvl(g_pos_0_bpm_dollar_grant_cost, 0)                                as g_pos_0_bpm_dollar_grant_cost
        ,nvl(g_pos_0_click_count, 0)                                          as g_pos_0_click_count
        ,nvl(g_pos_0_shop_ads_show_count, 0)                                  as g_pos_0_shop_ads_show_count
        ,nvl(g_pos_0_shop_ads_bpm_dollar_cost, 0)                             as g_pos_0_shop_ads_bpm_dollar_cost
        ,nvl(g_pos_0_shop_ads_bpm_dollar_grant_cost, 0)                       as g_pos_0_shop_ads_bpm_dollar_grant_cost
        ,nvl(g_pos_0_shop_ads_click_count, 0)                                 as g_pos_0_shop_ads_click_count
        ,nvl(g_pos_0_non_shop_ads_show_count, 0)                              as g_pos_0_non_shop_ads_show_count
        ,nvl(g_pos_0_non_shop_ads_bpm_dollar_cost, 0)                         as g_pos_0_non_shop_ads_bpm_dollar_cost
        ,nvl(g_pos_0_non_shop_ads_bpm_dollar_grant_cost, 0)                   as g_pos_0_non_shop_ads_bpm_dollar_grant_cost
        ,nvl(g_pos_0_non_shop_ads_click_count, 0)                             as g_pos_0_non_shop_ads_click_count
        ,nvl(g_pos_0_brand_ads_show_count, 0)                                 as g_pos_0_brand_ads_show_count
        ,nvl(g_pos_0_brand_ads_bpm_dollar_cost, 0)                            as g_pos_0_brand_ads_bpm_dollar_cost
        ,nvl(g_pos_0_brand_ads_bpm_dollar_grant_cost, 0)                      as g_pos_0_brand_ads_bpm_dollar_grant_cost
        ,nvl(g_pos_0_brand_ads_click_count, 0)                                as g_pos_0_brand_ads_click_count
        ,nvl(ole_ads_show_count, 0)                                           as ole_ads_show_count
        ,nvl(g_pos_0_ole_ads_show_count, 0)                                   as g_pos_0_ole_ads_show_count
        ,nvl(g_pos_0_to_3_ole_ads_show_count, 0)                              as g_pos_0_to_3_ole_ads_show_count
        ,nvl(g_pos_4_to_9_ole_ads_show_count, 0)                              as g_pos_4_to_9_ole_ads_show_count
        ,nvl(g_pos_10_plus_ole_ads_show_count, 0)                             as g_pos_10_plus_ole_ads_show_count
        ,nvl(ole_catalog_ads_show_count, 0)                                   as ole_catalog_ads_show_count
        ,nvl(g_pos_0_ole_catalog_ads_show_count, 0)                           as g_pos_0_ole_catalog_ads_show_count
        ,nvl(g_pos_0_to_3_ole_catalog_ads_show_count, 0)                      as g_pos_0_to_3_ole_catalog_ads_show_count
        ,nvl(g_pos_4_to_9_ole_catalog_ads_show_count, 0)                      as g_pos_4_to_9_ole_catalog_ads_show_count
        ,nvl(g_pos_10_plus_ole_catalog_ads_show_count, 0)                     as g_pos_10_plus_ole_catalog_ads_show_count
        ,nvl(ole_non_catalog_ads_show_count, 0)                               as ole_non_catalog_ads_show_count
        ,nvl(g_pos_0_ole_non_catalog_ads_show_count, 0)                       as g_pos_0_ole_non_catalog_ads_show_count
        ,nvl(g_pos_0_to_3_ole_non_catalog_ads_show_count, 0)                  as g_pos_0_to_3_ole_non_catalog_ads_show_count
        ,nvl(g_pos_4_to_9_ole_non_catalog_ads_show_count, 0)                  as g_pos_4_to_9_ole_non_catalog_ads_show_count
        ,nvl(g_pos_10_plus_ole_non_catalog_ads_show_count, 0)                 as g_pos_10_plus_ole_non_catalog_ads_show_count
        ,nvl(ole_video_ads_show_count, 0)                                     as ole_video_ads_show_count
        ,nvl(g_pos_0_ole_video_ads_show_count, 0)                             as g_pos_0_ole_video_ads_show_count
        ,nvl(g_pos_0_to_3_ole_video_ads_show_count, 0)                        as g_pos_0_to_3_ole_video_ads_show_count
        ,nvl(g_pos_4_to_9_ole_video_ads_show_count, 0)                        as g_pos_4_to_9_ole_video_ads_show_count
        ,nvl(g_pos_10_plus_ole_video_ads_show_count, 0)                       as g_pos_10_plus_ole_video_ads_show_count
        ,nvl(ole_carousel_ads_show_count, 0)                                  as ole_carousel_ads_show_count
        ,nvl(g_pos_0_ole_carousel_ads_show_count, 0)                          as g_pos_0_ole_carousel_ads_show_count
        ,nvl(g_pos_0_to_3_ole_carousel_ads_show_count, 0)                     as g_pos_0_to_3_ole_carousel_ads_show_count
        ,nvl(g_pos_4_to_9_ole_carousel_ads_show_count, 0)                     as g_pos_4_to_9_ole_carousel_ads_show_count
        ,nvl(g_pos_10_plus_ole_carousel_ads_show_count, 0)                    as g_pos_10_plus_ole_carousel_ads_show_count
        ,nvl(ole_ads_dollar_cost, 0)                                          as ole_ads_dollar_cost
        ,nvl(g_pos_0_ole_ads_dollar_cost, 0)                                  as g_pos_0_ole_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_ads_dollar_cost, 0)                             as g_pos_0_to_3_ole_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_ads_dollar_cost, 0)                             as g_pos_4_to_9_ole_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_ads_dollar_cost, 0)                            as g_pos_10_plus_ole_ads_dollar_cost
        ,nvl(ole_catalog_ads_dollar_cost, 0)                                  as ole_catalog_ads_dollar_cost
        ,nvl(g_pos_0_ole_catalog_ads_dollar_cost, 0)                          as g_pos_0_ole_catalog_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_catalog_ads_dollar_cost, 0)                     as g_pos_0_to_3_ole_catalog_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_catalog_ads_dollar_cost, 0)                     as g_pos_4_to_9_ole_catalog_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_catalog_ads_dollar_cost, 0)                    as g_pos_10_plus_ole_catalog_ads_dollar_cost
        ,nvl(ole_non_catalog_ads_dollar_cost, 0)                              as ole_non_catalog_ads_dollar_cost
        ,nvl(g_pos_0_ole_non_catalog_ads_dollar_cost, 0)                      as g_pos_0_ole_non_catalog_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_non_catalog_ads_dollar_cost, 0)                 as g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_non_catalog_ads_dollar_cost, 0)                 as g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_non_catalog_ads_dollar_cost, 0)                as g_pos_10_plus_ole_non_catalog_ads_dollar_cost
        ,nvl(ole_video_ads_dollar_cost, 0)                                    as ole_video_ads_dollar_cost
        ,nvl(g_pos_0_ole_video_ads_dollar_cost, 0)                            as g_pos_0_ole_video_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_video_ads_dollar_cost, 0)                       as g_pos_0_to_3_ole_video_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_video_ads_dollar_cost, 0)                       as g_pos_4_to_9_ole_video_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_video_ads_dollar_cost, 0)                      as g_pos_10_plus_ole_video_ads_dollar_cost
        ,nvl(ole_carousel_ads_dollar_cost, 0)                                 as ole_carousel_ads_dollar_cost
        ,nvl(g_pos_0_ole_carousel_ads_dollar_cost, 0)                         as g_pos_0_ole_carousel_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_carousel_ads_dollar_cost, 0)                    as g_pos_0_to_3_ole_carousel_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_carousel_ads_dollar_cost, 0)                    as g_pos_4_to_9_ole_carousel_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_carousel_ads_dollar_cost, 0)                   as g_pos_10_plus_ole_carousel_ads_dollar_cost
        ,nvl(ole_ads_dollar_revenue, 0)                                       as ole_ads_dollar_revenue
        ,nvl(g_pos_0_ole_ads_dollar_revenue, 0)                               as g_pos_0_ole_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_ads_dollar_revenue, 0)                          as g_pos_0_to_3_ole_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_ads_dollar_revenue, 0)                          as g_pos_4_to_9_ole_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_ads_dollar_revenue, 0)                         as g_pos_10_plus_ole_ads_dollar_revenue
        ,nvl(ole_catalog_ads_dollar_revenue, 0)                               as ole_catalog_ads_dollar_revenue
        ,nvl(g_pos_0_ole_catalog_ads_dollar_revenue, 0)                       as g_pos_0_ole_catalog_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_catalog_ads_dollar_revenue, 0)                  as g_pos_0_to_3_ole_catalog_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_catalog_ads_dollar_revenue, 0)                  as g_pos_4_to_9_ole_catalog_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_catalog_ads_dollar_revenue, 0)                 as g_pos_10_plus_ole_catalog_ads_dollar_revenue
        ,nvl(ole_non_catalog_ads_dollar_revenue, 0)                           as ole_non_catalog_ads_dollar_revenue
        ,nvl(g_pos_0_ole_non_catalog_ads_dollar_revenue, 0)                   as g_pos_0_ole_non_catalog_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue, 0)              as g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue, 0)              as g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_non_catalog_ads_dollar_revenue, 0)             as g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
        ,nvl(ole_video_ads_dollar_revenue, 0)                                 as ole_video_ads_dollar_revenue
        ,nvl(g_pos_0_ole_video_ads_dollar_revenue, 0)                         as g_pos_0_ole_video_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_video_ads_dollar_revenue, 0)                    as g_pos_0_to_3_ole_video_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_video_ads_dollar_revenue, 0)                    as g_pos_4_to_9_ole_video_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_video_ads_dollar_revenue, 0)                   as g_pos_10_plus_ole_video_ads_dollar_revenue
        ,nvl(ole_carousel_ads_dollar_revenue, 0)                              as ole_carousel_ads_dollar_revenue
        ,nvl(g_pos_0_ole_carousel_ads_dollar_revenue, 0)                      as g_pos_0_ole_carousel_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_carousel_ads_dollar_revenue, 0)                 as g_pos_0_to_3_ole_carousel_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_carousel_ads_dollar_revenue, 0)                 as g_pos_4_to_9_ole_carousel_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_carousel_ads_dollar_revenue, 0)                as g_pos_10_plus_ole_carousel_ads_dollar_revenue
        ,query_lang
        ,nvl(pseudo_ads_show_count,0)                                         as pseudo_ads_show_count
        ,nvl(g_pos_0_pseudo_ads_show_count,0)                                 as g_pos_0_pseudo_ads_show_count
        ,nvl(g_pos_0_to_3_pseudo_ads_show_count,0)                            as g_pos_0_to_3_pseudo_ads_show_count
        ,nvl(g_pos_0_to_3_shop_ads_show_count,0)                              as g_pos_0_to_3_shop_ads_show_count
        ,nvl(search_campaign_dollar_revenue,0)                                as search_campaign_dollar_revenue
        ,nvl(g_pos_0_to_3_show_count,0)                                       as g_pos_0_to_3_show_count
        ,nvl(user_ad_search.is_search_after_feed, 0)                          as is_search_after_feed
        ,nvl(user_ad_search.is_realizable_search, 0)                          as is_realizable_search
        ,nvl(user_ad_search.is_search_person, 0)                              as is_search_person
        ,nvl(doc_eui_metrics.total_play_cnt, 0)                               as total_play_cnt
        ,nvl(doc_eui_metrics.total_duration, 0)                               as total_duration
        ,nvl(doc_eui_metrics.distinct_video_played_cnt, 0)                    as distinct_video_played_cnt
        ,nvl(doc_eui_metrics.enter_personal_detail_cnt, 0)                    as enter_personal_detail_cnt
        ,nvl(doc_eui_metrics.enter_music_detail_cnt, 0)                       as enter_music_detail_cnt
        ,nvl(doc_eui_metrics.enter_tag_detail_cnt, 0)                         as enter_tag_detail_cnt
        ,nvl(doc_eui_metrics.enter_product_detail_cnt, 0)                     as enter_product_detail_cnt
from    (
            select   is_spam_user
                    ,nvl(user_search.search_new_source, ad_search.search_new_source) as search_new_source
                    ,nvl(user_search.search_tab, ad_search.search_tab)               as search_tab
                    ,if(user_search.search_id is not null, 1, 0)                     as is_user_search
                    ,if(ad_search.search_id is not null, 1, 0)                       as is_ad_search
                    ,coalesce(user_search.search_id, ad_search.search_id)            search_id
                    ,coalesce(user_search.query, ad_search.query)                    query
                    ,app_name_en
                    ,app_code
                    ,app_version
                    ,platform
                    ,os_version
                    ,ac
                    ,city_name
                    ,country_code
                    ,country_name_en
                    ,region_id
                    ,region_name_en
                    ,if(ad_search.is_valid is not null, ad_search.is_valid, 0)       as is_valid_request
                    ,vids
                    ,user_search.uid                                                 as uid
                    ,user_search.device_id                                           as device_id
                    ,ad_search.uid                                                   as req_uid
                    ,ad_search.device_id                                             as req_device_id
                    ,ad_search.is_brand_word                                         as is_brand_word
                    ,query_lang
                    ,user_search.is_search_after_feed
                    ,user_search.is_realizable_search
                    ,user_search.is_search_person
            from    user_search
            full outer join
                    ad_search
            on      user_search.search_id = ad_search.search_id
        ) user_ad_search
full outer join
        ad_behavior
on      user_ad_search.search_id = ad_behavior.search_id
left join
        doc_eui_metrics
on      coalesce(user_ad_search.search_id, ad_behavior.search_id) = doc_eui_metrics.search_id
