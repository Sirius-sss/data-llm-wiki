---
business: "search"
type: pipeline
title: "pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg"
created: "2026-08-05"
updated: "2026-08-10"
description: "Search Overture Stats 主 bid / brand 链路已从 ODS ad_stats_etl、billing 和 ads 维表到 DWD/DWI/DWA/DM 再到 Aeolus dataset；creative event stats 与 bid cost 是进入 bid daily 的并行上游，不是上下游关系。"
status: "partial"
tags:
  - pipeline
  - lineage
  - overture
---

# Pipeline: `pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg`

## 血缘图

```mermaid
flowchart TD
    classDef ods fill:#E3F2FD,stroke:#1565C0,stroke-width:1.2px,color:#111
    classDef dwd fill:#E8F5E9,stroke:#2E7D32,stroke-width:1.2px,color:#111
    classDef dwi fill:#FFF8E1,stroke:#F9A825,stroke-width:1.2px,color:#111
    classDef dwa fill:#FCE4EC,stroke:#AD1457,stroke-width:1.2px,color:#111
    classDef dm fill:#EDE7F6,stroke:#5E35B1,stroke-width:1.2px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff

    ods_stats["ad_ods.ods_bmq_overseas_log_ad_stats_etl_paimon_hi_utc0"]
    ods_amazon["ad_ods.ods_bmq_overseas_log_ad_stats_etl_amazon_paimon_hi_utc0"]
    dwd_event["ad_dwd.dwd_overseas_overture_event_log_hourly"]
    dwd_event_amazon["ad_dwd.dwd_overseas_overture_event_log_amazon_hourly"]
    dwi_event_ttp["ad_dwi.dwi_overseas_overture_event_log_agg_hourly_ttp"]
    dwi_event_eu["ad_dwi.dwi_overseas_overture_event_log_agg_hourly_ttp_eu"]
    dwi_event_amazon_ttp["ad_dwi.dwi_overseas_overture_event_log_amazon_agg_hourly_ttp"]
    dwi_event_amazon_eu["ad_dwi.dwi_overseas_overture_event_log_amazon_agg_hourly_ttp_eu"]
    dwd_event_full["ad_dwd.dwd_overseas_overture_event_log_hourly_full_view"]
    dwd_event_amazon_full["ad_dwd.dwd_overseas_overture_event_log_amazon_hourly_full_view"]
    dwd_cost["ad_dwd.dwd_overseas_overture_bid_event_cost_hourly"]
    dwi_cost_ttp["ad_dwi.dwi_overseas_overture_bid_event_cost_hourly_ttp"]
    dwi_cost_eu["ad_dwi.dwi_overseas_overture_bid_event_cost_hourly_ttp_eu"]
    creative_cost["ad_dwd.dwd_overseas_creative_cost_adjust_record_hourly"]
    dwd_cost_view["ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0\nbid cost sibling input"]
    dwa_hour["ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly\ncreative event stats sibling input"]
    dwa_bid["ad_dwa.dwa_overseas_overture_bid_creative_hour_stats_daily_utc0\njoins bid cost + creative stats"]
    billing_dwd["ad_addrd_billing.dwd_overseas_bill_charge_detail_hourly"]
    billing_dwa["ad_addrd_billing.dwa_overseas_bill_charge_detail_hourly"]
    brand_adjust["ad_dwd.dwd_overseas_adbilling_overture_brand_cost_adjust_record_hourly"]
    dwi_brand["ad_dwi.dwi_overseas_brand_split"]
    dwa_brand["ad_dwa.dwa_overseas_overture_brand_creative_stats_daily_utc0"]
    dwa_split["ad_dwa.dwa_overseas_overture_stats_creative_daily_split"]
    dm_main["ad_dm.dm_search_overture_ads_stats_di_utc0"]
    dataset["Search Overture Stats
Aeolus dataset 1244805"]

    ods_stats --> dwd_event
    ods_amazon --> dwd_event_amazon
    dwd_event --> dwd_event_full
    dwi_event_ttp --> dwd_event_full
    dwi_event_eu --> dwd_event_full
    dwd_event_amazon --> dwd_event_amazon_full
    dwi_event_amazon_ttp --> dwd_event_amazon_full
    dwi_event_amazon_eu --> dwd_event_amazon_full
    dwd_event_full --> dwa_hour
    dwd_event_amazon_full --> dwa_hour
    dwd_event --> dwd_cost
    billing_dwa --> creative_cost
    creative_cost --> dwd_cost
    dwi_event_ttp --> dwi_cost_ttp
    creative_cost --> dwi_cost_ttp
    dwi_event_eu --> dwi_cost_eu
    creative_cost --> dwi_cost_eu
    dwd_cost --> dwd_cost_view
    dwi_cost_ttp --> dwd_cost_view
    dwi_cost_eu --> dwd_cost_view
    dwd_cost_view --> dwa_bid
    dwa_hour --> dwa_bid
    billing_dwd --> billing_dwa
    billing_dwa --> brand_adjust
    brand_adjust --> dwi_brand
    dwa_hour --> dwi_brand
    dwi_brand --> dwa_brand
    dwa_bid --> dwa_split
    dwa_brand --> dwa_split
    dwa_split --> dm_main
    dm_main --> dataset

    class ods_stats,ods_amazon ods
    class dwd_event,dwd_event_amazon,dwd_event_full,dwd_event_amazon_full,dwd_cost,creative_cost,dwd_cost_view,billing_dwd,brand_adjust dwd
    class dwi_event_ttp,dwi_event_eu,dwi_event_amazon_ttp,dwi_event_amazon_eu,dwi_cost_ttp,dwi_cost_eu,dwi_brand dwi
    class dwa_hour,dwa_bid,billing_dwa,dwa_brand,dwa_split dwa
    class dm_main dm
    class dataset dataset

    click ods_stats "/wiki/search/tables/ods-bmq-overseas-log-ad-stats-etl-paimon-hi-utc0.md" "打开表页面"
    click ods_amazon "/wiki/search/tables/ods-bmq-overseas-log-ad-stats-etl-amazon-paimon-hi-utc0.md" "打开表页面"
    click dwd_event "/wiki/search/tables/dwd-overseas-overture-event-log-hourly.md" "打开表页面"
    click dwd_event_amazon "/wiki/search/tables/dwd-overseas-overture-event-log-amazon-hourly.md" "打开表页面"
    click dwd_event_full "/wiki/search/tables/dwd-overseas-overture-event-log-hourly-full-view.md" "打开表页面"
    click dwd_event_amazon_full "/wiki/search/tables/dwd-overseas-overture-event-log-amazon-hourly-full-view.md" "打开表页面"
    click dwd_cost "/wiki/search/tables/dwd-overseas-overture-bid-event-cost-hourly.md" "打开表页面"
    click creative_cost "/wiki/search/tables/dwd-overseas-creative-cost-adjust-record-hourly.md" "打开表页面"
    click dwd_cost_view "/wiki/search/tables/dwd-overseas-overture-adjusted-bid-event-cost-utc0.md" "打开表页面"
    click dwa_hour "/wiki/search/tables/dwa-overseas-overture-creative-hour-stats-hourly.md" "打开表页面"
    click dwa_bid "/wiki/search/tables/dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md" "打开表页面"
    click dwi_brand "/wiki/search/tables/dwi-overseas-brand-split.md" "打开表页面"
    click dwa_brand "/wiki/search/tables/dwa-overseas-overture-brand-creative-stats-daily-utc0.md" "打开表页面"
    click dwa_split "/wiki/search/tables/dwa-overseas-overture-stats-creative-daily-split.md" "打开表页面"
    click dm_main "/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md" "打开表页面"
    click dataset "/wiki/search/datasets/search-overture-stats-sg.md" "打开 dataset 页面"
```

