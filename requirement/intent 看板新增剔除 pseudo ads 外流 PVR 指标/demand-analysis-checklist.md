---
artifact_status: READY
development_type: "存量"
business_direction: "search"
pending_confirmations: 1
---

# intent 看板新增剔除 pseudo ads 外流 PVR 指标 G1 需求确认 Checklist

基于 PRD、嵌入交付表、`Search Intent Analysis` Aeolus 字段只读结果、Coral 表 DDL、本地 wiki 和 search playbooks 做的预评估。本文件只用于用户确认；尚未执行字段写入、发布、回溯或线上文档更新。

## 一、目标开发资产

| 目标开发资产 | 资产类型 | 新增 / 存量 | 本次处理 |
|---|---|---|---|
| `Search Intent Analysis` / `Search Intent Dataset New SG` | 风神数据集 | 存量 | 在既有数据集新增 2 个 PVR 指标；数据集 ID `1284482`，SLA 为 T-2，模型已消费 `ad_dm.dm_search_traffic_intent_metrics_di_utc0`。见 [dataset wiki](/wiki/search/datasets/search-intent-dataset-new-sg.md) 和 [traffic-dataset-fabric-model](/wiki/search/playbooks/traffic-dataset-fabric-model.md)。 |
| Intent 看板 | 看板 | 存量 | 使用或展示新增指标；PRD 未要求新增维度，沿用数据集现有维度。 |
| `ad_dm.dm_search_traffic_intent_metrics_di_utc0` | Hive 表 | 存量 | 优先复用已有字段；若确认 PRD 分子字段在表 / dataset 中缺失，则需要在存量链路补字段或补可引用表达式。见 [table wiki](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md)。 |

## 二、指标 / 维度与口径

| 名称 | 类型 | 口径 | 公式 |
|---|---|---|---|
| `PVR (Excluding Pseudo Ads) Outer Flow` | 指标 | 外流广告有效展示 PV 覆盖率，剔除 pseudo ads，分母沿用 `Search PV`。 | `sum([outer_ad_show_valid_pv_without_pseudo_ads]) / sum([Search PV])` |
| `Top4 Position PVR (Excluding Pseudo Ads) Outer Flow` | 指标 | 外流 Top4 位广告有效展示 PV 覆盖率，剔除 pseudo ads，分母沿用 `Search PV`。 | `sum([g_pos_0_3_outer_ad_show_valid_pv_without_pseudo_ads]) / sum([Search PV])` |

## 三、涉及的数据链路

```mermaid
flowchart LR
    A["ad_dm.dm_search_traffic_intent_metrics_di_utc0(SLA未知)"] --> B["Search Intent Analysis(T-2)"] --> C["Intent 看板(SLA未知)"]
```

| Step | 链路动作 | 载体 / 资产 |
|---|---|---|
| Step 1 | 核实或补齐 PRD 分子字段，重点是普通 outer 剔 pseudo 和 Top4 outer 剔 pseudo 两个 numerator。 | 表：`ad_dm.dm_search_traffic_intent_metrics_di_utc0` |
| Step 2 | 在存量 dataset 新增 2 个混合派生 PVR 指标；PVR 属于分子广告 PV + 分母 Search PV 的 dataset 层表达式，需要按 join 粒度验数。见 [fabric](/wiki/search/playbooks/fabric.md)。 | 数据集：`Search Intent Analysis` |
| Step 3 | 将新增指标暴露到 Intent 看板 / 周报取数路径，覆盖 PRD 填写的 `SG / US-TTP / EU-TTP`，并按 2025-01-01 至今回溯要求核实例。 | 看板：Intent 看板 |

## 四、数据来源

| 名称 | 类型 | 数据来源 | 来源说明 |
|---|---|---|---|
| `PVR (Excluding Pseudo Ads) Outer Flow` | 指标 | 待用户确认 | PRD 指向 `ad_dm.dm_search_traffic_intent_metrics_di_utc0` 的 `outer_ad_show_valid_pv_without_pseudo_ads`，但 Aeolus 字段和 Coral DDL 未命中该精确字段；表内可见 `ad_show_pv_without_pseudo_ads`、`outer_show_valid_pv`、首位 outer 剔 pseudo 字段等相邻口径。 |
| `Top4 Position PVR (Excluding Pseudo Ads) Outer Flow` | 指标 | 待用户确认 | PRD 写 `g_pos_0_3_outer_ad_show_valid_pv_without_pseudo_ads`；Aeolus 字段和 Coral DDL 未命中该精确字段，也未命中规范名 `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads`；现有字段有 `g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads` 和 `g_pos_0_to_3_outer_ad_show_valid_pv`。 |

## 五、风险与确认项

> **待确认 1：PRD 的 outer 剔 pseudo numerator 是否需要先补字段 / 派生后再加 dataset 指标**  
> 当前判断：`Search Intent Analysis` 已有 `First Position PVR (Excluding Pseudo Ads) Outer Flow`，其分子是 `g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads`；但普通 outer 剔 pseudo 分子和 Top4 outer 剔 pseudo 分子在 Aeolus 字段与 Coral DDL 中没有精确命中。  
> 建议口径：确认后按 PRD 语义补齐或暴露 `outer_ad_show_valid_pv_without_pseudo_ads` 与规范字段名 `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads`，再在 dataset 新增两个指标；不要用非 outer 字段、shop-only 字段或 Top6 字段替代。  
> 需要你回答：是否确认走“先补 / 暴露这两个 outer 剔 pseudo 分子字段，再新增 dataset 指标”的路线；如果已有正确字段名，请直接给出字段名或来源链接。

## 六、执行前置条件

只有在你明确回复确认后，才进入下一步：G2 Tech Design。

- 必须确认：待确认 1 中两个 numerator 的真实字段路径或补字段路线。
- 不允许默认决定：把 `g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads` 当作 outer 口径、把 shop-only / Top6 字段当作全广告 Top4 口径、或跳过回溯与跨机房核验。
- 下一步动作：确认 G1 后，进入 G2，输出 Tech Design 并明确 dataset 字段新增、必要的表 / Fabric model 补字段、验数与 2025-01-01 至今回溯审计路径。
