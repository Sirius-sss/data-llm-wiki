-- ********************************************************************
-- Author: liuhaotian.leeyx
-- CreateTime: 2024-05-16 03:21:00
-- Description:
-- Update: Task Update Description
-- ********************************************************************
--基础资源
-- set spark.shuffle.currentLimit.enabled=true;
-- set spark.driver.memory=20g;
-- set spark.driver.cores=3;
-- set spark.driver.memoryOverhead=2G;
-- set spark.executor.memory=10G;
-- set spark.executor.memoryOverhead=2G;
-- set spark.executor.cores=4;
-- set spark.vcore.boost.ratio=2;
-- --set spark.executor.extraJavaOptions=-XX:MaxDirectMemorySize=7168m -XX:+UseG1GC -XX:G1HeapRegionSize=4m -XX:-UseGCOverheadLimit -verbose:gc -XX:+PrintAdaptiveSizePolicy -XX:+UnlockDiagnosticVMOptions -XX:+G1SummarizeConcMark -Xss4m -XX:+ExitOnOutOfMemoryError;

-- --set spark.vcore.boost.ratio=2;
-- --动态executor申请
set spark.dynamicAllocation.minExecutors=10;
set spark.dynamicAllocation.maxExecutors=500;
set spark.network.timeout=300;
set spark.sql.adaptive.enabled=true;
set spark.sql.fragPartition.compactEnabled=true;
set spark.sql.fragPartition.expectedBytes=134217728;
set spark.sql.fragPartition.maxFileNumPerTask=16;
set spark.sql.adaptive.maxNumPostShufflePartitions=20000;
set spark.shuffle.highlyCompressedMapStatusThreshold=20000;
set spark.sql.files.maxPartitionBytes=67108864;
set spark.hadoop.hive.exec.dynamic.partition.mode=nonstrict;