## SQL 血缘

- `ad_ods.ods_bmq_overseas_log_ad_stats_etl_paimon_hi_utc0` -> `ad_dwd.dwd_overseas_overture_event_log_hourly`：普通 ad_stats_etl 事件明细进入 Overture DWD event log。
- `ad_ods.ods_bmq_overseas_log_ad_stats_etl_amazon_paimon_hi_utc0` -> `ad_dwd.dwd_overseas_overture_event_log_amazon_hourly`：Amazon ad_stats_etl 事件明细进入 Amazon DWD event log。
- DWD event log + TTP / EU TTP 聚合事件表 -> `ad_dwd.dwd_overseas_overture_event_log_hourly_full_view`；Amazon 分支同理进入 `ad_dwd.dwd_overseas_overture_event_log_amazon_hourly_full_view`。
- event full views + hourly ad dim -> `ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly`：按 creative / ad / campaign / advertiser / rit / country / hour 聚合 show/click/send/convert 等事件指标；已核 `250018719` producer SQL 和 Dorado upstream，该表不读取 `ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0`。
- billing DWD -> `ad_addrd_billing.dwa_overseas_bill_charge_detail_hourly` -> `ad_dwd.dwd_overseas_creative_cost_adjust_record_hourly`：形成 bid / TTP cost 分支复用的 creative-level cost adjust view。
- event/cost DWD + TTP/EU cost DWI + `ad_dwd.dwd_overseas_creative_cost_adjust_record_hourly` + hourly ad/campaign/creative/advertiser 维表 -> `ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0`：形成 bid cost 分支。
- `ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0` 与 `ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly` -> `ad_dwa.dwa_overseas_overture_bid_creative_hour_stats_daily_utc0`：两者是 bid daily 的并行 sibling 输入。`dwa_overseas_overture_bid_creative_hour_stats_daily_utc0` producer SQL 分别读取 adjusted bid cost 分支和 creative hour stats 分支；不能画成 `adjusted_bid_event_cost -> creative_hour_stats_hourly`。
- billing DWD -> `ad_addrd_billing.dwa_overseas_bill_charge_detail_hourly` -> `ad_dwd.dwd_overseas_adbilling_overture_brand_cost_adjust_record_hourly` -> `ad_dwi.dwi_overseas_brand_split` -> `ad_dwa.dwa_overseas_overture_brand_creative_stats_daily_utc0`：形成 brand 分支成本拆分。
- bid 分支 + brand 分支 -> `ad_dwa.dwa_overseas_overture_stats_creative_daily_split` -> `ad_dm.dm_search_overture_ads_stats_di_utc0`：DM 主事实表再补 advertiser、SMB、creative、pub_app、catalog、AIGC 等维表，供 Aeolus dataset 消费。
- SQL caveat：`ad_dwa.dwa_overseas_overture_stats_creative_daily_split` 最新分区含 `affiliate_commission`，本次 pipeline 重点覆盖 PRD Overture cost/show 的 bid/brand 主链路，且主链路已追到 ODS ad_stats_etl / billing 等日志或 ETL 输入；affiliate commission 分支未展开，故本页仍保持 `partial`。四个 DWI DES-HDFS 节点已补 sourceRegionInfos / DECC data link；两个 Amazon DES-HDFS 节点存在 sourceRegionInfos 与代码 / exact lookup 不一致，详见对应表页面 caveat。本页已按 `250018719` / `250023936` producer SQL 纠正 creative hour stats 与 adjusted bid cost 的 sibling 关系。

