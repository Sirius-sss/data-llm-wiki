---
source_platform: "hive+dorado+oceanus+decc"
source_type: "reference"
imported_at: "2026-07-21 19:45:00 +0800"
import_reason: "Supplement table-template sync / transfer / DECC evidence for re-ingesting ad_dwa.dwa_search_traffic_adgap_di_utc0."
---

# Platform Check: `ad_dwa.dwa_search_traffic_adgap_di_utc0` sync / DECC

## Scope

- Business: `search`
- Target table: `ad_dwa.dwa_search_traffic_adgap_di_utc0`
- Goal: verify table regions, producer task, replica sync, DES-HDFS / DECC transfer tasks, and current downstream graph before re-ingesting the table page with the new table template.

## Commands used

```bash
bytedcli -j hive search --query dwa_search_traffic_adgap_di_utc0 --type HiveTable --region sg
bytedcli -j hive search --query dwa_search_traffic_adgap_di_utc0 --type HiveTable --region va
bytedcli -j hive detail ad_dwa dwa_search_traffic_adgap_di_utc0 --region sg
bytedcli -j hive detail ad_dwa dwa_search_traffic_adgap_di_utc0 --region va

BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli -j oceanus node local-task-id get --global-node-uid zkWTwT3r

bytedcli -j dorado task get 304619927 --region sg
bytedcli -j dorado task data-outputs --task-id 304619927 --region sg
bytedcli -j dorado task downstream --task-id 304619927 --project-id 150000021 --depth 1 --region sg

bytedcli -j dorado task get 305122983 --region sg
bytedcli -j dorado task upstream --task-id 305122983 --project-id 150000021 --depth 1 --region sg
bytedcli -j dorado task data-outputs --task-id 305122983 --region sg

bytedcli -j dorado task get 304571270 --region sg
bytedcli -j dorado task get 304570265 --region sg
bytedcli -j dorado task data-outputs --task-id 304571270 --region sg
bytedcli -j dorado task data-outputs --task-id 304570265 --region sg
```

## Table region and catalog findings

- SG search returned the production table `ad_dwa.dwa_search_traffic_adgap_di_utc0` as `PRIMARY`.
  - latest partition: `p_date=20260720/zone=row`
  - location: `hdfs://harunasg/sunkist/user/tiger/warehouse/ad_dwa.db/dwa_search_traffic_adgap_di_utc0`
  - primary key from search metadata: `search_tab,search_new_source,country_code,rit,g_pos,adgap,tag,ecom_intent_cate`
- VA search returned the production table `ad_dwa.dwa_search_traffic_adgap_di_utc0` as `SECONDARY`.
  - latest partition: `p_date=20260718/zone=us`
  - location: `hdfs://harunava/default/user/tiger/warehouse/ad_dwa.db/dwa_search_traffic_adgap_di_utc0`
  - primary key from search metadata: `search_tab,search_new_source,country_code,rit,g_pos,adgap,tag,ecom_intent_cate`
- `hive detail` returned producer task `304619927` for SG and producer/sync task `305122983` for VA.

## Development task mapping

- Oceanus global node: `zkWTwT3r`
- Global project: `global_1156`
- Local task ids:
  - `Singapore=304619927`
  - `US-TTP=102340121`
  - `EU-TTP2=100016846`
- SG local Dorado task:
  - task id: `304619927`
  - project id: `150000021`
  - owner: `liuhaotian.leeyx`
  - type: `hsql`
  - output: `sg.ad_dwa.dwa_search_traffic_adgap_di_utc0`, `p_date=${date}`, `zone=row`

## Current SG local SQL findings

The SG local task `304619927` directly reads:

1. `ad_dwd.dwd_overseas_search_stats_hourly`
2. `ad_dim.dim_search_session_info_di_utc0`
3. `ad_dim.dim_overseas_ad`

The same SQL currently selects / derives:

- `ecom_intent_cate`
- `IF(ecom_intent_cate IS NOT NULL, 1, 0) AS is_ecom_intent`
- `is_local_service_poi_strong_intent`

The task writes:

```sql
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_adgap_di_utc0
PARTITION (p_date = '${date}', zone = '{{zone}}')
```

Important caveat: historical platform evidence from `2026-07-14` said the published DDL did not contain `is_ecom_intent`, `is_local_service_intent`, `pv_min_gap`, or `mingap`. The current task SQL shows `is_ecom_intent` and `is_local_service_poi_strong_intent` in the production SQL, but this check did not rerun full DDL comparison for all published columns.

## Current downstream and replica sync

`dorado task downstream --task-id 304619927 --project-id 150000021 --depth 1 --region sg` currently returned one direct downstream consumer task:

- `304950615`, `TTMPSearchAds_TTSAAdgapStartPosition_1784186915116_PROD`, type `hsql`, project `300000014`, region `sg`

The replica sync task still exists and is confirmed independently from VA producer metadata and task lookup:

- task id: `305122983`
- name: `fission_ad_dwa_dwa_search_traffic_adgap_di_utc0_replica_table_sync`
- type: `replica_sync`
- project id: `150000021`
- downstream region: `va`
- dependencies: `304619927`, `304571270`, `304570265`

Replica code:

```sql
copy overwrite ad_dwa.dwa_search_traffic_adgap_di_utc0 from primary partition (p_date='${date}') to (VA);
```

