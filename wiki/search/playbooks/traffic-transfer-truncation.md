---
business: "search"
type: playbook
title: "traffic-transfer-truncation"
created: "2026-08-13"
updated: "2026-08-13"
description: "沉淀 Search 流量侧因机房同步、跨机房 Join、DTS / Abase 传输和数据集生产阈值导致的截断排障、开发和审查规则。"
owner: "Search Ads DE"
status: "partial"
tags:
  - playbook
  - traffic
  - truncation
  - adlog
  - dataset
---

# Playbook: `traffic-transfer-truncation`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| 流量数据集截断信息 | [Lark wiki](https://bytedance.larkoffice.com/wiki/ChCrwDtvAiTFMnkvYgDcchmvnre?renamingWikiNode=false) | 核对 US 侧 Search PV 在各流量数据集与 Ground Truth 之间的截断差异。 | 已读取；US 机房截断对比核心来源。 |
| TTSA Data User Guide | [Lark wiki](https://bytedance.larkoffice.com/wiki/MxWXwdnQziqRcwkbPVmcu0rCnzD) | 选择 Search Core Metrics、Search Ads Traffic Metrics、Search Intent Lite / New 等数据集时判断截断风险。 | 已读取；4 大流量数据集截断规则核心来源。 |
| TTP1 -> TTP2 abase 同步问题 | [Lark wiki](https://bytedance.larkoffice.com/wiki/BSZKwzbkUizeXdkiDNTc2mE1nFd) | 排查 TTP1 / TTP2 跨机房 Send 与 client 事件不一致、Abase / DTS 同步积压。 | 已读取；传输型截断核心案例。 |
| TTP 与 maliva 同步切断 Tech Design | [Lark wiki](https://bytedance.larkoffice.com/wiki/wikcnWRYWmqFVKtEERzryQowiKf) | 排查 TTP 与 maliva 同步切断后，点击 / 转化跨机房归因样本损失。 | 已读取；历史切断设计核心来源。 |
| Global Join 导致 Search 开环高估复盘 | [Lark wiki](https://bytedance.larkoffice.com/wiki/L2Xowy91biwK9KkFpvQcgwKFnmd) | 排查 Adlog mirror 切 Global Join 后，Search 分流服务未消费全机房事件的问题。 | 已读取；Global Join / ingestion_dc 适配核心案例。 |

## 核心概念

Search 流量侧的“截断”有两类，排查时要先分清：

- **传输 / 同步型截断**：事件因为机房同步、mirror、DTS、Abase、Global Join、`ingestion_dc` 分流等链路问题，没有到达下游消费机房，或没有被正确拼接。典型表现是 show / click / convert 拼接率下降、模型样本少、流量断流、收入或 model diff 异常。
- **数据集生产型截断**：数据集为了控制数据量、隐私阈值、UV 阈值或维度叉乘规模，对 PV / UV / Query / Intent 维度做截断。典型表现是不同数据集同一 Search PV / PVR / ASN 对不齐，尤其 US、垂搜、Query、Intent New 更明显。

判断原则：如果拼接率、DTS / Abase 积压、Joiner 输入输出异常，优先按传输型截断排查；如果底层链路正常但 dataset 间 PV 差异稳定，优先按数据集生产型截断排查。

## 4 大流量数据集截断信息

| 数据集 | 消耗口径 | PV 截断 | 时效性 | 推荐使用场景 | Caveat |
|---|---|---|---|---|---|
| Search Core Metrics(by country) | 实扣 / revenue | 小 | T+1 | 观测大盘 PV / PVR / Revenue / CPM1。 | PVR、ASN 大盘分析推荐；用户指标存在实际 UV 阈值截断。 |
| Search Ads Traffic Metrics | 应扣 / cost | 小，略小于 Core Metrics by country | T+1 | 分析内外流、Adload、Adgap、inner / outer PVR。 | 内外流字段必选；不建议用于 revenue 大盘。 |
| Search Intent Dataset Lite | 实扣 / revenue | 中 | T+1 | 区分搜索意图 / 电商意图，并希望比 Intent New 更可信地看垂搜。 | 维度少于 Intent New，但垂搜截断更少。 |
| Search Intent Dataset New | 实扣 / revenue | 大；综搜约 `5%~10%`，垂搜约 `20%~25%` | T+2 | 高商流量、电商商品类目、多维度叉乘分析。 | 垂搜 PVR / ASN 等指标不置信，建议只看趋势，不做垂搜绝对值判断。 |

共同规则：Realizable PV 多为实际 UV 截断，Core / Traffic 截断小，Lite 适中，Intent New 大；Ad Show PV 多为广告预估 UV 截断，截断规则按商业化统一口径；Query 类数据集在 TTP / EU 机房有 UV 1000 截断，Daily 比 Weekly 截断更多，Weekly 能看到更多 query。

### US 机房 Search PV 截断对比

`流量数据集截断信息` 使用 2026-06-05 数据，对比 Search PV（外流 PV），Ground Truth 来自 Shuttle 数据。

| 数据源 | General Search PV | Vertical Search PV | 文档记录 diff / 备注 |
|---|---:|---:|---|
| Ground Truth（Shuttle） | 612,255,002 | 5,899,566 | 基准。 |
| Search Ads Traffic Metrics | 612,693,557 | 5,818,371 | 垂搜 `1.3% diff`；综搜 `-0.001% diff`。 |
| Search Ecom Intent Traffic Dataset(Global,UTC0) | 610,786,274 | 5,810,609 | 垂搜 `1.5% diff`；综搜 `0.2% diff`。 |
| Search Intent Dataset New SG | 594,543,214 | 4,484,466 | 垂搜 `24% diff`；综搜 `2.8% diff`。 |
| TTSA Vertical Traffic Dataset(Global,UTC0) | 581,104,995 | 3,825,260 | 垂搜 `35% diff`；综搜 `5.1% diff`。 |

解读：Search Ads Traffic Metrics 和 Ecom Intent 在该对比中截断较小，适合做外流 PV / PVR 绝对值分析；Search Intent Dataset New 和 Vertical Traffic 在 US 垂搜上截断显著，适合多维分析或趋势观察，不适合直接作为垂搜绝对值 Ground Truth。

## 排障手册

- 适用问题：Search PV / PVR / ASN / Adload 在不同数据集不一致；show / click / convert 拼接率下降；Search / Mall 模型断流；Global Join 或跨机房同步后 model diff 异常。
- 定位路径：先判断传输型还是数据集生产型；传输型查 Adlog / Abase / DTS / RMQ / Joiner / `ingestion_dc`，生产型查数据集说明、Ground Truth 对比、UV 阈值和维度叉乘范围。
- 判断标准：按机房拆 VA / SG / TTP1 / TTP2 / maliva，确认 Send、client、click、convert 是否在同一机房；按 RIT、Search Channel、inner / outer、general / vertical 拆分，避免大盘 SLA 掩盖垂类异常。
- 修复 / 升级：传输型问题升级给 Adlog / DTS / Abase / Joiner owner；数据集截断问题优先选择截断小的数据集补指标，或评估 Cube / 新链路，而不是在截断大的 Intent New 里做绝对值判断。

### 传输 / 同步型排查

- TTP1 -> TTP2 Abase / DTS：查看同步延迟、DTS 通道积压、Abase 集群 SLA、RMQ 集群水位、RIT 白名单是否覆盖当前业务。
- TTP -> maliva：查看点击事件所在机房与转化事件所在机房是否不一致，确认 TTP gateway / TCC 的 `send_in_ttp` 或等价路由逻辑是否按预期生效。
- Global Join：确认是否从 mirror 切到 Global Join，Search 分流服务是否消费全机房事件，并按 `ingestion_dc` / Send 机房重新分流。

### 数据集生产型排查

- 大盘 PV / PVR / Revenue / CPM1：优先 Search Core Metrics。
- 内外流、Adload、Adgap、inner / outer PVR：优先 Search Ads Traffic Metrics。
- 电商意图 / 垂搜绝对值：优先 Ecom Intent 或 Intent Lite；谨慎使用 Intent New。
- 高商、Query Label、商品类目、多维叉乘：可以使用 Intent New，但要标注垂搜截断大，结论偏趋势而非绝对值。

## 开发套路

- 新增 traffic 指标前，先确认指标是否要求绝对值可信。需要绝对值时优先落在 Search Ads Traffic Metrics / Ecom Intent 等截断较小链路；只看趋势时可考虑 Intent New。
- 涉及生服 / 电意 / query label / vertical intent 时，不只看维度是否存在，还要看该数据集在 US、垂搜、Query 下的截断比例。
- 涉及跨机房 Join / Global Join / mirror 改造时，必须同步改造下游分流服务：下游不能继续只读单机房事件，需要消费全机房事件并按 Send 机房重分流。
- 涉及 TTP / maliva 同步切断时，要明确点击和转化事件的机房归属，评估 30 天模型样本窗口。
- Fabric 适合解决纯广告指标从广告底表出、减少打平开发；不能解决 PV / UV 截断和多数据集对齐问题。解决截断需要考虑 Cube 或固定维度叉乘的新链路。

## 审查清单

- [ ] 已区分传输 / 同步型截断与数据集生产型截断。
- [ ] 已按机房拆分检查 Send / client / click / convert 事件所在机房。
- [ ] 已按 RIT、Search Channel、inner / outer、general / vertical 拆分看拼接率或 PV 差异。
- [ ] 已检查 Abase / DTS / RMQ / Joiner / Adlog 的同步延迟和积压。
- [ ] Global Join 后，下游分流服务已读取全机房事件，并按 `ingestion_dc` / Send 机房分流。
- [ ] 已确认当前数据集适合做绝对值判断，而不是只适合看趋势。
- [ ] 使用 Search Intent Dataset New 分析垂搜时，已标注垂搜截断大、PVR / ASN 不置信。
- [ ] 新增生服 / 电意等指标时，已评估落在 Traffic、Ecom Intent、Intent New、Cube 或新链路的截断差异。
- [ ] 已把大盘 SLA 与业务 RIT 级 SLA / SLO 分开看。
- [ ] 若修改 `wiki/`，已同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：为什么大盘 Adlog 拼接失败率没破线，Search / Mall 仍然受影响？
  A：大盘 SLA 会稀释跨机房流量和特定 RIT 风险。TTP 事故中，大盘失败率未必超过 10%，但 Search / Mall 因 Send 与 client 事件机房不一致，特定 RIT 拼接失败率可以显著升高。

- Q：为什么 Search Intent Dataset New 不适合看垂搜 PVR 绝对值？
  A：Intent New 截断大，综搜约 `5%~10%`，垂搜约 `20%~25%`；US 机房对比中垂搜 diff 约 `24%`。因此它更适合看趋势或多维叉乘探索，不适合做垂搜 PVR / ASN 绝对值 Ground Truth。

- Q：Search Ads Traffic Metrics 和 Search Core Metrics 怎么选？
  A：大盘 PV / PVR / Revenue / CPM1 优先 Search Core Metrics；内外流、Adload、Adgap、inner / outer PVR 优先 Search Ads Traffic Metrics。Traffic Metrics 是 cost 口径，不建议回答 revenue 大盘。

- Q：Fabric 能解决截断吗？
  A：不能完全解决。Fabric 能减少纯广告指标打平和透传成本，但不能解决截断 + 指标对不齐；解决截断需要考虑 Cube 或固定维度叉乘链路。

- Q：Global Join 改造为什么会造成 Search 开环高估？
  A：Adlog 把事件存到 client 机房后，Search 原有分流服务仍读单机房事件，和 predict feature 所在机房不一致，导致 click / convert 拼接率下降、负例少、开环高估。预期方案是下游消费全机房事件并按 Send 机房重分流。

## 历史复盘

### TTP1 -> TTP2 Abase 同步积压

- 历史案例：Search / Mall 的 Send 事件和客户端 show / click 事件所在机房不一致，TTP1 -> TTP2 Abase 同步在高峰期出现小时级积压或被关停。
- 根因：TTP2 Abase 资源不足，TTP1 -> TTP2 同步写入压力和延迟过大；Search / Mall 存在大量跨机房 Send 与 client 事件场景。
- 修正动作：停止全量同步，按 RIT / key 过滤同步；迁移 DTS 通道到独立 / 新 MQ 集群；中长期推进 `ingestion_dc` 和 Abase2。
- 遗留风险：只看大盘 SLA 会漏掉业务级截断；新增 RIT / 业务需要维护白名单和分业务监控。

### TTP -> maliva 同步切断

- 历史案例：断网 / 合规切断后，美国用户事件不能从 TTP 同步到 maliva；点击在 maliva、转化在 TTP 的长尾归因样本会缺失。
- 根因：点击和转化事件跨机房，切断 mirror 后归因事件无法在点击所在机房补齐。
- 修正动作：切断前按 10% / 30% / 60% / 100% 逐步放量，并通过 TCC 控制归因事件是否只发 TTP。
- 遗留风险：统计可通过多机房求和补全，但模型训练 30 天窗口内样本有损失，需要监控 drop 和 unmatched DC。

### Global Join 导致 Search 开环高估

- 历史案例：Adlog mirror 切 Global Join 后，Search 分流服务仍读取单机房事件，未消费全机房事件并按 Send 机房重分流。
- 根因：Adlog 链路改造改变了全量事件存储机房，但 Search 下游分流和 predict feature 机房假设没有同步改造。
- 修正动作：尝试 scale 容灾、修改分流规则增加 `ingestion_dc` 过滤，未完全生效后回滚，拼接率恢复。
- 遗留风险：跨平台改造周知范围不足，拼接率报警和 Global Join 变更未被及时关联。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [流量数据集截断信息](https://bytedance.larkoffice.com/wiki/ChCrwDtvAiTFMnkvYgDcchmvnre?renamingWikiNode=false) | 支撑 US 侧 Search PV 截断对比、截断方案调研、Cube / Fabric 对比。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [TTSA Data User Guide](https://bytedance.larkoffice.com/wiki/MxWXwdnQziqRcwkbPVmcu0rCnzD) | 支撑 4 大流量数据集截断规则、使用场景、Core / Traffic / Intent Lite / Intent New 差异。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [TTP1 -> TTP2 abase 同步问题](https://bytedance.larkoffice.com/wiki/BSZKwzbkUizeXdkiDNTc2mE1nFd) | 支撑 TTP1 -> TTP2 Abase / DTS 同步问题与短中长期修复方案。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [USTTP 拼接失败率高事故复盘](https://bytedance.larkoffice.com/wiki/PcrNwW5ARiyN5gkqGNacAAlgn3e) | 支撑 Search / Mall 因 Abase 同步积压导致拼接失败和收入损失的事故复盘。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [TTP 与 maliva 同步切断 Tech Design](https://bytedance.larkoffice.com/wiki/wikcnWRYWmqFVKtEERzryQowiKf) | 支撑 TTP 与 maliva 同步切断、归因样本和 30 天模型窗口影响。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [Global Join 导致 Search 开环高估复盘](https://bytedance.larkoffice.com/wiki/L2Xowy91biwK9KkFpvQcgwKFnmd) | 支撑 Global Join 改造导致 Search 分流未适配、拼接率下降和开环高估。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [Adlog TTP search join rate](https://bytedance.larkoffice.com/wiki/FULhwSzGUiJUTHkjs2tcFDAlnOc) | 支撑 TTP search join rate 监控、Abase 失败率、TTP1 -> TTP2 同步积压。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [黑五 / Adlog 问题汇总页](https://bytedance.larkoffice.com/wiki/Yb8bw84sAiJZIzkCnm0cwI7ln4d) | 支撑黑五期间 Adlog / VA / TTP2 拼接失败和 convert 消费积压案例。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [TTSA Data User Guide 2.0](https://bytedance.larkoffice.com/wiki/ZBp9wX1mZiXsBAktQChcDtRtngc) | 支撑 Query / Intent / Traffic 截断说明。 | 已读取。 |
| 流量数据传输截断综合 import | [playbook-traffic-transfer-truncation-2026-08-13.md](/raw/references/playbook-traffic-transfer-truncation-2026-08-13.md) | [容灾 / 多活讨论页](https://bytedance.larkoffice.com/wiki/XOsLwgPVWixUHUkvOpfcnCW0njd) | 仅支撑存在拼接容灾 / 训练容灾讨论大纲。 | keyword 导出失败，未纳入正文结论。 |
