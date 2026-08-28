---
business: "search"
type: table
title: "ad_dwd.dwd_overseas_search_pv_detail_daily_utc0"
created: "2026-08-27"
updated: "2026-08-27"
description: "搜索广告 PV 明细 DWD 表，以 search_id 为主键，按 p_date 和 zone 分区承接用户搜索、广告行为和 Overture 指标，是 PV / query traffic 链路的明细来源之一。"
owner: "gezhipeng"
region: "sg, global"
data_layer: "DWD"
dorado_task_id: "t303018446"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/t303018446?project=global_1156"
sla: "未获取到"
topic: "未获取到"
status: "partial"
tags:
  - table
  - dwd
  - search
---

## Table: `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0`

## 表描述

`ad_dwd.dwd_overseas_search_pv_detail_daily_utc0` 是搜索广告 PV 明细表，主 producer 汇总用户搜索、广告请求 / 展示行为和 Overture 指标后写入 `p_date + zone` 分区。该表在现有 Search Core Metrics 和 TTSA Daily Query 相关链路中作为明细来源或 ROW 分区来源使用。

本页重点沉淀该表的 Global / 三地域属性、主 producer、distcp / replica_sync 候选，以及本次未核到 DECC / DES-HDFS dataId 的结论边界。

## 表粒度

- 粒度：平台 metadata 标注 primary key 为 `search_id`；生产 SQL 里存在用户搜索和广告行为两侧拼接，具体消费前仍需按目标分组重聚合。
- 时间粒度：daily / UTC0。
- 粒度证据：Hive detail metadata 标注 `primaryKey=search_id`；主 producer SQL 写入 `p_date='${date}', zone='{{zone}}'`。

## 主键

- 主键 / 去重键：`search_id`
- 常用 join key：`search_id`, `p_date`, `zone`, `query`, `country_code`
- 唯一性 caveat：本次只做 metadata / 同步链路 ingest，未跑 `p_date + zone + search_id` 唯一性校验；用于 query 粒度指标时必须先按目标粒度聚合，不能直接裸 join 明细。

## 分区

- 分区字段：`p_date`, `zone`
- 必带过滤：查询必须带 `p_date`；跨区域取数时必须明确 `zone`。
- 分区 caveat：Hive detail 最新分区为 `p_date=20260825/zone=row`；`zone` 语义中 `row` 表示 Non-US，`us` 表示 US。虽然 metadata 标注 ROW / EU / US 三地域和 Global table，但当前只核到主 producer 写动态 `zone` 和部分 replica / distcp 候选，不能据此推断任意 SG 任务可裸读所有海外机房明细。

## 开发任务链接

- 优先入口：[dwd_overseas_search_pv_detail_daily_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/t303018446?project=global_1156)；Oceanus Global node `t303018446` / local Dorado task `303018446`。
- Regional local task ids：Singapore=`303018446`；distcp 候选 `304870613`；replica_sync 候选 `304800508`。
- SLA：未获取到；本次仅核到 Hive latest partition `p_date=20260825/zone=row`，没有追 producer 最新成功实例和目标分区可读性闭环。
- SLA 证据：Hive detail latest partition；未执行 Dorado instance record / instance list。
- 任务 caveat：主 producer 是 `hsql`，local projectId 为 `150000021`；Global URL 的 `project=global_1156` 不能当作 Dorado upstream / downstream 查询的 local projectId 使用。

## 表机房同步信息

