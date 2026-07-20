# `ad_dwa.dwa_search_traffic_adgap_di_utc0` lineage platform check

- captured_at: `2026-07-15`
- business: `search`
- target: `ad_dwa.dwa_search_traffic_adgap_di_utc0`
- reason: refresh upstream / downstream / lineage evidence for the target table page and the search lineage pipeline page

## 1. Global node mapping

- global node uid: `zkWTwT3r`
- global project id: `1156` (`NCMD - Data Warehouse Global`)
- regional local task ids: `Singapore=304619927`, `US-TTP=102340121`, `EU-TTP2=100016846`

Evidence:

```json
{"uid":"zkWTwT3r","name":"dwa_search_traffic_adgap_di_utc0","projectId":1156,"type":"hsql"}
{"localTaskId":102340121,"region":"US-TTP","globalNodeUid":"zkWTwT3r"}
{"localTaskId":100016846,"region":"EU-TTP2","globalNodeUid":"zkWTwT3r"}
{"localTaskId":304619927,"region":"Singapore","globalNodeUid":"zkWTwT3r"}
```

## 2. Current SG draft SQL direct-read upstream tables

Current SG draft SQL directly reads three tables:

1. `ad_dwd.dwd_overseas_search_stats_hourly`
2. `ad_dim.dim_search_session_info_di_utc0`
3. `ad_dim.dim_overseas_ad`

The exact excerpt is saved in:

- [dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql)

Important filters in the same excerpt:

- `label = 'show'`
- `p_date = '${date}'`
- `CASE WHEN '{{zone}}' IN ('us', 'eu') THEN dim.detection_uv ELSE 1001 END > 1000`

## 3. Current SG local online scheduler upstreams

The current SG local task `304619927` shows two confirmed online dependencies:

```json
{"projectId":150000021,"taskId":304619927,"queue":"root.virtual_ad_dw","cronExpression":null,"dependencies":[{"parentTaskId":303015816,"offsetsType":"interval","offsetFrequency":"hourly","offsets":[-23,0],"dependNonExistParents":false},{"parentTaskId":304571239,"offsetsType":"set","offsetFrequency":"daily","offsets":[0],"dependNonExistParents":false}]}
```

### 3.1 Upstream task `303015816`

```json
{"status":"success","data":{"id":303015816,"name":"dwd_overseas_search_stats_hourly","owner":"gezhipeng","frequency":"hourly","updateTime":"2026-07-07 09:10:22.000","region":"sg","projectId":150000021}}
```

`task data-outputs` did not return a registered output table for this task, so its output table was re-verified from the task SQL itself:

```sql
INSERT OVERWRITE TABLE ad_dwd.dwd_overseas_search_stats_hourly PARTITION(p_date='${date}',hour='${hour}',zone='{{zone}}')
```

### 3.2 Upstream task `304571239`

```json
{"status":"success","data":{"id":304571239,"name":"dim_search_session_info_di_utc0","owner":"liuhaotian.leeyx","frequency":"daily","updateTime":"2026-07-14 08:54:37.000","region":"sg","projectId":150000021}}
{"status":"success","data":{"taskId":304571239,"outputs":[{"type":"partition","storageRegion":"sg","databaseName":"ad_dim","tableName":"dim_search_session_info_di_utc0","partitions":[{"key":"p_date","value":"${date}"},{"key":"zone","value":"row"}]}]}}
```

### 3.3 What this does **not** prove

- This online dependency list does **not** include a direct task dependency for `ad_dim.dim_overseas_ad`.
- So `ad_dim.dim_overseas_ad` is currently a **verified SQL direct-read table**, but **not** a verified current SG local direct scheduler upstream from this check alone.

## 4. Unified / draft dependency signal that differs from the current SG local online task

Recursive extraction over the Oceanus `node get` payload shows three per-region local task configurations. The SG-shaped config includes an extra direct parent task `304480955`:

```json
{"projectId":1156,"taskId":102340121,"queue":"root.otter_ad_dw","cronExpression":"0 0 * * *","dependencies":"[{\"parentTaskId\":101549110,\"offsetsType\":\"set\",\"dependNonExistParents\":false,\"offsetFrequency\":\"daily\",\"offsets\":[0],\"branchIds\":null},{\"parentTaskId\":101652068,\"offsetsType\":\"set\",\"dependNonExistParents\":false,\"offsetFrequency\":\"daily\",\"offsets\":[0],\"branchIds\":null},{\"parentTaskId\":101545258,\"offsetsType\":\"interval\",\"dependNonExistParents\":false,\"offsetFrequency\":\"hourly\",\"offsets\":[-23,0],\"branchIds\":null},{\"parentTaskId\":102418830,\"offsetsType\":\"set\",\"dependNonExistParents\":false,\"offsetFrequency\":\"daily\",\"offsets\":[0],\"branchIds\":null}]"}
{"projectId":129,"taskId":100016846,"queue":"root.virtual_ad_dw","cronExpression":"0 0 * * *","dependencies":"[{\"parentTaskId\":100011228,\"offsetsType\":\"interval\",\"dependNonExistParents\":false,\"offsetFrequency\":\"hourly\",\"offsets\":[-23,0],\"branchIds\":null},{\"parentTaskId\":100013925,\"offsetsType\":\"set\",\"dependNonExistParents\":false,\"offsetFrequency\":\"daily\",\"offsets\":[0],\"branchIds\":null},{\"parentTaskId\":100003842,\"offsetsType\":\"set\",\"dependNonExistParents\":false,\"offsetFrequency\":\"daily\",\"offsets\":[0],\"branchIds\":null}]"}
{"projectId":150000021,"taskId":304619927,"queue":"root.virtual_ad_dw","cronExpression":"0 0 * * *","dependencies":"[{\"parentTaskId\":303015816,\"offsetsType\":\"interval\",\"dependNonExistParents\":false,\"offsetFrequency\":\"hourly\",\"offsets\":[-23,0],\"branchIds\":null},{\"parentTaskId\":304571239,\"offsetsType\":\"set\",\"dependNonExistParents\":false,\"offsetFrequency\":\"daily\",\"offsets\":[0],\"branchIds\":null},{\"parentTaskId\":304480955,\"offsetsType\":\"set\",\"dependNonExistParents\":true,\"offsetFrequency\":\"daily\",\"offsets\":[0],\"branchIds\":null}]"}
```

