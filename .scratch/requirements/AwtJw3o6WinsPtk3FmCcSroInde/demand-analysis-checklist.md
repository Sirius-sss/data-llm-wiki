---
artifact_status: READY
artifact_type: demand_analysis_checklist
requirement_id: "AwtJw3o6WinsPtk3FmCcSroInde"
requirement_name: "Search Ads Traffic Metrics 新增 LBS 匹配类型维度"
requirement_type: "existing_lineage_iteration"
business_direction: "search"
g1_decision: "PASS"
---

# Demand Analysis Checklist

## 用户确认 Checklist

| 确认项 | 当前结论 | 需要用户确认 / 动作 |
|---|---|---|
| 需求名称 | `Search Ads Traffic Metrics 新增 LBS 匹配类型维度`；slug=`search-traffic-lbs` | 无需确认，除非想改 topic 名。 |
| 需求类型 | 存量链路迭代，带跨区同步 / DECC 影响；不是新建表或新建 dataset。 | 无需确认。 |
| 目标开发资产 | 已确认目标 dataset 是 `Search Ads Traffic Metrics`；主 source node 是 `ad_dwa.dwa_search_traffic_metrics_di_utc0`。用户确认只让主表进行开发，不覆盖 ecom / delivery 两个 source node。 | 已确认。 |
| 关键字段 | 新增维度 `search_local_service_location_match_type`，DataPi adlog 已登记，枚举 `0 / 5`。 | 无需确认，除非展示名、枚举或字段名要调整。 |
| 数据链路 | 消费链路已有 wiki 覆盖；用户确认上游承接为 DataPi。DataPi adlog id `38294`，owner `chengdachuan`，ticket `46865086` 已完成。 | 已确认；Hive 主表仍需新增字段。 |
| 数据来源 / 回溯冲突 | PRD 要求 2025-01-01 起回溯；用户确认回溯计划按照 PRD 写。DataPi 字段创建时间是 2026-08-06，Tech Design 保留 caveat。 | 已确认。 |
| 是否进入 Tech Design | 用户确认写入目标文档 `https://bytedance.larkoffice.com/wiki/PGHXw0sT4iRonHke17kcs17Hngl`。 | 已确认。 |

## 简要结论

- requirement_id: `AwtJw3o6WinsPtk3FmCcSroInde`
- requirement_name: `Search Ads Traffic Metrics 新增 LBS 匹配类型维度`
- requirement_type: `existing_lineage_iteration`，同时涉及 `sync_or_region_change`
- business_direction: `search`
- G1 decision: `PASS`

## 推荐方案草图

- 推荐开发载体：在 `ad_dwa.dwa_search_traffic_metrics_di_utc0` 主 traffic source node 增加 `search_local_service_location_match_type BIGINT`，再在 Aeolus dataset `1276137` 暴露为维度；用户确认首期不扩展 ecom / delivery source nodes。
- source of truth：DataPi adlog id `38294` / `log_extra.search_local_service_location_match_type`，枚举 `0 / 5 / NULL`；PRD 提供业务含义，DataPi 提供字段登记和类型。
- 主要验证方式：字段分布校验、核心指标按新增维度回卷校验、DWA 与 dataset 分区一致性、SG / US / EU schema 和同步验证、DataHub 看板验收。
- Backfill / rollout caveat：用户确认按 PRD 要求 `2025/01/01` 至今回溯；DataPi adlog 当前登记时间为 `2026-08-06`，Tech Design 中保留历史可用性 caveat。
- Tech Design 模板：`simple`（默认模板，不需要用户确认）

## 详细分析

### 目标开发资产

| 资产 | 类型 | 新增 / 存量 | wiki / 平台路径 | 证据 | 状态 |
|---|---|---|---|---|---|
| `Search Ads Traffic Metrics` | Aeolus dataset / DataHub traffic board 数据集 | 存量修改 | `wiki/search/datasets/search-ads-traffic-metrics.md`；Aeolus appId `801258` / datasetId `1276137` | PRD 交付资产；Aeolus model 当前 source nodes 包含主 traffic、ecom、delivery 三个节点。 | `known` |
| `ad_dwa.dwa_search_traffic_metrics_di_utc0` | Hive DWA / 主 traffic source node | 存量改造候选 | `wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md` | Dataset wiki 和 Aeolus nodeConf 均显示该表是主 source node；Hive detail 当前未命中目标字段。 | `known` |
| `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` | Hive DWA / ecom source node | 首期不改造 | `wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md` | 用户确认只让主表进行开发；Aeolus model 中虽存在该 source node，但不纳入首期。 | `not_applicable` |
| `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view` | Hive DM/Fabric view / delivery source node | 首期不改造 | `wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md` | 用户确认只让主表进行开发；Aeolus model 中虽存在该 source node，但不纳入首期。 | `not_applicable` |
| DataPi adlog `38294` | 上游承接 / source of truth | 已登记 | DataPi adlog | PRD 写 Data Source=`ad_log`，用户确认上承接就是 DataPi；DataPi detail 显示 owner `chengdachuan`、ticket `46865086` 已完成、`isHiveField=否`。 | `known` |