## 调度与基线

- 调度入口：主 DM task `304586480`，DWA split 空跑依赖 task `304569209`，bid 分支 `152055561` / brand 分支 `152055564`。
- 基线链接：未获取到；本次未拿到 Dorado baseline relate URL。
- 监控规则：未展开 alarms；表页保留 task id 和频率。
- 简版基线口径：来自 `dorado task get` 的 frequency / scheduleTime，不代表长期 SLA。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ODS ad_stats_etl / billing / ads ODS | hourly | 每小时 | 未获取到 | 未获取到 | 主链路已达日志 / ETL 输入；affiliate commission 分支未展开 |
| 1 | DWD event / cost / billing views | hourly / daily | 0 或 00:00 | 未获取到 | 未获取到 | TTP DES-HDFS sourceRegionInfos 已补；Amazon source 设置仍需人工确认冲突 |
| 2 | DWA creative hour / bid daily / brand daily | hourly / daily | 1 / 02:00 / 00:00 | 未获取到 | 未获取到 | bid/brand 主链路已核 SQL 直接读表 |
| 3 | `ad_dm.dm_search_overture_ads_stats_di_utc0` / `304586480` | daily | 00:00 | 未获取到 | 未获取到 | 主事实已核；distcp 304295327 不含 DES-HDFS sourceRegionInfos，DECC 不适用 |
| 4 | Aeolus dataset `1244805` | dataset refresh | 未获取到 | 未获取到 | 未获取到 | refresh 入口未核到 |

