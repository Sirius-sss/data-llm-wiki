# Oceanus Global Development Evidence: `NeGn6Qw89` `dwm_log_cons_query_intents_di`

- global_node_uid: `NeGn6Qw89`
- task_name: `[TT搜索意图模型标签表]dwm_log_cons_query_intents_di`
- preferred_env: `oceanus-global`
- project_id: `1396`
- project_name: `NCMD - Data Science - Global`
- task_url: [dwm_log_cons_query_intents_di](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NeGn6Qw89?project=global_1396)
- known_local_task:
  - `Singapore=304480955`
- captured_at: `2026-07-10`
- captured_by: `Codex`
- commands:
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword "dwm_log_cons_query_intents_di"`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id NeGn6Qw89`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json dorado task get 304480955 --region sg`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json dorado task code --task-id 304480955 --region sg`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json hive detail dw_ies_search dwm_log_cons_query_intents_di --region sg`

## Why this import matters

- 这张表是 `dim_search_session_info_di_utc0` 引入生服意图字段时的直接上游来源。
- 当前 adgap 链路里真正能回答“是否生服意图”的底层口径，不在 Aeolus 数据集，也不在 adgap DWA 表，而是在这里先产出。

## Verified fields relevant to this requirement

- `is_ecom_intent`
- `is_local_service_intent`
- `is_local_service_strong_intent`
- `is_local_service_poi_strong_intent`
- `local_service_intent`
- `local_service_intent_online`
- `local_service_todo_model`
- `is_time_sensitive_intent`

## PRD-relevant SQL excerpt

```sql
INSERT OVERWRITE TABLE dw_ies_search.dwm_log_cons_query_intents_di PARTITION (date = '${date}')
SELECT  ...
        IF(
            query_intent_v2 LIKE '%shop%'
            OR query_intent_v2 LIKE '%addr%'
            OR query_intent_v2 LIKE '%ecom2%'
            OR query_intent_v2 LIKE '%ecom%',
            1,
            0
        ) AS is_ecom_intent,
        IF(is_local_service_intent = 1, 1, 0) AS is_local_service_intent,
        IF(local_service_intent IN ('strong'), 1, 0) AS is_local_service_strong_intent,
        local_service_intent AS local_service_intent,
        local_service_intent_online AS local_service_intent_online,
        local_service_todo_model AS local_service_todo_model,
        ...
        CASE WHEN is_realizable_search = 1 AND local_service_intent IN ('strong')
                  AND app_id IN ({{mt_main_pro_app_id}}) AND region IN ({{mt_vsls_okr_region}})
             THEN 1 ELSE 0
        END AS is_local_service_poi_strong_intent,
        ...
FROM    dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d t1
LEFT JOIN dw_ies_search.dim_mt_tiktok_search_session_info_di t2
ON      t1.search_id = t2.search_id
```

## What this proves

- “是否电商意图”在这张表里已经有现成布尔字段 `is_ecom_intent`。
- “是否生服意图”也不是没有口径，而是至少已有三种相关表达：
  - `is_local_service_intent`：生服意图，包含强弱
  - `is_local_service_strong_intent`：生服强意图
  - `is_local_service_poi_strong_intent`：强 POI 生服意图
- `dim_search_session_info_di_utc0` 当前只把其中一部分字段带下游了，说明问题不在源头，而在下游没有继续透传。

## Caveat

- 这张表当前更合适的主开发入口是你提供的 Oceanus Global 节点 `NeGn6Qw89`，不再默认把 SG Dorado task `304480955` 当成首选入口。
- SG Dorado task `304480955` 仍然可以作为 local 任务证据，但后续优先从 Global 入口定位和开发。
