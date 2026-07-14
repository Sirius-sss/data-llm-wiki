# Oceanus Global Development Evidence: `zkWTwT3r` `dwa_search_traffic_adgap_di_utc0`

- global_node_uid: `zkWTwT3r`
- task_name: `dwa_search_traffic_adgap_di_utc0`
- preferred_env: `oceanus-global`
- project_id: `1156`
- project_name: `NCMD - Data Warehouse Global`
- task_url: [dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156)
- local_task_ids:
  - `US-TTP=102340121`
  - `EU-TTP2=100016846`
  - `Singapore=304619927`
- captured_at: `2026-07-10`
- captured_by: `Codex`
- commands:
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword "dwa_search_traffic_adgap_di_utc0"`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id zkWTwT3r`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid zkWTwT3r`
  - `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node code get --node-id zkWTwT3r --region US-TTP`

## Task-level facts

- Type: `hsql`
- Queue: `root.virtual_ad_dw`
- Owner: `liuhaotian.leeyx`
- Draft update status: `modified`
- Global development entry: [Oceanus global node zkWTwT3r](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156)
- Legacy Singapore local entry: [Dorado task 304619927](https://dataleap-sg.tiktok-row.net/dorado/development/node/304619927?groupName=sg&project=sg_150000021)

## PRD-relevant SQL excerpt

```sql
WITH main AS (
    SELECT
        g_pos,
        stats.search_id,
        inner_search_id,
        search_tab,
        search_new_source,
        country_code,
        rit,
        show_count,
        dollar_cost,
        dimension_data,
        stats.ad_id,
        is_soft_ad,
        detection_uv,
        roi2_ad_type,
        ecom_card_type,
        external_type,
        ecom_intent_cate
    FROM ad_dwd.dwd_overseas_search_stats_hourly stats
    LEFT JOIN (
        SELECT search_id, ecom_intent_cate
        FROM ad_dim.dim_search_session_info_di_utc0
        WHERE p_date = '${date}'
    ) dim_session
    ON stats.search_id = dim_session.search_id
    LEFT JOIN (
        SELECT ad_id, detection_uv
        FROM ad_dim.dim_overseas_ad
        WHERE p_date = '${date}'
    ) dim
    ON stats.ad_id = dim.ad_id
    AND '{{zone}}' IN ('us', 'eu')
    WHERE p_date = '${date}'
      AND label = 'show'
      AND (CASE WHEN '{{zone}}' IN ('us', 'eu') THEN dim.detection_uv ELSE 1001 END) > 1000
)

INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_adgap_di_utc0
PARTITION (p_date = '${date}', zone = '{{zone}}')
```

## What this proves

- `dwa_search_traffic_adgap_di_utc0` 在 Oceanus Global 项目里能直接命中，应该把它当成这张表的首选开发入口。
- 这不是只有 SG 的单区任务。当前至少存在 `US-TTP`、`EU-TTP2`、`Singapore` 三个 local task 映射。
- 当前 SQL 仍然从 `ad_dwd.dwd_overseas_search_stats_hourly` 读取事实数据，并通过 `search_id` 关联 `ad_dim.dim_search_session_info_di_utc0` 引入 `ecom_intent_cate`。
- 当前快照里仍然只明确看到 `ecom_intent_cate`，没有看到“是否生服意图”布尔字段已经落表。

## Caveat

- 这里记录的是开发入口与关键 SQL 证据，不等于所有区都已经发布同一版代码。
- `online-remote` 接口当前返回结构异常，暂时不能把它当成线上发布态的唯一证据。
