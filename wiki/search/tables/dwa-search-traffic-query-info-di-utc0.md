---
business: search
type: table
title: "ad_dwa.dwa_search_traffic_query_info_di_utc0"
created: "2026-07-23"
updated: "2026-07-27"
description: "搜索 query 级标签画像 DWA 表，以每日搜索 session 中出现的 lower(query) 为粒度，拼接多行业 intent/tag、query 类目和 UV 等字段。"
owner: "gezhipeng"
region: "sg, va, us-ttp, eu-ttp2"
data_layer: "DWA"
dorado_task_id: "304609852, 304610044, 305126859"
dorado_project_id: "150000021"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NHRvziBjd?project=global_1156"
status: "partial"
tags:
  - table
  - dwa
  - search
  - intent
---

## Table: `ad_dwa.dwa_search_traffic_query_info_di_utc0`

## 表描述

这是 search 业务里的 query 级标签画像表。SG 详细生产 SQL 先从 `ad_dim.dim_search_session_info_di_utc0` 当日分区取当天出现过的 `lower(query)`，再把 `ad_search.dwa_query_intent_tag_lang` 近 30 天内按 `lower(query), industry` 排序出的最高 `version` 标签拼上来，最终写出 `Travel / Gaming / Ent / Auto / OLE / Fintech / Finserv / Edu` 等行业的 `intent/tag` 字段。

当前 SQL 注释中的“取尽可能多的分区作为 query 的预算流量标签去匹配搜索流量”，意思是：标签表不是只取当天，而是回看近 30 天并取到当前最大分区，以提高 query 能匹配到历史标签的覆盖率；匹配对象仍然是当天搜索 session 中出现的 query。

## 表粒度

- 粒度：一行是一个 `p_date`、`zone` 分区下的一个 `lower(query)`。
- 时间粒度：daily / UTC0。
- 粒度证据：SG 生产 SQL 的主驱动子查询 `session_tb` 从 `ad_dim.dim_search_session_info_di_utc0 where p_date='${date}'` 读取，并按 `lower(query)` group by 后写入目标表；Hive metadata 记录 primary key 为 `query`。

## 主键

- 主键 / 去重键：`query`。
- 常用 join key：`p_date`, `zone`, `query`。
- 唯一性 caveat：SG 详细生产 SQL 对 `lower(query)` 聚合后写入，因此单个分区内预期 query 唯一；US / EU local 详细生产 SQL 本次因鉴权未读到，需要后续补核是否与 SG 保持一致。

## 分区

- 分区字段：`p_date`, `zone`。
- 必带过滤：查询时建议至少带 `p_date`；跨区域分析时同时限定 `zone`。
- 分区 caveat：VA catalog latest partition 在取证时为 `p_date=20260722/zone=us`；SG 跨区汇聚任务会从 `EU2` 与 `US` 同名表写入 `zone=eu/us`，VA 任务再把 primary 分区同步到 VA secondary。

## 开发任务链接

- 优先入口：[dwa_search_traffic_query_info_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NHRvziBjd?project=global_1156)；这是主 detailed producer 的 Oceanus Global node。
- Regional local task ids：Global node `NHRvziBjd` 映射 SG `304609852`、US-TTP `102786080`、EU-TTP2 `100047678`；cross-region Global node `N34noa7fQ` 映射 SG `304610044`；SG -> VA replica sync local task `305126859`。
- 任务 caveat：[dwa_search_traffic_query_info_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N34noa7fQ?project=global_1156) 只负责把 US/EU 分区 union 回 primary，`305126859` 只负责 primary 到 VA 的 replica copy；真正包含 `query_cate` 版本选择和 `left join` 逻辑的是主 detailed producer。

## 表机房同步信息

