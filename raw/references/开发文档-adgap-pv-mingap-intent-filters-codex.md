<title>开发文档 - adgap PV mingap 与意图筛选 Codex 对话</title>

Created: 2026-07-29

Status: 本地 Codex 工作文档。本文只整理本次对话里的开发判断、字段说明、看板配置建议和只读平台观察；不代表已完成线上配置、代码上线或 wiki ingest。

# 相关材料

| 类型 | 位置 | 使用边界 |
| - | - | - |
| PRD | [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/Users/bytedance/Desktop/data-llm-wiki/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md) | 需求原始材料。用于确认本次要在 adgap 离线看板新增 PV 粒度 mingap 分布，并支持 `is_ecom_intent`、`is_local_service_poi_strong_intent` 筛选。 |
| Dorado 节点 | https://dataleap-norway.tiktok-row.net/dorado/development/node/100020358?mode=view&project=norway_20 | 只读查看。用于判断该节点是否为正常生产任务、同步任务或传感器任务。 |
| 本次对话截图 | 用户粘贴的 DataHub / 字段审核 / 全局筛选器截图 | 用于补充字段描述和看板筛选器判断。 |

# 当前需求范围

PRD 标题为“adgap看板上新增pv粒度指标，支持是否电商意图和是否生服意图的维度筛选”。核心目标是：

1. 在 adgap 离线看板中新增 PV 粒度的最小广告间隔分布。
2. 支持按 `is_ecom_intent` 区分是否电商意图。
3. 支持按 `is_local_service_poi_strong_intent` 区分是否生服意图。
4. 继续复用现有 adgap 离线看板的日期、国家、入口等公共分析维度。

# 字段描述补充

字段审核要求：字段描述必须提供足够业务上下文和用途，必须使用英文，且不能与字段名相同。

| Field | 建议英文描述 |
| - | - |
| `ad_id` | Unique identifier of the ad/ad group in the ads delivery system. It is used to group, filter, and join monetization metrics with ad-level attributes such as advertiser, campaign, creative, and delivery settings. |
| `auction_ratio` | Ratio calculated as `sum(cost) / sum(ecpm)` over the selected aggregation scope. It is used to compare actual ad spend against eCPM-based auction value and support advertiser bidding or bid-adjustment suggestions. |
| `bi_inventory_type` | Business inventory type or ad placement identifier used to distinguish where ads are served across monetization inventory. For Pangle traffic, typical values include `800000000` and `900000000`; use this field for placement-level filtering, grouping, and delivery diagnostics. |

# 看板全局筛选器判断

截图中 `Search Tab` 筛选器勾选了“设为必填项”。该配置的含义是：查询图表时 `Search Tab` 不能留空，必须至少选择一个入口值。

需要区分两个概念：

1. `Search Tab` 必填：表示这个筛选器自身必须有取值。
2. 级联筛选：表示后续筛选器的可选值是否依赖 `Search Tab` 的取值。

当前截图能确认的是第 1 点，不能仅凭截图确认“必须先筛 Search Tab 才能筛后面的 `country_code`、`p_date` 或 intent 字段”。后续筛选器是否被 `Search Tab` 约束，需要看 DataHub/Aeolus 是否配置了筛选器级联或联动。

对本次 PV mingap 图表的建议：

| 筛选器 | 建议 | 原因 |
| - | - | - |
| `Search Tab` / `search_tab` | 跟现有 adgap 离线看板保持一致；如果老图表必填，新 PV mingap 图表也建议必填。 | 保持入口口径一致，避免同一看板里不同图表默认入口范围不一致。 |
| `p_date` | 建议保留为全局筛选器，通常应必填或默认最近分区。 | 时间分区是所有趋势/分布分析的基本边界。 |
| `country_code` | 建议保留为全局筛选器，可选。 | PRD 要求支持国家/地区分析。 |
| `is_ecom_intent` | 建议作为可选全局筛选器，不建议必填。 | PRD 要求“支持筛选”，不是要求每次必须筛选。 |
| `is_local_service_poi_strong_intent` | 建议作为可选全局筛选器，不建议必填。 | PRD 要求“支持筛选”，不是要求每次必须筛选。 |
| `Adgap Or Start Position(必选)` | 新增 PV mingap 图表必须默认过滤为 `PV Min Gap`。 | 用于隔离 PV mingap 分支，避免与原 adgap / start position 行混用。 |

# PV mingap 开发方案

## 数据模型建议

优先改造现有 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 和现有 `TTSA Adgap&Start Position` dataset，而不是新建一套 dataset。

原因：现有 dataset 已经服务 adgap 离线看板，并且已有日期、国家、入口、tag、`search_pv`、`is_ecom_intent`、`is_local_service_poi_strong_intent` 等消费维度。把 PV mingap 放回同一 DWA / dataset，可以让看板在同一套过滤器下分析 adgap、start position 和 PV mingap，降低口径漂移风险。

## 底表新增字段

建议在 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 新增 `pv_min_gap`，表示 PV 粒度最小广告间隔分桶。

建议取值：

| `pv_min_gap` | 含义 |
| - | - |
| `-2` | 无广告 PV。 |
| `-1` | 仅 1 条广告的 PV。 |
| `0..9` | 同一 search PV 内相邻广告位置的最小 gap。 |
| `10` | 最小 gap 大于等于 10，统一归为 `10+`。 |

计算思路：

