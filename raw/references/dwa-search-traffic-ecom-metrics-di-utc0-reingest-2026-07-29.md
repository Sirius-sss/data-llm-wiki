# dwa_search_traffic_ecom_metrics_di_utc0 reingest evidence - 2026-07-29

## Scope

- Business: `search`.
- Table: `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`.
- Purpose: reingest table wiki page with current platform metadata, producer task, Global / local mapping, one-hop lineage, and sync / replica evidence.
- All platform actions were read-only.

## Commands

```bash
bytedcli --site i18n-tt --json hive search --query dwa_search_traffic_ecom_metrics_di_utc0 --type HiveTable --region sg --page-size 5
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword dwa_search_traffic_ecom_metrics_di_utc0 --limit 20
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id Nfni1jGPf
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid Nfni1jGPf
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id Naeu8LtLo
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid Naeu8LtLo
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node global-node-uid get --local-task-id 305126866 --region Singapore
bytedcli --site i18n-tt --json dorado task get 304585842 --region sg
bytedcli --site i18n-tt --json dorado task data-outputs --task-id 304585842 --region sg
bytedcli --site i18n-tt --json dorado task code --task-id 304585842 --region sg
bytedcli --site i18n-tt --json dorado task get 304585900 --region sg
bytedcli --site i18n-tt --json dorado task data-outputs --task-id 304585900 --region sg
bytedcli --site i18n-tt --json dorado task code --task-id 304585900 --region sg
bytedcli --site i18n-tt --json dorado task get 305126866 --region sg
bytedcli --site i18n-tt --json dorado task data-outputs --task-id 305126866 --region sg
bytedcli --site i18n-tt --json dorado task code --task-id 305126866 --region sg
bytedcli --site i18n-tt --json dorado task upstream --task-id 304585842 --project-id 150000021 --depth 1 --region sg
bytedcli --site i18n-tt --json dorado task downstream --task-id 304585842 --project-id 150000021 --depth 1 --region sg
bytedcli --site i18n-tt --json dorado task downstream --task-id 304585900 --project-id 150000021 --depth 1 --region sg
bytedcli --site i18n-tt dorado decc datas --endpoint-id 7008798765637370159 --decc-region US-TTP --target-region Singapore-Central -r sg --json
bytedcli --site i18n-tt dorado decc datas --endpoint-id 7224003337207841030 --decc-region EU-TTP2 --target-region Singapore-Central -r sg --json
```

## Metadata summary

- Hive exact prod table: `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0`.
- Alias / description: `电商侧流量数据聚合表` / `电商侧流量聚合数据`.
- Owner / business contact: `xiangfeng.2025`.
- Project: `NCMD - Data Warehouse Base`.
- Latest partition: `p_date=20260727/zone=row`.
- Partitions: `p_date`, `zone`.
- Catalog primary key: `search_tab,search_new_source,country_code`.
- TTL: `365`.
- Replica type: `PRIMARY`.
- Query count 30d / view count 30d: `0 / 0` in current Hive search result.
- Sample fields: `search_tab`, `search_new_source`, `search_result_show_cnt`, `ecom_content_show_pv`, `ecom_content_show_cnt`, `shop_card_ecom_content_pv`, `sub_ecom_content_show_cnt`, `goods_card_ecom_content_pv`, `live_ecom_content_show_cnt`, `video_ecom_content_show_cnt`.

## Oceanus / Dorado task evidence

| Role | Global node / task | Local mapping / task | Evidence |
|---|---|---|---|
| Main producer | `Nfni1jGPf` / `dwa_search_traffic_ecom_metrics_di_utc0` / `hsql` | Singapore `304585842`, US-TTP `102627243`, EU-TTP2 `100030247` | Oceanus Global node exists; current Global node `updateStatus=modified`, `updateTime=2026-07-29 07:51:05`, `updateUser=lizhuorui.7716`; SG local task status `runnable`, daily, queue `root.virtual_ad_dw`. |
| Cross-region loader | `Naeu8LtLo` / `dwa_search_traffic_ecom_metrics_di_utc0_cross_region` / `global_hsql` | Singapore `304585900` | SQL reads `eu2.ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0 where zone='eu'` and `us.ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0 where zone='us'`, then writes SG dynamic `p_date, zone`; current Global node `updateStatus=unmodified`, `updateTime=2026-07-16 03:08:04`. |
| Replica sync | no Oceanus Global mapping returned | Singapore `305126866` / `fission_ad_dwa_dwa_search_traffic_ecom_metrics_di_utc0_replica_table_sync` / `replica_sync` | Code snippet: `copy overwrite ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0 from primary partition (p_date='${date}') to (VA);`; data output storageRegion `va`, partition `p_date=${date}, zone=${dynamic}`. |

## Producer SQL summary

- Output: `INSERT OVERWRITE TABLE ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0 PARTITION (p_date='${date}', zone='{{zone}}')`.
- Main SQL has two branches:
  - inner flow branch: sets `search_tab='inner_flow_video'`, filters `inner_search_id <> '' and inner_search_id is not null`.
  - outer flow branch: keeps upstream `search_tab`, filters `inner_search_id = '' or inner_search_id is null`.
- Direct read tables in producer SQL:
  - `ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0`
  - `ad_dim.dim_search_session_info_di_utc0`
  - `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`
