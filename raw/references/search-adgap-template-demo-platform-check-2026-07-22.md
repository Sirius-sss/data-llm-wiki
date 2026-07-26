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
