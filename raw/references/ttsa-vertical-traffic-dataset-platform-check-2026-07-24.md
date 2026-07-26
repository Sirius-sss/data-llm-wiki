# Platform Check: TTSA Vertical Traffic Dataset( Global ,UTC0)

## 数据集定位

- Region: `sg`
- App ID: `801258`
- Dataset ID: `1274164`
- Dataset Name: `TTSA Vertical Traffic Dataset( Global ,UTC0)`
- Owner: `gezhipeng`
- Group: `Search Ads DE`
- Aeolus URL: https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1274164?appId=801258&belong=1
- Model type: `modelType=1`, `joinType=0`；本次按 hybrid / joined sources 编译。
- 白皮书 / demoUrl: `未核到`

## 字段与热度

- 字段总数: 450
- 角色分布: dimension=88, metric=362
- 热门字段规则: `heat > 0` 写入 core；`heat = 0` 写入 other。
- 热度语义: `heat` 来自 Aeolus `previewDimMetList`；按 Aeolus dataManage 前端文案理解为近 30 天字段查询次数，但接口响应不返回窗口元信息，真实前端请求也未携带天数参数。
- 热门字段: dimension=36, metric=90
- 非热门字段: dimension=52, metric=272
- 全量字段 CSV: [aeolus-dataset-1274164-field-heat-2026-07-24.csv](/raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv)

## 热度 Top 40

| 字段 | 角色 | 类型 | 热度 | 表达式 / 说明 |
|---|---|---|---:|---|
| `p_date` | dimension | date | 5344 | p_date |
| `search_pv` | metric | int | 4367 | search_pv |
| `search_tab` | dimension | string | 3967 | search_tab |
| `is_active_search` | dimension | string | 3421 | is_active_search |
| `zone` | dimension | string | 1211 | `zone` |
| `Search CPM1` | metric | float | 1211 | sum([Dollar Revenue])*1000/sum([search_pv]) |
| `travel_tag` | dimension | string | 999 | travel_tag |
| `travel_intent_fix` | dimension | string | 795 | case when `travel_intent` in ('强','中强') then `travel_intent` when `travel_intent` is null then null else '弱/无' end |
| `auto_tag` | dimension | string | 742 | auto_tag |
| `PVR` | metric | float | 709 | PVR(ad_show_pv/search_pv) |
| `auto_intent_fix` | dimension | string | 638 | case when `auto_intent` in ('强','中强') then `auto_intent` when `auto_intent` is null then null else '弱/无' end |
| `Dollar Cost` | metric | float | 614 | [bpm_dollar_cost]/100000 |
| `ent_intent_fix` | dimension | string | 556 | case when `ent_intent` in ('强','中强') then `ent_intent` when `ent_intent` is null then null else '弱/无' end |
| `CTR` | metric | float | 441 | sum([click_count])/sum([show_count]) |
| `CVR` | metric | float | 440 | sum([convert_count])/sum([click_count]) |
| `CPPV` | metric | float | 440 | sum([convert_count])*1000/sum([search_pv]) |
| `CPA` | metric | float | 440 | sum([Dollar Cost])/sum([convert_count]) |
| `fintech_intent` | dimension | string | 437 | fintech_intent |
| `edu_intent` | dimension | string | 437 | edu_intent |
| `finserv_intent` | dimension | string | 435 | finserv_intent |
| `Ind_Cate (With Ecom)` | dimension | string | 434 | 含电商意图的行业折叠 |
| `gaming_intent_fix` | dimension | string | 405 | case when `gaming_intent` in ('强','中强') then `gaming_intent` when `gaming_intent` is null then null else '弱/无' end |
| `ent_tag` | dimension | string | 381 | ent_tag |
| `Travel_without_promote_CPM1` | metric | float | 359 | sum(([Travel Dollar Cost])*1000)/sum([search_pv]) |
| `Ind_Cate` | dimension | string | 341 | 不含电商意图的非电商意图行业折叠 |
| `gaming_tag` | dimension | string | 334 | gaming_tag |
| `travel_intent` | dimension | string | 325 | travel_intent |
| `auto_intent` | dimension | string | 323 | auto_intent |
| `Region` | dimension | string | 323 | CASE WHEN`country_code`in ('ID','MY','PH','SG','TH','VN') THEN 'SEA' WHEN `country_code` in ('US') THEN 'US' WHEN `country_code`in ('GB','UK') THEN 'UK' WHEN... |
| `Lead_auto_without_promote_CPM1` | metric | float | 319 | sum(([lead_auto_bpm_dollar_cost_without_promote]/100000)*1000)/sum([search_pv]) |
| `country_code` | dimension | string | 306 | country_code |
| `Dollar Revenue` | metric | float | 254 | [bpm_dollar_cost]-[bpm_dollar_grant_cost] |
| `Travel_without_promote_PVR` | metric | float | 235 | sum( [travel_show_valid_pv_without_promote] )/sum([search_pv]) |
| `travel_show_valid_pv_without_promote` | metric | int | 222 | travel_show_valid_pv_without_promote |
| `Lead_auto_without_promote_PVR` | metric | float | 222 | sum([lead_auto_show_valid_pv_without_promote])/sum([search_pv]) |
| `app_gaming_show_valid_pv_without_promote` | metric | int | 218 | app_gaming_show_valid_pv_without_promote |
| `Gaming_without_promote_PVR` | metric | float | 218 | sum([app_gaming_show_valid_pv_without_promote])/sum((search_pv)) |
| `lead_auto_show_valid_pv_without_promote` | metric | int | 217 | lead_auto_show_valid_pv_without_promote |
| `ent_show_valid_pv_without_promote` | metric | int | 217 | ent_show_valid_pv_without_promote |
| `Ent_without_promote_PVR` | metric | float | 217 | sum( [ent_show_valid_pv_without_promote] )/sum((search_pv)) |