Task `304480955` itself is:

```json
{"status":"success","data":{"id":304480955,"name":"[TT搜索意图模型标签表]dwm_log_cons_query_intents_di","owner":"sunmingyuan.1","frequency":"daily","updateTime":"2026-07-09 07:13:28.000","region":"sg","projectId":300003636}}
{"status":"success","data":{"taskId":304480955,"outputs":[{"type":"partition","storageRegion":"sg","databaseName":"dw_ies_search","tableName":"dwm_log_cons_query_intents_di","partitions":[{"key":"date","value":"${date}"}]}]}}
```

Safe interpretation for wiki use:

- `dw_ies_search.dwm_log_cons_query_intents_di` is a **verified transitive intent source table** for the chain.
- It also appears as a **draft / unified dependency signal** in the SG-shaped Oceanus payload.
- But this check does **not** upgrade it to a **confirmed current SG local online direct scheduler upstream**, because `dorado task get 304619927 -r sg` does not list it.

## 5. Verified SG downstream

```json
{"root":{"id":304619927,"name":"dwa_search_traffic_adgap_di_utc0","version":20,"projectId":150000021},"downstream":[{"id":304950615,"name":"TTMPSearchAds_TTSAAdgapStartPosition_1763706375715_PROD","projectId":300000014,"projectName":"Data-数据平台-查询分析-风神_SG","type":"hsql","regionName":"sg"},{"id":305122983,"name":"fission_ad_dwa_dwa_search_traffic_adgap_di_utc0_replica_table_sync","projectId":150000021,"projectName":"NCMD - Data Warehouse Base","type":"replica_sync","regionName":"sg"}]}
```

Additional checks:

```json
{"status":"success","data":{"id":304950615,"name":"TTMPSearchAds_TTSAAdgapStartPosition_1763706375715_PROD","projectId":300000014,"projectName":null,"owner":"liuhaotian.leeyx","type":"hsql","frequency":"daily","detail":null}}
{"status":"success","data":{"taskId":304950615,"outputs":[]}}
{"status":"success","data":{"taskId":305122983,"outputs":[{"type":"partition","storageRegion":"va","databaseName":"ad_dwa","tableName":"dwa_search_traffic_adgap_di_utc0","partitions":[{"key":"p_date","value":"${date}"},{"key":"zone","value":"${dynamic}"}]}]}}
```

Safe interpretation for wiki use:

- `304950615` is a confirmed direct downstream consumer task, but this check did not verify a Hive table output for it.
- `305122983` is a confirmed direct downstream `replica_sync` task, and it writes `va.ad_dwa.dwa_search_traffic_adgap_di_utc0`.

## 6. Catalog limitation noted during this check

Direct Hive catalog lookup in SG did not return the table entity:

```json
{"message":"CoralNG API error: 您所访问的[table]: [ad_dwa.dwa_search_traffic_adgap_di_utc0] qualifiedName=table:///ad_dwa/dwa_search_traffic_adgap_di_utc0@6不存在","code":34013}
```

So this lineage refresh is intentionally anchored on:

1. Oceanus global node mapping
2. Current SG draft SQL excerpt
3. Current SG local Dorado task dependencies
4. Downstream task graph

## 7. Safe conclusions

1. Current **direct SQL read** upstream tables are `ad_dwd.dwd_overseas_search_stats_hourly`, `ad_dim.dim_search_session_info_di_utc0`, and `ad_dim.dim_overseas_ad`.
2. Current **confirmed SG local online direct scheduler upstreams** are `303015816 -> ad_dwd.dwd_overseas_search_stats_hourly` and `304571239 -> ad_dim.dim_search_session_info_di_utc0`.
3. `dw_ies_search.dwm_log_cons_query_intents_di` should be written as a **transitive intent source / draft-unified dependency signal**, not as a confirmed current SG local direct scheduler upstream.
4. Current **confirmed SG downstreams** include one consumer task (`304950615`) and one replica sync task (`305122983 -> va.ad_dwa.dwa_search_traffic_adgap_di_utc0`).
