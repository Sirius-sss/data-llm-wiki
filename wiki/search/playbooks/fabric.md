---
business: "search"
type: playbook
title: "fabric"
created: "2026-08-12"
updated: "2026-08-12"
description: "沉淀 Aeolus Data Fabric / Fabric 模型、分析主题、指标和性能优化的教程、开发与审查规则。"
owner: "lizhuorui.7716"
status: "partial"
tags:
  - playbook
  - fabric
  - aeolus
  - dataset
  - traffic
---

# Playbook: `fabric`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| Data Fabric 总览 | [Lark docx](https://bytedance.larkoffice.com/docx/C5GjdAjvwoL9WQxJz1HcNcuMn1d) | 需要理解 Fabric 模型、分析主题、指标、聚合物化和冷热查询的产品边界时优先看。 | 已读取，revision `7172`。 |
| 流量数据集纯广告指标添加指南 | [Lark wiki](https://bytedance.larkoffice.com/wiki/C4s7wxXPVitdsmk7p87c8BPDnfb) | 需要参考一个已改造 Fabric 数据集如何新增指标、配置字段表达式和做新旧指标对比时优先看。 | 已读取，revision `425`。 |

## 排障手册

- 适用问题：Aeolus / DataHub 数据集建设中出现 Fabric 模型、分析主题、指标、模型关联、多事实表报错、字段或指标新增、新旧指标 diff、冷热查询、聚合物化或找数困难相关问题。
- 定位路径：先看 [Fabric raw 证据](/raw/references/fabric-data-fabric-traffic-remodel-import-2026-08-12.md)，确认当前问题属于 Fabric 模型、分析主题、指标、聚合物化还是冷热查询；再回目标 dataset / table / pipeline 页面核模型、字段、来源表、视图任务和消费链路。
- 判断标准：Fabric 适合减少重复 DM / ADS / dataset 和 ETL 建设，但不能替代事实 / 维度关系设计、主键 / join key、字段来源、视图任务、权限、DECC / cross-region 和新旧口径验证。多事实表报错时优先回到模型关系，按事实表 + 维表或更合适的模型结构重构。
- 修复 / 升级：字段 / 指标表达式只引用目标数据集可见字段；模型关系、数据源、视图任务、底表字段、同步链路或合规通道需要对应 owner 处理。agent 默认只读核验，不修改 Fabric 模型、数据集字段、Dorado/Oceanus 任务、DECC 工单或线上指标。

## 开发套路

### 平台边界

Data Fabric 是风神面向数据集建设和找数难题的一站式方案，不是单一功能。它包含三层能力：数据集建设侧的 Fabric 模型，消费侧的分析主题和指标，以及查询性能侧的聚合物化和冷热查询。

Fabric 模型的核心价值是把多个事实表 / 维表及其关系配置到一个模型中，让查询时根据表关系和基数关系自动选择 join 逻辑，从而减少重复 ETL、重复 DM 表、重复数据集和整数据集回溯成本。分析主题负责把一个或多个 Fabric 模型 / 普通数据集的字段按业务窗口组织起来，并可单独授权；指标负责固化字段 + 筛选条件的口径，避免重复配置。

### 什么时候用 Fabric

优先考虑 Fabric 的场景：多个业务需求复用相同事实表和维表、需要替代多个相似数据集、不希望为每个消费场景重复建设 DM / ADS、维表新增属性不希望回溯整张宽表、长字符维度造成写放大、用户找字段困难需要分析主题承接。

不应直接用 Fabric 兜底的场景：已有历史字段要保持兼容、底表字段尚未上线、join key 或基数关系不清楚、指标依赖的维度不在模型字段中、合规 / 权限 / 同步未打通、需要强性能保障的大数据量长周期查询。冷查询适合低频长周期查询，大数据量且性能要求高时仍建议抽取数据集。

### Fabric 模型设计

建模时先区分事实表、维表和指标来源。事实 / 维度关系不是装饰信息，会影响查询时 join 选择；多事实表报错时，不要强行继续堆事实表，优先回到模型关系，改成事实表 + 维表或更清晰的多模型设计。

如果某张事实表数据量很大，或者某类指标需要在固定常用维度上消费，优先评估先建设聚合视图 / 视图任务，再由 Fabric 模型或数据集引用视图。这样能把复杂 SQL 逻辑留在可运维任务中，避免散落在数据集字段表达式里。

主键 / 关联字段必须明确保留。字段是否进入 Fabric 节点，不只看“业务是否想查”，还要看数据量、关联关系、字段可解释性、下游查询频率和验数结果。

### 分析主题 / 指标 / 性能优化

分析主题适合把同一个 Fabric 模型或多个数据集中的字段组织成业务窗口。它不是新物理表，而是面向业务方的字段集合、分组和权限入口；当用户找不到数据、字段太多、不同业务方只关心部分字段时，应优先考虑分析主题。

指标适合把字段、筛选条件和口径固化下来，供查询、看板指标卡或飞书文档引用。不要把“指标”理解成普通字段的别名；它的价值是口径收敛和复用。

聚合物化适合高频维度 + 指标组合的聚合查询，由平台根据历史查询行为生成和维护聚合物化视图。冷热查询适合短周期走数据集、长周期走底层 Hive 分区的场景，用来减少长周期回溯和存储成本；但大数据量、强性能保障场景仍要谨慎评估。

### 字段 / 指标新增

在 Fabric 或普通数据集中新增字段 / 指标时，先明确口径和目标数据集，再确认表达式所需的字段是否已经在目标模型或数据集中可见。字段表达式里的维度和指标必须从数据集字段中选取，不能直接写一个平台无法解析的外部字段名。

标准步骤：明确指标口径 -> 选择目标 dataset -> 新增字段 -> 用数据集字段拼表达式 -> 填字段名称并选择指标 / 维度 -> 查询验证 -> 与旧指标或基准逻辑做 diff。指南示例是在 Search Ecom Intent Traffic Dataset 中新增 `First Position VSA Click new`，表达式为：

```sql
if(shop_monetization_ads_format = 'VSA (shop)' AND g_pos = 0, click_count, 0)
```

如果字段还没有进入底表、视图任务或 Fabric 模型，先补生产链路；如果字段已经在模型中，就可以按数据集字段表达式新增，并通过查询结果验证。

### 验数与差异解释

验数必须用新旧逻辑或目标 dataset 结果对比，不能只看字段能否查询。对比时至少说明：关联粒度、主键、筛选条件、指标口径、时间范围、diff 数字和差异原因。

diff 不能只写数字，还要解释来源。常见差异来源包括 join 粒度不一致、主键不唯一、维度加工逻辑不同、历史脏数据、聚合前后粒度变化、字段缺省值或过滤条件不同。

### DECC / cross-region

Fabric 只解决消费建模和减少 ETL，不替代底表字段上线、机房同步和 DECC 通道。只要新增字段涉及底表、跨机房同步或合规通道，就必须回到对应表页 / table-template 规则核 sourceRegionInfos、DECC 工单和同步任务。

某些需求会建议 cross-region 任务改成 `select *` 模式，减少后续字段新增时重复修改同步 SQL。这个建议只能用于字段顺序、schema、DECC、上下游都能对齐的场景；上线前仍要按 sourceRegionInfos 和 DECC 真实配置核验，不能因为用了 Fabric 就跳过同步检查。

## 审查清单

- [ ] 已确认需求属于 `search` 业务，未跨业务沉淀。
- [ ] 已确认是 Fabric 模型、分析主题、指标、聚合物化、冷热查询，还是普通 Aeolus dataset 字段开发。
- [ ] 已确认目标 dataset 是否是 Fabric 模型、普通数据集或分析主题入口。
- [ ] 已区分事实表、维表、指标来源和消费字段，没有把不同粒度来源强行混成一张宽表。
- [ ] 已确认事实表 / 维表关系、基数关系、主键 / join key 和必须保留字段。
- [ ] 多事实表报错时，已评估事实表 + 维表重构，而不是继续堆多事实表。
- [ ] 数据量大的来源表已评估是否需要先聚合成视图，再给 Fabric 模型引用。
- [ ] 新增字段 / 指标时，表达式只引用目标 dataset 已有字段。
- [ ] 新旧指标 diff 已给出数值、口径、关联粒度和差异原因。
- [ ] 涉及底表新增字段时，已检查三机房、cross-region、DECC 通道和 sourceRegionInfos。
- [ ] agent 未主动修改 Fabric 模型、数据集字段、Dorado/Oceanus 任务、DECC 工单或线上指标。
- [ ] 如果修改 `wiki/`，已同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：Fabric 是不是可以替代所有 ETL？
  A：不是。Fabric 可以减少面向消费层的重复 ETL / 数据集建设，但底层公共层、字段上线、三机房同步、DECC、视图聚合和验数仍然需要按生产链路处理。

- Q：Fabric 模型查询时的 join 怎么选？
  A：模型配置时要维护表之间的基数关系，例如多对多、多对一、一对多；查询时系统据此选择 join 逻辑。基数关系不清楚时，不要把查询正确性交给平台猜。

- Q：多事实表报错怎么办？
  A：Search 流量改造证据里明确写多事实表仍会报错，可以用事实表 + 维表方式。先回到模型关系设计，不要只在字段表达式层面修。

- Q：新增指标是不是只需要在数据集里加字段？
  A：如果底层字段、视图任务和 Fabric 模型已经就绪，可以在数据集中新增字段并验数；如果字段还没进底表 / 视图 / 同步 / DECC，则必须先补生产链路。

- Q：diff 多少算可接受？
  A：没有全局固定阈值。历史 Search 流量改造案例里出现过 `0.04%`、`0.3%` 和一般 `0.1%` 的经验阈值，但实际是否接受要结合指标重要性、关联粒度、脏数据和加工逻辑解释。

## 历史复盘

- 历史案例：Search 流量数据集改造需求中，原流量数据集融合广告、用户、电商数据，只能在特定维度聚合。新增广告指标时常要从 DWD 开始新增、过合规、到应用层和数据集，同时还打平大量低使用率广告指标。
- 根因：普通宽表 / 普通数据集把不同粒度、不同业务域的指标过度耦合，导致新增字段成本高、回溯重、存储写放大、消费找字段困难；纯广告指标与流量 PV 类指标的来源也被混在同一条宽链路里。
- 修正动作：把该需求作为 Fabric 应用案例处理，而不是写成 Fabric 通用主流程。新增需打平的纯广告指标从 Fabric 模型出，广告指标从纯广告底表或聚合视图出，`Ad PV` / `Search PV` 等保留原链路；Traffic / Intent / Ecom / Vertical 分支分别建设聚合视图或 Fabric 节点，并通过新旧指标 diff 验证。
- 案例细节：Traffic Metrics 中 `dm_search_delivery_ads_metrics_utc0_di_view` 承接广告投放聚合视图，样例 diff 约 `0.04%`；Intent New / Ecom Intent 通过 `dwa_search_traffic_ad_stats_di_utc0` 聚合视图减少数据量，Intent New 样例 diff 约 `0.3%`；Vertical Intent 需要先把 vertical intent 字段补到 `ad_dwa.dwa_search_traffic_ad_stats_di_utc0`，并同步处理 cross-region 字段和 DECC 通道，文档给出一般 `0.1%` diff 可接受。
- 遗留风险：当前 playbook 的通用教程部分主要来自 Data Fabric 总览；Search 改造案例来自 Tech Design 和指南，未逐个复核四个 dataset 的当前线上配置、所有视图任务代码、DECC 工单状态和 sourceRegionInfos。后续做具体需求时必须回平台补证据。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| Fabric 教程与 Search 流量改造整合 | [fabric-data-fabric-traffic-remodel-import-2026-08-12.md](/raw/references/fabric-data-fabric-traffic-remodel-import-2026-08-12.md) | [Data Fabric 总览](https://bytedance.larkoffice.com/docx/C5GjdAjvwoL9WQxJz1HcNcuMn1d)<br>[Tech Design - 流量数据改造方案](https://bytedance.larkoffice.com/wiki/D5ygwlgWJihxUNkBQ7CcQTlZnzc)<br>[流量数据集纯广告指标添加指南](https://bytedance.larkoffice.com/wiki/C4s7wxXPVitdsmk7p87c8BPDnfb) | 支撑 Fabric 产品边界、教程型开发规则、Search 流量数据集改造历史案例、指标新增、验数 diff、DECC / cross-region caveat。 | 已读取；Tech Design 作为历史复盘案例证据，不作为通用主流程。 |
| Search Ads Traffic Metrics 现有 Fabric view | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](/raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md) | [dm_search_delivery_ads_metrics_utc0_di_view](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NtLv1kxdk?project=global_1156) | 支撑本 wiki 中已存在的 delivery ad-side Fabric 聚合视图和 Search Ads Traffic Metrics dataset 消费关系。 | 已有 table / dataset / pipeline 页面；本次未重跑平台核验。 |
