---
source_platform: "bytedcli"
source_type: "platform-check"
imported_at: "2026-07-22 16:40:00 +0800"
import_reason: "真实 ingest 展示：按最新模板为 search 业务各类别各沉淀一页，并补充非 table 模板规则。"
business: "search"
status: "read-only-platform-evidence"
---

# Search Adgap Template Demo Platform Check

本证据页只记录只读平台查询结果摘要，避免把大 JSON 原样写入 raw。平台命令用于补证据，不替代最终 wiki canonical 结论。

## 执行命令

```bash
bytedcli --json auth status
bytedcli --json coral hive table get --region sg --db-name ad_dwa --table-name dwa_search_traffic_adgap_di_utc0
bytedcli --json coral hive table dorado-tasks --region sg --db-name ad_dwa --table-name dwa_search_traffic_adgap_di_utc0
bytedcli --json coral hive table get --region sg --db-name ad_dim --table-name dim_search_session_info_di_utc0
bytedcli --json aeolus resolve-report --url 'https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419'
bytedcli --json aeolus list-authorized -r sg -t data_set --keyword gap --limit 10
bytedcli --json aeolus dataset-fields -r sg 1292403
bytedcli --json aeolus dataset-model-info -r sg --app-id 801258 --dataset-id 1292403
```

## 表元数据摘要

`ad_dwa.dwa_search_traffic_adgap_di_utc0`：

- Owner：`liuhaotian.leeyx`。
- Department：`Global Monetization Product and Technology-Monetization Data-Data Solutions-Data Warehouse & Experimentation`。
- Primary key：`search_tab,search_new_source,country_code,rit,g_pos,adgap,tag,ecom_intent_cate`。
- Partition keys：`p_date`, `zone`。
- Latest partition：`p_date=20260721/zone=row`。
- Oldest partition：`p_date=20250722/zone=eu`。
- Replica type：`PRIMARY`。
- Global table：`HiveTable:///ad_dwa/dwa_search_traffic_adgap_di_utc0@100`。
- 表描述：UTC0 日粒度搜索广告 adgap / start_position 汇总表，包含 `show_count`、`search_pv`、`dollar_cost`、`detection_uv`，并支持 `tag` 区分 total、排除 pseudo、排除 soft、同时排除 pseudo 和 soft 等范围。

关键字段：

- `adgap bigint`：相邻两条广告的位置间隔；横滑卡 `search_format_type = 5` 时先对 `g_pos` 做 `g_pos - 1` 修正，再与前一广告位置相减。
- `search_pv bigint`：Search PV，平台字段注释和 SQL 都显示为 `count(DISTINCT search_id)`。
- `ecom_intent_cate string`：电商意图分类，来自 session 维表。
- `is_ecom_intent bigint`：`IF(ecom_intent_cate IS NOT NULL, 1, 0)`。
- `is_local_service_poi_strong_intent bigint`：生服 POI strong intent，来自 session 维表。

## Producer Task 摘要

`coral hive table dorado-tasks` 返回 3 个相关任务：

- `304619927` / `dwa_search_traffic_adgap_di_utc0` / `hsql` / owner `liuhaotian.leeyx` / project `150000021`。
- `304571270` / `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0` / `global_hsql` / project `150000021`。
- `304570265` / `des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0` / `global_hsql` / project `150000021`。

### Oceanus Global node evidence

Command:

```bash
BYTEDCLI_NETWORK_PROFILE=prod BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword "dwa_search_traffic_adgap_di_utc0"
BYTEDCLI_NETWORK_PROFILE=prod BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid zkWTwT3r
BYTEDCLI_NETWORK_PROFILE=prod BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid N4Bv1f9mj
BYTEDCLI_NETWORK_PROFILE=prod BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid Nx4LmB2aP
```

Key evidence:

- Main producer Global node: `zkWTwT3r` / `dwa_search_traffic_adgap_di_utc0` / `hsql` / project `1156`; URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156`。
- US outbound Global node: `N4Bv1f9mj` / `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0` / `global_hsql` / project `1156`; URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4Bv1f9mj?project=global_1156`。
- EU outbound Global node: `Nx4LmB2aP` / `des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0` / `global_hsql` / project `1156`; URL: `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nx4LmB2aP?project=global_1156`。
- `zkWTwT3r` local mapping: SG `304619927`, US-TTP `102340121`, EU-TTP2 `100016846`。
- `N4Bv1f9mj` local mapping: SG `304571270`。
- `Nx4LmB2aP` local mapping: SG `304570265`。

Safe conclusion: the final wiki table page should use the main producer Global node as `dorado_task_url`, and write US/EU outbound Global nodes in the sync task row.

### Dorado monitoring / baseline / relation evidence补充