- 平台展示机房：VA secondary catalog 可查到本表；SG 任务链负责 primary 生产、跨区汇聚和 VA replica sync。
- DC / Zone：`zone=row/us/eu`；SG detailed producer 写 `zone='{{zone}}'`，cross-region task 写入 `zone=eu/us`。
- 副本 / 同步：SG primary -> VA secondary 通过 `replica_sync` task `305126859` 执行 `copy overwrite ... from primary partition (p_date='${date}') to (VA)`。
- 同步表 / 传输表：`EU2.ad_dwa.dwa_search_traffic_query_info_di_utc0(zone=eu) -> ad_dwa.dwa_search_traffic_query_info_di_utc0`；`US.ad_dwa.dwa_search_traffic_query_info_di_utc0(zone=us) -> ad_dwa.dwa_search_traffic_query_info_di_utc0`。
- 同步 / 传输任务链接：[dwa_search_traffic_query_info_di_utc0_cross_region](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N34noa7fQ?project=global_1156)；VA replica sync 本次只核到 local task id `305126859`，未核到 Global URL。
- DECC 工单与链接：已读取 cross-region local task `304610044` code / data outputs，未发现 `DECC Link`、`DECC Transfer Job ID` 或工单链接；VA replica local task `305126859` 为 `copy overwrite ... from primary ... to (VA)` 逻辑，未发现 DECC Link。
- 同步 caveat：US / EU local detailed producer code 因鉴权未读到；如果要把 `Gaming / Ent version=0` 过滤逻辑上线到全区域，需要补查并同步改对应区域任务。VA replica copy 不等同于 DES-HDFS outbound，当前只能写成已核但未发现 DECC 信息。

## 上下游（1级）

- SQL 直接读表：`ad_dim.dim_search_session_info_di_utc0`、`ad_search.dwa_query_intent_tag_lang`、`EU2.ad_dwa.dwa_search_traffic_query_info_di_utc0`、`US.ad_dwa.dwa_search_traffic_query_info_di_utc0`。
- 调度直接上游：SG detailed producer `304609852` 依赖 `304481004`, `304571239`；cross-region task `304610044` 依赖 `304609852`，并有 US/EU outer dependencies `102786080`, `100047678`；VA replica sync `305126859` 依赖 `304610044`。
- 直接下游：本次未核到消费任务或 dataset。
- Lineage caveat：本页只沉淀已从 SQL 与 task metadata 直接核到的一层输入和调度依赖，不把未读到代码的 US/EU local task 逻辑扩展成已验证结论。

## 相近表差异

- 相比 `ad_dim.dim_search_session_info_di_utc0`：本表是 query 级结果表，按 `lower(query)` 聚合 session 字段并拼接行业 intent/tag；`dim_search_session_info_di_utc0` 是搜索 session 信息来源表，适合追溯当天出现的 query 与 session 画像。
- 相比 `ad_search.dwa_query_intent_tag_lang`：本表只保留当天搜索 session 里出现的 query，并把标签展开成多行业字段；`dwa_query_intent_tag_lang` 是 query intent/tag 候选标签来源，存在同一 query、industry 多版本结果。

## 相关页面

- [dwa-search-traffic-adgap-di-utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)：同属 search DWA 消费层表，使用 query/session intent 类字段服务搜索流量分析。

## 证据

- [dwa-search-traffic-query-info-di-utc0-platform-check-2026-07-23.md](/raw/references/dwa-search-traffic-query-info-di-utc0-platform-check-2026-07-23.md)：支撑表 metadata、owner、分区、任务链、区域 caveat，以及 `Gaming / Ent version=0` 过滤影响的解释。
- [dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-07-23.sql](/raw/code/dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-07-23.sql)：支撑 SG detailed producer 的 `query_cate` 版本选择、`session_tb` 主驱动表、`left join` 连接方式和字段写入逻辑。
- [dwa-search-traffic-query-info-di-utc0-cross-region-304610044-sg-2026-07-23.sql](/raw/code/dwa-search-traffic-query-info-di-utc0-cross-region-304610044-sg-2026-07-23.sql)：支撑 EU / US 分区 union 回 primary 表的跨区汇聚逻辑。
- [search-table-decc-sync-evidence-2026-07-27.md](/raw/references/search-table-decc-sync-evidence-2026-07-27.md)：支撑本表 cross-region task code / outputs 与 VA replica task code 已读且未发现 DECC Link / Transfer Job ID 的结论。
- [search-table-decc-source-setting-evidence-2026-07-27.md](/raw/references/search-table-decc-source-setting-evidence-2026-07-27.md)：支撑本表同步链路为 cross-region 汇聚和 replica copy，不是 DES-HDFS outbound。
