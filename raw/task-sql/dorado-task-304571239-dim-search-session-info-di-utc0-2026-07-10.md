# Oceanus Global Development Evidence: `xe0CbL2C` `dim_search_session_info_di_utc0`

- global_node_uid: `xe0CbL2C`
- task_name: `dim_search_session_info_di_utc0`
- preferred_env: `oceanus-global`
- project_id: `1156`
- project_name: `NCMD - Data Warehouse Global`
- task_url: [dim_search_session_info_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156)
- local_task_ids:
  - `US-TTP=102418830`
  - `EU-TTP2=100003842`
  - `Singapore=304571239`
- captured_at: `2026-07-10`
- captured_by: `Codex`
- commands:
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword "dim_search_session_info_di_utc0"`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id xe0CbL2C`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid xe0CbL2C`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node code get --node-id xe0CbL2C --region Singapore`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json hive detail ad_dim dim_search_session_info_di_utc0 --region sg`

## Why this import matters

- 当前 Aeolus 数据集 `1292403` 没有暴露“是否生服意图”字段。
- `ad_dwa.dwa_search_traffic_adgap_di_utc0` 也没有落这个布尔维度。
- 但 `ad_dim.dim_search_session_info_di_utc0` 已经有生服相关字段，可以作为底表新增该维度时的直接 join 来源。

## Verified fields relevant to life-service intent

- `is_local_service_poi_strong_intent`
- `is_time_sensitive_intent`
- `is_textnet_travel`

## PRD-relevant SQL excerpt

```sql
select   session_tb.search_id
        ,ecom_intent_cate
        ,is_local_service_poi_strong_intent
        ,is_time_sensitive_intent
        ,search_new_source
        ,nvl(is_textnet_travel, 0) as is_textnet_travel
from    (... ) session_tb
left join 
        (
            select
                search_id
            , max(is_local_service_poi_strong_intent) as is_local_service_poi_strong_intent
            , max(is_time_sensitive_intent) as is_time_sensitive_intent
            , max(case when is_spam_user = 0 and is_realizable_search = 1 and local_service_intent = 'strong'
                       and local_service_todo_model in ('Accommodation', 'Travel') then 1 else 0 end) as is_textnet_travel
            from dw_ies_search.dwm_log_cons_query_intents_di
            where date = '${date}'
            group by search_id
        ) query_intents
on      session_tb.search_id = query_intents.search_id
```

## What this proves

- 生服相关口径并不是缺失在搜索画像链路里，而是已经存在于 `dim_search_session_info_di_utc0`。
- 当前 adgap 底表只接了 `ecom_intent_cate`，没有把这几个生服相关字段继续往下游传。
- 如果要在 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 里新增“是否生服意图”，最短路径是继续沿 `search_id` 从这张维表取值。

## Caveat

- 这张维表里最接近 PRD“是否生服意图”的现成布尔字段是 `is_local_service_poi_strong_intent`，它代表的是强 POI 生服意图，不一定等价于“所有生服意图”。
- 如果需求要的是强弱意图合并口径，得继续回到它的上游源表确认该用 `is_local_service_intent` 还是 `is_local_service_poi_strong_intent`。