Caveat: `task data-outputs` for `305122983` returned an empty outputs list in this run, while the older `2026-07-15` check returned `va.ad_dwa.dwa_search_traffic_adgap_di_utc0` with `p_date=${date}`, `zone=${dynamic}`. Because the task code and VA producer metadata still point to the same replica sync, the safe current conclusion is that `305122983` is the SG -> VA replica task, but `data-outputs` was not available in the latest run.

## DES-HDFS / DECC transfer tasks

The replica sync task has two DES-HDFS upstream global HSQL tasks. These are the current confirmed DECC / transfer evidence for US/EU data into the SG table.

### US_TTP -> SG

- Oceanus Global node uid: `N4Bv1f9mj`
- Oceanus Global URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4Bv1f9mj?project=global_1156`
- Dorado task id: `304571270`
- name: `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0`
- type: `global_hsql`
- project id: `150000021`
- owner: `liuhaotian.leeyx`
- outer dependency: `ttp` parent task `102340121`
- output: `sg.ad_dwa.dwa_search_traffic_adgap_di_utc0`, dynamic `p_date`, dynamic `zone`
- DECC Link: `https://decc.tiktok-row.net/des_hdfs/data/7308671517221536005`
- Dorado Transfer Task Link: `US_TTP:https://dataleap-tx.tiktok-row.net/dorado/development/node/102789879?groupName=tx&project=tx_1629`
- DECC Transfer Job ID: `7523124233824829752`
- DECC Channel Data ID: `7308671517221536005`
- DECC Channel ID: `7008798765637370159`

Global node verification added on `2026-07-22`: `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id N4Bv1f9mj` returned node name `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0`, type `global_hsql`, project id `1156`; `node local-task-id get --global-node-uid N4Bv1f9mj` mapped it to `Singapore=304571270`. `tree-node search --project-id 1156 --keyword "dwa_search_traffic_adgap_di_utc0"` returned this node, the EU outbound node, and the main table node. Searching the full transfer task name returned no nodes in this run, so the reliable lookup path is to search the table name and select the matching `des_hdfs_*_outbound` global node.

Transfer SQL:

```sql
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_adgap_di_utc0 PARTITION(p_date , zone)
SELECT *
FROM US.ad_dwa.dwa_search_traffic_adgap_di_utc0
WHERE `p_date` IN ('${date}')
AND `zone` IN ('us')
```

Caveat: `sourceRegionInfos.deccTransferJobId` was empty, but the task code comment contains the DECC Transfer Job ID above.

### EU_TTP2 -> SG

- Oceanus Global node uid: `Nx4LmB2aP`
- Oceanus Global URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nx4LmB2aP?project=global_1156`
- Dorado task id: `304570265`
- name: `des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0`
- type: `global_hsql`
- project id: `150000021`
- owner: `liuhaotian.leeyx`
- outer dependency: `norway` parent task `100016846`
- output: `sg.ad_dwa.dwa_search_traffic_adgap_di_utc0`, dynamic `p_date`, dynamic `zone`
- DECC Link: `https://decc.tiktok-row.net/des_hdfs/data/7308673720997069061`
- Dorado Transfer Task Link: `EU_TTP2:https://dataleap-norway.tiktok-row.net/dorado/development/node/100047017?groupName=norway&project=norway_38`
- DECC Transfer Job ID: `7522789413428986117`
- DECC Channel Data ID: `7308673720997069061`
- DECC Channel ID: `7224003337207841030`

Global node verification added on `2026-07-22`: `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id Nx4LmB2aP` returned node name `des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0`, type `global_hsql`, project id `1156`; `node local-task-id get --global-node-uid Nx4LmB2aP` mapped it to `Singapore=304570265`.

Transfer SQL:

```sql
INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_adgap_di_utc0 PARTITION (p_date, zone)
SELECT *
FROM EU2.ad_dwa.dwa_search_traffic_adgap_di_utc0
WHERE `p_date` IN ('${date}')
AND `zone` IN ('eu')
```

Caveat: `sourceRegionInfos.deccTransferJobId` was empty, but the task code comment contains the DECC Transfer Job ID above.

## Safe conclusions for wiki ingest

1. `ad_dwa.dwa_search_traffic_adgap_di_utc0` belongs to `search/tables` as the DWA consumer base table for adgap / start-position analysis.
2. Confirmed physical / task regions are SG primary, VA secondary, plus US-TTP and EU-TTP2 local Oceanus tasks feeding SG through DES-HDFS / DECC outbound tasks.
3. Confirmed SG local producer is task `304619927`, local Dorado project `150000021`; use this project id for downstream/upstream lookup, not the Oceanus global project `1156`.
4. Confirmed replica task is `305122983`, copying SG primary partition to VA.
5. Confirmed DECC transfer tasks are Global nodes `N4Bv1f9mj` for US_TTP -> SG and `Nx4LmB2aP` for EU_TTP2 -> SG, mapped to SG local tasks `304571270` and `304570265`; wiki table pages should prefer the Oceanus Global URLs and keep local Dorado / Dorado Transfer Task links only as local mapping or fallback evidence.
6. Current `downstream` output only returned consumer task `304950615`; older evidence included `305122983` in downstream. Treat the replica task as confirmed by task detail / VA producer metadata rather than by the latest downstream list alone.
