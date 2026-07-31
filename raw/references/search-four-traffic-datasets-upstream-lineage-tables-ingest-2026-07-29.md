# Search four traffic datasets upstream lineage tables ingest evidence - 2026-07-29

## 取证范围

- Datasets: `Search Traffic Metrics(Inner &Out Flow)`, `Search Ecom Intent Analysis`, `Search Intent Analysis`, `TTSA Vertical Traffic Analysis`.
- 本次 ingest 业务方向：`search`。
- 本次血缘边界：四个既有 pipeline 页面中已经出现的上游表节点，以及 raw `datahub-common-pipeline-lineage-expansion-2026-07-27.md` 已核到的 producer SQL 直接读表；不继续递归展开到所有 ODS / ByteLake / 公司全域上游。

## 复用证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 Common dataset、Aeolus dataset id、source node 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 dataset model 底表、producer task 和 direct SQL 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑 intent / ecom intent 中间 DWA 表 producer SQL 直接读表。
- [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md)：支撑 Search Traffic Metrics 主链路中已落表页的上游表集合。

## 本次只读命令摘要

```bash
bytedcli --json coral hive table get --region sg --db-name <db> --table-name <table>
bytedcli --json coral hive table dorado-tasks --region sg --db-name <db> --table-name <table>
bytedcli --json dorado task get <task_id> --region sg
bytedcli --json dorado task data-outputs --task-id <task_id> --region sg
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node global-node-uid get --local-task-id <task_id> --region Singapore
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id <global_node_uid>
bytedcli --site i18n-tt --json dorado decc datas --endpoint-id <endpoint_id> --decc-region <source_region> --target-region Singapore-Central -r sg
```

## 新增 / 更新表节点结论

| 表 | 角色 | 主 producer / Global node | SQL 直接读表 | 下游 |
|---|---|---|---|---|
| `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` | 广告 search traffic DWD 明细，给 intent / ecom intent ad metrics 和 ad stats view 提供事实明细 | SG `304569580` / `F24baosl`；US `102414538`；EU `100004303` | `ad_dwd.dwd_overseas_search_overture_detail_daily_utc0`、`ad_dim.dim_search_ad_info_df_utc0`、`ad_dim.dim_search_session_info_di_utc0`、`ad_dwi.dwi_overseas_search_adengine_request_log_hourly`、`ad_dim.dim_overseas_pub_app`、`ad_dim.dim_overseas_ad` | `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0`、`ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0`、`ad_dwa.dwa_search_traffic_ad_stats_di_utc0` 等 |
| `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` | Search Intent ad metrics 聚合分支 | SG `304620065` / `fvkBU5QZ`；US `102447228`；EU `100006756` | `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` | `ad_dm.dm_search_traffic_intent_metrics_di_utc0` |
| `ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0` | Search Intent user metrics 聚合分支 | SG `304620061` / `b7c7Khlf`；US `102427712`；EU `100004394` | `ad_dim.dim_search_session_info_di_utc0`、`dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`、`ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0` | `ad_dm.dm_search_traffic_intent_metrics_di_utc0` |
| `ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0` | Search Ecom Intent ad metrics 聚合分支 | SG `304618331` / `Na7L0x7dQ`；cross-region `304618594` / `Nfww0Lx54`；US `102676063`；EU `100034315` | `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` | `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0` |
| `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0` | Search Ecom Intent user metrics 聚合分支 | SG `304585845` / `Nmu5mGuia`；cross-region `304585913` / `Nyn88777a`；US `102676005`；EU `100034312` | `ad_dim.dim_search_session_info_di_utc0`、`dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`、`ad_dwd.dwd_search_traffic_ecom_metrics_di_utc0` | `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0` |
| `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` | TT Search doc 粒度 DWM，给 user metrics 分支补 doc / ecom content show / video play 等行为指标 | SG `304481002` / `zjA8uLFl`；US-EastRed `600184595`；US-TTP `102397882` | `dwm_flow_mt_impression_search_doc_sum_1d`、`dwm_impr_mt_mario_search_doc_sum_1d`、`dwm_flow_mt_impression_search_session_sum_1d`、`dwm_impr_mt_mario_search_session_bucket_sum_1d`（来自 Coral AI 描述和 producer 依赖摘要；未在本次继续逐表补页） | `ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0`、`ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0` |

## 分区 / 主键摘要

