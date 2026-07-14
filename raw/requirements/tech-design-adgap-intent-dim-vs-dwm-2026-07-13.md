Tech Design - Adgap Intent Dimensions Delivery

Author: Codex
Created Date: 2026-07-13
Last Modified Date: 2026-07-13
Requirement / PRD:
- PRD 原文：[adgap-pv-mingap-intent-filter-prd-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/prds/adgap-pv-mingap-intent-filter-prd-2026-07-10.md)
- 在线需求文档：[adgap看板上新增pv粒度指标，支持是否电商意图和是否生服意图的维度筛选](https://bytedance.sg.larkoffice.com/docx/NUq4dwf23otcT6x06qMlFeBkgeU)

## Background | 背景

当前 `adgap` 离线看板需要新增两个筛选维度：`是否电商意图`、`是否生服意图`。问题本质不是“多加两个字段”，而是要先定清楚这两个字段应该在哪一层产出，才能保证三件事同时成立：

1. 口径一致，不会出现不同项目各自定义 intent。
2. 下游 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的 join 方式稳定，不额外引入跨项目耦合。
3. 该表是三机房同步表，字段变更后能够完成 Global 开发、区域下发、DECC 同步、DES 传输表调整的完整交付链路。

本次设计覆盖两种实现路径：

1. 方法一：`ad_dwa.dwa_search_traffic_adgap_di_utc0` 直接引入 `dw_ies_search.dwm_log_cons_query_intents_di`。
2. 方法二：继续复用 `ad_dim.dim_search_session_info_di_utc0`，先在维表补充 `is_local_service_intent`，再由 `adgap` 底表统一从维表取两个 intent 字段。

## Research | 调研

### Data Research | 数据调研

已核对的本地证据如下：

- `ad_dwa.dwa_search_traffic_adgap_di_utc0` 权威页：[ad-dwa-dwa-search-traffic-adgap-di-utc0.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/wiki/tables/ad-dwa-dwa-search-traffic-adgap-di-utc0.md)
- `ad_dim.dim_search_session_info_di_utc0` 权威页：[ad-dim-dim-search-session-info-di-utc0.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/wiki/tables/ad-dim-dim-search-session-info-di-utc0.md)
- `dw_ies_search.dwm_log_cons_query_intents_di` 权威页：[dw-ies-search-dwm-log-cons-query-intents-di.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/wiki/tables/dw-ies-search-dwm-log-cons-query-intents-di.md)
- adgap 当前/修改后 SQL：
  - [snapshot-before-save-zkWTwT3r-2026-07-10.sql](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dwa-search-traffic-adgap-di-utc0-snapshot-before-save-zkWTwT3r-2026-07-10.sql)
  - [draft-global-zkWTwT3r-2026-07-10.sql](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dwa-search-traffic-adgap-di-utc0-draft-global-zkWTwT3r-2026-07-10.sql)
  - [online-vs-draft-2026-07-10.diff](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dwa-search-traffic-adgap-di-utc0-online-vs-draft-2026-07-10.diff)
- dim 当前/修改后 SQL：
  - [snapshot-before-save-xe0CbL2C-2026-07-13.sql](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dim-search-session-info-di-utc0-snapshot-before-save-xe0CbL2C-2026-07-13.sql)
  - [draft-global-xe0CbL2C-2026-07-13.sql](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dim-search-session-info-di-utc0-draft-global-xe0CbL2C-2026-07-13.sql)
  - [online-vs-draft-2026-07-13.diff](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dim-search-session-info-di-utc0-online-vs-draft-2026-07-13.diff)
- Dorado 开发任务原始说明：
  - [dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304619927-dwa-search-traffic-adgap-di-utc0-2026-07-10.md)
  - [dorado-task-304571239-dim-search-session-info-di-utc0-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304571239-dim-search-session-info-di-utc0-2026-07-10.md)
  - [dorado-task-304480955-dwm-log-cons-query-intents-di-2026-07-10.md](/Users/bytedance/Desktop/KDB-WIKI/kdb-wiki/raw/task-sql/dorado-task-304480955-dwm-log-cons-query-intents-di-2026-07-10.md)

调研结论：

1. `dw_ies_search.dwm_log_cons_query_intents_di` 已经直接产出 `is_ecom_intent` 与 `is_local_service_intent`，它是更接近口径源头的表。
2. `ad_dim.dim_search_session_info_di_utc0` 已经依赖 `dwm_log_cons_query_intents_di`，并已对下游暴露 `ecom_intent_cate` 等 intent 相关字段，因此它不是“没有 intent”，而是“没有把本次需要的两个布尔维度完整下传”。
3. `ad_dwa.dwa_search_traffic_adgap_di_utc0` 目前消费 intent 的最稳定 join 点是 `dim_search_session_info_di_utc0` 的 `search_id` 维表 join。

### Impact research | 影响调研

直接受影响对象：

1. Hive 底表 `ad_dwa.dwa_search_traffic_adgap_di_utc0`。
2. 若采用方法二，额外影响 `ad_dim.dim_search_session_info_di_utc0`。
3. 下游数据集 `TTSA Adgap&Start Position`，需要新增筛选维度映射。
4. 由于 `dwa_search_traffic_adgap_di_utc0` 是三机房同步表，Global 保存后仍需处理 EU / US DECC 合规同步与 DES 传输表变更。

风险点：

1. 若 `adgap` 直接依赖 `dwm_log_cons_query_intents_di`，会把跨项目依赖暴露到消费层，后续治理成本更高。
2. 若只在 `adgap` 表补字段而不在 `dim` 层收口，未来其他下游仍会重复做同样的 intent 引入。
3. 若只改 Global 草稿、不处理 EU/US 同步与 DES 传输表，跨机房数据会出现 schema 不一致。

## Tech Design | 技术设计

### Data Flow | 数据流图

```mermaid
flowchart LR
    A["dw_ies_search.dwm_log_cons_query_intents_di\nintent 源头口径"] --> B["ad_dim.dim_search_session_info_di_utc0\nsearch_id 画像维表"]
    B --> C["ad_dwa.dwa_search_traffic_adgap_di_utc0\nadgap 聚合底表"]
    C --> D["Aeolus Dataset 1292403\nTTSA Adgap&Start Position"]
    C --> E["EU / US DECC 同步"]
    E --> F["DES 传输表字段同步"]
```

两种方案的差异只在 `A -> C` 是否直连：

1. 方法一：增加 `A -> C` 直连，`C` 同时 join `A` 和 `B`。
2. 方法二：保持只有 `A -> B -> C`，`C` 不再直接依赖 `A`。

### Data Model | 数据模型

#### Table1 `dw_ies_search.dwm_log_cons_query_intents_di`

##### Metadata

- 数据层：`DWM`
- grain：`search_id`
- 分区：`date`
- 角色：intent 源头口径表
- 开发任务：[global_1396 / NeGn6Qw89](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NeGn6Qw89?project=global_1396)

##### Schema

| Type | Name | Description | Data Source | Calculation Logic |
| - | - | - | - | - |
| 现有 | `is_ecom_intent` | 是否电商意图 | 源表现有字段 | 口径源头直接产出 |
| 现有 | `is_local_service_intent` | 是否生服意图 | 源表现有字段 | 口径源头直接产出 |
| 现有 | `is_local_service_poi_strong_intent` | 生服 POI 强意图 | 源表现有字段 | 强意图子口径 |

#### Table2 `ad_dim.dim_search_session_info_di_utc0`

##### Metadata

- 数据层：`DIM`
- grain：`search_id`
- 分区：`p_date`, `zone`
- 角色：adgap 下游当前最稳定的 session 维度 join 层
- 开发任务：[global_1156 / xe0CbL2C](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156)

##### Schema

本次若采用方法二，需要补两个面向下游消费的布尔字段：

| Type | Name | Description | Data Source | Calculation Logic |
| - | - | - | - | - |
| 新增 | `is_ecom_intent` | 是否电商意图 | `ecom_intent_cate` / `dwm_log_cons_query_intents_di` | `if(ecom_intent_cate is not null, 1, 0)` |
| 新增 | `is_local_service_intent` | 是否生服意图 | `dw_ies_search.dwm_log_cons_query_intents_di` | `max(is_local_service_intent)` by `search_id` |
| 保留 | `ecom_intent_cate` | 电商意图类目 | 现有逻辑 | 继续保留给细分类场景使用 |

关键 SQL 改法已在本地验证稿中体现：

1. select 层新增 `is_ecom_intent` 与 `is_local_service_intent` 输出。
2. intent 聚合子查询新增 `max(is_local_service_intent) as is_local_service_intent`。
3. 下游仍然只需按 `search_id` 左 join 该维表，不改变既有使用方式。

#### Table3 `ad_dwa.dwa_search_traffic_adgap_di_utc0`

##### Metadata

- 数据层：`DWA`
- grain：按 adgap / start_position 桶聚合的日表
- 分区：`p_date`, `zone`
- 角色：adgap 看板底表
- 开发任务：[global_1156 / zkWTwT3r](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156)

##### Schema

底表最终对数据集暴露的新增字段如下：

| Type | Name | Description | Data Source | Calculation Logic |
| - | - | - | - | - |
| 新增 | `is_ecom_intent` | 是否电商意图 | 方法一：`dwm_log_cons_query_intents_di`；方法二：`dim_search_session_info_di_utc0` | 布尔字段透传 |
| 新增 | `is_local_service_intent` | 是否生服意图 | 方法一：`dwm_log_cons_query_intents_di`；方法二：`dim_search_session_info_di_utc0` | 布尔字段透传 |

如果采用方法一：

1. 保留现有 `dim_session` join 用于 `ecom_intent_cate` 等维度。
2. 继续单独 left join `dw_ies_search.dwm_log_cons_query_intents_di`，从中透传 `is_ecom_intent`、`is_local_service_intent`。
3. 所有 union 分支、group by、中间聚合分支都要透传新字段。

如果采用方法二：

1. `adgap` 只 left join `ad_dim.dim_search_session_info_di_utc0`。
2. `dim_session` 子查询中一并输出 `ecom_intent_cate`、`is_ecom_intent`、`is_local_service_intent`。
3. 删除 `adgap` 侧对 `dwm_log_cons_query_intents_di` 的直接依赖。

### 方案对比与推荐

#### 方法一：`adgap` 直接引 `dwm_log_cons_query_intents_di`

优点：

1. 最接近口径源头，字段语义最直接。
2. 改动面小，只动 `adgap` 一张表即可完成字段补充。

缺点：

1. `adgap` 所属项目会直接依赖其他项目的 DWM 表，耦合上升。
2. 未来其他下游若也要这两个字段，仍可能重复接 `dwm`，不利于在 `dim` 层收口。
3. 当前用户已经明确顾虑“不是我们项目的表，直接引用不方便”，这个约束是真实存在的，不应忽略。

#### 方法二：先补 `dim_search_session_info_di_utc0`，再让 `adgap` 统一从 dim 取

优点：

1. 下游消费层继续只依赖项目内维表，结构更稳定。
2. intent 字段在 `dim` 层统一暴露，后续其他下游可复用。
3. 更符合“源头口径在上游、消费字段在维表收口、聚合表只消费稳定维度”的分层原则。

缺点：

1. 改动会扩展为两张表，交付链更长。
2. 需要先完成 `dim` 的 schema 和逻辑补齐，再修改 `adgap`。

#### 推荐方案

推荐 **方法二**。

原因只有一个：当前问题的根因不是“`adgap` 不会算 intent”，而是“`dim_search_session_info_di_utc0` 没有把下游真正需要的两个 intent 布尔字段收口出来”。先修 `dim`，下游就能稳定复用；直接让 `adgap` 跨项目引 `dwm` 只是局部最短路径，不是长期最短路径。

### DECC合规工单

`ad_dwa.dwa_search_traffic_adgap_di_utc0` 为三机房同步表。Global 开发保存后，不等于 EU / US 已可用，必须补完同步链路。

#### 已知工单入口

- EU DECC 工单：[EU HDFS 同步工单](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7308673720997069061&version=8_num_)
- US DECC 工单：[US HDFS 同步工单](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7308671517221536005&version=8_num_)

#### 标准步骤

1. 先完成 Global SQL 修改并保存草稿，确认 `adgap` 产出已包含 `is_ecom_intent`、`is_local_service_intent`。
2. 将 Global 代码同步到各 region local node，保存但不发布。
3. 确认 EU / US 本地任务 schema 与 SQL 都已更新。
4. 打开对应 DECC 工单，在同步字段列表中新增：
   - `is_ecom_intent`
   - `is_local_service_intent`
5. 提交并跟进 EU / US 的 HDFS 同步审批。
6. 同步完成后，进入对应 `DES` 传输链路，修改传输表 schema 与字段映射。
7. 重新校验目的端表是否能看到新增字段，且字段类型、字段顺序、字段注释满足消费要求。

#### DES 传输表修改步骤

这里的关键不是“知道有 DECC”，而是同步后还要让 `DES` 消费链真正认新字段。

1. 在对应机房找到 `adgap` 的 DES 传输表或传输配置任务。
2. 补充源端 schema 中的新增字段：`is_ecom_intent`、`is_local_service_intent`。
3. 检查字段映射是否使用显式列清单；若是，需要将两列显式加入。
4. 若目的端表 schema 固化，先补目的端字段，再更新传输配置。
5. 做一次字段透传验证，确认目的端能够查到新增列且值非全空。

说明：当前仓内没有 DES 传输表的具体任务名，因此任务名在本设计中记为 `TBD`；实际实施时以 DECC 页面关联的传输任务为准。

### Dataset | 数据集

下游数据集：`TTSA Adgap&Start Position`（Aeolus `1292403`）。

数据集侧需要做两件事：

1. 将底表新字段 `is_ecom_intent`、`is_local_service_intent` 映射为可筛选维度。
2. 维度展示建议统一为 `Yes/No` 或 `1/0 -> Yes/No`，不要直接把整型暴露给业务。

如果最终采用方法二，数据集无感知上游 `dwm` 依赖，底表层仍只暴露稳定字段，维护成本更低。

## Tech Review | 技术评审

需要在评审中明确结论：

1. `is_local_service_intent` 不能用 `is_local_service_poi_strong_intent` 代替，两者语义不同。
2. `is_ecom_intent` 如果继续沿用已有项目内口径，可在 `dim` 层通过 `if(ecom_intent_cate is not null, 1, 0)` 暴露；如果未来集团要求强制统一 intent 主口径，再评估是否直接回收为 `dwm` 源口径。
3. `adgap` 表为三机房同步表，字段上线不以 Global 保存为完成标志，而以 DECC + DES 修改完成为完成标志。

评审建议：

1. 本次按方法二实施。
2. 将方法一保留为兜底方案，仅在 `dim` 层改动受阻时启用。
3. 如果后续还有更多 search intent 下游需求，应考虑把 `dim_search_session_info_di_utc0` 明确定位为 intent 消费收口维表。

## Test | 测试

### Test Result | 测试结果

#### Data Quality | 数据质量

待验证项：

1. `ad_dim.dim_search_session_info_di_utc0` 新增字段非全空。
2. `ad_dwa.dwa_search_traffic_adgap_di_utc0` 新增字段非全空。
3. `is_ecom_intent = 1` 的记录应与 `ecom_intent_cate is not null` 保持一致。
4. `is_local_service_intent = 1` 的记录量级应小于等于总量，且与上游 `dwm` 聚合结果同量级。

#### Business Quality | 业务质量

待验证项：

1. 数据集筛选后，adgap 分布和 start position 分布都能按两个 intent 维度正常切分。
2. 电商意图与生服意图筛选结果存在明显差异，不应出现两者完全等值的异常现象。
3. 业务方能在看板中使用两个维度完成目标分析。

#### Stability | 稳定性

待验证项：

1. 三机房任务保存后 schema 一致。
2. DECC 和 DES 同步后目的端字段可查。
3. 数据集刷新不报 schema mismatch。

### Test Case | 测试用例

#### Case 1: 校验 dim 新字段

```sql
select
    count(1) as total_cnt,
    sum(case when is_ecom_intent = 1 then 1 else 0 end) as ecom_cnt,
    sum(case when is_local_service_intent = 1 then 1 else 0 end) as local_service_cnt
from ad_dim.dim_search_session_info_di_utc0
where p_date = '${date}'
  and zone = 'sg';
```

#### Case 2: 校验 adgap 新字段是否透传

```sql
select
    count(1) as total_cnt,
    sum(case when is_ecom_intent = 1 then search_pv else 0 end) as ecom_search_pv,
    sum(case when is_local_service_intent = 1 then search_pv else 0 end) as local_service_search_pv
from ad_dwa.dwa_search_traffic_adgap_di_utc0
where p_date = '${date}'
  and zone = 'sg';
```

#### Case 3: 校验 dim 与 dwm 口径对齐

```sql
with src as (
    select
        search_id,
        max(is_local_service_intent) as is_local_service_intent
    from dw_ies_search.dwm_log_cons_query_intents_di
    where date = '${date}'
    group by search_id
)
select
    sum(case when coalesce(dim.is_local_service_intent, 0) = coalesce(src.is_local_service_intent, 0) then 1 else 0 end) as same_cnt,
    count(1) as total_cnt
from ad_dim.dim_search_session_info_di_utc0 dim
left join src
    on dim.search_id = src.search_id
where dim.p_date = '${date}'
  and dim.zone = 'sg';
```

#### Case 4: 校验 EU / US 同步结果

```sql
select *
from ${des_target_table}
where date = '${date}'
limit 10;
```

`des_target_table` 当前待确认，实施时替换为实际目的端传输表。
