---
artifact_status: READY
development_type: "存量"
business_direction: "search"
pending_confirmations: 0
---

# adgap / PV MinGap 新增独立意图维度 G1 需求确认 Checklist

基于线上 PRD、现有 wiki/search 页面、Aeolus 两个目标数据集的只读信息，以及用户确认的 `app = gaming` 口径做的预评估。本文件只用于用户确认；尚未执行字段写入、发布、回溯或线上文档更新。

## 一、目标开发资产

| 目标开发资产 | 资产类型 | 新增 / 存量 | 本次处理 |
|---|---|---|---|
| `ad_dwa.dwa_search_traffic_adgap_di_utc0` | 表 | 存量 | 保留电商、生服维度，新增 travel、auto、gaming、ent 四个独立意图标记。 |
| `TTSA Adgap&Start Position` | 数据集 | 存量 | 透传并暴露六个独立意图筛选维度，不新增统一 `search_intent`。 |
| `PV MinGap daily distribution` | 数据集 | 存量 | 在现有 Shuttle SQL 中产出并暴露六个独立意图筛选维度。 |
| `Adload & Adgap Analysis（adgap 离线看板）` | 看板 | 存量 | 使用六个独立筛选器，保留多意图同时命中的筛选能力。 |

## 二、指标 / 维度与口径

| 名称 | 类型 | 口径 | 公式 |
|---|---|---|---|
| `is_ecom_intent` | 维度 | 是否命中电商意图；保留现有布尔维度。 | `IF(ecom_intent_cate IS NOT NULL, 1, 0)` |
| `is_local_service_poi_strong_intent` | 维度 | 是否命中生服 POI 强意图；保留现有布尔维度。 | 来源字段为 `1` 时取 `1`，否则取 `0` |
| `is_travel_intent` | 维度 | 是否命中旅游强意图，并满足酒店、景点或交通标签范围。 | `travel_intent IN ('强','Strong') AND travel_tag IN ('酒店','景点','交通')` |
| `is_auto_intent` | 维度 | 是否命中汽车强意图，并满足车型车系词标签。 | `auto_intent IN ('强','Strong') AND auto_tag = '车型车系词'` |
| `is_gaming_intent` | 维度 | 是否命中 app / gaming 强意图；用户已确认 PRD 中 app 与 gaming 指同一业务范围。 | `gaming_intent IN ('强','Strong')` |
| `is_ent_intent` | 维度 | 是否命中娱乐强意图。 | `ent_intent IN ('强','Strong')` |
| `search_pv` | 指标 | 保持现有 Search PV 口径；按任一意图维度筛选后可聚合，跨意图求和不作为去重总量。 | `sum(search_pv)` |
| `detection_uv` | 指标 | 保持现有 UV 口径；不因意图字段展开产生重复行。 | `sum(detection_uv)` |

## 三、涉及的数据链路

```mermaid
flowchart LR
    A["ad_dwa.dwa_search_traffic_adgap_di_utc0(SLA未知)"] --> B["TTSA Adgap&Start Position(T-2)"]
    C["PV MinGap daily distribution(SLA未知)"]
```

| Step | 链路动作 | 载体 / 资产 |
|---|---|---|
| Step 1 | 在现有 adgap 汇总链路中保留 `is_ecom_intent`、`is_local_service_poi_strong_intent`，并把 travel、auto、gaming、ent 分别归并成单值 0/1 标记后参与聚合；不构造意图数组，不使用 `ARRAY JOIN` 展开搜索记录。 | 表：`ad_dwa.dwa_search_traffic_adgap_di_utc0` |
| Step 2 | 在现有数据集中分别暴露六个意图维度，使 `search_pv`、`detection_uv`、`show_count`、`dollar_cost` 沿原有行粒度回卷，并允许多个意图条件组合筛选。 | 数据集：`TTSA Adgap&Start Position` |
| Step 3 | 在现有 Shuttle SQL 中先按 query / search_id 将 travel、auto、gaming、ent 各自聚合成单值标记，再与现有电商、生服标记一起进入最终分组，避免一个 search_id 因同时命中多个意图被复制成多行。 | 数据集：`PV MinGap daily distribution` |
| Step 4 | 保留电商、生服筛选器并新增 travel、auto、gaming、ent 独立筛选器；不使用单一 `search_intent` 枚举筛选器替换它们。 | 看板：`Adload & Adgap Analysis（adgap 离线看板）` |

## 四、数据来源

| 名称 | 类型 | 数据来源 | 来源说明 |
|---|---|---|---|
| `is_ecom_intent` | 维度 | `ad_dim.dim_search_session_info_di_utc0.ecom_intent_cate` | 沿用现有电商意图来源，将非空电商意图类别归为 `1`。 |
| `is_local_service_poi_strong_intent` | 维度 | `ad_dim.dim_search_session_info_di_utc0.is_local_service_poi_strong_intent` | 沿用现有生服强意图字段。 |
| `is_travel_intent` | 维度 | `ad_dwa.dwa_search_traffic_query_info_di_utc0.travel_intent / travel_tag` | 先按规范化 query 聚合成单值标记，再进入两个目标消费链路。 |
| `is_auto_intent` | 维度 | `ad_dwa.dwa_search_traffic_query_info_di_utc0.auto_intent / auto_tag` | 先按规范化 query 聚合成单值标记，再进入两个目标消费链路。 |
| `is_gaming_intent` | 维度 | `ad_dwa.dwa_search_traffic_query_info_di_utc0.gaming_intent` | 先按规范化 query 聚合成单值标记；用户已确认该字段对应 PRD 标题中的 app 意图。 |
| `is_ent_intent` | 维度 | `ad_dwa.dwa_search_traffic_query_info_di_utc0.ent_intent` | 先按规范化 query 聚合成单值标记，再进入两个目标消费链路。 |
| `search_pv` | 指标 | adgap 表现有 `search_pv`；PV MinGap Shuttle SQL 的 `count(search_id)` | 两条链路保持各自现有口径，只新增独立筛选维度。 |
| `detection_uv` | 指标 | adgap 表现有 `detection_uv`；PV MinGap Shuttle SQL 的 `count(distinct user_id)` | 两条链路保持各自现有口径，不通过多意图展开复制 UV。 |

## 五、风险与确认项

当前没有阻塞 G2 的用户待确认项。用户已确认 PRD 中的 app 意图与正文、枚举及 SQL 中的 `gaming_intent` 是同一业务范围；本方案按独立的 `is_gaming_intent` 维度承接。

## 六、执行前置条件

只有在你明确表示当前 checklist / 方案可以通过后，才进入 G2 Tech Design。

- 必须确认：无阻塞口径项；仍需你明确批准本版整体方案。
- 不允许默认决定：不把“app = gaming”的单项回答视为整份 checklist 已通过。
- 下一步动作：你明确回复本版方案可以通过后，workflow 才记录 G1 `PASS` 并进入 G2。