- 平台展示机房：Hive detail 标注 `regionTags=ROW, EU, US`，`dataRegionTags=Global Data`。
- DC / Zone：表分区含 `zone`；已核 latest partition `p_date=20260825/zone=row`。
- 副本 / 同步：Hive detail 显示 `isConsistentWithOtherRegions=true`，`globalTables` 包含 `HiveTable:///ad_dwd/dwd_overseas_search_pv_detail_daily_utc0@100` 且 `syncFlag=true`，`replicaType=PRIMARY`，`replicaCids=[1]`。Dorado 搜到两个同步候选：`distcp_va_to_sg_ad_dwd_dwd_overseas_search_pv_detail_daily_utc0` 和 `rtsync_ad_dwd_dwd_overseas_search_pv_detail_daily_utc0_sg_to_va`。
- 同步表 / 传输表：`304870613` 的 common-template distcp 参数中 reader / writer 均为 `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0`，target 为 SG `p_date=${date}, zone=row`；`304800508` 是 `copy overwrite ... from primary partition (p_date='${date}',zone='row') to (VA)`，方向是 SG primary `zone=row` 到 VA。
- 同步 / 传输任务链接：[distcp_va_to_sg_ad_dwd_dwd_overseas_search_pv_detail_daily_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N5vHz1R99?project=global_1156)、[rtsync_ad_dwd_dwd_overseas_search_pv_detail_daily_utc0_sg_to_va](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NwufH1x56?project=global_1156)。
- DECC 工单与链接：未核到。主 producer `303018446`、distcp 候选 `304870613`、replica_sync 候选 `304800508` 均未返回 `sourceRegionInfos` / DECC / DES-HDFS dataId；按 `ad_dwd` 的 US->SG endpoint `7011575883651924270`、EU->SG endpoint `7224005972958789893`、SG->US endpoint `7025174052746641669` 查询 DECC datas，也未匹配到 `dwd_overseas_search_pv_detail_daily_utc0`。
- 同步 caveat：Global table / replica / distcp / replica_sync 已核，但它们不等价于 DES-HDFS / DECC data 链接。字段新增若需要跨地域 schema、replica 或 DataVersion 更新，需由 owner / 平台确认真实入口；在未取得 dataId 前不要在 Tech Design 或开发清单里构造 DECC 链接。

## 上下游（1级）

- SQL 直接读表：[ad_dwd.dwd_overseas_search_stats_hourly](/wiki/search/tables/dwd-overseas-search-stats-hourly.md)、[ad_dwi.dwi_overseas_search_adengine_request_log_hourly](/wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md)、[ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)、`dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`、`ad_dim.dim_overseas_pub_country_code_relation_utc0`、`ad_dwd.dwd_overseas_search_overture_detail_daily_utc0`
- 调度直接上游：未深挖；本页以 producer SQL 和既有 pipeline 页摘要为准。
- 直接下游：`ad_dwa.dwa_overseas_search_all_pv_daily_utc0`、`ad_dwa.dwa_overseas_search_pv_ttp_daily_utc0`、`ad_dwa.dwa_overseas_search_ad_pv_ttp_daily_utc0`、[ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md)
- Lineage caveat：上下游只保留已在生产 SQL、Hive metadata 或现有 pipeline 中核到的一跳关系；未对所有 transitive ODS / DWA 下游继续展开。

## 相近表差异

- 相比 [ad_dwd.dwd_overseas_search_stats_hourly](/wiki/search/tables/dwd-overseas-search-stats-hourly.md)：`stats_hourly` 是搜索广告小时级来源之一，`pv_detail_daily` 是下游 daily PV 明细承接表。
- 相比 [ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0](/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md)：两者都可出现在 search traffic 类链路中，但本表是 overseas search PV 明细并带 `p_date + zone` 分区，后者是 traffic metrics / ecom metrics 的用户侧明细来源之一。

## 相关页面

- [dm_metric_overseas_search_pv_daily_utc0 -> Search Core Metrics(by country)](/wiki/search/pipelines/pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md)：已有 pipeline 页记录本表向 Search Core Metrics 的 PV 链路位置。
- [TTSA Daily Query Dataset(Global,UTC0)](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md)：当前需求中本表作为 query daily ROW 分区来源和指标承接讨论对象。
- [DECC / DES-HDFS 表同步与合规工单](/wiki/search/playbooks/decc.md)：字段新增和跨区同步核验时按该 playbook 判断是否可写 DECC data 链接。

## 证据

- [dwd-overseas-search-pv-detail-sync-decc-ingest-2026-08-27.md](/raw/references/dwd-overseas-search-pv-detail-sync-decc-ingest-2026-08-27.md)：支撑本页 Global / 三地域 metadata、主 producer、distcp / replica_sync 候选、DECC endpoint 查询和未核到 dataId 的结论。
- [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](/raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md)：支撑本表在 PV detail -> PV daily -> Search Core Metrics 链路中的生产位置。