补充时间：`2026-07-27 10:35:00 +0800`。本次仅做只读查询，用于修正 pipeline 页面里的调度与基线描述。

Command:

```bash
bytedcli --json dorado task alarms --task-id 304619927 --project-id 150000021 --region sg
bytedcli --json dorado baseline get --task-id 304619927 --region sg
bytedcli --json dorado task relation-nodes --project-id 150000021 --task-id 304619927 --task-time '2026-07-26 00:00:00' --region sg --relation parent --depth 1 --task-type hsql
```

Key evidence:

- `dorado task alarms` 返回 main producer task `304619927` 的 alarm rules：`Default_Monitor_Every_Failure`、`Default_Monitor_Running_24_Hours`、`Default_Monitor_Every_Third_Failure`；`baseline=null`、`baselines=[]`，因此本次未获取到可用 baseline 绑定或 baseline 页面链接。
- `dorado baseline get --task-id 304619927 --region sg` 返回 `DORADO_BASELINE_REGION_UNSUPPORTED`，当前 CLI baseline_global BFF 尚未支持 sg region mapping；该结果不能证明平台没有基线，只能说明 CLI 未能通过 baseline_global 入口补证。
- `dorado task relation-nodes` 显示 main producer `dwa_search_traffic_adgap_di_utc0` / task `304619927` 为 daily，cron `0 0 * * *`，region `sg`，queue `root.virtual_ad_dw`；同次结果中直接相关上游包含 hourly `dwd_overseas_search_stats_hourly` / task `303015816` 和 daily `dim_search_session_info_di_utc0` / task `304571239`。
- relation-nodes 输出包含大量同一 hourly upstream 的不同业务小时实例；最终 pipeline 页只沉淀一级关键调度关系，不把所有 hourly instance 展开到图里。

### Pipeline upstream SQL evidence 补充

补充时间：`2026-07-27 11:25:00 +0800`。本次仅做只读查询，用于把 pipeline 血缘向上推到可核实的 ODS / DWD / DIM 层。

Command:

```bash
bytedcli --json dorado task get 304619927 --region sg
bytedcli --json dorado task get 303015816 --region sg
bytedcli --json dorado task get 304571239 --region sg
bytedcli --json dorado task get 303988756 --region sg
bytedcli --json dorado task get 304252754 --region sg
bytedcli --json dorado task get 304672122 --region sg
bytedcli --json dorado task get 304353744 --region sg
bytedcli --json dorado task get 304372201 --region sg
bytedcli --json dorado task get 304481004 --region sg
bytedcli --json dorado task get 304480955 --region sg
```

Key evidence:

- Main ad log branch：`ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0` 经 task `304672122` 写 `ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly`；`ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly` 经 task `304252754` 产出；task `303988756` 创建 / 替换 view `ad_dwd.dwd_adengine_ad_log_hi_utc0_view`，其 SQL 同时读取 `ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly` 和 `ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly`。
- Search stats branch：task `303015816` 写 `ad_dwd.dwd_overseas_search_stats_hourly`，读取 `ad_dwd.dwd_adengine_ad_log_hi_utc0_view`，并用 `ad_dim.dim_overseas_search_placement_rit_df_utc0` 过滤 search placement rit；task frequency 为 hourly。
- Session intent branch：task `304571239` 写 `ad_dim.dim_search_session_info_di_utc0`，读取 `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`、`dw_ies_search.dim_mt_tiktok_search_session_info_di`、`ecom.dwm_flw_search_query_category_info_di`、`dw_ies_search.dwm_log_cons_query_intents_di`，按 `search_id` / `query` 拼出 session、ecom intent、local-service intent 和 category 字段。
- Session merge upstream：task `304481004` 写 `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`，主要读取 `dw_ies_search.dwm_flow_mt_impression_search_session_sum_1d`、`dw_ies_search.dwm_impr_mt_mario_search_session_bucket_sum_1d`、`dw_ies_search.dwm_flow_mt_impression_search_doc_sum_1d`、`dw_ies_search.dwm_impr_mt_mario_search_doc_sum_1d`、`dw_ies_search.dwd_group_mt_search_after_feed_score_di`。
- Query category upstream：task `304353744` 写 `ecom.dwm_flw_search_query_category_info_di`，关键来源包括 `ecom.dwd_flw_search_session_di`、`ecom.dim_prd_cate_hf`、`ecom.dwd_flw_search_tcs_query_audit_df`、`data_ecom_kg_va.tts_recommend_query_tcs_daily`、`ecom.dim_flw_search_dirty_query_df`。
- Query intent upstream：task `304480955` 写 `dw_ies_search.dwm_log_cons_query_intents_di`，读取 `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`、`dw_ies_search.dim_mt_tiktok_search_session_info_di`、`dw_ies_search.dim_group_query_category_info`、`dw_ies_search.dim_ct_article_advantage_category_df`。
- Main producer branch：task `304619927` 读取 `ad_dwd.dwd_overseas_search_stats_hourly`、`ad_dim.dim_search_session_info_di_utc0`、`ad_dim.dim_overseas_ad`，写 `ad_dwa.dwa_search_traffic_adgap_di_utc0`；该表有 US/EU outbound 同步表，任务明细保留在 table 页面。
- Baseline caveat：`dorado task alarms` 能获取 task `304619927` 的 alarm rules，但 task detail / alarms 均未返回 baseline 绑定；`dorado baseline get --task-id 304619927 --region sg --region-value 107` 返回 404，因此本次未获取到可用 baseline relate 页面。