insert overwrite table ad_dm.dm_search_traffic_intent_metrics_di_utc0 partition (p_date, zone)
select   nvl(ad_tb.country_code, user_tb.country_code)                                             as country_code
        ,nvl(ad_tb.search_tab, user_tb.search_tab)                                                 as search_tab
        ,nvl(ad_tb.is_active_search, user_tb.is_active_search)                                     as is_active_search
        ,nvl(ad_tb.app_code, user_tb.app_code)                                                     as app_code
        ,nvl(ad_tb.label_level1, user_tb.label_level1)                                             as label_level1
        ,nvl(ad_tb.label_level2, user_tb.label_level2)                                             as label_level2
        ,nvl(ad_tb.label_level3, user_tb.label_level3)                                             as label_level3
        ,nvl(ad_tb.ecom_intent_cate, user_tb.ecom_intent_cate)                                     as ecom_intent_cate
        ,nvl(ad_tb.has_brand_intent, user_tb.has_brand_intent)                                     as has_brand_intent
        ,nvl(ad_tb.lvl1_cate_name, user_tb.lvl1_cate_name)                                         as lvl1_cate_name
        ,nvl(ad_tb.lvl2_cate_name, user_tb.lvl2_cate_name)                                         as lvl2_cate_name
        ,nvl(ad_tb.lvl3_cate_name, user_tb.lvl3_cate_name)                                         as lvl3_cate_name
        ,nvl(search_pv, 0)                                                                         as search_pv
        ,nvl(enter_inner_search_pv, 0)                                                             as enter_inner_search_pv
        ,nvl(search_result_show_cnt, 0)                                                            as search_result_show_cnt
        ,nvl(inner_video_play_cnt, 0)                                                              as inner_video_play_cnt
        ,nvl(dollar_cost, 0)                                                                       as dollar_cost
        ,nvl(bpm_dollar_cost, 0)                                                                   as bpm_dollar_cost
        ,nvl(bpm_dollar_credit_cost, 0)                                                            as bpm_dollar_credit_cost
        ,nvl(bpm_dollar_grant_cost, 0)                                                             as bpm_dollar_grant_cost
        ,nvl(bpm_dollar_prepay_cost, 0)                                                            as bpm_dollar_prepay_cost
        ,nvl(bpm_dollar_rebate_cost, 0)                                                            as bpm_dollar_rebate_cost
        ,nvl(send_count, 0)                                                                        as send_count
        ,nvl(show_count, 0)                                                                        as show_count
        ,nvl(click_count, 0)                                                                       as click_count
        ,nvl(convert_count, 0)                                                                     as convert_count
        ,nvl(ads_direct_gmv, 0)                                                                    as ads_direct_gmv
        ,nvl(ads_gmv, 0)                                                                           as ads_gmv
        ,nvl(inner_dollar_cost, 0)                                                                 as inner_dollar_cost
        ,nvl(inner_bpm_dollar_cost, 0)                                                             as inner_bpm_dollar_cost
        ,nvl(inner_bpm_dollar_credit_cost, 0)                                                      as inner_bpm_dollar_credit_cost
        ,nvl(inner_bpm_dollar_grant_cost, 0)                                                       as inner_bpm_dollar_grant_cost
        ,nvl(inner_bpm_dollar_prepay_cost, 0)                                                      as inner_bpm_dollar_prepay_cost
        ,nvl(inner_bpm_dollar_rebate_cost, 0)                                                      as inner_bpm_dollar_rebate_cost
        ,nvl(inner_send_count, 0)                                                                  as inner_send_count
        ,nvl(inner_show_count, 0)                                                                  as inner_show_count
        ,nvl(inner_click_count, 0)                                                                 as inner_click_count
        ,nvl(inner_convert_count, 0)                                                               as inner_convert_count
        ,nvl(inner_ads_direct_gmv, 0)                                                              as inner_ads_direct_gmv
        ,nvl(inner_ads_gmv, 0)                                                                     as inner_ads_gmv
        ,nvl(show_valid_pv, 0)                                                                     as show_valid_pv
        ,nvl(inner_show_valid_pv, 0)                                                               as inner_show_valid_pv
        ,nvl(shop_vsa_bpm_dollar_cost, 0)                                                          as shop_vsa_bpm_dollar_cost
        ,nvl(shop_psa_bpm_dollar_cost, 0)                                                          as shop_psa_bpm_dollar_cost
        ,nvl(shop_lsa_bpm_dollar_cost, 0)                                                          as shop_lsa_bpm_dollar_cost
        ,nvl(shop_vsa_bpm_dollar_grant_cost, 0)                                                    as shop_vsa_bpm_dollar_grant_cost
        ,nvl(shop_psa_bpm_dollar_grant_cost, 0)                                                    as shop_psa_bpm_dollar_grant_cost
        ,nvl(shop_lsa_bpm_dollar_grant_cost, 0)                                                    as shop_lsa_bpm_dollar_grant_cost
        ,nvl(shop_vsa_send_count, 0)                                                               as shop_vsa_send_count
        ,nvl(shop_psa_send_count, 0)                                                               as shop_psa_send_count
        ,nvl(shop_lsa_send_count, 0)                                                               as shop_lsa_send_count
        ,nvl(shop_vsa_show_count, 0)                                                               as shop_vsa_show_count
        ,nvl(shop_psa_show_count, 0)                                                               as shop_psa_show_count
        ,nvl(shop_lsa_show_count, 0)                                                               as shop_lsa_show_count
        ,nvl(shop_vsa_click_count, 0)                                                              as shop_vsa_click_count
        ,nvl(shop_psa_click_count, 0)                                                              as shop_psa_click_count
        ,nvl(shop_lsa_click_count, 0)                                                              as shop_lsa_click_count
        ,nvl(shop_vsa_convert_count, 0)                                                            as shop_vsa_convert_count
        ,nvl(shop_psa_convert_count, 0)                                                            as shop_psa_convert_count
        ,nvl(shop_lsa_convert_count, 0)                                                            as shop_lsa_convert_count
        ,nvl(shop_vsa_show_valid_pv, 0)                                                            as shop_vsa_show_valid_pv
        ,nvl(shop_psa_show_valid_pv, 0)                                                            as shop_psa_show_valid_pv
        ,nvl(shop_lsa_show_valid_pv, 0)                                                            as shop_lsa_show_valid_pv
        ,nvl(shop_ads_show_valid_pv, 0)                                                            as shop_ads_show_valid_pv
        ,nvl(g_pos_0_send_count, 0)                                                                as g_pos_0_send_count
        ,nvl(g_pos_0_show_count, 0)                                                                as g_pos_0_show_count
        ,nvl(g_pos_0_click_count, 0)                                                               as g_pos_0_click_count
        ,nvl(g_pos_0_convert_count, 0)                                                             as g_pos_0_convert_count
        ,nvl(g_pos_0_bpm_dollar_cost, 0)                                                           as g_pos_0_bpm_dollar_cost
        ,nvl(g_pos_0_bpm_dollar_grant_cost, 0)                                                     as g_pos_0_bpm_dollar_grant_cost
        ,nvl(g_pos_0_ad_show_valid_pv, 0)                                                          as g_pos_0_ad_show_valid_pv
        ,nvl(g_pos_0_to_3_send_count, 0)                                                           as g_pos_0_to_3_send_count
        ,nvl(g_pos_0_to_3_show_count, 0)                                                           as g_pos_0_to_3_show_count
        ,nvl(g_pos_0_to_3_click_count, 0)                                                          as g_pos_0_to_3_click_count
        ,nvl(g_pos_0_to_3_convert_count, 0)                                                        as g_pos_0_to_3_convert_count
        ,nvl(g_pos_0_to_3_bpm_dollar_cost, 0)                                                      as g_pos_0_to_3_bpm_dollar_cost
        ,nvl(g_pos_0_to_3_bpm_dollar_grant_cost, 0)                                                as g_pos_0_to_3_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_3_ad_show_valid_pv, 0)                                                     as g_pos_0_to_3_ad_show_valid_pv
        ,nvl(g_pos_0_shop_vsa_bpm_dollar_cost, 0)                                                  as g_pos_0_shop_vsa_bpm_dollar_cost
        ,nvl(g_pos_0_shop_psa_bpm_dollar_cost, 0)                                                  as g_pos_0_shop_psa_bpm_dollar_cost
        ,nvl(g_pos_0_shop_lsa_bpm_dollar_cost, 0)                                                  as g_pos_0_shop_lsa_bpm_dollar_cost
        ,nvl(g_pos_0_shop_vsa_bpm_dollar_grant_cost, 0)                                            as g_pos_0_shop_vsa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_shop_psa_bpm_dollar_grant_cost, 0)                                            as g_pos_0_shop_psa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_shop_lsa_bpm_dollar_grant_cost, 0)                                            as g_pos_0_shop_lsa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_shop_vsa_send_count, 0)                                                       as g_pos_0_shop_vsa_send_count
        ,nvl(g_pos_0_shop_psa_send_count, 0)                                                       as g_pos_0_shop_psa_send_count
        ,nvl(g_pos_0_shop_lsa_send_count, 0)                                                       as g_pos_0_shop_lsa_send_count
        ,nvl(g_pos_0_shop_vsa_show_count, 0)                                                       as g_pos_0_shop_vsa_show_count
        ,nvl(g_pos_0_shop_psa_show_count, 0)                                                       as g_pos_0_shop_psa_show_count
        ,nvl(g_pos_0_shop_lsa_show_count, 0)                                                       as g_pos_0_shop_lsa_show_count
        ,nvl(g_pos_0_shop_vsa_click_count, 0)                                                      as g_pos_0_shop_vsa_click_count
        ,nvl(g_pos_0_shop_psa_click_count, 0)                                                      as g_pos_0_shop_psa_click_count
        ,nvl(g_pos_0_shop_lsa_click_count, 0)                                                      as g_pos_0_shop_lsa_click_count
        ,nvl(g_pos_0_shop_vsa_convert_count, 0)                                                    as g_pos_0_shop_vsa_convert_count
        ,nvl(g_pos_0_shop_psa_convert_count, 0)                                                    as g_pos_0_shop_psa_convert_count
        ,nvl(g_pos_0_shop_lsa_convert_count, 0)                                                    as g_pos_0_shop_lsa_convert_count
        ,nvl(g_pos_0_shop_vsa_show_valid_pv, 0)                                                    as g_pos_0_shop_vsa_show_valid_pv
        ,nvl(g_pos_0_shop_psa_show_valid_pv, 0)                                                    as g_pos_0_shop_psa_show_valid_pv
        ,nvl(g_pos_0_shop_lsa_show_valid_pv, 0)                                                    as g_pos_0_shop_lsa_show_valid_pv
        ,nvl(g_pos_0_shop_ads_show_valid_pv, 0)                                                    as g_pos_0_shop_ads_show_valid_pv
        ,nvl(g_pos_0_to_3_shop_vsa_bpm_dollar_cost, 0)                                             as g_pos_0_to_3_shop_vsa_bpm_dollar_cost
        ,nvl(g_pos_0_to_3_shop_psa_bpm_dollar_cost, 0)                                             as g_pos_0_to_3_shop_psa_bpm_dollar_cost
        ,nvl(g_pos_0_to_3_shop_lsa_bpm_dollar_cost, 0)                                             as g_pos_0_to_3_shop_lsa_bpm_dollar_cost
        ,nvl(g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost, 0)                                       as g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost, 0)                                       as g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost, 0)                                       as g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_3_shop_vsa_send_count, 0)                                                  as g_pos_0_to_3_shop_vsa_send_count
        ,nvl(g_pos_0_to_3_shop_psa_send_count, 0)                                                  as g_pos_0_to_3_shop_psa_send_count
        ,nvl(g_pos_0_to_3_shop_lsa_send_count, 0)                                                  as g_pos_0_to_3_shop_lsa_send_count
        ,nvl(g_pos_0_to_3_shop_vsa_show_count, 0)                                                  as g_pos_0_to_3_shop_vsa_show_count
        ,nvl(g_pos_0_to_3_shop_psa_show_count, 0)                                                  as g_pos_0_to_3_shop_psa_show_count
        ,nvl(g_pos_0_to_3_shop_lsa_show_count, 0)                                                  as g_pos_0_to_3_shop_lsa_show_count
        ,nvl(g_pos_0_to_3_shop_vsa_click_count, 0)                                                 as g_pos_0_to_3_shop_vsa_click_count
        ,nvl(g_pos_0_to_3_shop_psa_click_count, 0)                                                 as g_pos_0_to_3_shop_psa_click_count
        ,nvl(g_pos_0_to_3_shop_lsa_click_count, 0)                                                 as g_pos_0_to_3_shop_lsa_click_count
        ,nvl(g_pos_0_to_3_shop_vsa_convert_count, 0)                                               as g_pos_0_to_3_shop_vsa_convert_count
        ,nvl(g_pos_0_to_3_shop_psa_convert_count, 0)                                               as g_pos_0_to_3_shop_psa_convert_count
        ,nvl(g_pos_0_to_3_shop_lsa_convert_count, 0)                                               as g_pos_0_to_3_shop_lsa_convert_count
        ,nvl(g_pos_0_to_3_shop_vsa_show_valid_pv, 0)                                               as g_pos_0_to_3_shop_vsa_show_valid_pv
        ,nvl(g_pos_0_to_3_shop_psa_show_valid_pv, 0)                                               as g_pos_0_to_3_shop_psa_show_valid_pv
        ,nvl(g_pos_0_to_3_shop_lsa_show_valid_pv, 0)                                               as g_pos_0_to_3_shop_lsa_show_valid_pv
        ,nvl(g_pos_0_to_3_shop_ads_show_valid_pv, 0)                                               as g_pos_0_to_3_shop_ads_show_valid_pv
        ,nvl(non_shop_ads_show_valid_pv, 0)                                                        as non_shop_ads_show_valid_pv
        ,nvl(g_pos_0_to_3_non_shop_ads_show_valid_pv, 0)                                           as g_pos_0_to_3_non_shop_ads_show_valid_pv
        ,nvl(app_ads_bpm_dollar_cost, 0)                                                           as app_ads_bpm_dollar_cost
        ,nvl(app_ads_bpm_dollar_grant_cost, 0)                                                     as app_ads_bpm_dollar_grant_cost
        ,nvl(app_ads_send_count, 0)                                                                as app_ads_send_count
        ,nvl(app_ads_show_count, 0)                                                                as app_ads_show_count
        ,nvl(app_ads_click_count, 0)                                                               as app_ads_click_count
        ,nvl(app_ads_convert_count, 0)                                                             as app_ads_convert_count
        ,nvl(app_ads_show_valid_pv, 0)                                                             as app_ads_show_valid_pv
        ,nvl(web_ads_bpm_dollar_cost, 0)                                                           as web_ads_bpm_dollar_cost
        ,nvl(web_ads_bpm_dollar_grant_cost, 0)                                                     as web_ads_bpm_dollar_grant_cost
        ,nvl(web_ads_send_count, 0)                                                                as web_ads_send_count
        ,nvl(web_ads_show_count, 0)                                                                as web_ads_show_count
        ,nvl(web_ads_click_count, 0)                                                               as web_ads_click_count
        ,nvl(web_ads_convert_count, 0)                                                             as web_ads_convert_count
        ,nvl(web_ads_show_valid_pv, 0)                                                             as web_ads_show_valid_pv
        ,nvl(lead_ads_bpm_dollar_cost, 0)                                                          as lead_ads_bpm_dollar_cost
        ,nvl(lead_ads_bpm_dollar_grant_cost, 0)                                                    as lead_ads_bpm_dollar_grant_cost
        ,nvl(lead_ads_send_count, 0)                                                               as lead_ads_send_count
        ,nvl(lead_ads_show_count, 0)                                                               as lead_ads_show_count
        ,nvl(lead_ads_click_count, 0)                                                              as lead_ads_click_count
        ,nvl(lead_ads_convert_count, 0)                                                            as lead_ads_convert_count
        ,nvl(lead_ads_show_valid_pv, 0)                                                            as lead_ads_show_valid_pv
        ,nvl(pseudo_ads_show_count, 0)                                                             as pseudo_ads_show_count
        ,nvl(pseudo_ads_click_count, 0)                                                            as pseudo_ads_click_count
        ,nvl(pseudo_ads_convert_count, 0)                                                          as pseudo_ads_convert_count
        ,nvl(pseudo_ads_bpm_dollar_cost, 0)                                                        as pseudo_ads_bpm_dollar_cost
        ,nvl(pseudo_ads_bpm_dollar_grant_cost, 0)                                                  as pseudo_ads_bpm_dollar_grant_cost
        ,nvl(ad_show_pv_without_pseudo_ads, 0)                                                     as ad_show_pv_without_pseudo_ads
        ,nvl(shop_ads_show_pv_without_pseudo_ads, 0)                                               as shop_ads_show_pv_without_pseudo_ads
        ,nvl(pseudo_ads_show_count_no_lift1, 0)                                                    as pseudo_ads_show_count_no_lift1
        ,nvl(pseudo_ads_click_count_no_lift1, 0)                                                   as pseudo_ads_click_count_no_lift1
        ,nvl(pseudo_ads_convert_count_no_lift1, 0)                                                 as pseudo_ads_convert_count_no_lift1
        ,nvl(pseudo_ads_bpm_dollar_cost_no_lift1, 0)                                               as pseudo_ads_bpm_dollar_cost_no_lift1
        ,nvl(pseudo_ads_bpm_dollar_grant_cost_no_lift1, 0)                                         as pseudo_ads_bpm_dollar_grant_cost_no_lift1
        ,nvl(ad_show_pv_without_pseudo_ads_no_lift1, 0)                                            as ad_show_pv_without_pseudo_ads_no_lift1
        ,nvl(shop_ads_show_pv_without_pseudo_ads_no_lift1, 0)                                      as shop_ads_show_pv_without_pseudo_ads_no_lift1
        ,nvl(g_pos_0_pseudo_ads_show_count, 0)                                                     as g_pos_0_pseudo_ads_show_count
        ,nvl(g_pos_0_pseudo_ads_click_count, 0)                                                    as g_pos_0_pseudo_ads_click_count
        ,nvl(g_pos_0_pseudo_ads_convert_count, 0)                                                  as g_pos_0_pseudo_ads_convert_count
        ,nvl(g_pos_0_pseudo_ads_bpm_dollar_cost, 0)                                                as g_pos_0_pseudo_ads_bpm_dollar_cost
        ,nvl(g_pos_0_pseudo_ads_bpm_dollar_grant_cost, 0)                                          as g_pos_0_pseudo_ads_bpm_dollar_grant_cost
        ,nvl(g_pos_0_ad_show_valid_pv_without_pseudo_ads, 0)                                       as g_pos_0_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_pseudo_ads_show_count_no_lift1, 0)                                            as g_pos_0_pseudo_ads_show_count_no_lift1
        ,nvl(g_pos_0_pseudo_ads_click_count_no_lift1, 0)                                           as g_pos_0_pseudo_ads_click_count_no_lift1
        ,nvl(g_pos_0_pseudo_ads_convert_count_no_lift1, 0)                                         as g_pos_0_pseudo_ads_convert_count_no_lift1
        ,nvl(g_pos_0_pseudo_ads_bpm_dollar_cost_no_lift1, 0)                                       as g_pos_0_pseudo_ads_bpm_dollar_cost_no_lift1
        ,nvl(g_pos_0_pseudo_ads_bpm_dollar_grant_cost_no_lift1, 0)                                 as g_pos_0_pseudo_ads_bpm_dollar_grant_cost_no_lift1
        ,nvl(g_pos_0_ad_show_valid_pv_without_pseudo_ads_no_lift1, 0)                              as g_pos_0_ad_show_valid_pv_without_pseudo_ads_no_lift1
        ,nvl(g_pos_0_to_3_pseudo_ads_show_count, 0)                                                as g_pos_0_to_3_pseudo_ads_show_count
        ,nvl(g_pos_0_to_3_pseudo_ads_click_count, 0)                                               as g_pos_0_to_3_pseudo_ads_click_count
        ,nvl(g_pos_0_to_3_pseudo_ads_convert_count, 0)                                             as g_pos_0_to_3_pseudo_ads_convert_count
        ,nvl(g_pos_0_to_3_pseudo_ads_bpm_dollar_cost, 0)                                           as g_pos_0_to_3_pseudo_ads_bpm_dollar_cost
        ,nvl(g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost, 0)                                     as g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads, 0)                                  as g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_to_3_pseudo_ads_show_count_no_lift1, 0)                                       as g_pos_0_to_3_pseudo_ads_show_count_no_lift1
        ,nvl(g_pos_0_to_3_pseudo_ads_click_count_no_lift1, 0)                                      as g_pos_0_to_3_pseudo_ads_click_count_no_lift1
        ,nvl(g_pos_0_to_3_pseudo_ads_convert_count_no_lift1, 0)                                    as g_pos_0_to_3_pseudo_ads_convert_count_no_lift1
        ,nvl(g_pos_0_to_3_pseudo_ads_bpm_dollar_cost_no_lift1, 0)                                  as g_pos_0_to_3_pseudo_ads_bpm_dollar_cost_no_lift1
        ,nvl(g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost_no_lift1, 0)                            as g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost_no_lift1
        ,nvl(g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads_no_lift1, 0)                         as g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads_no_lift1
        ,nvl(g_pos_0_to_5_ad_send_count, 0)                                                        as g_pos_0_to_5_ad_send_count
        ,nvl(g_pos_0_to_5_ad_show_count, 0)                                                        as g_pos_0_to_5_ad_show_count
        ,nvl(g_pos_0_to_5_ad_click_count, 0)                                                       as g_pos_0_to_5_ad_click_count
        ,nvl(g_pos_0_to_5_ad_convert_count, 0)                                                     as g_pos_0_to_5_ad_convert_count
        ,nvl(g_pos_0_to_5_bpm_dollar_cost, 0)                                                      as g_pos_0_to_5_bpm_dollar_cost
        ,nvl(g_pos_0_to_5_bpm_dollar_grant_cost, 0)                                                as g_pos_0_to_5_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_5_show_valid_pv, 0)                                                        as g_pos_0_to_5_show_valid_pv
        ,nvl(g_pos_0_to_5_pseudo_ads_show_count, 0)                                                as g_pos_0_to_5_pseudo_ads_show_count
        ,nvl(g_pos_0_to_5_pseudo_ads_click_count, 0)                                               as g_pos_0_to_5_pseudo_ads_click_count
        ,nvl(g_pos_0_to_5_pseudo_ads_convert_count, 0)                                             as g_pos_0_to_5_pseudo_ads_convert_count
        ,nvl(g_pos_0_to_5_pseudo_ads_bpm_dollar_cost, 0)                                           as g_pos_0_to_5_pseudo_ads_bpm_dollar_cost
        ,nvl(g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost, 0)                                     as g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost
        ,nvl(g_pos_0_to_5_show_valid_pv_without_pseudo_ads, 0)                                     as g_pos_0_to_5_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_to_5_pseudo_ads_show_count_no_lift1, 0)                                       as g_pos_0_to_5_pseudo_ads_show_count_no_lift1
        ,nvl(g_pos_0_to_5_pseudo_ads_click_count_no_lift1, 0)                                      as g_pos_0_to_5_pseudo_ads_click_count_no_lift1
        ,nvl(g_pos_0_to_5_pseudo_ads_convert_count_no_lift1, 0)                                    as g_pos_0_to_5_pseudo_ads_convert_count_no_lift1
        ,nvl(g_pos_0_to_5_pseudo_ads_bpm_dollar_cost_no_lift1, 0)                                  as g_pos_0_to_5_pseudo_ads_bpm_dollar_cost_no_lift1
        ,nvl(g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost_no_lift1, 0)                            as g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost_no_lift1
        ,nvl(g_pos_0_to_5_show_valid_pv_without_pseudo_ads_no_lift1, 0)                            as g_pos_0_to_5_show_valid_pv_without_pseudo_ads_no_lift1
        ,nvl(promote_send_count, 0)                                                                as promote_send_count
        ,nvl(promote_show_count, 0)                                                                as promote_show_count
        ,nvl(promote_click_count, 0)                                                               as promote_click_count
        ,nvl(promote_convert_count, 0)                                                             as promote_convert_count
        ,nvl(promote_bpm_dollar_cost, 0)                                                           as promote_bpm_dollar_cost
        ,nvl(promote_bpm_dollar_grant_cost, 0)                                                     as promote_bpm_dollar_grant_cost
        ,nvl(show_valid_pv_without_promote, 0)                                                     as show_valid_pv_without_promote
        ,nvl(show_valid_pv_without_promote_and_pseudo_ads, 0)                                      as show_valid_pv_without_promote_and_pseudo_ads
        ,nvl(shop_vsa_direct_gmv, 0)                                                               as shop_vsa_direct_gmv
        ,nvl(shop_vsa_sub_order_count, 0)                                                          as shop_vsa_sub_order_count
        ,nvl(shop_vsa_sku_main_order_count, 0)                                                     as shop_vsa_sku_main_order_count
        ,nvl(shop_psa_direct_gmv, 0)                                                               as shop_psa_direct_gmv
        ,nvl(shop_psa_sub_order_count, 0)                                                          as shop_psa_sub_order_count
        ,nvl(shop_psa_sku_main_order_count, 0)                                                     as shop_psa_sku_main_order_count
        ,nvl(shop_lsa_direct_gmv, 0)                                                               as shop_lsa_direct_gmv
        ,nvl(shop_lsa_sub_order_count, 0)                                                          as shop_lsa_sub_order_count
        ,nvl(shop_lsa_sku_main_order_count, 0)                                                     as shop_lsa_sku_main_order_count
        ,nvl(sub_order_count, 0)                                                                   as sub_order_count
        ,nvl(sku_main_order_count, 0)                                                              as sku_main_order_count
        ,nvl(g_pos_0_shop_ads_show_valid_pv_without_pseudo_ads, 0)                                 as g_pos_0_shop_ads_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo_ads, 0)                            as g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_to_5_shop_ads_show_valid_pv_without_pseudo_ads, 0)                            as g_pos_0_to_5_shop_ads_show_valid_pv_without_pseudo_ads
        ,nvl(shop_vsa_pseudo_ads_bpm_dollar_cost, 0)                                               as shop_vsa_pseudo_ads_bpm_dollar_cost
        ,nvl(shop_vsa_pseudo_ads_bpm_dollar_grant_cost, 0)                                         as shop_vsa_pseudo_ads_bpm_dollar_grant_cost
        ,nvl(shop_psa_pseudo_ads_bpm_dollar_cost, 0)                                               as shop_psa_pseudo_ads_bpm_dollar_cost
        ,nvl(shop_psa_pseudo_ads_bpm_dollar_grant_cost, 0)                                         as shop_psa_pseudo_ads_bpm_dollar_grant_cost
        ,nvl(shop_lsa_pseudo_ads_bpm_dollar_cost, 0)                                               as shop_lsa_pseudo_ads_bpm_dollar_cost
        ,nvl(shop_lsa_pseudo_ads_bpm_dollar_grant_cost, 0)                                         as shop_lsa_pseudo_ads_bpm_dollar_grant_cost
        ,nvl(goods_collect_show_pv, 0)                                                             as goods_collect_show_pv
        ,nvl(double_goods_collect_show_pv, 0)                                                      as double_goods_collect_show_pv
        ,nvl(2_2_double_goods_collect_show_pv, 0)                                                  as 2_2_double_goods_collect_show_pv
        ,nvl(shop_vsa_pseudo_ads_show_count, 0)                                                    as shop_vsa_pseudo_ads_show_count
        ,nvl(shop_psa_pseudo_ads_show_count, 0)                                                    as shop_psa_pseudo_ads_show_count
        ,nvl(shop_lsa_pseudo_ads_show_count, 0)                                                    as shop_lsa_pseudo_ads_show_count
        ,nvl(shop_vsa_show_valid_pv_without_pseudo_ads, 0)                                         as shop_vsa_show_valid_pv_without_pseudo_ads
        ,nvl(shop_psa_show_valid_pv_without_pseudo_ads, 0)                                         as shop_psa_show_valid_pv_without_pseudo_ads
        ,nvl(shop_lsa_show_valid_pv_without_pseudo_ads, 0)                                         as shop_lsa_show_valid_pv_without_pseudo_ads
        ,nvl(goods_collect_ad_show_num_without_pseudo_ads, 0)                                      as goods_collect_ad_show_num_without_pseudo_ads
        ,nvl(double_goods_collect_ad_show_num_without_pseudo_ads, 0)                               as double_goods_collect_ad_show_num_without_pseudo_ads
        ,nvl(2_2_double_goods_collect_ad_show_num_without_pseudo_ads, 0)                           as 2_2_double_goods_collect_ad_show_num_without_pseudo_ads
        ,nvl(goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                                 as goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(double_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                          as double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                      as 2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(goods_collect_ad_bpm_dollar_cost_without_pseudo_ads, 0)                               as goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
        ,nvl(double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads, 0)                        as double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
        ,nvl(2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads, 0)                    as 2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
        ,nvl(goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads, 0)                         as goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
        ,nvl(double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads, 0)                  as double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
        ,nvl(2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads, 0)              as 2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
        ,nvl(goods_collect_show_num, 0)                                                            as goods_collect_show_num
        ,nvl(double_goods_collect_show_num, 0)                                                     as double_goods_collect_show_num
        ,nvl(2_2_double_goods_collect_show_num, 0)                                                 as 2_2_double_goods_collect_show_num
        ,null                                                                                      as is_high_monetization_value
        ,nvl(outer_show_valid_pv, 0)                                                               as outer_show_valid_pv
        ,nvl(outer_show_valid_pv_without_promote, 0)                                               as outer_show_valid_pv_without_promote
        ,nvl(outer_show_valid_pv_without_pseudo_ads, 0)                                            as outer_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_to_3_outer_ad_show_valid_pv, 0)                                               as g_pos_0_to_3_outer_ad_show_valid_pv
        ,nvl(g_pos_0_to_3_outer_ad_show_valid_pv_without_promote, 0)                               as g_pos_0_to_3_outer_ad_show_valid_pv_without_promote
        ,nvl(g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads, 0)                            as g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_outer_ad_show_valid_pv, 0)                                                    as g_pos_0_outer_ad_show_valid_pv
        ,nvl(g_pos_0_outer_ad_show_valid_pv_without_promote, 0)                                    as g_pos_0_outer_ad_show_valid_pv_without_promote
        ,nvl(inner_show_valid_pv_without_promote, 0)                                               as inner_show_valid_pv_without_promote
        ,nvl(g_pos_0_to_3_inner_ad_show_valid_pv, 0)                                               as g_pos_0_to_3_inner_ad_show_valid_pv
        ,nvl(g_pos_0_to_3_inner_ad_show_valid_pv_without_promote, 0)                               as g_pos_0_to_3_inner_ad_show_valid_pv_without_promote
        ,nvl(2_and_2_2_double_goods_collect_show_pv, 0)                                            as 2_and_2_2_double_goods_collect_show_pv
        ,nvl(2_and_2_2_double_goods_collect_show_num, 0)                                           as 2_and_2_2_double_goods_collect_show_num
        ,nvl(all_goods_collect_show_pv, 0)                                                         as all_goods_collect_show_pv
        ,nvl(all_goods_collect_show_num, 0)                                                        as all_goods_collect_show_num
        ,nvl(goods_collect_ad_show_cnt_without_pseudo_ads, 0)                                      as goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(double_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                               as double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                     as 2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(all_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                                  as all_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(roi2_pseudo_all_goods_collect_ad_show_cnt, 0)                                         as roi2_pseudo_all_goods_collect_ad_show_cnt
        ,nvl(roi2_normal_all_goods_collect_ad_show_cnt, 0)                                         as roi2_normal_all_goods_collect_ad_show_cnt
        ,nvl(g_pos_0_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                              as g_pos_0_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(g_pos_0_double_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                       as g_pos_0_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(g_pos_0_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads, 0)             as g_pos_0_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(g_pos_0_all_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                          as g_pos_0_all_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(g_pos_1_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                              as g_pos_1_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(g_pos_1_double_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                       as g_pos_1_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(g_pos_1_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads, 0)             as g_pos_1_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(g_pos_1_all_goods_collect_ad_show_cnt_without_pseudo_ads, 0)                          as g_pos_1_all_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(double_and_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads, 0)          as double_and_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
        ,nvl(2_and_2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads, 0)        as 2_and_2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
        ,nvl(2_and_2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads, 0)              as 2_and_2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
        ,nvl(2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                as 2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(all_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                             as all_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(roi2_pseudo_all_goods_collect_ad_show_valid_pv, 0)                                    as roi2_pseudo_all_goods_collect_ad_show_valid_pv
        ,nvl(roi2_normal_all_goods_collect_ad_show_valid_pv, 0)                                    as roi2_normal_all_goods_collect_ad_show_valid_pv
        ,nvl(g_pos_0_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                         as g_pos_0_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_double_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                  as g_pos_0_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)        as g_pos_0_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_all_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                     as g_pos_0_all_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_1_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                         as g_pos_1_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_1_double_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                  as g_pos_1_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_1_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)        as g_pos_1_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_1_all_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)                     as g_pos_1_all_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(double_and_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads, 0)     as double_and_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
        ,nvl(goods_collect_search_result_show_cnt, 0)                                              as goods_collect_search_result_show_cnt
        ,nvl(double_goods_collect_search_result_show_cnt, 0)                                       as double_goods_collect_search_result_show_cnt
        ,nvl(2_and_2_2_double_goods_collect_search_result_show_cnt, 0)                             as 2_and_2_2_double_goods_collect_search_result_show_cnt
        ,nvl(all_goods_collect_search_result_show_cnt, 0)                                          as all_goods_collect_search_result_show_cnt
        --- new add 2025.03.11
        ,nvl(ole_show_valid_pv_without_promote, 0)                                                 as ole_show_valid_pv_without_promote
        ,nvl(travel_ent_show_valid_pv_without_promote, 0)                                          as travel_ent_show_valid_pv_without_promote
        ,nvl(lead_services_show_valid_pv_without_promote, 0)                                       as lead_services_show_valid_pv_without_promote
        ,nvl(app_gaming_show_valid_pv_without_promote, 0)                                          as app_gaming_show_valid_pv_without_promote
        ,nvl(travel_show_valid_pv_without_promote, 0)                                              as travel_show_valid_pv_without_promote
        ,nvl(ent_show_valid_pv_without_promote, 0)                                                 as ent_show_valid_pv_without_promote
        ,nvl(lead_auto_show_valid_pv_without_promote, 0)                                           as lead_auto_show_valid_pv_without_promote
        ,nvl(lead_unauto_show_valid_pv_without_promote, 0)                                         as lead_unauto_show_valid_pv_without_promote
        ,nvl(shop_card_ads_show_valid_pv, 0)                                                       as shop_card_ads_show_valid_pv
        ,nvl(ole_show_without_promote, 0)                                                          as ole_show_without_promote
        ,nvl(travel_ent_show_without_promote, 0)                                                   as travel_ent_show_without_promote
        ,nvl(lead_services_show_without_promote, 0)                                                as lead_services_show_without_promote
        ,nvl(app_gaming_show_without_promote, 0)                                                   as app_gaming_show_without_promote
        ,nvl(travel_show_without_promote, 0)                                                       as travel_show_without_promote
        ,nvl(ent_show_without_promote, 0)                                                          as ent_show_without_promote
        ,nvl(lead_auto_show_without_promote, 0)                                                    as lead_auto_show_without_promote
        ,nvl(lead_unauto_show_without_promote, 0)                                                  as lead_unauto_show_without_promote
        ,nvl(shop_card_ads_show_count, 0)                                                          as shop_card_ads_show_count
        ,nvl(normal_loose_gmv, 0)                                                                  as normal_loose_gmv
        ,nvl(normal_loose_live_gmv, 0)                                                             as normal_loose_live_gmv
        ,nvl(normal_loose_video_gmv, 0)                                                            as normal_loose_video_gmv
        ,nvl(normal_loose_goods_gmv, 0)                                                            as normal_loose_goods_gmv
        ,nvl(normal_loose_order_line_cnt, 0)                                                       as normal_loose_order_line_cnt
        ,nvl(normal_loose_sku_order_cnt, 0)                                                        as normal_loose_sku_order_cnt
        ,nvl(normal_loose_live_sku_order_cnt, 0)                                                   as normal_loose_live_sku_order_cnt
        ,nvl(normal_loose_video_sku_order_cnt, 0)                                                  as normal_loose_video_sku_order_cnt
        ,nvl(normal_loose_goods_sku_order_cnt, 0)                                                  as normal_loose_goods_sku_order_cnt
        ,nvl(ecom_content_show_cnt, 0)                                                             as ecom_content_show_cnt
        ,nvl(shop_card_ecom_content_show_cnt, 0)                                                   as shop_card_ecom_content_show_cnt
        ,nvl(shop_card_normal_loose_gmv, 0)                                                        as shop_card_normal_loose_gmv
        ,nvl(shop_card_normal_loose_order_line_cnt, 0)                                             as shop_card_normal_loose_order_line_cnt
        ,nvl(shop_card_normal_loose_sku_order_cnt, 0)                                              as shop_card_normal_loose_sku_order_cnt
        ,nvl(shop_card_normal_loose_live_sku_order_cnt, 0)                                         as shop_card_normal_loose_live_sku_order_cnt
        ,nvl(shop_card_normal_loose_video_sku_order_cnt, 0)                                        as shop_card_normal_loose_video_sku_order_cnt
        ,nvl(shop_card_normal_loose_goods_sku_order_cnt, 0)                                        as shop_card_normal_loose_goods_sku_order_cnt
        ,nvl(shop_card_normal_loose_live_gmv, 0)                                                   as shop_card_normal_loose_live_gmv
        ,nvl(shop_card_normal_loose_video_gmv, 0)                                                  as shop_card_normal_loose_video_gmv
        ,nvl(shop_card_normal_loose_goods_gmv, 0)                                                  as shop_card_normal_loose_goods_gmv
        ,nvl(shop_card_ecom_content_pv, 0)                                                         as shop_card_ecom_content_pv
        ,nvl(ecom_content_show_pv, 0)                                                              as ecom_content_show_pv
        ,nvl(shop_card_ads_dollar_cost, 0)                                                         as shop_card_ads_dollar_cost
        ,nvl(shop_card_ads_dollar_grant_cost, 0)                                                   as shop_card_ads_dollar_grant_cost
        ,nvl(shop_card_show_pv, 0)                                                                 as shop_card_show_pv
        ,nvl(sub_ecom_content_show_cnt, 0)                                                         as sub_ecom_content_show_cnt
        ,nvl(goods_collect_sub_ecom_content_show_cnt, 0)                                           as goods_collect_sub_ecom_content_show_cnt
        ,nvl(double_goods_collect_sub_ecom_content_show_cnt, 0)                                    as double_goods_collect_sub_ecom_content_show_cnt
        ,nvl(2_and_2_2_double_goods_collect_sub_ecom_content_show_cnt, 0)                          as 2_and_2_2_double_goods_collect_sub_ecom_content_show_cnt
        ,nvl(all_goods_collect_sub_ecom_content_show_cnt, 0)                                       as all_goods_collect_sub_ecom_content_show_cnt
        ,nvl(ole_bpm_dollar_cost_without_promote, 0)                                               as ole_bpm_dollar_cost_without_promote
        ,nvl(travel_ent_bpm_dollar_cost_without_promote, 0)                                        as travel_ent_bpm_dollar_cost_without_promote
        ,nvl(lead_services_bpm_dollar_cost_without_promote, 0)                                     as lead_services_bpm_dollar_cost_without_promote
        ,nvl(app_gaming_bpm_dollar_cost_without_promote, 0)                                        as app_gaming_bpm_dollar_cost_without_promote
        ,nvl(travel_bpm_dollar_cost_without_promote, 0)                                            as travel_bpm_dollar_cost_without_promote
        ,nvl(ent_bpm_dollar_cost_without_promote, 0)                                               as ent_bpm_dollar_cost_without_promote
        ,nvl(lead_auto_bpm_dollar_cost_without_promote, 0)                                         as lead_auto_bpm_dollar_cost_without_promote
        ,nvl(lead_unauto_bpm_dollar_cost_without_promote, 0)                                       as lead_unauto_bpm_dollar_cost_without_promote
        ,nvl(ole_bpm_dollar_grant_cost_without_promote, 0)                                         as ole_bpm_dollar_grant_cost_without_promote
        ,nvl(travel_ent_bpm_dollar_grant_cost_without_promote, 0)                                  as travel_ent_bpm_dollar_grant_cost_without_promote
        ,nvl(lead_services_bpm_dollar_grant_cost_without_promote, 0)                               as lead_services_bpm_dollar_grant_cost_without_promote
        ,nvl(app_gaming_bpm_dollar_grant_cost_without_promote, 0)                                  as app_gaming_bpm_dollar_grant_cost_without_promote
        ,nvl(travel_bpm_dollar_grant_cost_without_promote, 0)                                      as travel_bpm_dollar_grant_cost_without_promote
        ,nvl(ent_bpm_dollar_grant_cost_without_promote, 0)                                         as ent_bpm_dollar_grant_cost_without_promote
        ,nvl(lead_auto_bpm_dollar_grant_cost_without_promote, 0)                                   as lead_auto_bpm_dollar_grant_cost_without_promote
        ,nvl(lead_unauto_bpm_dollar_grant_cost_without_promote, 0)                                 as lead_unauto_bpm_dollar_grant_cost_without_promote
        ,nvl(ole_convert_count_without_promote, 0)                                                 as ole_convert_count_without_promote
        ,nvl(travel_ent_convert_count_without_promote, 0)                                          as travel_ent_convert_count_without_promote
        ,nvl(lead_services_convert_count_without_promote, 0)                                       as lead_services_convert_count_without_promote
        ,nvl(app_gaming_convert_count_without_promote, 0)                                          as app_gaming_convert_count_without_promote
        ,nvl(travel_convert_count_without_promote, 0)                                              as travel_convert_count_without_promote
        ,nvl(ent_convert_count_without_promote, 0)                                                 as ent_convert_count_without_promote
        ,nvl(lead_auto_convert_count_without_promote, 0)                                           as lead_auto_convert_count_without_promote
        ,nvl(lead_unauto_convert_count_without_promote, 0)                                         as lead_unauto_convert_count_without_promote
        ,nvl(vsa_iac_format_17_ad_show_pv, 0)                                                      as vsa_iac_format_17_ad_show_pv
        ,nvl(psa_iac_format_17_ad_show_pv, 0)                                                      as psa_iac_format_17_ad_show_pv
        ,nvl(vsa_iac_format_18_ad_show_pv, 0)                                                      as vsa_iac_format_18_ad_show_pv
        ,nvl(psa_iac_format_18_ad_show_pv, 0)                                                      as psa_iac_format_18_ad_show_pv
        ,nvl(vsa_iac_format_19_ad_show_pv, 0)                                                      as vsa_iac_format_19_ad_show_pv
        ,nvl(psa_iac_format_19_ad_show_pv, 0)                                                      as psa_iac_format_19_ad_show_pv
        ,nvl(iac_format_17_ad_show_pv, 0)                                                          as iac_format_17_ad_show_pv
        ,nvl(iac_format_18_ad_show_pv, 0)                                                          as iac_format_18_ad_show_pv
        ,nvl(iac_format_19_ad_show_pv, 0)                                                          as iac_format_19_ad_show_pv
        ,nvl(vsa_iac_ad_show_pv, 0)                                                                as vsa_iac_ad_show_pv
        ,nvl(psa_iac_ad_show_pv, 0)                                                                as psa_iac_ad_show_pv
        ,nvl(iac_ad_show_pv, 0)                                                                    as iac_ad_show_pv
        ,nvl(vsa_iac_format_17_ad_show_count, 0)                                                   as vsa_iac_format_17_ad_show_count
        ,nvl(psa_iac_format_17_ad_show_count, 0)                                                   as psa_iac_format_17_ad_show_count
        ,nvl(vsa_iac_format_18_ad_show_count, 0)                                                   as vsa_iac_format_18_ad_show_count
        ,nvl(psa_iac_format_18_ad_show_count, 0)                                                   as psa_iac_format_18_ad_show_count
        ,nvl(vsa_iac_format_19_ad_show_count, 0)                                                   as vsa_iac_format_19_ad_show_count
        ,nvl(psa_iac_format_19_ad_show_count, 0)                                                   as psa_iac_format_19_ad_show_count
        ,nvl(iac_format_17_ad_show_count, 0)                                                       as iac_format_17_ad_show_count
        ,nvl(iac_format_18_ad_show_count, 0)                                                       as iac_format_18_ad_show_count
        ,nvl(iac_format_19_ad_show_count, 0)                                                       as iac_format_19_ad_show_count
        ,nvl(vsa_iac_ad_show_count, 0)                                                             as vsa_iac_ad_show_count
        ,nvl(psa_iac_ad_show_count, 0)                                                             as psa_iac_ad_show_count
        ,nvl(iac_ad_show_count, 0)                                                                 as iac_ad_show_count
        ,nvl(vsa_iac_format_17_ad_bpm_dollar_cost, 0)                                              as vsa_iac_format_17_ad_bpm_dollar_cost
        ,nvl(psa_iac_format_17_ad_bpm_dollar_cost, 0)                                              as psa_iac_format_17_ad_bpm_dollar_cost
        ,nvl(vsa_iac_format_18_ad_bpm_dollar_cost, 0)                                              as vsa_iac_format_18_ad_bpm_dollar_cost
        ,nvl(psa_iac_format_18_ad_bpm_dollar_cost, 0)                                              as psa_iac_format_18_ad_bpm_dollar_cost
        ,nvl(vsa_iac_format_19_ad_bpm_dollar_cost, 0)                                              as vsa_iac_format_19_ad_bpm_dollar_cost
        ,nvl(psa_iac_format_19_ad_bpm_dollar_cost, 0)                                              as psa_iac_format_19_ad_bpm_dollar_cost
        ,nvl(vsa_iac_format_17_ad_bpm_dollar_grant_cost, 0)                                        as vsa_iac_format_17_ad_bpm_dollar_grant_cost
        ,nvl(psa_iac_format_17_ad_bpm_dollar_grant_cost, 0)                                        as psa_iac_format_17_ad_bpm_dollar_grant_cost
        ,nvl(vsa_iac_format_18_ad_bpm_dollar_grant_cost, 0)                                        as vsa_iac_format_18_ad_bpm_dollar_grant_cost
        ,nvl(psa_iac_format_18_ad_bpm_dollar_grant_cost, 0)                                        as psa_iac_format_18_ad_bpm_dollar_grant_cost
        ,nvl(vsa_iac_format_19_ad_bpm_dollar_grant_cost, 0)                                        as vsa_iac_format_19_ad_bpm_dollar_grant_cost
        ,nvl(psa_iac_format_19_ad_bpm_dollar_grant_cost, 0)                                        as psa_iac_format_19_ad_bpm_dollar_grant_cost
        ,nvl(enter_inner_ecom_content_show_cnt, 0)                                                 as enter_inner_ecom_content_show_cnt
        ,nvl(enter_inner_sub_ecom_content_show_cnt, 0)                                             as enter_inner_sub_ecom_content_show_cnt
        ,nvl(ad_tb.is_experience_intent, user_tb.is_experience_intent)                             as is_experience_intent
        ,nvl(ad_tb.is_local_service_poi_strong_intent, user_tb.is_local_service_poi_strong_intent) as is_local_service_poi_strong_intent
        ,nvl(ole_ads_show_valid_pv, 0)                                                             as ole_ads_show_valid_pv
        ,nvl(g_pos_0_ole_ads_show_valid_pv, 0)                                                     as g_pos_0_ole_ads_show_valid_pv
        ,nvl(g_pos_0_to_3_ole_ads_show_valid_pv, 0)                                                as g_pos_0_to_3_ole_ads_show_valid_pv
        ,nvl(g_pos_4_to_9_ole_ads_show_valid_pv, 0)                                                as g_pos_4_to_9_ole_ads_show_valid_pv
        ,nvl(g_pos_10_plus_ole_ads_show_valid_pv, 0)                                               as g_pos_10_plus_ole_ads_show_valid_pv
        ,nvl(ole_catalog_ads_show_valid_pv, 0)                                                     as ole_catalog_ads_show_valid_pv
        ,nvl(g_pos_0_ole_catalog_ads_show_valid_pv, 0)                                             as g_pos_0_ole_catalog_ads_show_valid_pv
        ,nvl(g_pos_0_to_3_ole_catalog_ads_show_valid_pv, 0)                                        as g_pos_0_to_3_ole_catalog_ads_show_valid_pv
        ,nvl(g_pos_4_to_9_ole_catalog_ads_show_valid_pv, 0)                                        as g_pos_4_to_9_ole_catalog_ads_show_valid_pv
        ,nvl(g_pos_10_plus_ole_catalog_ads_show_valid_pv, 0)                                       as g_pos_10_plus_ole_catalog_ads_show_valid_pv
        ,nvl(ole_non_catalog_ads_show_valid_pv, 0)                                                 as ole_non_catalog_ads_show_valid_pv
        ,nvl(g_pos_0_ole_non_catalog_ads_show_valid_pv, 0)                                         as g_pos_0_ole_non_catalog_ads_show_valid_pv
        ,nvl(g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv, 0)                                    as g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
        ,nvl(g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv, 0)                                    as g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
        ,nvl(g_pos_10_plus_ole_non_catalog_ads_show_valid_pv, 0)                                   as g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
        ,nvl(ole_video_ads_show_valid_pv, 0)                                                       as ole_video_ads_show_valid_pv
        ,nvl(g_pos_0_ole_video_ads_show_valid_pv, 0)                                               as g_pos_0_ole_video_ads_show_valid_pv
        ,nvl(g_pos_0_to_3_ole_video_ads_show_valid_pv, 0)                                          as g_pos_0_to_3_ole_video_ads_show_valid_pv
        ,nvl(g_pos_4_to_9_ole_video_ads_show_valid_pv, 0)                                          as g_pos_4_to_9_ole_video_ads_show_valid_pv
        ,nvl(g_pos_10_plus_ole_video_ads_show_valid_pv, 0)                                         as g_pos_10_plus_ole_video_ads_show_valid_pv
        ,nvl(ole_carousel_ads_show_valid_pv, 0)                                                    as ole_carousel_ads_show_valid_pv
        ,nvl(g_pos_0_ole_carousel_ads_show_valid_pv, 0)                                            as g_pos_0_ole_carousel_ads_show_valid_pv
        ,nvl(g_pos_0_to_3_ole_carousel_ads_show_valid_pv, 0)                                       as g_pos_0_to_3_ole_carousel_ads_show_valid_pv
        ,nvl(g_pos_4_to_9_ole_carousel_ads_show_valid_pv, 0)                                       as g_pos_4_to_9_ole_carousel_ads_show_valid_pv
        ,nvl(g_pos_10_plus_ole_carousel_ads_show_valid_pv, 0)                                      as g_pos_10_plus_ole_carousel_ads_show_valid_pv
        ,nvl(ole_ads_show_count, 0)                                                                as ole_ads_show_count
        ,nvl(g_pos_0_ole_ads_show_count, 0)                                                        as g_pos_0_ole_ads_show_count
        ,nvl(g_pos_0_to_3_ole_ads_show_count, 0)                                                   as g_pos_0_to_3_ole_ads_show_count
        ,nvl(g_pos_4_to_9_ole_ads_show_count, 0)                                                   as g_pos_4_to_9_ole_ads_show_count
        ,nvl(g_pos_10_plus_ole_ads_show_count, 0)                                                  as g_pos_10_plus_ole_ads_show_count
        ,nvl(ole_catalog_ads_show_count, 0)                                                        as ole_catalog_ads_show_count
        ,nvl(g_pos_0_ole_catalog_ads_show_count, 0)                                                as g_pos_0_ole_catalog_ads_show_count
        ,nvl(g_pos_0_to_3_ole_catalog_ads_show_count, 0)                                           as g_pos_0_to_3_ole_catalog_ads_show_count
        ,nvl(g_pos_4_to_9_ole_catalog_ads_show_count, 0)                                           as g_pos_4_to_9_ole_catalog_ads_show_count
        ,nvl(g_pos_10_plus_ole_catalog_ads_show_count, 0)                                          as g_pos_10_plus_ole_catalog_ads_show_count
        ,nvl(ole_non_catalog_ads_show_count, 0)                                                    as ole_non_catalog_ads_show_count
        ,nvl(g_pos_0_ole_non_catalog_ads_show_count, 0)                                            as g_pos_0_ole_non_catalog_ads_show_count
        ,nvl(g_pos_0_to_3_ole_non_catalog_ads_show_count, 0)                                       as g_pos_0_to_3_ole_non_catalog_ads_show_count
        ,nvl(g_pos_4_to_9_ole_non_catalog_ads_show_count, 0)                                       as g_pos_4_to_9_ole_non_catalog_ads_show_count
        ,nvl(g_pos_10_plus_ole_non_catalog_ads_show_count, 0)                                      as g_pos_10_plus_ole_non_catalog_ads_show_count
        ,nvl(ole_video_ads_show_count, 0)                                                          as ole_video_ads_show_count
        ,nvl(g_pos_0_ole_video_ads_show_count, 0)                                                  as g_pos_0_ole_video_ads_show_count
        ,nvl(g_pos_0_to_3_ole_video_ads_show_count, 0)                                             as g_pos_0_to_3_ole_video_ads_show_count
        ,nvl(g_pos_4_to_9_ole_video_ads_show_count, 0)                                             as g_pos_4_to_9_ole_video_ads_show_count
        ,nvl(g_pos_10_plus_ole_video_ads_show_count, 0)                                            as g_pos_10_plus_ole_video_ads_show_count
        ,nvl(ole_carousel_ads_show_count, 0)                                                       as ole_carousel_ads_show_count
        ,nvl(g_pos_0_ole_carousel_ads_show_count, 0)                                               as g_pos_0_ole_carousel_ads_show_count
        ,nvl(g_pos_0_to_3_ole_carousel_ads_show_count, 0)                                          as g_pos_0_to_3_ole_carousel_ads_show_count
        ,nvl(g_pos_4_to_9_ole_carousel_ads_show_count, 0)                                          as g_pos_4_to_9_ole_carousel_ads_show_count
        ,nvl(g_pos_10_plus_ole_carousel_ads_show_count, 0)                                         as g_pos_10_plus_ole_carousel_ads_show_count
        ,nvl(ole_ads_dollar_cost, 0)                                                               as ole_ads_dollar_cost
        ,nvl(g_pos_0_ole_ads_dollar_cost, 0)                                                       as g_pos_0_ole_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_ads_dollar_cost, 0)                                                  as g_pos_0_to_3_ole_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_ads_dollar_cost, 0)                                                  as g_pos_4_to_9_ole_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_ads_dollar_cost, 0)                                                 as g_pos_10_plus_ole_ads_dollar_cost
        ,nvl(ole_catalog_ads_dollar_cost, 0)                                                       as ole_catalog_ads_dollar_cost
        ,nvl(g_pos_0_ole_catalog_ads_dollar_cost, 0)                                               as g_pos_0_ole_catalog_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_catalog_ads_dollar_cost, 0)                                          as g_pos_0_to_3_ole_catalog_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_catalog_ads_dollar_cost, 0)                                          as g_pos_4_to_9_ole_catalog_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_catalog_ads_dollar_cost, 0)                                         as g_pos_10_plus_ole_catalog_ads_dollar_cost
        ,nvl(ole_non_catalog_ads_dollar_cost, 0)                                                   as ole_non_catalog_ads_dollar_cost
        ,nvl(g_pos_0_ole_non_catalog_ads_dollar_cost, 0)                                           as g_pos_0_ole_non_catalog_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_non_catalog_ads_dollar_cost, 0)                                      as g_pos_0_to_3_ole_non_catalog_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_non_catalog_ads_dollar_cost, 0)                                      as g_pos_4_to_9_ole_non_catalog_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_non_catalog_ads_dollar_cost, 0)                                     as g_pos_10_plus_ole_non_catalog_ads_dollar_cost
        ,nvl(ole_video_ads_dollar_cost, 0)                                                         as ole_video_ads_dollar_cost
        ,nvl(g_pos_0_ole_video_ads_dollar_cost, 0)                                                 as g_pos_0_ole_video_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_video_ads_dollar_cost, 0)                                            as g_pos_0_to_3_ole_video_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_video_ads_dollar_cost, 0)                                            as g_pos_4_to_9_ole_video_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_video_ads_dollar_cost, 0)                                           as g_pos_10_plus_ole_video_ads_dollar_cost
        ,nvl(ole_carousel_ads_dollar_cost, 0)                                                      as ole_carousel_ads_dollar_cost
        ,nvl(g_pos_0_ole_carousel_ads_dollar_cost, 0)                                              as g_pos_0_ole_carousel_ads_dollar_cost
        ,nvl(g_pos_0_to_3_ole_carousel_ads_dollar_cost, 0)                                         as g_pos_0_to_3_ole_carousel_ads_dollar_cost
        ,nvl(g_pos_4_to_9_ole_carousel_ads_dollar_cost, 0)                                         as g_pos_4_to_9_ole_carousel_ads_dollar_cost
        ,nvl(g_pos_10_plus_ole_carousel_ads_dollar_cost, 0)                                        as g_pos_10_plus_ole_carousel_ads_dollar_cost
        ,nvl(ole_ads_dollar_revenue, 0)                                                            as ole_ads_dollar_revenue
        ,nvl(g_pos_0_ole_ads_dollar_revenue, 0)                                                    as g_pos_0_ole_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_ads_dollar_revenue, 0)                                               as g_pos_0_to_3_ole_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_ads_dollar_revenue, 0)                                               as g_pos_4_to_9_ole_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_ads_dollar_revenue, 0)                                              as g_pos_10_plus_ole_ads_dollar_revenue
        ,nvl(ole_catalog_ads_dollar_revenue, 0)                                                    as ole_catalog_ads_dollar_revenue
        ,nvl(g_pos_0_ole_catalog_ads_dollar_revenue, 0)                                            as g_pos_0_ole_catalog_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_catalog_ads_dollar_revenue, 0)                                       as g_pos_0_to_3_ole_catalog_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_catalog_ads_dollar_revenue, 0)                                       as g_pos_4_to_9_ole_catalog_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_catalog_ads_dollar_revenue, 0)                                      as g_pos_10_plus_ole_catalog_ads_dollar_revenue
        ,nvl(ole_non_catalog_ads_dollar_revenue, 0)                                                as ole_non_catalog_ads_dollar_revenue
        ,nvl(g_pos_0_ole_non_catalog_ads_dollar_revenue, 0)                                        as g_pos_0_ole_non_catalog_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue, 0)                                   as g_pos_0_to_3_ole_non_catalog_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue, 0)                                   as g_pos_4_to_9_ole_non_catalog_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_non_catalog_ads_dollar_revenue, 0)                                  as g_pos_10_plus_ole_non_catalog_ads_dollar_revenue
        ,nvl(ole_video_ads_dollar_revenue, 0)                                                      as ole_video_ads_dollar_revenue
        ,nvl(g_pos_0_ole_video_ads_dollar_revenue, 0)                                              as g_pos_0_ole_video_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_video_ads_dollar_revenue, 0)                                         as g_pos_0_to_3_ole_video_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_video_ads_dollar_revenue, 0)                                         as g_pos_4_to_9_ole_video_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_video_ads_dollar_revenue, 0)                                        as g_pos_10_plus_ole_video_ads_dollar_revenue
        ,nvl(ole_carousel_ads_dollar_revenue, 0)                                                   as ole_carousel_ads_dollar_revenue
        ,nvl(g_pos_0_ole_carousel_ads_dollar_revenue, 0)                                           as g_pos_0_ole_carousel_ads_dollar_revenue
        ,nvl(g_pos_0_to_3_ole_carousel_ads_dollar_revenue, 0)                                      as g_pos_0_to_3_ole_carousel_ads_dollar_revenue
        ,nvl(g_pos_4_to_9_ole_carousel_ads_dollar_revenue, 0)                                      as g_pos_4_to_9_ole_carousel_ads_dollar_revenue
        ,nvl(g_pos_10_plus_ole_carousel_ads_dollar_revenue, 0)                                     as g_pos_10_plus_ole_carousel_ads_dollar_revenue
        ,nvl(agg_pos_0_pac_ads_show_cnt_without_pseudo_ads, 0)                                     as agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(agg_pos_1_pac_ads_show_cnt_without_pseudo_ads, 0)                                     as agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(agg_pos_2_pac_ads_show_cnt_without_pseudo_ads, 0)                                     as agg_pos_2_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(agg_pos_3_pac_ads_show_cnt_without_pseudo_ads, 0)                                     as agg_pos_3_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(agg_pos_0_pac_ads_show_pv_without_pseudo_ads, 0)                                      as agg_pos_0_pac_ads_show_pv_without_pseudo_ads
        ,nvl(agg_pos_1_pac_ads_show_pv_without_pseudo_ads, 0)                                      as agg_pos_1_pac_ads_show_pv_without_pseudo_ads
        ,nvl(agg_pos_2_pac_ads_show_pv_without_pseudo_ads, 0)                                      as agg_pos_2_pac_ads_show_pv_without_pseudo_ads
        ,nvl(agg_pos_3_pac_ads_show_pv_without_pseudo_ads, 0)                                      as agg_pos_3_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_5_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads, 0)                            as format_5_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(format_5_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads, 0)                            as format_5_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(format_12_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads, 0)                           as format_12_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(format_12_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads, 0)                           as format_12_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads, 0)                           as format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads, 0)                           as format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads, 0)                           as format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads, 0)                           as format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(format_5_agg_pos_0_pac_ads_show_pv_without_pseudo_ads, 0)                             as format_5_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_5_agg_pos_1_pac_ads_show_pv_without_pseudo_ads, 0)                             as format_5_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_12_agg_pos_0_pac_ads_show_pv_without_pseudo_ads, 0)                            as format_12_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_12_agg_pos_1_pac_ads_show_pv_without_pseudo_ads, 0)                            as format_12_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_0_pac_ads_show_pv_without_pseudo_ads, 0)                            as format_13_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_1_pac_ads_show_pv_without_pseudo_ads, 0)                            as format_13_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_2_pac_ads_show_pv_without_pseudo_ads, 0)                            as format_13_agg_pos_2_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_3_pac_ads_show_pv_without_pseudo_ads, 0)                            as format_13_agg_pos_3_pac_ads_show_pv_without_pseudo_ads
        ,nvl(format_5_agg_pos_0_pac_ads_gmv_without_pseudo_ads, 0)                                 as format_5_agg_pos_0_pac_ads_gmv_without_pseudo_ads
        ,nvl(format_5_agg_pos_1_pac_ads_gmv_without_pseudo_ads, 0)                                 as format_5_agg_pos_1_pac_ads_gmv_without_pseudo_ads
        ,nvl(format_12_agg_pos_0_pac_ads_gmv_without_pseudo_ads, 0)                                as format_12_agg_pos_0_pac_ads_gmv_without_pseudo_ads
        ,nvl(format_12_agg_pos_1_pac_ads_gmv_without_pseudo_ads, 0)                                as format_12_agg_pos_1_pac_ads_gmv_without_pseudo_ads
        ,nvl(format_13_agg_pos_0_pac_ads_gmv_without_pseudo_ads, 0)                                as format_13_agg_pos_0_pac_ads_gmv_without_pseudo_ads
        ,nvl(format_13_agg_pos_1_pac_ads_gmv_without_pseudo_ads, 0)                                as format_13_agg_pos_1_pac_ads_gmv_without_pseudo_ads
        ,nvl(format_13_agg_pos_2_pac_ads_gmv_without_pseudo_ads, 0)                                as format_13_agg_pos_2_pac_ads_gmv_without_pseudo_ads
        ,nvl(format_13_agg_pos_3_pac_ads_gmv_without_pseudo_ads, 0)                                as format_13_agg_pos_3_pac_ads_gmv_without_pseudo_ads
        ,nvl(vsa_pac_ads_show_cnt_without_pseudo_ads, 0)                                           as vsa_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(psa_pac_ads_show_cnt_without_pseudo_ads, 0)                                           as psa_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(lsa_pac_ads_show_cnt_without_pseudo_ads, 0)                                           as lsa_pac_ads_show_cnt_without_pseudo_ads
        ,nvl(vsa_pac_ads_show_pv_without_pseudo_ads, 0)                                            as vsa_pac_ads_show_pv_without_pseudo_ads
        ,nvl(psa_pac_ads_show_pv_without_pseudo_ads, 0)                                            as psa_pac_ads_show_pv_without_pseudo_ads
        ,nvl(lsa_pac_ads_show_pv_without_pseudo_ads, 0)                                            as lsa_pac_ads_show_pv_without_pseudo_ads
        ,nvl(vsa_pac_ads_gmv_without_pseudo_ads, 0)                                                as vsa_pac_ads_gmv_without_pseudo_ads
        ,nvl(psa_pac_ads_gmv_without_pseudo_ads, 0)                                                as psa_pac_ads_gmv_without_pseudo_ads
        ,nvl(lsa_pac_ads_gmv_without_pseudo_ads, 0)                                                as lsa_pac_ads_gmv_without_pseudo_ads
        ,nvl(pac_ads_gmv_without_pseudo_ads, 0)                                                    as pac_ads_gmv_without_pseudo_ads
        ,nvl(format_13_agg_pos_0_and_1_ads_show_pv_without_pseudo_ads, 0)                          as format_13_agg_pos_0_and_1_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_0_and_2_ads_show_pv_without_pseudo_ads, 0)                          as format_13_agg_pos_0_and_2_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_0_and_3_ads_show_pv_without_pseudo_ads, 0)                          as format_13_agg_pos_0_and_3_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_1_and_2_ads_show_pv_without_pseudo_ads, 0)                          as format_13_agg_pos_1_and_2_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_1_and_3_ads_show_pv_without_pseudo_ads, 0)                          as format_13_agg_pos_1_and_3_ads_show_pv_without_pseudo_ads
        ,nvl(format_13_agg_pos_2_and_3_ads_show_pv_without_pseudo_ads, 0)                          as format_13_agg_pos_2_and_3_ads_show_pv_without_pseudo_ads
        ,nvl(goods_collect_normal_loose_gmv, 0)                                                    as goods_collect_normal_loose_gmv
        ,nvl(double_goods_collect_normal_loose_gmv, 0)                                             as double_goods_collect_normal_loose_gmv
        ,nvl(2_and_2_2_double_goods_collect_normal_loose_gmv, 0)                                   as 2_and_2_2_double_goods_collect_normal_loose_gmv
        ,nvl(all_goods_collect_normal_loose_gmv, 0)                                                as all_goods_collect_normal_loose_gmv
        ,nvl(product_card_pac_normal_loose_gmv, 0)                                                 as product_card_pac_normal_loose_gmv
        ,nvl(video_pac_normal_loose_gmv, 0)                                                        as video_pac_normal_loose_gmv
        ,nvl(live_pac_normal_loose_gmv, 0)                                                         as live_pac_normal_loose_gmv
        ,nvl(product_card_pac_ecom_content_show_cnt, 0)                                            as product_card_pac_ecom_content_show_cnt
        ,nvl(video_pac_ecom_content_show_cnt, 0)                                                   as video_pac_ecom_content_show_cnt
        ,nvl(live_pac_ecom_content_show_cnt, 0)                                                    as live_pac_ecom_content_show_cnt
        ,nvl(product_card_pac_ecom_content_show_pv, 0)                                             as product_card_pac_ecom_content_show_pv
        ,nvl(video_pac_ecom_content_show_pv, 0)                                                    as video_pac_ecom_content_show_pv
        ,nvl(live_pac_ecom_content_show_pv, 0)                                                     as live_pac_ecom_content_show_pv
        ,nvl(g_pos_0_inner_ad_show_valid_pv,0)                                                     as g_pos_0_inner_ad_show_valid_pv
        ,nvl(g_pos_0_to_3_outer_shop_ads_show_valid_pv,0)                                          as g_pos_0_to_3_outer_shop_ads_show_valid_pv
        ,nvl(g_pos_0_to_3_inner_shop_ads_show_valid_pv,0)                                          as g_pos_0_to_3_inner_shop_ads_show_valid_pv
        ,nvl(g_pos_0_outer_shop_ads_show_valid_pv,0)                                               as g_pos_0_outer_shop_ads_show_valid_pv
        ,nvl(g_pos_0_inner_shop_ads_show_valid_pv,0)                                               as g_pos_0_inner_shop_ads_show_valid_pv
        ,nvl(g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads,0)                                  as g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_inner_ad_show_valid_pv_without_pseudo_ads,0)                                  as g_pos_0_inner_ad_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_inner_ad_show_valid_pv_without_promote,0)                                     as g_pos_0_inner_ad_show_valid_pv_without_promote
        ,nvl(g_pos_0_to_5_outer_shop_ads_show_valid_pv_without_pseudo_ads,0)                       as g_pos_0_to_5_outer_shop_ads_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_to_5_inner_shop_ads_show_valid_pv_without_pseudo_ads,0)                       as g_pos_0_to_5_inner_shop_ads_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_outer_shop_ads_show_valid_pv_without_pseudo_ads,0)                            as g_pos_0_outer_shop_ads_show_valid_pv_without_pseudo_ads
        ,nvl(g_pos_0_inner_shop_ads_show_valid_pv_without_pseudo_ads,0)                            as g_pos_0_inner_shop_ads_show_valid_pv_without_pseudo_ads
        --动态分区字段
        ,'${date}'                                                                                 as p_date
        ,nvl(ad_tb.zone, user_tb.zone)                                                             as zone
