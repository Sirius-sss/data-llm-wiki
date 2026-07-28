---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_adgap_di_utc0"
created: "2026-07-22"
updated: "2026-07-27"
description: "搜索广告 adgap 与 start_position 的 UTC0 日粒度 DWA 汇总表，按搜索入口、国家、广告位、gap、数据范围和意图维度聚合 PV、展现、成本和 UV。"
owner: "liuhaotian.leeyx"
region: "sg, us-ttp, eu-ttp2"
data_layer: "DWA"
dorado_task_id: "304619927"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156"
status: "verified"
tags:
  - table
  - dwa
  - adgap
  - search
---

## Table: `ad_dwa.dwa_search_traffic_adgap_di_utc0`

## 表描述

这是 search 业务里承载 adgap / start position 看板消费的 DWA 汇总表。表按 `p_date`、`zone` 分区，在 `search_tab`、`search_new_source`、`country_code`、`rit`、`g_pos`、`adgap`、`tag`、`ecom_intent_cate` 等维度上聚合 `show_count`、`search_pv`、`dollar_cost` 和 `detection_uv`。

## 表粒度

- 粒度：一行是一个日期分区和 zone 下，一组搜索入口、国家、广告位 / adgap、数据范围 tag、意图维度的聚合结果。
- 时间粒度：daily / UTC0。
- 粒度证据：Coral primary key 为 `search_tab,search_new_source,country_code,rit,g_pos,adgap,tag,ecom_intent_cate`；Dorado producer SQL 以这些字段 group by 后写入目标表。

## 主键

- 主键 / 去重键：`search_tab, search_new_source, country_code, rit, g_pos, adgap, tag, ecom_intent_cate`。
- 常用 join key：`p_date`, `zone`, `search_tab`, `country_code`, `rit`, `tag`。
- 唯一性 caveat：producer SQL 在不同 `UNION ALL` 分支分别产出 adgap part 与 start_position part，`g_pos/adgap` 和 `start_position` 有互斥空值场景；查询时需要带 `tag` 和 adgap / start_position 选择条件避免混用。

## 分区

- 分区字段：`p_date`, `zone`。
- 必带过滤：建议至少带 `p_date`；Aeolus dataset model 对 `p_date` 设置 required row filter `${date}`。
- 分区 caveat：`zone` 包含 `row/us/eu` 等区域；US / EU 分区存在 DES-HDFS outbound 传输任务，跨区排查时不要只看 ROW 分区。

## 开发任务链接

- 优先入口：[dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156)；这是主 producer 的 Oceanus Global node。
- Regional local task ids：Global node `zkWTwT3r` 映射 SG `304619927`、US-TTP `102340121`、EU-TTP2 `100016846`；US outbound Global node `N4Bv1f9mj` 映射 SG `304571270`；EU outbound Global node `Nx4LmB2aP` 映射 SG `304570265`。
- 任务 caveat：`coral hive table dorado-tasks` 返回的主 producer SQL 可以直接支撑字段口径；本页 Global 链接已由 Oceanus `tree-node search` 与 `node local-task-id get` 补核。

## 表机房同步信息

- 平台展示机房：SG primary，并有 US / EU / ROW region tags。
- DC / Zone：`zone=row/us/eu`；Coral latest partition 为 `p_date=20260721/zone=row`，oldest partition 为 `p_date=20250722/zone=eu`。
- 副本 / 同步：US / EU 分区通过 DES-HDFS outbound global_hsql 写回目标表；SG / ROW 主生产由 `304619927` 写入。
- 同步表 / 传输表：`US.ad_dwa.dwa_search_traffic_adgap_di_utc0 -> ad_dwa.dwa_search_traffic_adgap_di_utc0(zone=us)`；`EU2.ad_dwa.dwa_search_traffic_adgap_di_utc0 -> ad_dwa.dwa_search_traffic_adgap_di_utc0(zone=eu)`。
- 同步 / 传输任务链接：[des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N4Bv1f9mj?project=global_1156)；[des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/Nx4LmB2aP?project=global_1156)。
- DECC 工单与链接：源机房设置核到真正 DES-HDFS 同步表为 `dwa_search_traffic_adgap_di_utc0`。US `DES-HDFS Database=7008798765637370159`、[DES-HDFS Hive Table data 7308671517221536005](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7308671517221536005)、Transfer Job ID `7523124233824829752`；EU `DES-HDFS Database=7224003337207841030`、[DES-HDFS Hive Table data 7308673720997069061](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7308673720997069061)、Transfer Job ID `7522789413428986117`。
- 同步 caveat：DES-HDFS outbound 的同步表名以源机房设置里的 `DES-HDFS Hive Table` 为准；本次只补同步链路证据，不改变 adgap / start position 业务口径。

## 上下游（1级）

- SQL 直接读表：`ad_dwd.dwd_overseas_search_stats_hourly`、`ad_dim.dim_search_session_info_di_utc0`、`ad_dim.dim_overseas_ad`。
- 调度直接上游：本次未完整核调度 upstream；SQL 直读层以 producer task code 为准。
- 直接下游：[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) 消费本表。
- Lineage caveat：Coral lineage 输出非常大，本次只沉淀 producer SQL 直读关系和 Aeolus backing table，不把 transitive lineage 全部写成一级上下游。

## 相近表差异

- 相比 `ad_dwd.dwd_overseas_search_stats_hourly`：本表是 DWA 预聚合表，已经按 adgap / start_position / tag / intent 维度聚合；DWD 表是小时级广告明细，适合重算和字段追溯。
- 相比 `ad_dim.dim_search_session_info_di_utc0`：本表消费其中的意图字段；DIM 表是 search session 粒度画像表，不承载 show / PV / cost 聚合。

## 相关页面

- [search-pv](/wiki/search/metrics/core/search-pv.md)：本表的核心 PV 指标。
- [is-ecom-intent](/wiki/search/dimensions/core/is-ecom-intent.md)：本表暴露的电商意图布尔维度。
- [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md)：Aeolus 消费层 dataset。
- [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md)：从本 DWA 表到 TTSA Adgap&Start Position dataset 的主生产链路页。

## 证据

- [search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md)：支撑表 metadata、producer task、字段、dataset backing 和同步任务摘要。
- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)：支撑本表服务的看板需求背景、PV 指标和意图维度诉求。
- [search-table-decc-sync-evidence-2026-07-27.md](/raw/references/search-table-decc-sync-evidence-2026-07-27.md)：支撑本表 US / EU DES-HDFS outbound 的 DECC Link、Transfer Job ID、Channel Data ID 和 Channel ID。
- [search-table-decc-source-setting-evidence-2026-07-27.md](/raw/references/search-table-decc-source-setting-evidence-2026-07-27.md)：支撑本表 US / EU 源机房设置中真正 DES-HDFS Hive Table 为 `dwa_search_traffic_adgap_di_utc0`。