主 producer SQL 摘要：

- `main` CTE 从 `ad_dwd.dwd_overseas_search_stats_hourly stats` 读搜索广告 hourly 明细。
- 左连 `ad_dim.dim_search_session_info_di_utc0`，按 `search_id` 取 `ecom_intent_cate` 和 `is_local_service_poi_strong_intent`。
- 左连 `ad_dim.dim_overseas_ad` 取 `detection_uv`，并且只在 `{{zone}} IN ('us', 'eu')` 时关联维表；ROW 用 `1001` 兜底。
- 写入 `ad_dwa.dwa_search_traffic_adgap_di_utc0 PARTITION (p_date='${date}', zone='{{zone}}')`。
- adgap 部分用 `lag(g_pos, 1) over (partition by search_id, search_tab, rit, inner_search_id order by g_pos)` 取前一广告位置。
- `search_pv` 在各分组内用 `count(DISTINCT search_id)` 计算。
- `is_ecom_intent` 在 producer SQL 中写作 `IF(ecom_intent_cate IS NOT NULL, 1, 0)`。
- 通过 `UNION ALL` 生成 `ALL`、`Exclude Pseudo Ads`、`Exclude Soft Ads`、`Exclude Pseudo&Soft Ads` 四类 `tag`。

跨区传输任务摘要：

- US outbound task 从 `US.ad_dwa.dwa_search_traffic_adgap_di_utc0` 读取 `zone='us'` 分区并写回目标表；task code 注释记录 `DECC Transfer Job ID: 7523124233824829752`、`DECC Channel Data ID: 7308671517221536005`、`DECC Channel ID: 7008798765637370159`。
- EU outbound task 从 `EU2.ad_dwa.dwa_search_traffic_adgap_di_utc0` 读取 `zone='eu'` 分区并写回目标表；task code 注释记录 `DECC Transfer Job ID: 7522789413428986117`、`DECC Channel Data ID: 7308673720997069061`、`DECC Channel ID: 7224003337207841030`。

### Pipeline baseline / instance evidence 补充

补充时间：`2026-07-27 11:45:00 +0800`。本次仅做只读查询，用于把 pipeline 页面 `调度与基线` 改为“真实 baseline 链接优先；拿不到时写简版基线表”。

Command:

```bash
bytedcli --json dorado task alarms --task-id 304619927 --project-id 150000021 --region sg
bytedcli --json dorado baseline get --task-id 304619927 --region sg --region-value 107
bytedcli --json dorado baseline list --project-id 150000021 --baseline "dwa_search_traffic_adgap" --region-value 107 --region sg
bytedcli --json dorado baseline instances --project-id 150000021 --baseline "dwa_search_traffic_adgap" --start-baseline-time "2026-07-26 00" --end-baseline-time "2026-07-27 00" --region-value 107 --region sg
bytedcli --json dorado instance record 304619927 --project-id 150000021 --region sg --schedule 2026-07-25+00:00:00
bytedcli --json dorado instance record 304571239 --project-id 150000021 --region sg --schedule 2026-07-25+00:00:00
bytedcli --json dorado instance record 303015816 --project-id 150000021 --region sg --schedule 2026-07-25+23:00:00
bytedcli --json dorado instance record 303988756 --project-id 150000021 --region sg --schedule 2026-07-25+23:00:00
bytedcli --json dorado instance record 304672122 --project-id 150000021 --region sg --schedule 2026-07-25+23:00:00
bytedcli --json dorado instance record 304252754 --project-id 150000021 --region sg --schedule 2026-07-25+23:00:00
bytedcli --json dorado instance record 304481004 --project-id 300003636 --region sg --schedule 2026-07-25+00:00:00
bytedcli --json dorado instance record 304353744 --project-id 150000521 --region sg --schedule 2026-07-25+00:00:00
bytedcli --json dorado instance record 304372201 --project-id 300003636 --region sg --schedule 2026-07-25+00:00:00
bytedcli --json dorado instance record 304480955 --project-id 300003636 --region sg --schedule 2026-07-25+00:00:00
```