from    (
            select   country_code
                    ,search_tab
                    ,is_active_search
                    ,app_code
                    ,label_level1
                    ,label_level2
                    ,label_level3
                    ,ecom_intent_cate
                    ,has_brand_intent
                    ,lvl1_cate_name
                    ,lvl2_cate_name
                    ,lvl3_cate_name
                    ,zone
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
                    ,inner_dollar_cost
                    ,inner_bpm_dollar_cost
                    ,inner_bpm_dollar_credit_cost
                    ,inner_bpm_dollar_grant_cost
                    ,inner_bpm_dollar_prepay_cost
                    ,inner_bpm_dollar_rebate_cost
                    ,inner_send_count
                    ,inner_show_count
                    ,inner_click_count
                    ,inner_convert_count
                    ,inner_ads_direct_gmv
                    ,inner_ads_gmv
                    ,show_valid_pv
                    ,inner_show_valid_pv
                    ,shop_vsa_bpm_dollar_cost
                    ,shop_psa_bpm_dollar_cost
                    ,shop_lsa_bpm_dollar_cost
                    ,shop_vsa_bpm_dollar_grant_cost
                    ,shop_psa_bpm_dollar_grant_cost
                    ,shop_lsa_bpm_dollar_grant_cost
                    ,shop_vsa_send_count
                    ,shop_psa_send_count
                    ,shop_lsa_send_count
                    ,shop_vsa_show_count
                    ,shop_psa_show_count
                    ,shop_lsa_show_count
                    ,shop_vsa_click_count
                    ,shop_psa_click_count
                    ,shop_lsa_click_count
                    ,shop_vsa_convert_count
                    ,shop_psa_convert_count
                    ,shop_lsa_convert_count
                    ,shop_vsa_show_valid_pv
                    ,shop_psa_show_valid_pv
                    ,shop_lsa_show_valid_pv
                    ,shop_ads_show_valid_pv
                    ,g_pos_0_send_count
                    ,g_pos_0_show_count
                    ,g_pos_0_click_count
                    ,g_pos_0_convert_count
                    ,g_pos_0_bpm_dollar_cost
                    ,g_pos_0_bpm_dollar_grant_cost
                    ,g_pos_0_ad_show_valid_pv
                    ,g_pos_0_to_3_send_count
                    ,g_pos_0_to_3_show_count
                    ,g_pos_0_to_3_click_count
                    ,g_pos_0_to_3_convert_count
                    ,g_pos_0_to_3_bpm_dollar_cost
                    ,g_pos_0_to_3_bpm_dollar_grant_cost
                    ,g_pos_0_to_3_ad_show_valid_pv
                    ,g_pos_0_shop_vsa_bpm_dollar_cost
                    ,g_pos_0_shop_psa_bpm_dollar_cost
                    ,g_pos_0_shop_lsa_bpm_dollar_cost
                    ,g_pos_0_shop_vsa_bpm_dollar_grant_cost
                    ,g_pos_0_shop_psa_bpm_dollar_grant_cost
                    ,g_pos_0_shop_lsa_bpm_dollar_grant_cost
                    ,g_pos_0_shop_vsa_send_count
                    ,g_pos_0_shop_psa_send_count
                    ,g_pos_0_shop_lsa_send_count
                    ,g_pos_0_shop_vsa_show_count
                    ,g_pos_0_shop_psa_show_count
                    ,g_pos_0_shop_lsa_show_count
                    ,g_pos_0_shop_vsa_click_count
                    ,g_pos_0_shop_psa_click_count
                    ,g_pos_0_shop_lsa_click_count
                    ,g_pos_0_shop_vsa_convert_count
                    ,g_pos_0_shop_psa_convert_count
                    ,g_pos_0_shop_lsa_convert_count
                    ,g_pos_0_shop_vsa_show_valid_pv
                    ,g_pos_0_shop_psa_show_valid_pv
                    ,g_pos_0_shop_lsa_show_valid_pv
                    ,g_pos_0_shop_ads_show_valid_pv
                    ,g_pos_0_to_3_shop_vsa_bpm_dollar_cost
                    ,g_pos_0_to_3_shop_psa_bpm_dollar_cost
                    ,g_pos_0_to_3_shop_lsa_bpm_dollar_cost
                    ,g_pos_0_to_3_shop_vsa_bpm_dollar_grant_cost
                    ,g_pos_0_to_3_shop_psa_bpm_dollar_grant_cost
                    ,g_pos_0_to_3_shop_lsa_bpm_dollar_grant_cost
                    ,g_pos_0_to_3_shop_vsa_send_count
                    ,g_pos_0_to_3_shop_psa_send_count
                    ,g_pos_0_to_3_shop_lsa_send_count
                    ,g_pos_0_to_3_shop_vsa_show_count
                    ,g_pos_0_to_3_shop_psa_show_count
                    ,g_pos_0_to_3_shop_lsa_show_count
                    ,g_pos_0_to_3_shop_vsa_click_count
                    ,g_pos_0_to_3_shop_psa_click_count
                    ,g_pos_0_to_3_shop_lsa_click_count
                    ,g_pos_0_to_3_shop_vsa_convert_count
                    ,g_pos_0_to_3_shop_psa_convert_count
                    ,g_pos_0_to_3_shop_lsa_convert_count
                    ,g_pos_0_to_3_shop_vsa_show_valid_pv
                    ,g_pos_0_to_3_shop_psa_show_valid_pv
                    ,g_pos_0_to_3_shop_lsa_show_valid_pv
                    ,g_pos_0_to_3_shop_ads_show_valid_pv
                    ,non_shop_ads_show_valid_pv
                    ,g_pos_0_to_3_non_shop_ads_show_valid_pv
                    ,app_ads_bpm_dollar_cost
                    ,app_ads_bpm_dollar_grant_cost
                    ,app_ads_send_count
                    ,app_ads_show_count
                    ,app_ads_click_count
                    ,app_ads_convert_count
                    ,web_ads_bpm_dollar_cost
                    ,web_ads_bpm_dollar_grant_cost
                    ,web_ads_send_count
                    ,web_ads_show_count
                    ,web_ads_click_count
                    ,web_ads_convert_count
                    ,lead_ads_bpm_dollar_cost
                    ,lead_ads_bpm_dollar_grant_cost
                    ,lead_ads_send_count
                    ,lead_ads_show_count
                    ,lead_ads_click_count
                    ,lead_ads_convert_count
                    ,app_ads_show_valid_pv
                    ,web_ads_show_valid_pv
                    ,lead_ads_show_valid_pv
                    ,pseudo_ads_show_count
                    ,pseudo_ads_click_count
                    ,pseudo_ads_convert_count
                    ,pseudo_ads_bpm_dollar_cost
                    ,pseudo_ads_bpm_dollar_grant_cost
                    ,ad_show_pv_without_pseudo_ads
                    ,shop_ads_show_pv_without_pseudo_ads
                    ,pseudo_ads_show_count_no_lift1
                    ,pseudo_ads_click_count_no_lift1
                    ,pseudo_ads_convert_count_no_lift1
                    ,pseudo_ads_bpm_dollar_cost_no_lift1
                    ,pseudo_ads_bpm_dollar_grant_cost_no_lift1
                    ,ad_show_pv_without_pseudo_ads_no_lift1
                    ,shop_ads_show_pv_without_pseudo_ads_no_lift1
                    ,g_pos_0_pseudo_ads_show_count
                    ,g_pos_0_pseudo_ads_click_count
                    ,g_pos_0_pseudo_ads_convert_count
                    ,g_pos_0_pseudo_ads_bpm_dollar_cost
                    ,g_pos_0_pseudo_ads_bpm_dollar_grant_cost
                    ,g_pos_0_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_pseudo_ads_show_count_no_lift1
                    ,g_pos_0_pseudo_ads_click_count_no_lift1
                    ,g_pos_0_pseudo_ads_convert_count_no_lift1
                    ,g_pos_0_pseudo_ads_bpm_dollar_cost_no_lift1
                    ,g_pos_0_pseudo_ads_bpm_dollar_grant_cost_no_lift1
                    ,g_pos_0_ad_show_valid_pv_without_pseudo_ads_no_lift1
                    ,g_pos_0_to_3_pseudo_ads_show_count
                    ,g_pos_0_to_3_pseudo_ads_click_count
                    ,g_pos_0_to_3_pseudo_ads_convert_count
                    ,g_pos_0_to_3_pseudo_ads_bpm_dollar_cost
                    ,g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost
                    ,g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_to_3_pseudo_ads_show_count_no_lift1
                    ,g_pos_0_to_3_pseudo_ads_click_count_no_lift1
                    ,g_pos_0_to_3_pseudo_ads_convert_count_no_lift1
                    ,g_pos_0_to_3_pseudo_ads_bpm_dollar_cost_no_lift1
                    ,g_pos_0_to_3_pseudo_ads_bpm_dollar_grant_cost_no_lift1
                    ,g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads_no_lift1
                    ,g_pos_0_to_5_ad_send_count
                    ,g_pos_0_to_5_ad_show_count
                    ,g_pos_0_to_5_ad_click_count
                    ,g_pos_0_to_5_ad_convert_count
                    ,g_pos_0_to_5_bpm_dollar_cost
                    ,g_pos_0_to_5_bpm_dollar_grant_cost
                    ,g_pos_0_to_5_show_valid_pv
                    ,g_pos_0_to_5_pseudo_ads_show_count
                    ,g_pos_0_to_5_pseudo_ads_click_count
                    ,g_pos_0_to_5_pseudo_ads_convert_count
                    ,g_pos_0_to_5_pseudo_ads_bpm_dollar_cost
                    ,g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost
                    ,g_pos_0_to_5_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_to_5_pseudo_ads_show_count_no_lift1
                    ,g_pos_0_to_5_pseudo_ads_click_count_no_lift1
                    ,g_pos_0_to_5_pseudo_ads_convert_count_no_lift1
                    ,g_pos_0_to_5_pseudo_ads_bpm_dollar_cost_no_lift1
                    ,g_pos_0_to_5_pseudo_ads_bpm_dollar_grant_cost_no_lift1
                    ,g_pos_0_to_5_show_valid_pv_without_pseudo_ads_no_lift1
                    ,promote_send_count
                    ,promote_show_count
                    ,promote_click_count
                    ,promote_convert_count
                    ,promote_bpm_dollar_cost
                    ,promote_bpm_dollar_grant_cost
                    ,show_valid_pv_without_promote
                    ,show_valid_pv_without_promote_and_pseudo_ads
                    ,shop_vsa_direct_gmv
                    ,shop_vsa_sub_order_count
                    ,shop_vsa_sku_main_order_count
                    ,shop_psa_direct_gmv
                    ,shop_psa_sub_order_count
                    ,shop_psa_sku_main_order_count
                    ,shop_lsa_direct_gmv
                    ,shop_lsa_sub_order_count
                    ,shop_lsa_sku_main_order_count
                    ,sub_order_count
                    ,sku_main_order_count
                    ,g_pos_0_shop_ads_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_to_3_shop_ads_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_to_5_shop_ads_show_valid_pv_without_pseudo_ads
                    ,shop_vsa_pseudo_ads_bpm_dollar_cost
                    ,shop_vsa_pseudo_ads_bpm_dollar_grant_cost
                    ,shop_psa_pseudo_ads_bpm_dollar_cost
                    ,shop_psa_pseudo_ads_bpm_dollar_grant_cost
                    ,shop_lsa_pseudo_ads_bpm_dollar_cost
                    ,shop_lsa_pseudo_ads_bpm_dollar_grant_cost
                    --20240820
                    ,shop_vsa_pseudo_ads_show_count
                    ,shop_psa_pseudo_ads_show_count
                    ,shop_lsa_pseudo_ads_show_count
                    ,shop_vsa_show_valid_pv_without_pseudo_ads
                    ,shop_psa_show_valid_pv_without_pseudo_ads
                    ,shop_lsa_show_valid_pv_without_pseudo_ads
                    ,goods_collect_ad_show_num_without_pseudo_ads
                    ,double_goods_collect_ad_show_num_without_pseudo_ads
                    ,2_2_double_goods_collect_ad_show_num_without_pseudo_ads
                    ,goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,double_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
                    ,double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
                    ,2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
                    ,goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
                    ,double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
                    ,2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
                    ,outer_show_valid_pv
                    ,outer_show_valid_pv_without_promote
                    ,outer_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_to_3_outer_ad_show_valid_pv
                    ,g_pos_0_to_3_outer_ad_show_valid_pv_without_promote
                    ,g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_outer_ad_show_valid_pv
                    ,g_pos_0_outer_ad_show_valid_pv_without_promote
                    ,inner_show_valid_pv_without_promote
                    ,g_pos_0_to_3_inner_ad_show_valid_pv
                    ,g_pos_0_to_3_inner_ad_show_valid_pv_without_promote
                    ,goods_collect_ad_show_cnt_without_pseudo_ads
                    ,double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,all_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,roi2_pseudo_all_goods_collect_ad_show_cnt
                    ,roi2_normal_all_goods_collect_ad_show_cnt
                    ,g_pos_0_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,g_pos_0_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,g_pos_0_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,g_pos_0_all_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,g_pos_1_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,g_pos_1_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,g_pos_1_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,g_pos_1_all_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,double_and_2_and_2_2_double_goods_collect_ad_show_cnt_without_pseudo_ads
                    ,2_and_2_2_double_goods_collect_ad_bpm_dollar_grant_cost_without_pseudo_ads
                    ,2_and_2_2_double_goods_collect_ad_bpm_dollar_cost_without_pseudo_ads
                    ,2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,all_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,roi2_pseudo_all_goods_collect_ad_show_valid_pv
                    ,roi2_normal_all_goods_collect_ad_show_valid_pv
                    ,g_pos_0_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_all_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_1_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_1_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_1_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_1_all_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,double_and_2_and_2_2_double_goods_collect_ad_show_valid_pv_without_pseudo_ads
                    ,ole_show_valid_pv_without_promote
                    ,travel_ent_show_valid_pv_without_promote
                    ,lead_services_show_valid_pv_without_promote
                    ,app_gaming_show_valid_pv_without_promote
                    ,travel_show_valid_pv_without_promote
                    ,ent_show_valid_pv_without_promote
                    ,lead_auto_show_valid_pv_without_promote
                    ,lead_unauto_show_valid_pv_without_promote
                    ,shop_card_ads_show_valid_pv
                    ,ole_show_without_promote
                    ,travel_ent_show_without_promote
                    ,lead_services_show_without_promote
                    ,app_gaming_show_without_promote
                    ,travel_show_without_promote
                    ,ent_show_without_promote
                    ,lead_auto_show_without_promote
                    ,lead_unauto_show_without_promote
                    ,shop_card_ads_show_count
                    ,shop_card_ads_dollar_cost
                    ,shop_card_ads_dollar_grant_cost
                    ,ole_bpm_dollar_cost_without_promote
                    ,travel_ent_bpm_dollar_cost_without_promote
                    ,lead_services_bpm_dollar_cost_without_promote
                    ,app_gaming_bpm_dollar_cost_without_promote
                    ,travel_bpm_dollar_cost_without_promote
                    ,ent_bpm_dollar_cost_without_promote
                    ,lead_auto_bpm_dollar_cost_without_promote
                    ,lead_unauto_bpm_dollar_cost_without_promote
                    ,ole_bpm_dollar_grant_cost_without_promote
                    ,travel_ent_bpm_dollar_grant_cost_without_promote
                    ,lead_services_bpm_dollar_grant_cost_without_promote
                    ,app_gaming_bpm_dollar_grant_cost_without_promote
                    ,travel_bpm_dollar_grant_cost_without_promote
                    ,ent_bpm_dollar_grant_cost_without_promote
                    ,lead_auto_bpm_dollar_grant_cost_without_promote
                    ,lead_unauto_bpm_dollar_grant_cost_without_promote
                    ,ole_convert_count_without_promote
                    ,travel_ent_convert_count_without_promote
                    ,lead_services_convert_count_without_promote
                    ,app_gaming_convert_count_without_promote
                    ,travel_convert_count_without_promote
                    ,ent_convert_count_without_promote
                    ,lead_auto_convert_count_without_promote
                    ,lead_unauto_convert_count_without_promote
                    ,vsa_iac_format_17_ad_show_pv
                    ,psa_iac_format_17_ad_show_pv
                    ,vsa_iac_format_18_ad_show_pv
                    ,psa_iac_format_18_ad_show_pv
                    ,vsa_iac_format_19_ad_show_pv
                    ,psa_iac_format_19_ad_show_pv
                    ,iac_format_17_ad_show_pv
                    ,iac_format_18_ad_show_pv
                    ,iac_format_19_ad_show_pv
                    ,vsa_iac_ad_show_pv
                    ,psa_iac_ad_show_pv
                    ,iac_ad_show_pv
                    ,vsa_iac_format_17_ad_show_count
                    ,psa_iac_format_17_ad_show_count
                    ,vsa_iac_format_18_ad_show_count
                    ,psa_iac_format_18_ad_show_count
                    ,vsa_iac_format_19_ad_show_count
                    ,psa_iac_format_19_ad_show_count
                    ,iac_format_17_ad_show_count
                    ,iac_format_18_ad_show_count
                    ,iac_format_19_ad_show_count
                    ,vsa_iac_ad_show_count
                    ,psa_iac_ad_show_count
                    ,iac_ad_show_count
                    ,vsa_iac_format_17_ad_bpm_dollar_cost
                    ,psa_iac_format_17_ad_bpm_dollar_cost
                    ,vsa_iac_format_18_ad_bpm_dollar_cost
                    ,psa_iac_format_18_ad_bpm_dollar_cost
                    ,vsa_iac_format_19_ad_bpm_dollar_cost
                    ,psa_iac_format_19_ad_bpm_dollar_cost
                    ,vsa_iac_format_17_ad_bpm_dollar_grant_cost
                    ,psa_iac_format_17_ad_bpm_dollar_grant_cost
                    ,vsa_iac_format_18_ad_bpm_dollar_grant_cost
                    ,psa_iac_format_18_ad_bpm_dollar_grant_cost
                    ,vsa_iac_format_19_ad_bpm_dollar_grant_cost
                    ,psa_iac_format_19_ad_bpm_dollar_grant_cost
                    ,is_experience_intent
                    ,is_local_service_poi_strong_intent
                    ,ole_ads_show_valid_pv
                    ,g_pos_0_ole_ads_show_valid_pv
                    ,g_pos_0_to_3_ole_ads_show_valid_pv
                    ,g_pos_4_to_9_ole_ads_show_valid_pv
                    ,g_pos_10_plus_ole_ads_show_valid_pv
                    ,ole_catalog_ads_show_valid_pv
                    ,g_pos_0_ole_catalog_ads_show_valid_pv
                    ,g_pos_0_to_3_ole_catalog_ads_show_valid_pv
                    ,g_pos_4_to_9_ole_catalog_ads_show_valid_pv
                    ,g_pos_10_plus_ole_catalog_ads_show_valid_pv
                    ,ole_non_catalog_ads_show_valid_pv
                    ,g_pos_0_ole_non_catalog_ads_show_valid_pv
                    ,g_pos_0_to_3_ole_non_catalog_ads_show_valid_pv
                    ,g_pos_4_to_9_ole_non_catalog_ads_show_valid_pv
                    ,g_pos_10_plus_ole_non_catalog_ads_show_valid_pv
                    ,ole_video_ads_show_valid_pv
                    ,g_pos_0_ole_video_ads_show_valid_pv
                    ,g_pos_0_to_3_ole_video_ads_show_valid_pv
                    ,g_pos_4_to_9_ole_video_ads_show_valid_pv
                    ,g_pos_10_plus_ole_video_ads_show_valid_pv
                    ,ole_carousel_ads_show_valid_pv
                    ,g_pos_0_ole_carousel_ads_show_valid_pv
                    ,g_pos_0_to_3_ole_carousel_ads_show_valid_pv
                    ,g_pos_4_to_9_ole_carousel_ads_show_valid_pv
                    ,g_pos_10_plus_ole_carousel_ads_show_valid_pv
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
                    ,agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
                    ,agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
                    ,agg_pos_2_pac_ads_show_cnt_without_pseudo_ads
                    ,agg_pos_3_pac_ads_show_cnt_without_pseudo_ads
                    ,agg_pos_0_pac_ads_show_pv_without_pseudo_ads
                    ,agg_pos_1_pac_ads_show_pv_without_pseudo_ads
                    ,agg_pos_2_pac_ads_show_pv_without_pseudo_ads
                    ,agg_pos_3_pac_ads_show_pv_without_pseudo_ads
                    ,format_5_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
                    ,format_5_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
                    ,format_12_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
                    ,format_12_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
                    ,format_13_agg_pos_0_pac_ads_show_cnt_without_pseudo_ads
                    ,format_13_agg_pos_1_pac_ads_show_cnt_without_pseudo_ads
                    ,format_13_agg_pos_2_pac_ads_show_cnt_without_pseudo_ads
                    ,format_13_agg_pos_3_pac_ads_show_cnt_without_pseudo_ads
                    ,format_5_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
                    ,format_5_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
                    ,format_12_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
                    ,format_12_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_0_pac_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_1_pac_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_2_pac_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_3_pac_ads_show_pv_without_pseudo_ads
                    ,format_5_agg_pos_0_pac_ads_gmv_without_pseudo_ads
                    ,format_5_agg_pos_1_pac_ads_gmv_without_pseudo_ads
                    ,format_12_agg_pos_0_pac_ads_gmv_without_pseudo_ads
                    ,format_12_agg_pos_1_pac_ads_gmv_without_pseudo_ads
                    ,format_13_agg_pos_0_pac_ads_gmv_without_pseudo_ads
                    ,format_13_agg_pos_1_pac_ads_gmv_without_pseudo_ads
                    ,format_13_agg_pos_2_pac_ads_gmv_without_pseudo_ads
                    ,format_13_agg_pos_3_pac_ads_gmv_without_pseudo_ads
                    ,vsa_pac_ads_show_cnt_without_pseudo_ads
                    ,psa_pac_ads_show_cnt_without_pseudo_ads
                    ,lsa_pac_ads_show_cnt_without_pseudo_ads
                    ,vsa_pac_ads_show_pv_without_pseudo_ads
                    ,psa_pac_ads_show_pv_without_pseudo_ads
                    ,lsa_pac_ads_show_pv_without_pseudo_ads
                    ,vsa_pac_ads_gmv_without_pseudo_ads
                    ,psa_pac_ads_gmv_without_pseudo_ads
                    ,lsa_pac_ads_gmv_without_pseudo_ads
                    ,pac_ads_gmv_without_pseudo_ads
                    ,format_13_agg_pos_0_and_1_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_0_and_2_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_0_and_3_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_1_and_2_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_1_and_3_ads_show_pv_without_pseudo_ads
                    ,format_13_agg_pos_2_and_3_ads_show_pv_without_pseudo_ads
                    ,g_pos_0_inner_ad_show_valid_pv
                    ,g_pos_0_to_3_outer_shop_ads_show_valid_pv
                    ,g_pos_0_to_3_inner_shop_ads_show_valid_pv
                    ,g_pos_0_outer_shop_ads_show_valid_pv
                    ,g_pos_0_inner_shop_ads_show_valid_pv
                    ,outer_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_inner_ad_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_inner_ad_show_valid_pv_without_promote
                    ,g_pos_0_to_5_outer_shop_ads_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_to_5_inner_shop_ads_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_outer_shop_ads_show_valid_pv_without_pseudo_ads
                    ,g_pos_0_inner_shop_ads_show_valid_pv_without_pseudo_ads
            from    ad_dwa.dwa_search_traffic_ad_metrics_di_utc0
            where   p_date = '${date}'
        ) ad_tb