## 相关页面

- Tables：[ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md), [ad_dim.dim_overseas_smb_label_advertiser_utc0](/wiki/search/tables/dim-overseas-smb-label-advertiser-utc0.md), [ad_dm.dm_overseas_account_dim_table_for_aeolus_non_partition_df_utc0](/wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md), [ad_dim.dim_search_advertiser_profile_di_utc0](/wiki/search/tables/dim-search-advertiser-profile-di-utc0.md), [ad_dm.dm_creative_aigc_adlevel_delivery_stats_di_utc0](/wiki/search/tables/dm-creative-aigc-adlevel-delivery-stats-di-utc0.md), [ad_dwa.dwa_overseas_overture_stats_creative_daily_split](/wiki/search/tables/dwa-overseas-overture-stats-creative-daily-split.md), [ad_dwa.dwa_overseas_overture_bid_creative_hour_stats_daily_utc0](/wiki/search/tables/dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md), [ad_dwa.dwa_overseas_overture_brand_creative_stats_daily_utc0](/wiki/search/tables/dwa-overseas-overture-brand-creative-stats-daily-utc0.md), [ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0](/wiki/search/tables/dwd-overseas-overture-adjusted-bid-event-cost-utc0.md), [ad_dwd.dwd_overseas_creative_cost_adjust_record_hourly](/wiki/search/tables/dwd-overseas-creative-cost-adjust-record-hourly.md), [ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly](/wiki/search/tables/dwa-overseas-overture-creative-hour-stats-hourly.md)
- Datasets：[Search Overture Stats](/wiki/search/datasets/search-overture-stats-sg.md)
- Metrics / Dimensions：本次未新增独立 metric / dimension 页面；`is_local_intent` 开发口径在 raw/references 开发文档中。

## 证据

- [search-overture-stats-sync-decc-followup-2026-08-06.md](/raw/references/search-overture-stats-sync-decc-followup-2026-08-06.md)：补证 DES-HDFS sourceRegionInfos、DECC exact lookup、distcp 同步和普通表 DECC 不适用结论。
- [search-overture-creative-hour-lineage-correction-2026-08-06.md](/raw/references/search-overture-creative-hour-lineage-correction-2026-08-06.md)：支撑 `dwa_overseas_overture_creative_hour_stats_hourly` 不以上游 `adjusted_bid_event_cost` 生产，以及两者共同进入 `dwa_overseas_overture_bid_creative_hour_stats_daily_utc0` 的纠错结论。
- [search-overture-stats-lineage-ingest-2026-08-05.md](/raw/references/search-overture-stats-lineage-ingest-2026-08-05.md)：支撑本 pipeline 的 SQL 直接读表、Dorado task、Hive metadata 和 caveat。
- [local-intent-relevance-budget-industry-M90XwNp6gi5nW5kR9oecFoh5nMg.md](/raw/prds/local-intent-relevance-budget-industry-M90XwNp6gi5nW5kR9oecFoh5nMg.md)：支撑本 dataset 与生服意图开发诉求的业务来源。
