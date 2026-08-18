---
business: "search"
type: pipeline
title: "ad core ETL / adengine stats -> Search Campaign Ad Stats OT3"
created: "2026-08-18"
updated: "2026-08-18"
description: "从 ad core / overture / adengine stats、campaign ad stats、billing ratio、cumulative metrics 和 advertiser timezone dims 上推到 Search Campaign Ad Stats OT3 dataset 的 Open Loop 链路。"
status: "partial"
tags:
  - pipeline
  - lineage
  - open-loop
---

# Pipeline: `ad core ETL / adengine stats -> Search Campaign Ad Stats OT3`

## 血缘图

```mermaid
flowchart TD
    classDef etl fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef dm fill:#FFF3E0,stroke:#EF6C00,stroke-width:1.5px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef dim fill:#F3E5F5,stroke:#6A1B9A,stroke-width:1.2px,color:#111

    ad_etl["ad core / overture ETL ODS"]
    overture_stats["overture creative / adengine daily stats"]
    search_ad_stats["ad_dm.dm_search_delivery_search_campaign_ad_stats_di_advertiser_timezone\n304620060"]
    delivery_ad_stats["ad_dm.dm_search_overture_delivery_ad_stats_di_advertiser_timezone\n304622370"]
    adengine_stats["ad_dm.dm_analytic_overseas_overture_ad_adengine_stats_advertiser_timezone\n304622603"]
    cumulative["ad_dm.dm_search_delivery_search_campaign_ad_cumulative_metrics_df_advertiser_timezone\n304823783"]
    billing["ad_dm.dm_adgroup_billing_ratio_ot3d_di_advertiser_timezone\n304611287"]
    adv_stats["ad_dm.dm_search_delivery_search_campaign_adv_stats_df_advertiser_timezone\n304619350"]
    dims["advertiser / campaign / keyword / placement dims"]
    dataset["Search Campaign Ad Stats OT3\nAeolus dataset 1279755"]

    ad_etl --> overture_stats --> adengine_stats
    overture_stats --> delivery_ad_stats
    adengine_stats --> search_ad_stats
    delivery_ad_stats --> search_ad_stats
    delivery_ad_stats --> cumulative
    overture_stats --> billing
    search_ad_stats --> adv_stats
    delivery_ad_stats --> adv_stats
    cumulative --> dataset
    billing --> dataset
    adv_stats --> dataset
    search_ad_stats --> dataset
    dims --> search_ad_stats
    dims --> adv_stats
    dims --> dataset

    class ad_etl etl
    class search_ad_stats,delivery_ad_stats,adengine_stats,cumulative,billing,adv_stats,overture_stats dm
    class dims dim
    class dataset dataset

    click dataset "/wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md" "打开页面"
    click adengine_stats "/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md" "打开相关 Overture 页面"
```

## SQL 血缘

- Dataset model reads campaign / overture / billing / advertiser profile / account alignment tables and direct table nodes.
- Campaign ad stats `304620060` writes `ad_dm.dm_search_delivery_search_campaign_ad_stats_di_advertiser_timezone` from search delivery ad stats, overture accumulate stats, keyword / campaign / advertiser dims, estimated PV, campaign adv dims, and adengine stats.
- Campaign adv stats `304619350` writes advertiser timezone campaign adv stats from campaign ad stats, overture delivery ad stats, creative daily topview, creative product relation, campaign adv dim, and ad dims.
- Adengine branch `304622603` writes `dm_analytic_overseas_overture_ad_adengine_stats_advertiser_timezone` from overture adengine daily, creative topview, opt log, flow control, advertiser / campaign / creative dims, risk / profile sources.
- Delivery ad stats `304622370` writes `dm_search_overture_delivery_ad_stats_di_advertiser_timezone` from overture adengine stats, placement RIT dims, effective budget, keyword, advertiser, landing page / creative dims.
- Cumulative metrics `304823783` and billing ratio `304611287` are downstream derivations consumed by the dataset.
- SQL caveat：campaign family has many advertiser timezone dimension branches; overview only draws stable fact branches and groups dims.

## 调度与基线

- 调度入口：Dorado tasks `304620060`, `304619350`, `304622603`, `304622370`, `304823783`, `304611287`。
- 基线链接：未获取到统一 baseline relate URL。
- 监控规则：未批量拉取全部 upstream alarm rules。
- 简版基线口径：来自 2026-08-18 Hive / Dorado / Aeolus 只读取证。

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| 0 | ad core / overture ETL, adengine daily, advertiser timezone dims | hourly / daily | producer 定义 | producer 定义 | 未拉实例样本 | overview boundary |
| 1 | campaign ad / delivery ad / adengine / billing / cumulative tasks | daily | Dorado producer 定义 | producer 定义 | 未拉实例样本 | direct reads verified |
| 2 | Search Campaign Ad Stats OT3 / `1279755` | full refresh | Aeolus dataset refresh | dataset refresh | 未拉实例样本 | model source verified |

## 相关页面

- Tables：[ad_dm.dm_search_overture_ads_stats_di_utc0](/wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md)、[ad_dim.dim_search_advertiser_profile_di_utc0](/wiki/search/tables/dim-search-advertiser-profile-di-utc0.md)、[ad_dim.dim_overseas_ad](/wiki/search/tables/dim-overseas-ad.md)
- Datasets：[Search Campaign Ad Stats OT3 (Advertiser Timezone)](/wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md)
- Existing reusable pipelines：[dm_search_overture_ads_stats -> Search Overture Stats](/wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md)

## 证据

- [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](/raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md)：支撑 campaign producer、SQL direct reads 和 caveat。
- [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](/raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md)：支撑 dataset id、source tables 和字段统计。