### 指标、维度以及正确路径

| 名称 | 类型 | 正确路径 | 口径 / 枚举 / 字段来源 | 证据 | 状态 |
|---|---|---|---|---|---|
| `search_local_service_location_match_type` | 新增维度 | DataPi adlog field id `38294` -> adlog / core ETL -> DWD/DWI/DWA 候选透传 -> Aeolus dataset `1276137` 维度 -> DataHub traffic 看板 | 广告 L2 位置与用户位置信息是否匹配；`0=匹配/未过滤`，`5=不匹配`；类型 `int64` / Hive 建议 `BIGINT`。 | PRD revision 137；DataPi adlog search 命中 id `38294`；Hive/Aeolus 当前未暴露。 | `inferred_with_source` |
| Metrics | 指标 | 不新增 | PRD Metrics=`无`。 | PRD revision 137。 | `known` |

### 涉及的数据链路

| 链路 | wiki 是否覆盖 | 相关页面 | 缺失证据 | 是否建议先 ingest |
|---|---|---|---|---|
| adlog -> search traffic DWA -> Search Ads Traffic Metrics -> DataHub traffic | 已覆盖主要消费链路，但未覆盖本新字段 | `wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md`、dataset / table 页面 | 目标字段从 DataPi/adlog 到哪个 core ETL / DWD / DWI 任务落地；真实 owner / field link。 | 暂不 ingest；当前请求没有 `ingest` 指令。 |
| DWA SG / US / EU 同步链路 | 已覆盖表级同步 caveat | `wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md` | 新字段 schema / DECC 工单、US/EU 回填顺序和同步验证结果。 | 不在本次 workflow 内写 wiki。 |
| ecom / delivery source nodes -> Search Ads Traffic Metrics | dataset wiki 已覆盖 source node；首期不纳入开发 | `wiki/search/datasets/search-ads-traffic-metrics.md` | 用户确认只让主表进行开发。 | 不 ingest。 |

### 数据来源

| 来源 | 类型 | 支撑结论 | 冲突 / caveat |
|---|---|---|---|
| PRD wiki `AwtJw3o6WinsPtk3FmCcSroInde` / doc `XD7ldWMGBomtsgxFTYKmhARhyQc` | 需求来源 | 需求名称、业务方、P0、交付资产、DC、回溯范围、维度和无指标。 | PRD 回溯起点与 DataPi 字段创建时间存在潜在冲突。 |
| `raw/prds/lbs-XD7ldWMGBomtsgxFTYKmhARhyQc.md` | 本地 raw PRD | 与当前线上 revision 137 一致。 | 如线上 PRD 后续变化，需要重新 import raw。 |
| `raw/references/开发文档-search-traffic-lbs-codex.md` | 旧本地 Tech Design / 历史参考 | 提供旧版调研、线上 Tech Design 链接、DDL 草案、旧口径。 | 其中 DataPi/adlog 未登记结论已过期。 |
| DataPi adlog | 平台元数据 | 当前已登记 adlog field id `38294`，dataType=`int64`，枚举备注 0/5。 | DataPi dimension 搜索仍未命中。 |
| Aeolus dataset model | 平台元数据 | Dataset 当前 3 个 source nodes；目标字段未出现在 nodeConf fields。 | wiki 字段统计旧于当前平台值，Tech Design 应以平台当前值为准。 |
| Hive detail | 平台元数据 | 候选 DWA / DWD / DWI / adlog view 当前均未命中目标字段名。 | 只能证明当前 schema 未暴露字段，不能证明 raw log 历史不存在。 |

### 业务方向

- business：`search`
- 已读页面：`wiki/search/datasets/search-ads-traffic-metrics.md`、`wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md`、`wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md`、`wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md`
- 缺失页面：暂无需本次创建；若字段成为稳定复用维度，可后续单独 `ingest` 新增 dimension 并更新 pipeline/table/dataset。
- 不应纳入范围：当前请求没有 `ingest`，不修改 `wiki/` 或 `WIKI-LOG.md`；不新建 dataset。

## 过程确认项

