---
source_platform: "oceanus+hive+aeolus"
source_type: "reference"
imported_at: "2026-07-14 21:36:33 +0800"
import_reason: "Platform investigation for search business ingest of the adgap pv-mingap and intent-filter requirement."
---

# Platform Check: adgap pv-mingap + intent filters

## Scope

- Business: `search`
- Requirement: `adgap看板上新增pv粒度指标，支持是否电商意图和是否生服意图的维度筛选`
- Goal: verify what is already published, what only exists in Oceanus draft SQL, and what is still only in PRD / tech design.

## Commands used

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli -j oceanus node local-task-id get \
  --global-node-uid NeGn6Qw89 --global-node-uid xe0CbL2C --global-node-uid zkWTwT3r

BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli -j oceanus node get --node-id NeGn6Qw89
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli -j oceanus node get --node-id xe0CbL2C
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli -j oceanus node get --node-id zkWTwT3r

BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j hive ddl dw_ies_search dwm_log_cons_query_intents_di --region va
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j hive ddl ad_dim dim_search_session_info_di_utc0 --region va
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j hive ddl ad_dwa dwa_search_traffic_adgap_di_utc0 --region va

BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j hive search --query 'dwm_log_cons_query_intents_di' --type HiveTable --region va
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j hive search --query 'dim_search_session_info_di_utc0' --type HiveTable --region va
BYTEDCLI_NETWORK_PROFILE=prod bytedcli -j hive search --query 'dwa_search_traffic_adgap_di_utc0' --type HiveTable --region va

bytedcli -j aeolus dataset-fields -r sg 1292403
bytedcli -j aeolus dataset-model-info -r sg --app-id 801258 --dataset-id 1292403
```

## Oceanus node mapping

| Global node uid | Entity | Project | Local task ids |
|---|---|---|---|
| `NeGn6Qw89` | `dwm_log_cons_query_intents_di` | `global_1396` | `Singapore=304480955`, `US-TTP=102585452`, `US-EastRed=600301610` |
| `xe0CbL2C` | `dim_search_session_info_di_utc0` | `global_1156` | `Singapore=304571239`, `US-TTP=102418830`, `EU-TTP2=100003842` |
| `zkWTwT3r` | `dwa_search_traffic_adgap_di_utc0` | `global_1156` | `Singapore=304619927`, `US-TTP=102340121`, `EU-TTP2=100016846` |

## Verified findings

1. `dw_ies_search.dwm_log_cons_query_intents_di` published DDL already contains:
   - `is_ecom_intent`
   - `is_local_service_intent`
   - `is_local_service_poi_strong_intent`

2. `ad_dim.dim_search_session_info_di_utc0` published DDL contains:
   - `ecom_intent_cate`
   - `is_local_service_intent`
   - `is_local_service_poi_strong_intent`

3. `ad_dim.dim_search_session_info_di_utc0` published DDL does **not** contain `is_ecom_intent`.

4. `ad_dim.dim_search_session_info_di_utc0` current Oceanus draft SQL still joins `dwm_log_cons_query_intents_di`, but only materializes local-service intent fields from that join. It does not materialize `is_ecom_intent` into the published dimension table shape.

5. `ad_dwa.dwa_search_traffic_adgap_di_utc0` published DDL contains:
   - `adgap`
   - `search_pv`
   - `ecom_intent_cate`

6. `ad_dwa.dwa_search_traffic_adgap_di_utc0` published DDL does **not** contain:
   - `is_ecom_intent`
   - `is_local_service_intent`
   - `pv_min_gap`
   - `mingap`

7. `ad_dwa.dwa_search_traffic_adgap_di_utc0` current Oceanus draft SQL already joins `dwm_log_cons_query_intents_di` and selects:
   - `is_ecom_intent`
   - `is_local_service_intent`

8. Grep on the current DWA draft SQL found no `mingap`, `min_gap`, or `pv_min_gap` token.

9. Aeolus dataset `1292403` (`TTSA Adgap&Start Position`) currently exposes:
   - dimensions: `p_date`, `zone`, `Region`, `Search Tab`, `search_tab`, `adgap`, `search_new_source`, `ecom_intent_cate`, ...
   - metrics: `search_pv`, `show_count`, `dollar_cost`, `detection_uv`, `avgstartpos`

10. Aeolus dataset `1292403` currently does **not** expose:
   - `is_ecom_intent`
   - `is_local_service_intent`
   - `pv_min_gap`
   - `mingap`

11. Aeolus dataset model info shows the backing table is `ad_dwa.dwa_search_traffic_adgap_di_utc0`, with a required row filter on `p_date = ${date}`.

## Working conclusion for ingest

- Intent bool source of truth is the published table `dw_ies_search.dwm_log_cons_query_intents_di`.
- `dim_search_session_info_di_utc0` is a convenience dimension, but its published schema is not the source of truth for `is_ecom_intent`.
- `dwa_search_traffic_adgap_di_utc0` is the intended consumer-layer base table, but the published schema still lags the current draft SQL for the two intent bool dimensions.
- `TTSA Adgap&Start Position` still lags further behind: it has neither the two bool dimensions nor `pv_min_gap` / `mingap`.
- `PV MinGap Distribution` is still only supported by PRD / tech design evidence in this investigation. No matching published field or draft SQL token was found.
