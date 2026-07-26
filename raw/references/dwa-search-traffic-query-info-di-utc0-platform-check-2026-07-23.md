# `ad_dwa.dwa_search_traffic_query_info_di_utc0` platform check

- captured_at: `2026-07-23`
- business: `search`
- target: `ad_dwa.dwa_search_traffic_query_info_di_utc0`
- reason: support ingest for query-level intent/tag table and assess whether filtering `Gaming` / `Ent` `version = 0` affects search query row count.

## 1. Hive / Data Catalog metadata

Command:

```bash
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j hive detail ad_dwa dwa_search_traffic_query_info_di_utc0 --region va
```

Key evidence:

- VA catalog entity: `HiveTable:///ad_dwa/dwa_search_traffic_query_info_di_utc0@1`
- owner: `gezhipeng`
- table description: `search query category`
- latest partition at capture time: `p_date=20260722/zone=us`
- primary key from metadata: `query`
- partitions: `p_date`, `zone`
- producer Dorado task from catalog: `305126859` (`DoradoTask:///305126859@6`)
- table is a VA secondary replica; location: `hdfs://harunava/default/user/tiger/warehouse/ad_dwa.db/dwa_search_traffic_query_info_di_utc0`

Field set observed in metadata includes:

- query / label fields: `query`, `label_level1` ... `label_level5`, `query_category_list_level1_name` ... `query_category_list_level3_name`, `query_lang`
- intent/tag fields: `ecom_intent_cate`, `travel_intent`, `travel_tag`, `ent_intent`, `ent_tag`, `gaming_intent`, `gaming_tag`, `auto_intent`, `auto_tag`, `ole_intent`, `ole_tag`, `fintech_intent`, `fintech_tag`, `finserv_intent`, `finserv_tag`, `edu_intent`, `edu_tag`
- boolean / metric fields: `is_experience_intent`, `is_high_monetization_value`, `detection_uv`, `is_local_service_poi_strong_intent`, `is_time_sensitive_intent`

## 2. VA replica sync producer task

Command:

```bash
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j dorado task get 305126859 --region sg
BYTEDCLI_NETWORK_PROFILE=prod bytedcli dorado task code --task-id 305126859 --region sg
```

Task evidence:

- task id: `305126859`
- name: `fission_ad_dwa_dwa_search_traffic_query_info_di_utc0_replica_table_sync`
- type: `replica_sync`
- project id: `150000021`
- region: `sg`
- downstream region: `va`
- direct dependency: `304610044`

Task code:

```sql
set tqs.query.engine.type=sparkcli;
set tqs.use.bytequery.process.directly=true;
copy overwrite ad_dwa.dwa_search_traffic_query_info_di_utc0 from primary partition (p_date='${date}') to (VA);
```

Safe conclusion: `305126859` only copies the primary partition to VA; it is not the SQL that builds the query intent/tag fields.

## 2.1 Oceanus Global node evidence

Command:

```bash
BYTEDCLI_NETWORK_PROFILE=prod BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword "dwa_search_traffic_query_info_di_utc0"
BYTEDCLI_NETWORK_PROFILE=prod BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid NHRvziBjd
BYTEDCLI_NETWORK_PROFILE=prod BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid N34noa7fQ
```

Key evidence:

- Main detailed producer Global node: `NHRvziBjd` / `dwa_search_traffic_query_info_di_utc0` / `hsql` / project `1156`; URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NHRvziBjd?project=global_1156`.
- Cross-region Global node: `N34noa7fQ` / `dwa_search_traffic_query_info_di_utc0_cross_region` / `global_hsql` / project `1156`; URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N34noa7fQ?project=global_1156`.
- `NHRvziBjd` local mapping: SG `304609852`, US-TTP `102786080`, EU-TTP2 `100047678`.
- `N34noa7fQ` local mapping: SG `304610044`.

Safe conclusion: the final wiki table page should use the main detailed producer Global node as `dorado_task_url`, and keep the cross-region Global node as a related sync/aggregation task link.