| 确认域 | 当前结论 | 证据 | 状态 | 是否需要用户确认 |
|---|---|---|---|---|
| action_mode | 用户确认写入 `https://bytedance.larkoffice.com/wiki/PGHXw0sT4iRonHke17kcs17Hngl`。 | `g2-tech-design` Mandatory First Branch；当前消息已明确“写在这个文档”。 | `known` | 否 |
| requirement_type | 存量链路迭代，带跨区同步影响；非新增表 / dataset。 | PRD + dataset/wiki/platform evidence。 | `known` | 否 |
| target_development_assets | 目标 dataset 和主 DWA 已知；用户确认只开发主表，不纳入 ecom / delivery。 | Aeolus model 3 source nodes + 用户确认。 | `known` | 否 |
| metrics_dimensions_and_paths | 只新增 `search_local_service_location_match_type` 维度。 | PRD + DataPi + Hive + Aeolus evidence。 | `inferred_with_source` | 否，除非改字段名 / 枚举 / 展示名 |
| involved_data_lineage | 消费链路已知；用户确认上游承接为 DataPi。 | DataPi adlog id `38294`，owner `chengdachuan`，ticket `46865086` 已完成。 | `known` | 否 |
| data_sources | PRD 和 DataPi 支持字段存在；用户确认回溯按 PRD 写。 | PRD backfill=`2025/01/01` 至今；DataPi 创建时间=`2026-08-06`。 | `known` | 否 |
| business_direction | `search`。 | PRD 业务方 Global Monetization - Search Ads；现有 `wiki/search` 覆盖相关资产。 | `known` | 否 |

## Grilling 合同清单

| Slot | 问题 | 推荐答案 | 为什么阻塞 | 状态 |
|---|---|---|---|---|
| `action_mode` | 这次继续 G2 时，你要我生成/更新正式 Tech Design，还是只输出开发建议？ | 用户确认写入目标 Lark 文档 `PGHXw0sT4iRonHke17kcs17Hngl`。 | G2 第一 P0 分支已闭合。 | `known` |
| `target_development_assets.downstream_exposure` | 新维度是否只要求主 traffic 指标可切，还是 ecom / delivery source node 的指标也必须按该维度可切？ | 用户确认只让主表进行开发，即首期只支持主 `ad_dwa.dwa_search_traffic_metrics_di_utc0` 的 traffic 指标。 | 开发范围已闭合。 | `known` |
| `data_sources.backfill` | PRD 要求从 2025-01-01 回溯，但 DataPi 显示字段 2026-08-06 才登记；历史分区如何处理？ | 用户确认回溯计划按照 PRD 写，即 `2025-01-01` 至上线日 / 当前。 | Backfill 范围已闭合；Tech Design 保留 DataPi 登记时间 caveat。 | `known` |
| `involved_data_lineage.source_set` | 请确认 `log_extra.search_local_service_location_match_type` 应由哪个 upstream owner / core ETL / adlog view / DWI 任务承接并透传。 | 用户确认上游承接是 DataPi；DataPi adlog id `38294`，owner `chengdachuan`，ticket `46865086` 已完成。 | 上游承接已闭合；Hive 主表仍需新增字段。 | `known` |

## Open Questions

| 问题 | 为什么阻塞 | 推荐答案 | 等待谁确认 |
|---|---|---|---|
| 是否允许后续更新已有线上 Tech Design `https://bytedance.larkoffice.com/wiki/EglywOIF4iCdSbk6S8tcjY9Bnkf`？ | 项目约束默认不做线上写操作。 | 先做本地 Tech Design；线上写入等本地版确认后再授权。 | 用户 |
| 是否要后续单独 `ingest` 更新 wiki/search 页面？ | 当前请求不含 `ingest`，按 AGENTS 不能改 `wiki/` / `WIKI-LOG.md`。 | 本次不 ingest；字段上线或方案确认后再发 `ingest` 指令。 | 用户 |

## Evidence

- Lark PRD read-only fetch：`document_id=XD7ldWMGBomtsgxFTYKmhARhyQc`，`revision_id=137`。
- 本地 PRD raw：`raw/prds/lbs-XD7ldWMGBomtsgxFTYKmhARhyQc.md`。
- 本地旧 Tech Design 参考：`raw/references/开发文档-search-traffic-lbs-codex.md`；其中 DataPi/adlog 未登记结论已被本次新证据更新。
- DataPi adlog：命中 id `38294` / status `已登记` / dataType `int64`。
- DataPi dimension：返回 0 条。
- Aeolus dataset：datasetId `1276137`，目标字段未命中，当前 model 有 3 个 source nodes。
- Hive detail field checks：候选 DWA / DWD / DWI / adlog view 字段名筛选均无目标字段命中。

## G1 Decision

`PASS`

原因：G1 已完成需求分类、资产识别、字段口径和主要链路定位；用户已确认输出到目标 Lark 文档、只开发主 traffic 表、按 PRD 回溯、上游承接为 DataPi，可进入 G2 Tech Design。