1. 以全量 search PV base 为基础，否则无法产出“无广告”桶。
2. 左连广告展示位置 base。
3. 在同一 `search_id + search_channel` 内按归一化广告位置排序。
4. 计算相邻广告位置差值 `pos_gap - 1`，取最小值。
5. 无广告置为 `-2`，仅 1 条广告置为 `-1`，大于等于 10 置为 `10`。
6. `search_format_type = 5` 时沿用现有 adgap 逻辑，对 `g_pos` 做 `g_pos - 1` 归一化后再计算 gap。
7. `pos_gap = 0` 的重复广告位置不参与最小 gap 计算，避免重复位置把 min gap 拉成异常值。

PV mingap 分支应让 `g_pos`、`adgap`、`start_position` 为空，避免和原 adgap / start position 分支混在一起。

## Dataset 字段建议

| Type | Name | 建议说明 | 计算逻辑 |
| - | - | - | - |
| 新增 | `pv_min_gap` | PV 最小 gap 数值分桶，支持排序和过滤。 | 直接暴露底表 `pv_min_gap`。 |
| 新增 | `PV Min Gap` | PV 最小 gap 展示字段。 | `case when [pv_min_gap] = -2 then '无广' when [pv_min_gap] = -1 then '仅1条广告' when [pv_min_gap] = 10 then '10+' else cast([pv_min_gap] as string) end`。 |
| 修改 | `Adgap Or Start Position(必选)` | 分析类型必选字段，增加第三类 `PV Min Gap`。 | `case when [pv_min_gap] is not null then 'PV Min Gap' when [g_pos] is not null then 'Adgap' when [g_pos] is null then 'Start Position' else 'Others' end`。 |
| 复用 | `search_pv` | Search PV。 | PV mingap 分支内按消费维度 `count(distinct search_id)` 后写入。 |
| 复用 | `is_ecom_intent` | 是否电商意图。 | 保持现有 dimension；建议展示文案映射 `0=否`、`1=是`。 |
| 复用 | `is_local_service_poi_strong_intent` | 是否生服意图。 | 保持现有 dimension；建议展示文案映射 `0=否`、`1=是`。 |

## 新图表配置建议

新增 PV mingap 图表必须配置默认过滤：

```text
Adgap Or Start Position(必选) = 'PV Min Gap'
```

或使用等价过滤：

```text
pv_min_gap is not null
```

图表横轴建议使用展示字段 `PV Min Gap`，排序字段使用数值字段 `pv_min_gap`，避免字符串排序导致 `10+`、`2`、`3` 等顺序异常。

# Dorado 节点 100020358 判断

## 只读观察结果

用户给出的链接：

```text
https://dataleap-norway.tiktok-row.net/dorado/development/node/100020358?mode=view&project=norway_20
```

页面只读观察到的关键配置：

| 配置项 | 值 |
| - | - |
| 页面项目 | `SENSOR公共项目` |
| 页面机房选择 | `EU-TTP2` |
| 任务类型 / 数据类型 | `hive_partition-sensor` |
| 任务名前缀 | `HPSensor_...` |
| 机房 | `EU-TTP2` |
| 数据库 | `dw_ies_search` |
| 数据表 | `dwm_flow_mt_merge_search_core_doc_sum_1d` |
| 分区字段 | `date` |
| 分区内容 | `${date}` |
| 负责人 | `SYSTEM` |
| 调度周期 | 天级 |
| 任务执行时间 | UTC 时间每天 `00:00` |
| 失败重试次数 | `600` |
| 重跑时间间隔 | `5` 分钟 |

CLI 取证边界：

- `bytedcli` 默认不认识 `norway` region。
- 临时配置 `DORADO_REGION_NORWAY_API_BASE_URL=https://dataleap-norway.tiktok-row.net/dorado_api` 后，请求能打到服务，但返回 Maat `Restrict Notice` HTML，不是任务 JSON。
- 因此本次任务类型判断主要来自 Dorado 页面可见配置，不来自 CLI JSON。

## 结论

该节点不是常规 HSQL / Spark / Python 等“产数型生产任务”，也不像 DTS / DECC / outbound 这类“同步任务”。它更准确地说是 **Hive 分区传感器任务**，即 `hive_partition-sensor`。

它的作用是探测并等待：

```text
EU-TTP2.dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d/date=${date}
```

这个 Hive 分区是否 ready。

判断依据：

1. 任务类型明确显示为 `hive_partition-sensor`。
2. 任务名以 `HPSensor_` 开头，符合 Hive Partition Sensor 命名习惯。
3. 页面配置只有机房、库、表、分区、调度、重试等探测参数，没有生产 SQL、source/target 映射或写入目标表配置。
4. owner 为 `SYSTEM`，且位于 `SENSOR公共项目`，更像平台自动生成 / 统一托管的 sensor 节点。
5. `600` 次失败重试、`5` 分钟间隔，符合“等分区 ready”的轮询任务特征。

所以它可以作为下游任务的依赖检查节点：当目标分区 ready 后，下游产数任务再继续跑。它本身一般不产出业务表数据，也不负责跨机房同步。

# 验证建议

上线或提交配置前建议确认：

1. 下游任务依赖的是这个 sensor，还是直接依赖真实 producer task。
2. sensor 检查的分区 `date=${date}` 是否和下游任务业务日期参数一致。
3. 如果下游任务需要的是 Norway / ROW 可用数据，确认 `EU-TTP2` 这个分区 ready 是否足够代表下游所需机房的数据 ready。
4. 如果需要判断真实生产链路，不要把 sensor 当 producer；应继续追 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 的真实产出任务或同步链路。

# 当前未执行的动作

- 未修改线上 Dorado 任务。
- 未修改线上 DataHub / Aeolus 看板或 dataset。
- 未执行 ingest，因此未写 `wiki/` 或 `WIKI-LOG.md`。
- 未提交代码、未发布、未触发回刷或重跑。