Key evidence:

- `dorado task alarms` 对 main task `304619927` 返回 `baseline=null`、`baselines=[]`；`baseline get/list/instances` 走 sg `baseline_global` + `region_value=107` 返回 404，因此本次未获取到可用 baseline relate 页面链接。
- 平台实例返回 `avgConsumeTime=null`，因此 wiki 页面不能把单日结果写成长期平均，只能写 `2026-07-25` 成功实例的观察耗时。
- `2026-07-25` 业务分区成功实例观察：`304672122` hourly `23:00` 耗时 `1h 12m 44s`，endTime `2026-07-26 01:42:46`；`304252754` hourly `23:00` 耗时 `30m 18s`，endTime `2026-07-26 02:33:48`；`303988756` hourly `23:00` 耗时 `3m 26s`，endTime `2026-07-26 02:37:19`；`303015816` hourly `23:00` 耗时 `31m 50s`，endTime `2026-07-26 03:09:10`。
- Session branch 成功实例观察：`304372201` 耗时 `1h 26m 56s`，endTime `2026-07-26 02:24:58`；`304481004` 耗时 `12m 9s`，endTime `2026-07-26 05:05:49`；`304480955` 耗时 `13m 4s`，endTime `2026-07-26 05:18:58`；`304353744` 耗时 `22m 55s`，endTime `2026-07-26 06:23:24`；`304571239` 耗时 `47m 23s`，endTime `2026-07-26 07:10:49`。
- Main producer `304619927` 对 `2026-07-25` 业务分区耗时 `57m 24s`，endTime `2026-07-26 08:08:14`。同一查询口径下，`2026-07-26` 业务分区的 `304571239` 和 `304619927` 在查询时仍为 pending，状态说明为等待上游依赖完成。
- Aeolus dataset model 只能核到 `TTSA Adgap&Start Position` daily `00:00` sync 配置，本次未获取到 dataset 刷新实例耗时。

## Session DIM 维度证据摘要

`ad_dim.dim_search_session_info_di_utc0`：

- Owner：`liuhaotian.leeyx`。
- Primary key：`search_id`。
- Partition keys：`p_date`, `zone`。
- Latest partition：`p_date=20260721/zone=row`。
- `ecom_intent_cate` 枚举：`shop_intent`、`addr_intent`、`strong_intent`、`weak_intent`；平台 AI 注释说明来源为 `query_intent_v2` 标记解析。
- `is_local_service_poi_strong_intent` 枚举：`0` 无本地生活服务 POI 强意图，`1` 有本地生活服务 POI 强意图。

## Aeolus Dataset 摘要

PRD 中 DataHub portal URL：`https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419`。

- `aeolus resolve-report --url` 对该 URL 返回 `Unsupported Aeolus host: ttads-datahub-lark.tiktok-row.net`，不能直接解析。
- `aeolus list-authorized -r sg -t data_set --keyword gap --limit 10` 返回 dataset：`TTSA Adgap&Start Position`，`resId=1292403`，app `801258 / TTMP Search Ads`，owner `liuhaotian.leeyx`。
- `dataset-fields -r sg 1292403` 返回维度字段：`p_date`、`zone`、`Region`、`Search Tab`、`search_tab`、`country_code`、`start_position`、`rit`、`g_pos`、`adgap`、`ecom_intent_cate` 等；metric 字段包括 `dollar_cost`、`show_count`、`search_pv`、`detection_uv`、`avgstartpos`。
- `dataset-fields` 中 `adgap` 表达式为 `coalesce(adgap-1 , -2)`；`search_pv` metric 表达式为 `search_pv`。
- `dataset-model-info -r sg --app-id 801258 --dataset-id 1292403` 显示 backing table 为 `maliva//ad_dwa//dwa_search_traffic_adgap_di_utc0`，required row filter 为 `p_date = ${date}`。
- model info 暴露 `ecom_intent_cate`、`is_ecom_intent`、`is_local_service_poi_strong_intent`，并显示 sync schedule frequency 为 `daily`、schedule time `00:00`。

## 关联 raw 证据

- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)：PRD 明确目标看板、`search_pv` 指标、`pv_min_gap` / `is_ecom_intent` / `is_local_service_poi_strong_intent` 维度诉求。
- [pasted_file2_search_gap.sql](/raw/code/pasted_file2_search_gap.sql)：展示型 PV min gap SQL，按 `search_id` 计算 `pv_min_gap` 并聚合 `search_pv` / `detection_uv`。
- [pasted_file1_search_gap.sql](/raw/code/pasted_file1_search_gap.sql)：另一版 ad gap / intent join SQL，提供 `ecom_intent_cate`、`is_local_service_poi_strong_intent` 和 ad gap 聚合证据。
