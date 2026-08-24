---
business: "search"
type: playbook
title: "traffic-dataset-fabric-model"
created: "2026-08-21"
updated: "2026-08-21"
description: "沉淀四个 Search 流量数据集的 Fabric 广告节点建模、纯广告/流量指标分类、开发打平和验数规则。"
owner: "Search Ads DE"
status: "partial"
tags:
  - playbook
  - fabric
  - traffic
  - dataset
  - ads-metric
---

# Playbook: `traffic-dataset-fabric-model`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| Tech Design - 流量数据改造方案 | [Lark wiki](https://bytedance.larkoffice.com/wiki/D5ygwlgWJihxUNkBQ7CcQTlZnzc) | 需要理解四个流量数据集为什么引入 Fabric 广告节点、各 view 任务、数据 diff 和 Vertical Intent 上游字段改造时优先看。 | 已读取，revision `135`。 |
| 流量数据集纯广告指标添加指南 | [Lark wiki](https://bytedance.larkoffice.com/wiki/C4s7wxXPVitdsmk7p87c8BPDnfb) | 需要在已改造的流量数据集中新增纯广告指标、配置字段表达式和做新旧指标对比时优先看。 | 已读取，revision `425`。 |
| Data Fabric 通用 playbook | [fabric](/wiki/search/playbooks/fabric.md) | 需要回到 Aeolus Data Fabric 模型、分析主题、指标和性能优化的通用概念时参考。 | 已沉淀；本页只记录四个 Search 流量数据集的专项模型规则。 |

## 排障手册

- 适用问题：四个 Search 流量数据集新增 `show` / `cost` / `click` / `convert` 等纯广告指标、判断指标应该走广告 Fabric view 还是原流量链路、解释新旧指标 diff、或排查广告维度能否切流量 PV。
- 定位路径：先按下方“纯广告 / 流量 / 混合派生分类”判断指标类型；再到目标 dataset 页确认 source node、join key 和 required filter；纯广告指标继续查对应 Fabric ad-side view 表页，流量指标继续查原 traffic DM / DWA 表页。
- 判断标准：纯广告指标的事实分子来自广告投放事实或广告聚合 view，可以通过 Fabric 广告节点打平；流量指标的分母或事实来自 search request / PV / UV / `search_id` 侧，仍以原流量链路为准；混合派生指标必须同时核分子、分母和 join 粒度。
- 修复 / 升级：如果字段缺在广告 view，先补 view 或其上游广告事实表；如果字段只存在广告侧且要作为全局维度切 Search PV，需要回需求方确认是否只看广告指标，或补流量侧同口径维度 / 关联链路。agent 默认只读沉淀，不修改 Aeolus dataset、Fabric model、Dorado / Oceanus 任务或 DECC 工单。

## 开发套路

### 纯广告、流量和混合派生分类

分类不要只看字段名里有没有 `pv`、`pvr`、`show` 或 `cost`，要看事实来源、分母来源和能否在 join 粒度上闭合。

| 类型 | 判断标准 | 典型指标 | 推荐来源 / 做法 | 关键限制 |
|---|---|---|---|---|
| 纯广告指标 | 分子和过滤条件都来自广告投放事实、广告维表或广告聚合 view，不需要 Search PV / 用户 PV 作为分母。 | `show_count`、`cost`、`dollar_cost`、`click_count`、`convert_count`、按 `g_pos` / `shop_monetization_ads_format` 过滤的广告展示或点击。 | 从目标 dataset 的 Fabric ad-side view 节点出，在数据集中新增打平指标字段。 | 广告侧维度只适合服务广告指标；如果要切流量 PV，必须证明流量侧也有同口径维度。 |
| 流量指标 | 事实主体是 search request / PV / UV / `search_id`，或指标口径依赖内外流、search tab、活跃搜索等流量域加工。 | `Search PV`、`Outer Search PV`、`Inner Search PV`、用户 / query / session 类 PV 或 UV。 | 仍沿用原 traffic DM / DWA 链路，不因为 Fabric 广告节点存在就迁到广告 view。 | 广告 view 只能覆盖有广告事实的集合，不能代表全量搜索流量。 |
| 混合派生指标 | 分子或过滤可能来自广告侧，分母或边界来自流量侧，需要 dataset join 后计算。 | `PVR` / 覆盖率、Adload、CPM1、广告 PV 与 Search PV 组合类指标。 | 在 dataset 层按已有字段表达式打平，先确认分子来自哪条 node、分母来自哪条 node，再按 dataset 主键验数。 | 不能把 `PVR` 简化成纯广告指标；它通常至少依赖 Search PV 分母，因此 join 粒度和内外流过滤会影响口径。 |

开发判断可以按这个顺序走：

1. 指标只问广告曝光、点击、消耗、转化及广告侧条件过滤时，优先归为纯广告指标。
2. 指标问全量搜索流量、内外流流量、用户 / query / session 覆盖时，优先归为流量指标。
3. 指标是比率或覆盖率时，先拆分子分母；只要分母是 `Search PV` 或流量 PV，就归为混合派生指标。
4. 维度只存在广告侧时，不加成全局维度；如果业务只看广告指标，可以把广告指标按该维度打平成多个指标。
5. 维度要同时切流量指标和广告指标时，必须确认流量侧有同口径字段，或需求接受只在广告指标上生效。

### 四个数据集 Fabric 模型清单

| DataHub 节点 | Dataset wiki | Dataset ID | 原流量 / 主模型来源 | Fabric ad-side view | View 任务 | 建模说明 |
|---|---|---:|---|---|---|---|
| Search Traffic Metrics(Inner &Out Flow) | [Search Ads Traffic Metrics](/wiki/search/datasets/search-ads-traffic-metrics.md) | `1276137` | [ad_dwa.dwa_search_traffic_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md)、[ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md) | [ad_dm.dm_search_delivery_ads_metrics_utc0_di_view](/wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md) | `NtLv1kxdk` | 广告 delivery facts 先聚合为 view，再和原 traffic / ecom metrics source nodes join。 |
| Search Intent Analysis | [Search Intent Dataset New SG](/wiki/search/datasets/search-intent-dataset-new-sg.md) | `1284482` | [ad_dm.dm_search_traffic_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md) | [ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md) | `NcQe29Rjt` | 将 `dwa_search_traffic_ad_stats_di_utc0` 按 intent 常用维度聚合后作为广告节点。 |
| Search Ecom Intent Analysis | [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | `1292417` | [ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md) | [ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md) | `Nmd73d5wz` | 链路与 Intent New 类似，面向 ecom intent 维度聚合广告指标。 |
| TTSA Vertical Traffic Analysis | [TTSA Vertical Traffic Dataset( Global ,UTC0)](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | `1274164` | [ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md) | [ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md) | `Njfekj09B` | 在 intent 链路基础上增加 vertical intent/tag 字段，字段和 cross-region 同步要先补齐。 |

### 新增纯广告指标步骤

1. 明确目标数据集和指标类型：纯广告指标才优先走 Fabric ad-side view；流量指标保留原链路；混合派生指标拆分子分母。
2. 明确字段表达式依赖：表达式只能引用目标 dataset 已暴露字段，缺字段时先补广告 view / 底表 / Fabric model node。
3. 在目标 dataset 中新增指标字段，按现有数据集命名风格打平；历史已存在的大量打平字段不主动改造。
4. 对新旧指标或基准 SQL 做 diff，必须记录对比时间、过滤条件、join key、指标口径和差异原因。
5. 如果涉及 vertical intent 新字段、cross-region 表或 DECC 通道，先确认 `ad_dwa.dwa_search_traffic_ad_stats_di_utc0`、`dwa_search_traffic_ad_stats_di_utc0_cross_region` 和相关 DECC 工单是否同步更新。

指南示例是在 [Search Ecom Intent Traffic Dataset(Global,UTC0)](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) 中新增 `First Position VSA Click new`，表达式为：

```sql
if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos = 0, click_count, 0)
```

### 验数和差异解释

| 数据集 | 已知 diff | 对比粒度 / 说明 | 差异原因或 caveat |
|---|---:|---|---|
| Search Ads Traffic Metrics | `0.04%` | 在 Traffic Metrics 主键上关联，对比 `Dollar cost` 和 `show count` 总指标。 | Traffic 数据集在 `search_id` 粒度上对国家、`app_id` 等其他维度取 `max`，脏数据会造成差异。 |
| Search Intent Dataset New SG | `0.3%` | 对比 `Dollar cost` 和 `show count` 总指标。 | Intent New 对 `search_tab` 和 `is_active` 有加工，Intent Ad view 没有完全对齐。 |
| Search Ecom Intent Traffic Dataset(Global,UTC0) | 待补具体 diff | 链路同 Intent New，新增指标后按同样方式做新旧对比。 | 需按 ecom intent 维度和 dataset join key 复核。 |
| TTSA Vertical Traffic Dataset( Global ,UTC0) | 一般 `0.1%` 可接受 | 类似 Traffic 数据集，确保 `cost` / `show` 等指标从新节点出。 | vertical 字段必须先补到广告 stats 和 cross-region 链路；主键字段缺失会导致关联问题。 |

## 审查清单

- [ ] 已明确当前需求落在四个 Search 流量数据集之一，未跨业务沉淀。
- [ ] 已把指标拆成纯广告、流量或混合派生三类，而不是按字段名猜链路。
- [ ] 纯广告指标已确认依赖字段存在于目标 dataset 的 Fabric ad-side view 或可由该 view 补齐。
- [ ] `Search PV`、`Ad PV`、内外流 PV、用户 / query / session 类指标未误迁到纯广告 view。
- [ ] `PVR` / 覆盖率、Adload、CPM1 等混合派生指标已拆分子分母，并确认 dataset join 粒度。
- [ ] 广告侧独有维度没有直接加成全局维度；如只服务广告指标，已按现有命名风格打平成广告指标。
- [ ] 新增字段表达式只引用目标 dataset 字段，不直接引用模型外表字段。
- [ ] 新旧指标 diff 已记录数值、时间范围、过滤条件、join key 和差异原因。
- [ ] Vertical Intent 涉及的 vertical intent/tag 字段、cross-region 同步和 DECC 通道已单独核验。
- [ ] 若修改 `wiki/`，已同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：为什么有 `show` / `cost` 的流量数据集还要分纯广告和流量？
  A：因为数据集是消费层 joined model。`show` / `cost` 的事实可以来自广告节点，但 `Search PV`、内外流和很多覆盖率分母来自流量节点；两类来源能在 dataset 层组合，不代表它们属于同一条生产链路。

- Q：PVR 是不是就是覆盖率，所以可以当纯广告指标？
  A：不能默认这样处理。PVR / 覆盖率通常要拆分子分母：分子可能是广告 PV / show PV，分母往往是 Search PV 或流量 PV。只要分母来自流量侧，它就是混合派生指标，必须按 dataset join 粒度验数。

- Q：广告侧独有维度能不能进流量数据集？
  A：可以服务广告指标，但不应直接当全局维度切所有指标。如果需求只看广告指标，可以把指标按该广告维度打平；如果要用该维度切流量 PV，需要先证明流量侧能产出同口径维度或有可靠关联关系。

- Q：为什么不建议改造历史打平字段？
  A：Tech Design 明确历史打平指标过多且成本高；本轮经验是保留历史字段兼容，未来新的需打平广告指标从 Fabric 模型出。

- Q：新增指标时先改 dataset 还是先改 view？
  A：如果表达式依赖字段已经在目标 dataset 中暴露，可以先在 dataset 新增字段；如果字段缺在 dataset / Fabric model / view 中，要先补广告 view 或其上游生产链路。

## 历史复盘

- 历史案例：Search 流量数据集原先融合广告、用户、电商数据，只能在特定维度聚合。新增广告指标时，常从 DWD 开始加字段、过合规、到应用层和数据集，开发成本高且产生大量低使用率打平指标。
- 根因：流量事实、广告事实和电商事实被宽表化耦合；纯广告指标与 `Search PV` / `Ad PV` 等流量链路指标混在同一条链路里，导致字段新增和回溯成本被放大。
- 修正动作：四个目标流量数据集引入 Fabric 广告节点。纯广告指标从广告底表或广告聚合 view 出；`Ad PV` / `Search PV` 等仍沿用原链路；未来新增纯广告指标通过 dataset 字段表达式打平并验数。
- 遗留风险：当前两份文档支撑的是设计方案和指南；本页没有执行线上 dataset 写入、Dorado 发布、DECC 更新或全量 view SQL 复核。做具体需求时仍需按目标字段逐一核 source field、join key、数据量和 diff。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| Tech Design - 流量数据改造方案 | [traffic-dataset-fabric-model-tech-design-2026-08-21.md](/raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md) | [Lark wiki](https://bytedance.larkoffice.com/wiki/D5ygwlgWJihxUNkBQ7CcQTlZnzc) | 支撑四个数据集的 Fabric 改造背景、view 任务、diff、Vertical Intent 字段和 cross-region caveat。 | 已读取，revision `135`。 |
| 流量数据集纯广告指标添加指南 | [traffic-dataset-fabric-ad-metric-guide-2026-08-21.md](/raw/references/traffic-dataset-fabric-ad-metric-guide-2026-08-21.md) | [Lark wiki](https://bytedance.larkoffice.com/wiki/C4s7wxXPVitdsmk7p87c8BPDnfb) | 支撑四个改造后数据集清单、纯广告指标新增流程和字段表达式示例。 | 已读取，revision `425`。 |
| Fabric 教程与 Search 流量改造整合 | [fabric-data-fabric-traffic-remodel-import-2026-08-12.md](/raw/references/fabric-data-fabric-traffic-remodel-import-2026-08-12.md) | [fabric playbook](/wiki/search/playbooks/fabric.md) | 支撑 Data Fabric 通用概念、模型关系、字段新增和验数 caveat。 | 已沉淀到通用 playbook；本页复用其通用边界。 |
