---
business: "search"
type: pipeline
title: "pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg"
created: "2026-07-27"
updated: "2026-08-10"
description: "search_adengine_stats_sg pipeline，Search Adengine 主事实链路已从 DWA vertical_behavior 上推到 ad log view、core ETL ODS 和 sensor / 权限边界；维表分支未追到日志表 / ETL 链路，保持 partial。"
status: "partial"
tags:
  - pipeline
  - lineage
  - adengine
---

# Pipeline: `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg`

## 血缘图

```mermaid
flowchart TD
    classDef ods fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef dwd fill:#E8F5E9,stroke:#2E7D32,stroke-width:1.2px,color:#111
    classDef dwi fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dwa fill:#FCE4EC,stroke:#AD1457,stroke-width:1.2px,color:#111
    classDef dm fill:#EDE7F6,stroke:#5E35B1,stroke-width:1.2px,color:#111
    classDef dim fill:#F5F5F5,stroke:#616161,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff

    ods_sg_bts["ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0\nupstream reaches HPSensor / FSSensor boundary"]
    ods_amazon["ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly\nAmazon branch"]
    dwi_src_split["ad_dwi.dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0"]
    dwi_dup_split["ad_dwi.dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0"]
    dwi_core_split["ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0\n0-4 split tasks"]
    dwd_core["ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly"]
    adlog_view["ad_dwd.dwd_adengine_ad_log_hi_utc0_view\nraw ad event view"]
    dwi_vertical["ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0"]
    global_dwi_vertical["GLOBAL.ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0"]
    vertical_behavior["ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0"]
    creative_info["ad_dwi.dwi_adengine_stats_utc0_creative_info"]
    inv_type["ad_dim.dim_overseas_inventory_type"]
    pub_app["ad_dim.dim_overseas_pub_app"]
    placement_rel["ad_dim.dim_overseas_inventory_type_placement_relation_utc0"]
    overture_stats["ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily"]
    main["ad_dm.dm_overseas_search_adengine_stats_utc0_daily"]
    dim_ad["ad_dim.dim_overseas_ad"]
    dim_campaign["ad_dim.dim_overseas_campaign"]
    dim_creative["ad_dim.dim_overseas_creative"]
    creative_product["ad_dim.dim_overseas_creative_product_relation_utc0"]
    salesman["ad_dm.dm_overseas_advertiser_department_salesman_utc0"]
    dataset["search_adengine_stats_sg\nAeolus dataset 1281437"]

    ods_sg_bts --> dwi_src_split
    ods_sg_bts --> dwi_dup_split
    ods_sg_bts --> ods_amazon
    dwi_src_split --> dwi_core_split
    dwi_dup_split --> dwi_core_split
    inv_type --> dwi_core_split
    pub_app --> dwi_core_split
    dwi_core_split --> dwd_core
    dwd_core --> adlog_view
    ods_amazon --> adlog_view
    adlog_view --> dwi_vertical
    dwi_vertical --> global_dwi_vertical
    global_dwi_vertical --> vertical_behavior
    vertical_behavior --> overture_stats
    creative_info --> overture_stats
    inv_type --> overture_stats
    pub_app --> overture_stats
    placement_rel --> overture_stats
    overture_stats --> main
    main --> dataset
    dim_ad --> dataset
    dim_campaign --> dataset
    dim_creative --> dataset
    creative_product --> dataset
    salesman --> dataset

    class ods_sg_bts,ods_amazon ods
    class dwd_core,adlog_view dwd
    class dwi_src_split,dwi_dup_split,dwi_core_split,dwi_vertical,global_dwi_vertical,creative_info dwi
    class vertical_behavior,overture_stats dwa
    class main dm
    class inv_type,pub_app,placement_rel,dim_ad,dim_campaign,dim_creative,creative_product,salesman dim
    class dataset dataset

    click ods_sg_bts "/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md" "打开表页面"
    click ods_amazon "/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md" "打开表页面"
    click dwi_src_split "/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md" "打开表页面"
    click dwi_dup_split "/wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md" "打开表页面"
    click dwi_core_split "/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md" "打开表页面"
    click dwd_core "/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md" "打开表页面"
    click adlog_view "/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md" "打开表页面"
    click dwi_vertical "/wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md" "打开表页面"
    click vertical_behavior "/wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md" "打开表页面"
    click main "/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md" "打开表页面"
    click dim_ad "/wiki/search/tables/dim-overseas-ad.md" "打开表页面"
    click dim_campaign "/wiki/search/tables/dim-overseas-campaign.md" "打开表页面"
    click dim_creative "/wiki/search/tables/dim-overseas-creative.md" "打开表页面"
    click creative_product "/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md" "打开表页面"
    click salesman "/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md" "打开表页面"
    click dataset "/wiki/search/datasets/search-adengine-stats-sg.md" "打开 dataset 页面"
```

## SQL 血缘