| 表 | latest partition | 分区字段 | 主键 / 去重键 |
|---|---|---|---|
| `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` | `p_date=20260727/zone=row` | `p_date`, `zone` | `search_id` |
| `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` | `p_date=20260727/zone=eu` | `p_date`, `zone` | `country_code,search_tab,is_active_search,app_code,label_level1,label_level2,label_level3,ecom_intent_cate,has_brand_intent,lvl1_cate_name,lvl2_cate_name,lvl3_cate_name` |
| `ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0` | `date=20260727/zone=row` | `date`, `zone` | 未声明；按 group by 维度理解 |
| `ad_dwa.dwa_search_traffic_ecom_intent_ad_metrics_di_utc0` | `p_date=20260727/zone=us` | `p_date`, `zone` | `country_code,search_tab,is_active_search,app_code,ecom_intent_cate,has_brand_intent` |
| `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0` | `p_date=20260727/zone=us` | `p_date`, `zone` | `country_code,search_tab,is_active_search,app_code,ecom_intent_cate,has_brand_intent` |
| `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` | `date=20260728` | `date` | `uniq_id` |

## 同步 / DECC 取证摘要

| 表 / 同步任务 | sourceRegionInfos 结论 | DECC exact lookup | 编译口径 |
|---|---|---|---|
| `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_ad_metrics_di_utc0` / `NHmiH1319` | US-TTP endpoint `7008798765637370159`、source data id `7569191967385534732`、owner `kanwaldeep.kaur`、queue `root.otter_ad_stats_core` | endpoint 下 `7569191967385534732` 对应 `dwa_search_traffic_overall_metrics_di_utc0`；同 endpoint 另有 `dwa_search_traffic_ad_metrics_di_utc0` / `7382792781858799877` | 最终页以 sourceRegionInfos 的 data id 为源机房设置口径，同时 caveat 说明 task code 注释里的目标表 data id 不作为源设置结论 |
| `des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_ad_metrics_di_utc0` / `Nw25afx4n` | EU-TTP2 endpoint `7224003337207841030`、source data id `7569204888463245580`、owner `liuhaotian.leeyx`、queue `root.virtual_ad_dw` | endpoint 下 `7569204888463245580` 对应 `dwa_search_traffic_overall_metrics_di_utc0`；同 endpoint 另有 `dwa_search_traffic_ad_metrics_di_utc0` / `7382820507143471366` | 同上 |
| `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_intent_user_metrics_di_utc0` / `Naw7vjjGf` | US-TTP endpoint `7008798765637370159`、source data id `7569191967385534732`、owner `kanwaldeep.kaur`、queue `root.otter_ad_stats_core` | endpoint 下 source data id 对应 `dwa_search_traffic_overall_metrics_di_utc0`；同 endpoint 另有 `dwa_search_traffic_intent_user_metrics_di_utc0` / `7369221737466216709` | 同上 |
| `des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_intent_user_metrics_di_utc0` / `Nkn9waR1d` | EU-TTP2 endpoint `7224003337207841030`、source data id `7569204888463245580`、owner `liuhaotian.leeyx`、queue `root.virtual_ad_dw` | endpoint 下 source data id 对应 `dwa_search_traffic_overall_metrics_di_utc0`；同 endpoint 另有 `dwa_search_traffic_intent_user_metrics_di_utc0` / `7369343069474537734` | 同上 |
| `dwa_search_traffic_ecom_intent_ad_metrics_di_utc0_cross_region` / `Nfww0Lx54` | US-TTP / SG / EU-TTP2 source rooms；US / EU source data id 仍为 `7569191967385534732` / `7569204888463245580` | endpoint 下另有 ecom intent ad target data id `7483494524648702213` / `7483498282980262149`，但 source setting data id 对应 `dwa_search_traffic_overall_metrics_di_utc0` | 写清 cross-region 从 US/EU 同名表汇入；DECC data link 只按 sourceRegionInfos 写 |
| `dwa_search_traffic_ecom_intent_user_metrics_di_utc0_cross_region` / `Nyn88777a` | US-TTP / SG / EU-TTP2 source rooms；US / EU source data id 仍为 `7569191967385534732` / `7569204888463245580` | endpoint 下另有 ecom intent user target data id `7483494123790500151` / `7483494123790696759`，但 source setting data id 对应 `dwa_search_traffic_overall_metrics_di_utc0` | 同上 |

## Caveat

- 这次只 ingest 四个流量 dataset pipeline 已涉及的上游表；`ad_dwd.dwd_search_traffic_ad_stats_di_utc0` 的更上游 `ad_dwd.dwd_overseas_search_overture_detail_daily_utc0` 等没有继续递归落页。
- 多个 DES-HDFS / cross-region node 的 `sourceRegionInfos` 返回的 DECC data id 均指向 `dwa_search_traffic_overall_metrics_di_utc0`；但 task code / DECC endpoint 下也能查到目标表同名 data id。按当前项目规则，最终页只把 `sourceRegionInfos` 作为 DECC 源机房设置结论，目标表同名 data id 只作为 caveat。
- `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 的上游源表来自 Coral AI 描述和 Oceanus dependency 摘要，本次没有继续为这些 Search BP 上游表补 wiki 表页。
