set spark.executor.memory=30g;
set spark.executor.cores=4;
set spark.driver.memory=12g;
set spark.network.timeout=300;
set spark.dynamicAllocation.maxExecutors=2000;
set spark.sql.adaptive.enabled=true;
set spark.sql.fragPartition.compactEnabled=true;
set spark.sql.fragPartition.expectedBytes=134217728;
set spark.sql.fragPartition.maxFileNumPerTask=16;
set spark.sql.adaptive.maxNumPostShufflePartitions=20000;
set spark.shuffle.highlyCompressedMapStatusThreshold=20000;
set spark.sql.files.maxPartitionBytes=67108864;

with query_cate as (
    -- 依赖dwa_query_intent_tag1  取尽可能多的分区作为query 的预算流量标签 去匹配 搜索流量; 增加了version,默认同一个query 默认高版本模型结果
    SELECT
        query
        ,industry
        ,intent
        ,tag
    from (
            select   lower(query) as query
                        ,industry
                        ,intent  as intent
                        ,tag     as tag
                        ,row_number() over(partition by lower(query),industry order by coalesce(version,0) desc) as rn
                from    ad_search.dwa_query_intent_tag_lang
                where   date >= '${date-30}'
                and     date <= max_pt('ad_search.dwa_query_intent_tag_lang', 'date', 'yyyyMMdd')
                and ( industry not in ('Gaming', 'Ent') or coalesce(version, 0) <> 0)
    ) t
    where   t.rn = 1
)
insert overwrite table ad_dwa.dwa_search_traffic_query_info_di_utc0 partition (p_date = '${date}', zone = '{{zone}}')
select   session_tb.query
        ,label_level1
        ,label_level2
        ,label_level3
        ,label_level4
        ,label_level5
        ,ecom_intent_cate
        ,is_experience_intent
        ,null                as is_high_monetization_value
        ,travel_query.intent as travel_intent
        ,travel_query.tag    as travel_tag
        ,ent.intent          as ent_intent
        ,ent.tag             as ent_tag
        ,gaming_query.intent as gaming_intent
        ,gaming_query.tag    as gaming_tag
        ,auto_query.intent   as auto_intent
        ,auto_query.tag      as auto_tag
        ,detection_uv
        ,ole_query_cate.intent               as ole_intent
        ,ole_query_cate.tag               as ole_tag
        ,session_tb.query_lang
        ,fintech_query.intent as fintech_intent
        ,fintech_query.tag    as fintech_tag
        ,finserv_query.intent as finserv_intent
        ,finserv_query.tag    as finserv_tag
        ,edu_query.intent     as edu_intent
        ,edu_query.tag        as edu_tag
        ,query_category_list_level1_name
        ,query_category_list_level2_name
        ,query_category_list_level3_name
        ,is_local_service_poi_strong_intent
        ,is_time_sensitive_intent
from    (
            select   lower(query)                                                              as query
                    -- query 会对应多个label level , 因为textnet 模型识别分接近，所以存在单query 对应多个label
                    ,max(label_level1) as label_level1 --1级分类
                    ,max(label_level2) as label_level2 --2级分类
                    ,max(label_level3) as label_level3 --3级分类
                    ,max(label_level4) as label_level4 --4级分类
                    ,max(label_level5) as label_level5 --5级分类
                    ,max(ecom_intent_cate)                                                     as ecom_intent_cate
                    ,max(is_experience_intent) as is_experience_intent
                    ,count(distinct user_id)                                                   as detection_uv
                    ,max(query_lang)                                                           as query_lang
                    ,max(query_category_list_level1_name)                                      as query_category_list_level1_name
                    ,max(query_category_list_level2_name)                                      as query_category_list_level2_name
                    ,max(query_category_list_level3_name)                                      as query_category_list_level3_name
                    ,max(is_local_service_poi_strong_intent)                                   as is_local_service_poi_strong_intent
                    ,max(is_time_sensitive_intent)                                             as is_time_sensitive_intent
            from    ad_dim.dim_search_session_info_di_utc0
            where   p_date = '${date}'
            group by
                    lower(query)
        ) session_tb
left join
        (
            select   query
                    ,intent
                    ,tag
            from    query_cate
            where   industry = 'Travel'
        ) travel_query
on      session_tb.query = travel_query.query
left join
        (
            select   query
                    ,intent
                    ,tag
            from    query_cate
            where   industry = 'Gaming'
        ) gaming_query
on      session_tb.query = gaming_query.query
left join
        (
            select   query
                    ,intent
                    ,tag
            from    query_cate
            where   industry = 'Ent'
        ) ent
on      session_tb.query = ent.query
left join
        (
            select   query
                    ,intent
                    ,tag
            from    query_cate
            where   industry = 'Auto'
        ) auto_query
on      session_tb.query = auto_query.query
left  join
        (
            select query 
                    ,intent
                    ,tag
            from    query_cate
            where   industry = 'Fintech'
        ) fintech_query
on      session_tb.query = fintech_query.query
left  join
        (
            select query 
                    ,intent
                    ,tag
            from    query_cate
            where   industry = 'Finserv'
        ) finserv_query 
on      session_tb.query = finserv_query.query     
left  join
        (
            select query 
                    ,intent
                    ,tag
            from    query_cate
            where   industry = 'Edu'
        ) edu_query
on      session_tb.query = edu_query.query
left join
        (
            select   query
                    ,intent
                    ,tag
            from    query_cate
            where   industry = 'OLE'
        ) ole_query_cate
on      session_tb.query = ole_query_cate.query