- [ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md) -> [ad_dwi.dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md)：task `304840661` 按小时从 SG BTS ODS 读 core etl pb 原始字段并写 src split。
- [ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md) -> [ad_dwi.dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0](/wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md)：task `304776348` 按小时从同一 ODS 读去重 / unique_id split 相关数据。
- `src_split` + `dup_unique_id_split` + [ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md) + [ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md) -> [ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md)：task `304837201` 代表 0-4 split 任务之一，清洗 / join / 分片写 DWI core etl split。
- `ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0` 0-4 split tasks -> [ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly](/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md)：task `304252754` 汇总 split 输入写 DWD core etl pb hourly。
- [ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly](/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md) + [ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md) -> [ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)：task `303988756` 创建 / 替换 adengine ad log view；字段列表开头包含 `user_id`、`uid`、`vid`、`client_time`、`tag`、`refer`、`label`、`creative_id`、`ad_id`、`campaign_id`、`advertiser_id`、`event_type`、`video_play_type`、`invalid_event`、`bill_type`、`ml_label`、`device_id` 等原始 ad event 字段。
- [ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md) -> [ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)：task `304609858` 直接读取 ad log view 聚合 vertical behavior DWI。
- `ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` -> `GLOBAL.ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` -> [ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)：task `304648113` 读取 Global DWI 并写 DWA vertical behavior，另有 fission / replica / distcp 任务服务跨区消费。
- [ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md) + `ad_dwi.dwi_adengine_stats_utc0_creative_info` + [ad_dim.dim_overseas_inventory_type](/wiki/search/tables/dim-overseas-inventory-type.md) + [ad_dim.dim_overseas_pub_app](/wiki/search/tables/dim-overseas-pub-app.md) + [ad_dim.dim_overseas_inventory_type_placement_relation_utc0](/wiki/search/tables/dim-overseas-inventory-type-placement-relation-utc0.md) -> `ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily`：按 adengine 行为、creative 信息和 inventory / app 维度聚合搜索 adengine 统计。
- `ad_dwa.dwa_overseas_overture_adengine_stats_utc0_daily` -> [ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)：Common model 主事实表。
- 主事实表 + 广告 / campaign / creative / salesman 维表 -> [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)：Aeolus dataset 消费主事实和补充维表。
- SQL caveat：主事实链路已上推到 core ETL ODS 和 sensor / 权限边界；`304643184` 在 Dorado upstream 中可见但当前账号无项目权限，页面保留明确权限边界。泛广告维表与 `creative_info` 分支未逐表追到日志表 / ETL 链路，因此本页保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)，producer 摘要为 `dm_overseas_search_adengine_stats_utc0_daily` / `304585453`；Aeolus dataset 入口为 [search_adengine_stats_sg](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1281437?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 304585453` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：见 raw task alarm 摘要；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | `ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0` / sensor boundary | hourly | sensor | 未获取到 | 未获取到 | 上游达到 HPSensor / FSSensor；`304643184` 权限受限。 |
| 1 | `dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0` / `304840661` | hourly | `:00` | 未获取到 | 未获取到 | 读取 SG BTS ODS。 |
| 1 | `dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0` / `304776348` | hourly | `:00` | 未获取到 | 未获取到 | 读取 SG BTS ODS。 |
| 2 | `dwi_overseas_log_ad_core_etl_pb_split_hi_utc0` / `304837201` 等 0-4 split | hourly | `:00` | 未获取到 | 未获取到 | 代表 0-4 split 任务之一；另有 `304864727/728/729/731`。 |
| 3 | `dwd_overseas_log_ad_core_etl_pb_hourly` / `304252754` | hourly | `:10` | 未获取到 | 未获取到 | 汇总 split 输入。 |
| 3 | `ods_overseas_log_ad_core_etl_pb_amazon_hourly` / `304672122` | hourly | `:00` | 未获取到 | 未获取到 | Amazon branch，同样上达 ODS sensor boundary。 |
| 4 | `dwd_adengine_ad_log_hi_utc0_view` / `303988756` | hourly | `:00` | 未获取到 | 未获取到 | 创建 / 替换 ad log view。 |
| 5 | `dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` / `304609858` | hourly | `:53` | 未获取到 | 未获取到 | 读取 ad log view。 |
| 6 | `[Global]dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0` / `304648113` | hourly | `:03` | 未获取到 | 未获取到 | 写 DWA vertical behavior；存在 fission / replica / distcp 任务。 |
| 7 | `dm_overseas_search_adengine_stats_utc0_daily` / `304585453` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL。 |
| 8 | Aeolus dataset `1281437` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取。 |

## 相关页面

- Tables：[ad_dm.dm_overseas_search_adengine_stats_utc0_daily](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md)、[ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)、[ad_dwi.dwi_adengine_vertical_behavior_multi_dimension_1h_hi_utc0](/wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md)、[ad_dwd.dwd_adengine_ad_log_hi_utc0_view](/wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md)、[ad_dwd.dwd_overseas_log_ad_core_etl_pb_hourly](/wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md)、[ad_dwi.dwi_overseas_log_ad_core_etl_pb_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md)、[ad_dwi.dwi_overseas_log_ad_core_etl_pb_src_split_hi_utc0](/wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md)、[ad_dwi.dwi_overseas_ad_core_etl_dup_unique_id_split_hi_utc0](/wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md)、[ad_ods.ods_overseas_log_ad_core_etl_pb_sg_bts_hi_utc0](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md)、[ad_ods.ods_overseas_log_ad_core_etl_pb_amazon_hourly](/wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md)
- Datasets：[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [search-adengine-stats-lineage-deepening-2026-08-06.md](/raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md)：支撑把 Search Adengine 主链路从 `vertical_behavior` 上推到 `dwd_adengine_ad_log_hi_utc0_view`、core ETL ODS 和 sensor / 权限边界；维表分支仍按新规则保留日志表 / ETL 缺口。
- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑原有对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check。
