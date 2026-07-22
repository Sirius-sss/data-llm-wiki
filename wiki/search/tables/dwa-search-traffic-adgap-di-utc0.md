---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_adgap_di_utc0"
created: "2026-07-14"
updated: "2026-07-22"
description: "搜索广告 adgap / start position 的 DWA 日级消费聚合表，适合看广告间隔分布和看板底表血缘，但不能直接当作 PV 最小 gap 明细表。"
owner: "liuhaotian.leeyx"
region: "sg, va, us-ttp, eu-ttp2"
data_layer: "DWA"
dorado_task_id: "zkWTwT3r"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - adgap
  - traffic
---

# Table: `ad_dwa.dwa_search_traffic_adgap_di_utc0`

## 表描述

这张表是 search adgap / start position 看板的 DWA consumer base table，按搜索入口、国家、广告位、adgap / start position、tag、intent cate 等维度聚合 `show_count`、`search_pv`、`dollar_cost` 和 `detection_uv`。当前最安全的用法是解释现有 adgap bucket 和 start_position bucket，不要把它直接当成“每个 PV 的最小 gap”明细层。

## 表粒度

- 粒度：聚合 bucket 行，不是一行一个 `search_id`；同一分区内有 `adgap` 行和 `start_position` 行两类 bucket。
- 时间粒度：daily / UTC0。
- 粒度证据：SG local task `304619927` 的 SQL 以 `ad_dwd.dwd_overseas_search_stats_hourly` 为主表，按 `search_tab`、`search_new_source`、`country_code`、`rit`、`g_pos/adgap` 或 `start_position`、`tag`、`ecom_intent_cate` 等维度聚合并写入 DWA 表。

## 主键

- 主键 / 去重键：`search_tab`, `search_new_source`, `country_code`, `rit`, `g_pos`, `adgap`, `tag`, `ecom_intent_cate`；Hive search metadata 在 SG / VA 都返回这组 key。
- 常用 join key：`p_date`, `zone`, `search_tab`, `search_new_source`, `country_code`, `rit`, `tag`, `ecom_intent_cate`。
- 唯一性 caveat：`adgap` 行和 `start_position` 行不能混作同一种指标行；`g_pos/adgap` 有值时通常是 adgap bucket，`start_position` 有值时通常是 start_position bucket。

## 分区

- 分区字段：`p_date`, `zone`。
- 必带过滤：查询消费时至少带 `p_date` 和 `zone`；看板口径通常还要带 `tag`。
- 分区 caveat：SG 主生产任务 `304619927` 的 `data-outputs` 只登记了 `zone=row`，但 DES-HDFS 传输任务会把 US / EU 数据以 `zone=us` / `zone=eu` 写回 SG 表；VA 副本由 replica sync 从 SG primary 分区复制。

## 开发任务链接

- 优先入口：Oceanus Global，主链接见 frontmatter。
- Regional local task ids：`Singapore=304619927`, `US-TTP=102340121`, `EU-TTP2=100016846`。
- 任务 caveat：`dorado_task_id` 使用 Oceanus Global node uid `zkWTwT3r`；查 Dorado `upstream/downstream` 时要用 SG local task `304619927` 的 local project id `150000021`，不要把 Oceanus Global project `1156` 当成 Dorado local project。最终页的表相关开发入口只展示 Oceanus Global；local task mapping 留在 raw 证据页。

## 表机房信息