## 3. Cross-region primary aggregation task

Command:

```bash
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j dorado task get 304610044 --region sg
BYTEDCLI_NETWORK_PROFILE=prod bytedcli dorado task code --task-id 304610044 --region sg
```

Task evidence:

- task id: `304610044`
- name: `dwa_search_traffic_query_info_di_utc0_cross_region`
- type: `global_hsql`
- project id: `150000021`
- region: `sg`
- direct dependency: `304609852`
- outer dependencies: `ttp -> 102786080`, `norway -> 100047678`

Full code saved as:

- [dwa-search-traffic-query-info-di-utc0-cross-region-304610044-sg-2026-07-23.sql](/raw/code/dwa-search-traffic-query-info-di-utc0-cross-region-304610044-sg-2026-07-23.sql)

Safe conclusion: this task union-writes `EU2.ad_dwa.dwa_search_traffic_query_info_di_utc0 zone=eu` and `US.ad_dwa.dwa_search_traffic_query_info_di_utc0 zone=us` into the primary table. It does not contain the `query_cate` model-version logic.

## 4. SG row-zone detailed producer task

Command:

```bash
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j dorado task get 304609852 --region sg
BYTEDCLI_NETWORK_PROFILE=prod bytedcli dorado task code --task-id 304609852 --region sg
```

Task evidence:

- task id: `304609852`
- name: `dwa_search_traffic_query_info_di_utc0`
- type: `hsql`
- project id: `150000021`
- region: `sg`
- dependencies: `304481004`, `304571239`
- target: `ad_dwa.dwa_search_traffic_query_info_di_utc0 partition (p_date='${date}', zone='{{zone}}')`

Full code saved as:

- [dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-07-23.sql](/raw/code/dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-07-23.sql)

Important logic from the full SQL:

1. `query_cate` scans `ad_search.dwa_query_intent_tag_lang` for `date >= '${date-30}'` and up to `max_pt(...)`.
2. It ranks one row per `lower(query), industry` by `coalesce(version, 0) desc`.
3. It currently does **not** filter `version = 0`, `version is null`, or old-version rows before `row_number()`.
4. The main driving table is `session_tb`, built from `ad_dim.dim_search_session_info_di_utc0` where `p_date = '${date}'`, grouped by `lower(query)`.
5. All industry-specific intent/tag joins from `query_cate` to `session_tb` are `left join`, including `Gaming` and `Ent`.

Safe interpretation for the current `Gaming` / `Ent` question:

- Filtering `Gaming` / `Ent` `version = 0` inside `query_cate` would reduce `gaming_intent/gaming_tag` or `ent_intent/ent_tag` coverage for queries that only have old `version = 0` rows.
- Because the producer SQL uses `session_tb left join query_cate` for `Gaming` and `Ent`, filtering those old tag rows in this producer does not remove rows from the target table by itself. The affected fields become `NULL`.
- Row count can still decrease downstream if a consumer later uses `inner join` against these tags or filters `gaming_tag is not null`, `ent_tag is not null`, etc. That is a downstream-consumption caveat, not the direct behavior of this producer SQL.

## 5. Auth / coverage caveat

Attempts to read the regional US / EU local tasks were blocked by auth in this session:

```bash
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j dorado task get 102786080 --region us-ttp
BYTEDCLI_NETWORK_PROFILE=prod bytedcli dorado task code --task-id 102786080 --region us-ttp
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j dorado task get 100047678 --region eu-ttp2
BYTEDCLI_NETWORK_PROFILE=prod bytedcli dorado task code --task-id 100047678 --region eu-ttp2
```

Observed error:

```text
Not authenticated. Run `bytedcli auth login [--begin]` to authenticate.
```

So the current ingest uses the fully readable SG detailed producer `304609852`, the readable SG cross-region aggregation task `304610044`, and the readable SG->VA replica sync task `305126859`. US / EU detailed code should be checked later if the change needs to be applied consistently across regional local tasks.
