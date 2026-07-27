---
business: search
type: dimension
title: "Region"
created: "2026-07-27"
updated: "2026-07-27"
description: "Search 业务字段 `Region` 的维度页，记录消费层取值、来源 dataset 和使用边界。"
status: "partial"
tags:
  - dimension
  - "public_large"
---

# Dimension: `Region`

## 维度定义

- 定义：字段表未提供更完整业务定义；本页按 Aeolus dataset 暴露字段沉淀消费层维度口径。
- 业务对象：country / region
- 默认口径：读取已导入字段表中的 Aeolus 消费层字段；最大 heat=`613`，维度页 Top 20% 阈值=`36`。
- 维护类型：`public_large`。命中公共大维度：分区 / 时间 / 区域字段，或在大量 dataset 中复用。
- core / other 判定：`other`。分区 / 纯技术字段优先落 other，口径写在字段页和 dataset 说明中。

## 拆分规则

- 拆分方式：按该字段取值分组 / 过滤。
- 生成逻辑：`if(country_code = 'US', 'US', 'ROW')`；`CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'others' END`；`if(country_code = 'US','US','ROW')`；`CASE WHEN`country_code`in ('ID','MY','PH','SG','TH','VN') THEN 'SEA' WHEN `country_code` in ('US') THEN 'US' WHEN `country_code`in ('GB','UK') THEN 'UK' WHEN `country_code`in ('ES','IE','DE','IT','FR') THEN 'EU(Exclude UK)' WHEN `country_code`in ('JP') THEN '…`；`CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'Others' END`
- 新增值处理：字段表未提供枚举治理规则；新增枚举应优先回到来源 dataset / table 验证。

## 枚举含义

- 枚举来源：本次字段表未导出稳定枚举全集。
- 默认值 / 兜底值：如表达式中出现 `Other`、`Unknown`、`-1`、`-2`，需按所在 dataset 的表达式解释。
- 枚举 caveat：本页不把消费层展示名推断为生产枚举定义。

## 取值口径

- 来源字段 / 表达式：`if(country_code = 'US', 'US', 'ROW')`；`CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'others' END`；`if(country_code = 'US','US','ROW')`；`CASE WHEN`country_code`in ('ID','MY','PH','SG','TH','VN') THEN 'SEA' WHEN `country_code` in ('US') THEN 'US' WHEN `country_code`in ('GB','UK') THEN 'UK' WHEN `country_code`in ('ES','IE','DE','IT','FR') THEN 'EU(Exclude UK)' WHEN `country_code`in ('JP') THEN '…`；`CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'Others' END`
- 来源表：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- 过滤条件：以所在 dataset 的默认过滤和查询条件为准；字段表本身不提供额外过滤语义。
- 时间 / 分区要求：如字段为 `p_date` / `date` / `hour` / `zone`，按 dataset / table 分区说明使用。
- 生成任务：未在本次字段导入中展开 Dorado / Oceanus 生产任务。

## 适用范围

- 适用业务问题：用于 Search 相关 dataset 中按 `Region` 做拆分、过滤或下钻。
- 适用统计粒度：以所在 dataset 暴露的行粒度和指标预聚合状态为准。
- 适用过滤条件：复用前先确认 dataset 默认过滤、时区和分区。
- 不适用范围：不能仅凭本页将同名字段推广到其他业务目录或未导入的 dataset。
- 常见误解：dataset 展示名、表达式字段和底表字段可能不同；同名不必然代表完全同口径。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `Region` | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `if(country_code = 'US', 'US', 'ROW')` | 来源字段：`country_code`；heat=613。 |
| `Region` | [search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md) | `CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'others' END` | 来源字段：`country_code`；heat=469。 |
| `Region` | [Search Core Metrics(by country)](/wiki/search/datasets/search-core-metrics-by-country.md) | `if(country_code = 'US','US','ROW')` | 来源字段：`country_code`；heat=388。 |
| `Region` | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `CASE WHEN`country_code`in ('ID','MY','PH','SG','TH','VN') THEN 'SEA' WHEN `country_code` in ('US') THEN 'US' WHEN `country_code`in ('GB','UK') THEN 'UK' WHEN `country_code`in ('ES','IE','DE','IT','FR') THEN 'EU(Exclude UK)' WHEN `country_c…` | 来源字段：`country_code`；heat=330。 |
| `Region` | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'others' END` | 来源字段：`country_code`；heat=263。 |
| `Region` | [TTSA Intent Ad Stats (Only Search)_SG](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | `CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'Others' END` | 来源字段：`country_code`；heat=222。 |
| `Region` | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `CASE WHEN [Country Code] = 'US' THEN 'US' WHEN [Country Code] = 'GB' THEN 'GB' WHEN [Country Code] in ('SG', 'ID', 'TH', 'VN', 'PH', 'MY') THEN 'SEA(including ID)' else 'others' END` | 来源字段：`country_code`；heat=154。 |
| `Region` | [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md) | `if(country_code = 'US', 'US', 'ROW')` | 来源字段：`country_code`；heat=0。 |

## 相关页面

- 相关 datasets：[Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md)、[search_adengine_stats_sg](/wiki/search/datasets/search-adengine-stats-sg.md)；维护类型要求只保留代表性链接，全量来源见上方差异表和 raw 字段表。
- 相关 tables：[ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)
- 缺失 table 链接：`dm_ad.hive_sql-table-1`
## 证据

- raw 证据：[aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md)、[aeolus-dataset-1281437-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1281437-field-check-2026-07-27.md)、[aeolus-dataset-1291871-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1291871-field-check-2026-07-27.md)、[aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md)、[aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md)、[aeolus-dataset-1275749-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1275749-field-check-2026-07-27.md)、[aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md)、[aeolus-dataset-1292403-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292403-field-check-2026-07-27.md)
- 字段检查表：[UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc)，本页只使用该表中已导入的字段行，不直接调用接口补写字段。
- 字段覆盖：合并 `8` 条字段行，覆盖 `8` 个 dataset。
