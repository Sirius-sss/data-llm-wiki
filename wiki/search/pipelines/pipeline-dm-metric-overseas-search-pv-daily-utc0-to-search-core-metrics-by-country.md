---
business: "search"
type: pipeline
title: "pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country"
created: "2026-07-27"
updated: "2026-07-27"
description: "Search Core Metrics(by country) pipeline，上推到 country DIM 的 ODS larksheet 来源和 search PV 主事实的 DWA 聚合来源；PV 分支更上游 DWD / ODS producer 仍需补证据。"
status: "partial"
tags:
  - pipeline
  - lineage
---

# Pipeline: `pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country`

## 血缘图

```mermaid
flowchart TD
    classDef upstream fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef mid fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef gap fill:#FFEBEE,stroke:#C62828,stroke-width:1.2px,color:#111

    ods_country_tz["ad_ods.ods_larksheet_overseas_country_timezone_relation_df_utc0"]
    ods_country_code["ad_ods.ods_larksheet_overseas_pub_country_code_relation_utc0"]
    dim_country["ad_dim.dim_overseas_pub_country_code_relation_utc0"]
    pv_all["ad_dwa.dwa_overseas_search_all_pv_daily_utc0"]
    pv_ttp["ad_dwa.dwa_overseas_search_pv_ttp_daily_utc0"]
    pv_ad_ttp["ad_dwa.dwa_overseas_search_ad_pv_ttp_daily_utc0"]
    pv_daily["ad_dwa.dwa_overseas_search_pv_daily_utc0\nunion search PV sources"]
    dm_pv["ad_dm.dm_metric_overseas_search_pv_daily_utc0\ncountry-level PV metrics"]
    dataset["Search Core Metrics(by country)\nAeolus dataset 1291871"]
    pv_gap["PV DWA sources\nDWD/ODS producer not yet traced"]

    ods_country_tz --> dim_country
    ods_country_code --> dim_country
    pv_gap --> pv_all
    pv_gap --> pv_ttp
    pv_gap --> pv_ad_ttp
    pv_all --> pv_daily
    pv_ttp --> pv_daily
    pv_ad_ttp --> pv_daily
    pv_daily --> dm_pv
    dim_country --> dataset
    dm_pv --> dataset

    class ods_country_tz,ods_country_code upstream
    class dim_country,pv_all,pv_ttp,pv_ad_ttp,pv_daily,dm_pv mid
    class dataset dataset
    class pv_gap gap

    click dim_country "/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md" "打开表页面"
    click dm_pv "/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md" "打开表页面"
    click dataset "/wiki/search/datasets/search-core-metrics-by-country.md" "打开 dataset 页面"
```

## SQL 血缘

- `ad_ods.ods_larksheet_overseas_country_timezone_relation_df_utc0` + `ad_ods.ods_larksheet_overseas_pub_country_code_relation_utc0` -> [ad_dim.dim_overseas_pub_country_code_relation_utc0](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md)：国家 / 时区 / country code 维表，用于 dataset country 侧补充。
- `ad_dwa.dwa_overseas_search_all_pv_daily_utc0` + `ad_dwa.dwa_overseas_search_pv_ttp_daily_utc0` + `ad_dwa.dwa_overseas_search_ad_pv_ttp_daily_utc0` -> `ad_dwa.dwa_overseas_search_pv_daily_utc0` -> [ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md)：主事实链路按 country / date 聚合搜索 PV 指标。
- [ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md) + [ad_dim.dim_overseas_pub_country_code_relation_utc0](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md) -> [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)：Aeolus node 读取两个底表，required filters 为两个表的 `p_date=${date}`；dataset model join key 未核到。
- SQL caveat：PV DWA 三个直接来源本次只核到生产 `ad_dwa.dwa_overseas_search_pv_daily_utc0`，其自身更上游 DWD / ODS 尚未核到，故本页保持 `partial`。

## 调度与基线

- 调度入口：主消费表 [ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md)，producer 摘要为 `dm_metric_overseas_search_pv_daily_utc0` / `303014941`；Aeolus dataset 入口为 [Search Core Metrics(by country)](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1291871?appId=801258&belong=1)。
- 基线链接：未获取到。`dorado task alarms --task-id 303014941` 返回 `baseline=null`、`baselines=[]`，本次没有可写入的 baseline relate URL。
- 监控规则：`Default_Monitor_Every_Third_Failure_new`、`Default_Monitor_Every_Failure`、`Default_Monitor_Running_24_Hours`、`QA风险监控_D4D5任务超7天未成功完成`。
- 简版基线口径：本批只读查询补到了主消费任务和部分中间任务的 `frequency / scheduleTime / alarm`；未取得长期 `avgConsumeTime`，因此不写平均耗时。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | country larksheet ODS -> dim country | daily | 未获取到 | 未获取到 | 未获取到 | DIM 来源已核到 ODS，调度细节未取 |
| 1 | `dwa_overseas_search_pv_daily_utc0` | daily | 未获取到 | 未获取到 | 未获取到 | DWA 直接读表已核到，更上游未核 |
| 2 | `dm_metric_overseas_search_pv_daily_utc0` / `303014941` | daily | 见 raw task 摘要 | 未获取到 | 未获取到 | 无 baseline relate URL |
| 3 | Aeolus dataset `1291871` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | dataset refresh 耗时未取 |

## 相关页面

- Tables：[ad_dim.dim_overseas_pub_country_code_relation_utc0](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md)、[ad_dm.dm_metric_overseas_search_pv_daily_utc0](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md)
- Datasets：[Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md)
- Metrics / Dimensions：详见对应 dataset 页面和字段 workflow raw；本页不重复展开字段清单。

## 证据

- [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md)：支撑 DataHub Common 节点、Aeolus dataset 映射、source nodes、required filters 和 join key。
- [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md)：支撑 Common model 底表 inventory、producer task 摘要、latest partition、direct SQL 粗解析和 task alarm / baseline 摘要。
- [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md)：支撑本次对中间 DWA / DM / DWS 表 producer SQL 的只读 spot check、DWD / ODS / DIM 上推结果和仍未核到的缺口。