## 模型关系

- Source nodes:
- `Hive-sql-0`：`maliva//Hive-db-0//Hive-sql-0`
- `dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view`：`maliva//ad_dwa//dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view`
- Join cardinality: `['many', 'one']`
- Join fields count: 26
- Join fields 摘要: `country_code, search_tab, is_active_search, label_level1, label_level2, label_level3, ecom_intent_cate, has_brand_intent, lvl1_cate_name, zone, is_high_monetization_value, travel_intent, travel_tag, ent_intent, ent_tag, gaming_intent, gaming_tag, auto_intent, auto_tag, ole_intent, ole_tag, fintech_intent, finserv_intent, edu_intent, p_date, app_code`
- Required filters: SQL node 使用 `p_date = ${date}`；view node row filter 为 `p_date = ${date}`；SQL node 分区配置包含 `p_date=${date}` 与 dynamic `zone`。
- Sync: daily schedule `00:00`；yarn queue `root.virtual_ad_dw`；monitor user `gezhipeng`。

## 底表与视图

| 资产 | 类型 | Owner | 字段 / 分区 | 说明 |
|---|---|---|---|---|
| `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` | Hive managed table | `gezhipeng` | fields=280; partition=`p_date`,`zone` | 流量行业意图指标数据 |
| `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view` | Hive virtual view | `xiangfeng.2025` | fields=48; partition-like field=`p_date` | 视图 SQL 聚合 `ad_dwa.dwa_search_traffic_ad_stats_di_utc0`，并 left join `ad_dim.dim_search_ad_info_df_utc0` 与 `ad_dim.dim_overseas_pub_app`。 |

## 取证命令

```bash
node scripts/export_aeolus_field_heat.mjs --region sg --app-id 801258 --dataset-id 1274164 --dataset-name "TTSA Vertical Traffic Dataset( Global ,UTC0)" --out /tmp/aeolus-dataset-1274164-field-heat.csv
bytedcli --json aeolus dataset-model-info -r sg --app-id 801258 --dataset-id 1274164
bytedcli --json aeolus dataset-fields -r sg 1274164
bytedcli --json coral hive table get --region sg --db-name ad_dm --table-name dm_search_traffic_vertical_intent_metrics_di_utc0
bytedcli --json coral hive table get --region sg --db-name ad_dwa --table-name dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view
bytedcli --json coral hive table dorado-tasks --region sg --db-name ad_dwa --table-name dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view
```

## 说明

- 本页是只读平台取证摘要；具体 wiki 结论以 `wiki/search/...` 编译页为准。
- Aeolus 字段表达式是消费层口径，不能单独替代表或 producer SQL 的 canonical 口径。