- 平台展示机房：SG primary、VA secondary、US-TTP local task、EU-TTP2 local task。
- DC / Zone：SG 主表最新核到 `p_date=20260720/zone=row`；VA 副本最新核到 `p_date=20260718/zone=us`；US/EU 通过 DES-HDFS outbound 汇入 SG 的 `zone=us` / `zone=eu`。
- 副本 / 同步：`305122983` 是 `replica_sync`，代码为 `copy overwrite ad_dwa.dwa_search_traffic_adgap_di_utc0 from primary partition (p_date='${date}') to (VA);`，即 SG primary -> VA secondary。
- 同步表 / 传输表：`US.ad_dwa.dwa_search_traffic_adgap_di_utc0 zone=us -> sg.ad_dwa.dwa_search_traffic_adgap_di_utc0`；`EU2.ad_dwa.dwa_search_traffic_adgap_di_utc0 zone=eu -> sg.ad_dwa.dwa_search_traffic_adgap_di_utc0`；`sg.ad_dwa.dwa_search_traffic_adgap_di_utc0 -> va.ad_dwa.dwa_search_traffic_adgap_di_utc0`。
- 同步 / 传输任务链接：[des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4Bv1f9mj?project=global_1156)；[des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nx4LmB2aP?project=global_1156)。
- DECC 工单与链接：US DECC [data 7308671517221536005](https://decc.tiktok-row.net/des_hdfs/data/7308671517221536005), Transfer Job ID `7523124233824829752`, Channel Data ID `7308671517221536005`, Channel ID `7008798765637370159`；EU DECC [data 7308673720997069061](https://decc.tiktok-row.net/des_hdfs/data/7308673720997069061), Transfer Job ID `7522789413428986117`, Channel Data ID `7308673720997069061`, Channel ID `7224003337207841030`。
- 同步 caveat：本次 `sourceRegionInfos.deccTransferJobId` 为空，但 task code 注释明确给出了 Transfer Job ID；`305122983` 本次 `data-outputs` 返回空，而 `2026-07-15` 旧检查曾返回 VA 输出分区，因此当前以 task code + VA producer metadata 确认 SG -> VA replica，不单独依赖最新 `data-outputs`。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_overseas_search_stats_hourly](/wiki/search/tables/dwd-overseas-search-stats-hourly.md), [ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md), `ad_dim.dim_overseas_ad`。
- 调度直接上游：`303015816 -> ad_dwd.dwd_overseas_search_stats_hourly`, `304571239 -> ad_dim.dim_search_session_info_di_utc0`；replica sync 的直接上游还包括 US outbound `304571270` 和 EU outbound `304570265`。
- 直接下游：`304950615 -> TTMPSearchAds_TTSAAdgapStartPosition_1784186915116_PROD`；`305122983 -> va.ad_dwa.dwa_search_traffic_adgap_di_utc0` replica sync。
- Lineage caveat：`dw_ies_search.dwm_log_cons_query_intents_di` 是 transitive intent source / draft-unified dependency signal；不要写成当前 SG local online direct scheduler upstream。最新 downstream 命令只返回 `304950615`，replica sync 由 VA producer metadata、`305122983 task get` 和旧 downstream 证据共同确认。

## 相近表差异

- 相比 [ad_dim.dim_search_session_info_di_utc0](/wiki/search/tables/dim-search-session-info-di-utc0.md)：本表是 adgap / start_position bucket 聚合消费层，不是一行一个 search session 的画像维表。
- 相比 [ad_dwd.dwd_overseas_search_stats_hourly](/wiki/search/tables/dwd-overseas-search-stats-hourly.md)：本表已经聚合到 DWA bucket 层，不保留 raw hourly stats 的事件级语义。
- 相比 [dw_ies_search.dwm_log_cons_query_intents_di](/wiki/search/tables/dwm-log-cons-query-intents-di.md)：后者是 intent source / session-search 粒度事实表，本表只是消费层透传或派生部分 intent 字段。

## 相关页面

- [Adgap PV MinGap Intent Filters](/wiki/search/topics/adgap-pv-mingap-intent-filters.md)：本表所属需求主题入口。
- [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position-1292403.md)：当前消费本表的 Aeolus dataset。
- [PV MinGap Distribution](/wiki/search/metrics/pv-mingap-distribution.md)：PRD 计划中的 PV 粒度 min-gap 指标，不能直接等同于本表现有 `adgap` bucket。
- [Search Adgap Intent Lineage](/wiki/search/pipelines/search-adgap-intent-lineage.md)：本表的 source intent -> DIM -> DWA -> dataset 链路页。

## 证据

- [dwa-search-traffic-adgap-di-utc0-sync-platform-check-2026-07-21.md](/raw/references/dwa-search-traffic-adgap-di-utc0-sync-platform-check-2026-07-21.md)：支撑 SG / VA region、local task id、SG producer task、replica sync、DES-HDFS / DECC transfer task、US/EU outbound Oceanus Global node、DECC Link / Transfer Job ID / Channel ID。
- [dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md](/raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md)：支撑旧版 lineage 分层、SG local online upstream、旧 downstream graph 和 `dw_ies_search.dwm_log_cons_query_intents_di` 的 transitive / draft-unified caveat。
- [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md)：支撑 Oceanus node mapping、published schema 与 draft SQL / dataset 暴露字段差异。
- [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](/raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md)：支撑 PRD / design 期望新增 intent 维度、PV MinGap Distribution 和对应 US / EU DECC 传输表改造；不能单独支撑已上线事实。
- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)：支撑业务目标和看板需求，不能单独支撑当前表 schema 已发布结论。
