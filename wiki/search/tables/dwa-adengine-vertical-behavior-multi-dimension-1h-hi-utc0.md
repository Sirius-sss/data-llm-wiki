---
business: "search"
type: table
title: "ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0"
created: "2026-08-06"
updated: "2026-08-07"
description: "Search Adengine Stats 主事实链路的 DWA vertical behavior 小时表，由 Global DWI vertical behavior 写入并供 overture adengine stats 聚合消费。"
owner: "wangyuhan.linfin"
region: "sg"
data_layer: "DWA"
dorado_task_id: "304648113"
dorado_project_id: "150000021"
status: "partial"
tags:
  - table
  - terminal
  - dwa
  - adengine
---

## Table: `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`

## 表描述

Search Adengine Stats 上游的 DWA vertical behavior 小时聚合表。`304648113` 为 Global HSQL 生产任务，读取 `GLOBAL.ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` 后写入本表。

## 表粒度

- 粒度：adengine vertical behavior 多维小时聚合，具体 group by 以 producer SQL 为准。
- 时间粒度：hourly。
- 粒度证据：producer task `304648113` frequency=`hourly`，SQL `INSERT OVERWRITE TABLE ... PARTITION(p_date='${date}',hour='${hour}',zone)`。

## 主键

- 主键 / 去重键：未声明强主键。
- 常用 join key：`p_date`, `hour`, `zone` 及 ad / campaign / creative / advertiser / rit 等业务维度，需按下游 SQL 选择。
- 唯一性 caveat：未跑数验证唯一性；新增字段或回填前需按下游聚合粒度校验。

## 分区

- 分区字段：`p_date`, `hour`, `zone`。
- 必带过滤：查询需带分区过滤。
- 分区 caveat：`zone` 可能表达 ROW / US / EU 等跨区语义，跨区使用需核 producer 和同步任务。

## 开发任务链接

- 优先入口：Dorado task `304648113` / `[Global]dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`，project `150000021`，region `sg`。
- Regional local task ids：Singapore=`304648113`；同名空跑 / fission / distcp 任务见本页同步信息。
- 任务 caveat：本页沉淀 Search Adengine 主链路 producer、一跳上下游，以及已核到的两条 DES-HDFS restore 同步任务。字段 / schema 变更优先看主 Global 任务 `304648113.sourceRegionInfos`；restore 任务自己的 DECC data 只作为 restore/des_adapt 任务维度的同步补证。

## 表机房同步信息

- 平台展示机房：SG / Global HSQL。
- DC / Zone：`sg`，表分区含 `zone`。
- 副本 / 同步：task list 核到同名空跑、distcp、replica_sync 和 DES-HDFS restore 任务：`304585223`, `304585604`, `304165324`, `304165314`, `304165337`, `304895945`, `304571256`, `304570261`。
- 同步表 / 传输表：两条已核 DES-HDFS restore 都写入 / 读取 `ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0_des_adapt`，分区含 `p_date`, `hour`, `zone`；`304570261` 对应 `zone='eu'`，`304571256` 对应 `zone='us'`。
- 同步 / 传输任务链接：EU/outbound restore 为 `304570261` / `des_hdfs_outbound_ad_dwa_dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0_des_adapt_restore`，code comment 中 transfer task 为 [EU_TTP2 node 100047239](https://dataleap-norway.tiktok-row.net/dorado/development/node/100047239?groupName=norway&project=norway_38)，transfer job id `7523103184613589304`；US-to-VA restore 为 `304571256` / `des_hdfs_us_to_va_ad_dwa_dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0_des_adapt_restore`，code comment 中 transfer task 为 [US_TTP node 102788649](https://dataleap-tx.tiktok-row.net/dorado/development/node/102788649?groupName=tx&project=tx_1629)，transfer job id `7522772559767601413`。
- DECC 工单与链接：字段 / schema 变更主入口来自 Dorado task `304648113` 的 `sourceRegionInfos`：US_TTP endpoint `7009163423326044462` -> dataId [7381295559111622918](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7381295559111622918) / `dm_traffic_ads_stats_des_adapt`；EU_TTP2 endpoint `7224005972958773509` -> dataId [7381341847278338310](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7381341847278338310) / `dm_traffic_ads_stats_des_adapt`。
- Restore 同步补证：按 restore task 自身 `sourceRegionInfos` 和 `dorado decc datas` exact lookup，EU_TTP2 endpoint `7224003337207841030` -> dataId [7322384103708393733](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7322384103708393733) / `dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0_des_adapt`；US_TTP endpoint `7008798765637370159` -> dataId [7322397708579340550](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7322397708579340550) / `dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0_des_adapt`。
- 同步 caveat：本页保留 `partial`，因为 distcp / replica_sync 任务仍只做一跳摘要；字段 / schema 变更主 DECC dataId、两条 DES-HDFS restore 的 dataId、endpoint、transfer task 和目标表已按任务配置核到。

## 上下游（1级）

- SQL 直接读表：`GLOBAL.ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0`。
- 调度直接上游：`304609858` / [ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)。
- 直接下游：`ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily`，见 [Search Adengine pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)。

## 相近表差异

- 相比 [ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)：本表是 DWA / Global HSQL 写出的下游聚合表，DWI 表直接读取 ad log view。

## 相关页面

- [Search Adengine Stats pipeline](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md)：本表是 Search Adengine 主事实链路的关键 DWA 输入。
- [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：最终消费 dataset。

## 证据

- [playbook-terminal-tables-by-bp-2026-08-07.md](/raw/references/playbook-terminal-tables-by-bp-2026-08-07.md)：`ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` 命中 Terminal 平台表清单，本页 frontmatter tags 增加 `terminal`。
- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑 producer task、SQL 直接读表、同步任务摘要和 pipeline 位置。
- [search-adengine-vertical-behavior-sync-decc-2026-08-07.md](/raw/references/search-adengine-vertical-behavior-sync-decc-2026-08-07.md)：支撑两条 DES-HDFS restore 任务、transfer task、DECC endpoint/dataId 和 `304648113` 主任务 sourceRegionInfos 的差异说明。
