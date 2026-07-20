---
source_url: "https://bytedance.larkoffice.com/wiki/K6hBwBYV3inXszkPI1rc53U1nZc"
source_platform: "lark-doc"
source_type: "reference"
source_maturity: "draft_partial"
document_id: "SV8Hd8hPWokjwlxgKUrld1dOgeE"
revision_id: 122
imported_at: "2026-07-14 21:29:31 +0800"
import_reason: "User requested import-only into raw/references and stated this tech design is only half finished."
---

<title>Tech Design - adgap看板上新增pv粒度指标，支持是否电商意图和是否生服意图的维度筛选</title>

**Author**: 李卓芮

**Created Date**: 2026-07-13

**Last Modified Date**: 2026-07-13

**Requirement / PRD**: [adgap看板上新增pv粒度指标，支持是否电商意图和是否生服意图的维度筛选](https://bytedance.sg.larkoffice.com/docx/NUq4dwf23otcT6x06qMlFeBkgeU)

---

# Local Update (2026-07-17)

以下内容是本地开发补充，不覆盖原始 tech design，只用于当前这次实现和审查：

- 生服维度当前按 `is_local_service_poi_strong_intent` 开发，不再使用更宽的 `is_local_service_intent` 作为本次最终交付字段。
- `pv_min_gap` 本次优先走 `Shuttle to Dataset` 路线，避免直接改造现有 adgap 主数据集，降低对原有看板的影响。
- Shuttle SQL 当前本地保留两份：
  - 原始导入版：[pv-mingap-shuttle-dataset-prd-attachment-2026-07-17.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/pv-mingap-shuttle-dataset-prd-attachment-2026-07-17.sql)
  - 全机房修订版：[pv-mingap-shuttle-dataset-prd-all-zone-2026-07-17.sql](/Users/bytedance/Desktop/data-llm-wiki/raw/code/pv-mingap-shuttle-dataset-prd-all-zone-2026-07-17.sql)

## Shuttle To Dataset Steps

1. 在 Aeolus 新建一个 Shuttle dataset，不直接改原有 adgap dataset。
2. 将本地 SQL `pv-mingap-shuttle-dataset-prd-all-zone-2026-07-17.sql` 粘贴到 Shuttle 查询编辑器。
3. 注册输出字段：`p_date`、`country_code`、`app_code`、`search_channel`、`is_ecom_intent`、`is_local_service_poi_strong_intent`、`pv_min_gap`、`search_pv`、`detection_uv`。
4. 用 `${date}` 试跑，确认 `detection_uv > 1000` 后保存数据集，再在看板中新增图表或替换对应查询。

## Why This Route

- `pv_min_gap` 是 PV 粒度的新口径，和现有 adgap 聚合口径不同。
- 单独 Shuttle dataset 可以更快验证 PRD，且不会直接影响原有 adgap 数据集整体逻辑。
- 如果后续确认要常态化，再考虑把这套逻辑下沉到正式 Hive / DWA 表。

# BackGround

adgap 离线看板是搜索广告策略和用户体验分析中的高频看板，日常会用它观察广告间隔分布和 start position 等结果。当前看板已经能看 adgap 分布，但还缺少从 `pv 粒度` 观察 mingap 的能力，因此无法直接评估“每个 pv 下最小 gap”的分布情况。

同时，看板还缺少 `是否电商意图` 和 `是否生服意图` 两个维度筛选，导致业务方无法区分不同 intent 流量下的 gap 分布差异，也无法做更有针对性的策略分析。

因此，本次需求需要交付两类内容：

- 新增 `PV MinGap Distribution` 指标，支持从 pv 粒度看 mingap 分布。
- 新增 `is_ecom_intent` 和 `is_local_service_intent` 两个维度，支持数据集和看板筛选。

---

# Research

| 调研内容 | 结论 |
|-|-|
| [adgap离线看板](https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2419&sheetId=574971&dataset-query-id=699654010) | 这是本次需求直接服务的分析看板，新增的两个 intent 维度和 pv mingap 指标最终都要在这里被消费。 |
| [dw_ies_search.dwm_log_cons_query_intents_di](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NeGn6Qw89?project=global_1396) | 这是电商意图和生服意图的源头口径表，已直接产出两个 intent 字段。 |
| [ad_dim.dim_search_session_info_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156) | 该维表已依赖 intent 源表，适合作为下游统一取数的收口层。 |
| [ad_dwa.dwa_search_traffic_adgap_di_utc0](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156) | 这是当前数据集底表；新增维度和指标都要在这里完成透传和产出，且后续仍需做跨机房同步。 |
| [Aeolus 1292403](https://aeolus-sg.tiktok-row.net/aeolus/pages/dataManage/detail/1292403?appId=801258&dashboardId=517587&inline=false&isDefault=1&reportQuerySchemaKey=bac8c8b8-42f5-4765-be9d-bd69378ff54c&waitForDataReady=0) | 下游消费对象就是 `TTSA Adgap&Start Position`，需要同步新增两个筛选维度和一个指标。 |

---

# Data Models

```mermaid
graph TD
    A["dw_ies_search.dwm_log_cons_query_intents_di<br/>intent 源头口径"] -->|"search_id + is_ecom_intent + is_local_service_intent"| B["ad_dim.dim_search_session_info_di_utc0<br/>session 画像维表"]
    B -->|"search_id + intent fields"| C["ad_dwa.dwa_search_traffic_adgap_di_utc0<br/>adgap 底表"]
    C -->|"维度 + 指标输出"| D["Aeolus 1292403<br/>TTSA Adgap&Start Position"]

    N1["新增维度<br/>is_ecom_intent<br/>is_local_service_intent"] -.-> B
    N2["新增指标<br/>PV MinGap Distribution"] -.-> C
    N3["跨机房同步<br/>需要 DECC + DES"] -.-> C

    classDef source fill:#f5f5f5,stroke:#999999,color:#333333;
    classDef dim fill:#f5f5f5,stroke:#8f8f8f,color:#333333;
    classDef dwa fill:#dff5e5,stroke:#7ea68a,color:#d93025;
    classDef dataset fill:#eae2fe,stroke:#9c89d9,color:#333333;
    classDef note fill:#fef1ce,stroke:#d5b55a,color:#333333;

    class A source;
    class B dim;
    class C dwa;
    class D dataset;
    class N1,N2,N3 note;

```

## Tables&Datasets

| Data Center | Timezone | Table / Dataset Name                                                                                                                                                                                                                                     | 开发说明                                                                                                                                                                                                                                                                                                             |
| ----------- | -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| SG          | UTC0     | [**ad_dim.dim_search_session_info_di_utc0**](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156)                                                                                                               | 维表新增is_local_service_intent                                                                                                                                                                                                                                                                                      |
| SG / TTP    | UTC0     | [**ad_dwa.dwa_search_traffic_adgap_di_utc0**](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156)                                                                                                              | 从 ad_dim.dim_search_session_info_di_utc0 透传两个维度，同时新增 PV MinGap Distribution 指标产出逻辑  <br/>✅DECC 工单：[US](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7308671517221536005&version=8_num_) / [EU](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7308673720997069061&version=8_num_)  <br/>修改对应 DES 传输表 |
| SG          | UTC0     | [**TTSA Adgap&Start Position (1292403)**](https://aeolus-sg.tiktok-row.net/aeolus/pages/dataManage/detail/1292403?appId=801258&dashboardId=517587&inline=false&isDefault=1&reportQuerySchemaKey=bac8c8b8-42f5-4765-be9d-bd69378ff54c&waitForDataReady=0) | 补齐两个维度：is_ecom_intent、is_local_service_intent  <br/>新增 PV MinGap Distribution 指标，供看板按 pv 粒度查看 mingap 分布                                                                                                                                                                                                          |

# Test Case

- 校验 `dim_search_session_info_di_utc0` 新增字段非全空。
- 校验 `dwa_search_traffic_adgap_di_utc0` 新增字段已透传，且可按 intent 维度切分。
- 校验数据集中两个 intent 维度可以正常筛选。
- 校验 `PV MinGap Distribution` 指标产出正常，且能反映不同 gap 值下的 pv 分布。

```sql
select
    count(1) as total_cnt,
    sum(case when is_ecom_intent = 1 then 1 else 0 end) as ecom_cnt,
    sum(case when is_local_service_intent = 1 then 1 else 0 end) as local_service_cnt
from ad_dim.dim_search_session_info_di_utc0
where p_date = '${date}'
  and zone = 'sg';
```

```sql
select
    count(1) as total_cnt,
    sum(case when is_ecom_intent = 1 then search_pv else 0 end) as ecom_search_pv,
    sum(case when is_local_service_intent = 1 then search_pv else 0 end) as local_service_search_pv
from ad_dwa.dwa_search_traffic_adgap_di_utc0
where p_date = '${date}'
  and zone = 'sg';
```

```sql
select
    mingap,
    count(1) as pv_cnt
from ${test_table_or_prod_table}
group by mingap
order by mingap;
```

# Backfill

TBD