- Producer SQL groups final output by `search_tab`, `search_new_source`, `country_code`, `app_id`, `is_standalone_toko`.
- Producer SQL contains `is_local_service_poi_strong_intent_ecom_content_show_pv`, calculated as `count(if(ecom_content_show_cnt > 0 and dim_session.is_local_service_poi_strong_intent = 1, ecom.search_id, null))`.
- Producer SQL applies `HAVING if('{{zone}}' = 'row', 1001, detection_uv) > 1000`.

## One-hop lineage

### Direct scheduler upstream of SG local task `304585842`

| Task id | Task name | Owner | Type | Region |
|---:|---|---|---|---|
| `304585672` | `dwd_search_traffic_ecom_metrics_di_utc0` | `xiangfeng.2025` | `hsql` | `sg` |
| `304571239` | `dim_search_session_info_di_utc0` | `liuhaotian.leeyx` | `hsql` | `sg` |
| `304585200` | `dwd_search_traffic_user_metrics_detail_di_utc0` | `liuhaotian.leeyx` | `hsql` | `sg` |

### Direct scheduler downstream of SG local task `304585842`

| Task id | Task name | Owner | Project | Note |
|---:|---|---|---:|---|
| `304835932` | `TTMPSearchAds_SearchShopAdsPlacementPerspectiveDataset_1761114525_PROD` | `xiangfeng.2025` | `300000014` | Aeolus managed downstream. |
| `304850106` | `TTMPSearchAds_SearchAdsTrafficMetrics_dwa_search_traffic_ecom_metrics_di_utc0_1785209733557_PROD` | `liuhaotian.leeyx` | `300000014` | Aeolus managed downstream for `Search Ads Traffic Metrics`, dataset `1276137`, app `801258`. |
| `305126866` | `fission_ad_dwa_dwa_search_traffic_ecom_metrics_di_utc0_replica_table_sync` | `xiangfeng.2025` | `150000021` | Replica sync to VA. |
| `306683304` | `TTMPSearchAds_SearchAdsTrafficMetrics迭代Fabrisearch_traffic_ecom_metrics_di_utc0_1779433357654_PROD` | `xiangfeng.2025` | `300000014` | Aeolus Fabric test dataset downstream, dataset `1600408`, app `801258`. |

## Sync / DECC finding

- Main SG producer task `304585842`: code and outputs read; no `DECC`, `DES-HDFS`, or `des_hdfs` keyword found.
- Cross-region task `304585900` / Global node `Naeu8LtLo`: code and outputs read; code itself does not contain `DECC`, `DES-HDFS`, or `des_hdfs` keyword, but Oceanus `node get` returned `metadata.configuration.regions[0].taskConf.conf.configuration.operator.parameter.sourceRegionInfos`, which is the source-room setting used for DECC / DES-HDFS evidence. Therefore code / outputs keyword search is not a legal way to get DECC for this task type.
  - Source rooms from `sourceRegionInfos`: `US_TTP`, `SG`, `EU_TTP2`.
  - US-TTP source setting: owner `kanwaldeep.kaur`, Yarn queue `us-ttp/USEAST5/otter/root.otter_ad_dw`, DES-HDFS Database / endpoint id `7008798765637370159`, endpoint name `ad_dwa`, DES-HDFS Hive Table / data name `dwa_search_traffic_overall_metrics_di_utc0`, [DECC data 7569191967385534732](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569191967385534732), transfer job id empty.
  - SG source setting: Yarn queue `sg/MY/byodel26/root.byodel26_mix_ad_migrate`; no DECC endpoint / data id because it is the target storage region.
  - EU-TTP2 source setting: owner `xiangfeng.2025`, Yarn queue `eu-ttp-no/no1a/wyodel02/root.ad_dw`, DES-HDFS Database / endpoint id `7224003337207841030`, endpoint name `ad_dwa`, DES-HDFS Hive Table / data name `dwa_search_traffic_overall_metrics_di_utc0`, [DECC data 7569204888463245580](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569204888463245580), transfer job id empty.
  - Exact DECC lookup command for US source endpoint: `bytedcli --site i18n-tt dorado decc datas --endpoint-id 7008798765637370159 --decc-region US-TTP --target-region Singapore-Central -r sg --json`; validated source-setting table `dwa_search_traffic_overall_metrics_di_utc0` -> data id `7569191967385534732`.
  - Exact DECC lookup command for EU source endpoint: `bytedcli --site i18n-tt dorado decc datas --endpoint-id 7224003337207841030 --decc-region EU-TTP2 --target-region Singapore-Central -r sg --json`; validated source-setting table `dwa_search_traffic_overall_metrics_di_utc0` -> data id `7569204888463245580`.
  - Compile rule: final DECC sync table name follows the `Naeu8LtLo` source-room setting only; `dorado decc datas` is only used to validate source-room endpoint / data name.
- Replica sync task `305126866`: code and outputs read; no `DECC`, `DES-HDFS`, or `des_hdfs` keyword found. It copies primary partition to VA.
- `oceanus node global-node-uid get --local-task-id 305126866 --region Singapore` returned empty data, so no Global node was written for replica_sync.

## Compile notes

- Use Oceanus Global URL for main producer: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nfni1jGPf?project=global_1156`.
- Use Oceanus Global URL for cross-region loader: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Naeu8LtLo?project=global_1156`.
- The SG local Dorado project id is `150000021`; do not use it as the Oceanus Global URL project id.
- For table grain, do not rely only on Catalog primary key. Producer SQL also groups by `app_id` and `is_standalone_toko`, and partition keys are `p_date`, `zone`.