full outer join
        (
            select   country_code
                    ,search_tab
                    ,is_active_search
                    ,app_code
                    ,label_level1
                    ,label_level2
                    ,label_level3
                    ,ecom_intent_cate
                    ,has_brand_intent
                    ,lvl1_cate_name
                    ,lvl2_cate_name
                    ,lvl3_cate_name
                    ,search_pv
                    ,enter_inner_search_pv
                    ,search_result_show_cnt
                    ,inner_video_play_cnt
                    ,zone
                    ,goods_collect_show_pv
                    ,double_goods_collect_show_pv
                    ,2_2_double_goods_collect_show_pv
                    ,goods_collect_show_num
                    ,double_goods_collect_show_num
                    ,2_2_double_goods_collect_show_num
                    ,2_and_2_2_double_goods_collect_show_pv
                    ,2_and_2_2_double_goods_collect_show_num
                    ,all_goods_collect_show_pv
                    ,all_goods_collect_show_num
                    ,goods_collect_search_result_show_cnt
                    ,double_goods_collect_search_result_show_cnt
                    ,2_and_2_2_double_goods_collect_search_result_show_cnt
                    ,all_goods_collect_search_result_show_cnt
                    ,normal_loose_gmv
                    ,normal_loose_live_gmv
                    ,normal_loose_video_gmv
                    ,normal_loose_goods_gmv
                    ,normal_loose_order_line_cnt
                    ,normal_loose_sku_order_cnt
                    ,normal_loose_live_sku_order_cnt
                    ,normal_loose_video_sku_order_cnt
                    ,normal_loose_goods_sku_order_cnt
                    ,ecom_content_show_cnt
                    ,shop_card_ecom_content_show_cnt
                    ,shop_card_normal_loose_gmv
                    ,shop_card_normal_loose_order_line_cnt
                    ,shop_card_normal_loose_sku_order_cnt
                    ,shop_card_normal_loose_live_sku_order_cnt
                    ,shop_card_normal_loose_video_sku_order_cnt
                    ,shop_card_normal_loose_goods_sku_order_cnt
                    ,shop_card_normal_loose_live_gmv
                    ,shop_card_normal_loose_video_gmv
                    ,shop_card_normal_loose_goods_gmv
                    ,shop_card_ecom_content_pv
                    ,ecom_content_show_pv
                    ,shop_card_show_pv
                    ,sub_ecom_content_show_cnt
                    ,goods_collect_sub_ecom_content_show_cnt
                    ,double_goods_collect_sub_ecom_content_show_cnt
                    ,2_and_2_2_double_goods_collect_sub_ecom_content_show_cnt
                    ,all_goods_collect_sub_ecom_content_show_cnt
                    ,enter_inner_ecom_content_show_cnt
                    ,enter_inner_sub_ecom_content_show_cnt
                    ,is_experience_intent
                    ,is_local_service_poi_strong_intent
                    ,goods_collect_normal_loose_gmv
                    ,double_goods_collect_normal_loose_gmv
                    ,2_and_2_2_double_goods_collect_normal_loose_gmv
                    ,all_goods_collect_normal_loose_gmv
                    ,product_card_pac_normal_loose_gmv
                    ,video_pac_normal_loose_gmv
                    ,live_pac_normal_loose_gmv
                    ,product_card_pac_ecom_content_show_cnt
                    ,video_pac_ecom_content_show_cnt
                    ,live_pac_ecom_content_show_cnt
                    ,product_card_pac_ecom_content_show_pv
                    ,video_pac_ecom_content_show_pv
                    ,live_pac_ecom_content_show_pv
            from    ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0
            where   date = '${date}'
        ) user_tb
on      ad_tb.country_code = user_tb.country_code
and     ad_tb.search_tab = user_tb.search_tab
and     ad_tb.is_active_search = user_tb.is_active_search
and     ad_tb.app_code = user_tb.app_code
and     ad_tb.label_level1 = user_tb.label_level1
and     ad_tb.label_level2 = user_tb.label_level2
and     ad_tb.label_level3 = user_tb.label_level3
and     ad_tb.ecom_intent_cate = user_tb.ecom_intent_cate
and     ad_tb.has_brand_intent = user_tb.has_brand_intent
and     ad_tb.lvl1_cate_name = user_tb.lvl1_cate_name
and     ad_tb.lvl2_cate_name = user_tb.lvl2_cate_name
and     ad_tb.lvl3_cate_name = user_tb.lvl3_cate_name
and     ad_tb.zone = user_tb.zone
and     ad_tb.is_experience_intent = user_tb.is_experience_intent
and     ad_tb.is_local_service_poi_strong_intent = user_tb.is_local_service_poi_strong_intent
