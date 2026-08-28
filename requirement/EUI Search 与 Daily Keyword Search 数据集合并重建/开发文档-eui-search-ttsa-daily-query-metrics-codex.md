---
artifact_status: READY
artifact_type: tech_design_working_doc
requirement_id: EUI Search 与 Daily Keyword Search 数据集合并重建
topic_slug: eui-search-ttsa-daily-query-metrics
---

# 开发文档-eui-search-ttsa-daily-query-metrics-codex

## Current Summary

本轮按用户要求对照本地 wiki 与线上 SQL 重新复查血缘后，修正 Tech Design 为“不新增数据源、不新建中间表、沿现有 query traffic 链路补指标”的方案。关键纠偏如下：

- `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0` 已在生产 SQL 中直接读取 `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`，因此本需求新增原子字段优先在 `pv_detail` 从 `session_sum` 透传 / 映射，不需要把 `ad_dim.dim_search_session_info_di_utc0` 作为新增指标承载层。
- `ad_dim.dim_search_session_info_di_utc0 -> ad_dwa.dwa_search_traffic_query_info_di_utc0` 是现有 query label / intent 分支，用于维度和标签画像；本轮不在 dim 表新增指标字段。
- `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 是当前生产链路已有 `ai_search_*` 指标来源，不作为本需求新增 EUI 指标的数据源。
- ROW 链路：`session_sum -> pv_detail -> query_daily -> dataset`。
- US/EU 链路：`session_sum -> pv_detail -> dwi_query_stats -> l200d_acc -> query_daily -> dataset`。
- `search_uv` 优先复用现有 `detection_uv` / `uid_sketch` 去重链路在 dataset 层暴露为 EUI 口径，不新增物理 UV 差分字段，避免用 `l200d - l199d` 直接计算去重 UV。

## 0. Project Skill Inventory

| Skill | Reason used / skipped | Action |
| - | - | - |
| `g2-tech-design` | 当前请求是复查血缘并更新线上 Tech Design。 | read / apply |
| `lark-doc` | 读取并更新线上 Feishu / Lark Tech Design。 | read / apply |
| `pipeline-painting` | 血缘图规则沿用：节点只放数据资产，颜色区分开发承载 / 上下文 / dataset。 | apply_rule |
| `g4-test-report` | 后续测试表方案需要覆盖字段传播、粒度、ROW 与 US/EU 链路对数。 | referenced |

## 1. P0 Boundary Status

| Slot | Status | Resolution |
| - | - | - |
| `action_mode` | `PASS` | 用户要求更新线上 Tech Design。 |
| `demand_analysis_approval` | `PASS` | 用户最新约束已明确：不新增数据源，尽量从现有链路开发新增指标。 |
| `online_doc_target` | `PASS` | Tech Design：`https://bytedance.larkoffice.com/wiki/FbeuwVBRIiSzfIkI0F3cab2knec`。 |
| `write_permission` | `PASS` | 用户本轮明确要求“复查后帮我更新 tech design”。 |
| `topic` | `PASS` | `eui-search-ttsa-daily-query-metrics`。 |
| `business_scope` | `PASS` | `search`；只覆盖 TTSA Daily Query Dataset / query daily 底表的 EUI 指标补齐。 |
| `source_set` | `PASS` | PRD、字段分析表、最新白板方案、本地 wiki、线上 SQL 快照、用户 2026-08-27 最新约束。 |
| `author` | `PASS` | 用户指定 `@lizhuorui.7716`；线上文档保留 Feishu mention。 |
| `reviewer_or_owner` | `WARN` | 表 owner 已核到 `gezhipeng` / `liuhaotian.leeyx` 等，最终 reviewer 可在 CR 前补齐。 |
| `lineage_diagram_requirement` | `PASS` | 血缘图节点只保留数据资产，不放 task / join / CTE / 聚合节点。 |

## 2. Wiki Context Pack

`business_scope`：Search / TTSA Daily Query Dataset。排除旧 USDS 数据集下线、历史回溯执行和看板前端配置；当前只做存量底表与数据集指标补齐设计。

`source_set`：

| Source | Evidence | Key conclusion |
| - | - | - |
| PRD | `https://bytedance.larkoffice.com/wiki/VHYXw5vjQiVl8ZkFUm3c0DXXnbe` | EUI / Daily Keyword Search 需要在统一消费入口看到搜索入口、看后搜、可变现 / 搜内容、播放消费和详情页进入指标。 |
| 字段分析表 | `https://bytedance.larkoffice.com/wiki/Mk83wtAJKiaTZHkQVG2c2H8OnVb?sheet=wJgBzq` | 维度基本由现有 TTSA Daily Query Dataset 覆盖，新增工作集中在指标补齐。 |
| 最新方案白板 | `https://bytedance.larkoffice.com/wiki/LyJRwBToXi3mBHk5ksxccgbenxg` | 不新建 enrichment 表，尽量复用现有 query traffic 链路。 |
| Dataset wiki | `wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md` | Dataset 事实表是 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`，并关联现有 brand / category 维表。 |
| Pipeline wiki | `wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | 现有链路包含 `pv_detail -> query_daily`、`l200d_acc -> query_daily`、`query_info -> query_daily` 和 dataset 维表 join；`doc_sum -> dwi` 在 wiki 中是 partial / 待补证，不作为本需求新增来源。 |
| Table wiki | `wiki/search/tables/dwd-overseas-search-pv-detail-daily-utc0.md` | `pv_detail` 是 search_id 粒度明细，主 producer 直接读取 `session_sum`，并被 query daily ROW 分支和 DWI US/EU 分支消费。 |
| Table wiki | `wiki/search/tables/dim-search-session-info-di-utc0.md` | dim 表的直接上游是 `session_sum` 等 session / intent 表，主要承接 search_id 画像与标签，不承载聚合指标。 |
| Online SQL | `/tmp/ttsa_lineage_20260827/*.sql` 与 `requirement/.../code/online/*.sql` | `query_daily` ROW 从 `pv_detail` 聚合；US/EU 从 `l200d_acc` 差分；`dwi_query_stats` 从 `pv_detail` 聚合；`pv_detail` 已直接读 `session_sum`。 |

`touched_assets`：

| Asset | Role | Touch type |
| - | - | - |
| `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0` | 现有 search_id 明细承接层 | 本需求开发资产；从既有上游 `session_sum` 透传 / 映射新增原子字段，不新增外部来源。 |
| `ad_dwi.dwi_search_traffic_query_stats_di_utc0` | US/EU query 粒度统计承接层 | 本需求开发资产；从本区域 `pv_detail` 聚合新增 query 粒度指标，供 `l200d_acc` 使用。 |
| `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` | US/EU 累计与 SG 同步承接表 | 本需求开发资产；新增非 UV 指标的 `l200d_` / `l199d_` 累计字段。 |
| `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | TTSA Daily Query Dataset 主事实底表 | 本需求开发资产；ROW 从 `pv_detail` 聚合，US/EU 从 `l200d_acc` 差分，新增 EUI 指标字段。 |
| `TTSA Daily Query Dataset(Global,UTC0)` / dataset `1252739` | 业务消费数据集 | 后续开发资产；透出新增指标，并将 `search_cnt` / `active_search_cnt` / `search_uv` 处理为 dataset 层复用或别名。 |

`candidate_wiki_pages`：

| Page | Used for |
| - | - |
| `wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md` | 数据集模型、主事实表和维表关系。 |
| `wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | 当前 query daily 到 dataset 的生产血缘。 |
| `wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md` | 目标底表、分区、直接上游、dataset 下游。 |
| `wiki/search/tables/dwd-overseas-search-pv-detail-daily-utc0.md` | search_id 明细粒度、三机房 caveat、与 query daily / DWI 的关系。 |
| `wiki/search/tables/dwi-search-traffic-query-stats-di-utc0.md` | US/EU DWI 承接层；当前仍为 partial，开发链接待 owner 回填。 |
| `wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md` | query label / intent 画像分支和 cross-region 汇聚方式。 |
| `wiki/search/tables/dim-search-session-info-di-utc0.md` | session 画像分支、三机房 local task 和 `session_sum` 上游。 |

`missing_evidence`：

| Missing item | Impact | Next action |
| - | - | - |
| `ad_dwi.dwi_search_traffic_query_stats_di_utc0` 官方开发入口 / DDL | 影响 G3 提交和字段类型确认。 | owner 回填 Coral / Dorado / Oceanus 链接；现阶段只基于已取回 US/EU SQL 和用户确认设计。 |
| `search_uv` 最终暴露名 | 现有底表已有 `detection_uv`，dataset 可别名为 `search_uv`；如新增物理字段会增加链路改动。 | 建议 dataset 层复用 `detection_uv` 作为 `search_uv`，G3 与业务确认展示名即可。 |
| `search_new_source` 枚举映射 | 入口类指标依赖枚举。 | G3 用样例数据验证枚举覆盖，并与 PRD 口径逐项对齐。 |
| 跨区 schema / replica / DECC 入口 | `pv_detail`、`l200d_acc` 是多机房 / 跨区链路，字段新增可能需要 schema 或同步配置变更。 | G3 按 `sourceRegionInfos`、replica / distcp 任务和 owner 链接确认，不在 G2 构造未核实 DECC 链接。 |

## 3. Playbook Triage

| Playbook | Status | Reason | Action for this Tech Design |
| - | - | - | - |
| `decc.md` | `relevant` | 多机房表和跨区承接链路新增字段，需要确认 schema / 同步变更入口。 | 写成 G3 待确认，不构造未核实 DECC 链接。 |
| `fabric.md` | `relevant` | 底表上线后需要 Aeolus / DataHub dataset 字段透出。 | 本轮只设计底表和 dataset 暴露，实际 dataset 配置放后续开发。 |
| `shuttle.md` | `relevant` | PRD 提到 `search_uv > 1000` 阈值。 | 用户已确认底表不做全行过滤；仅在暴露层作为敏感指标遮蔽规则。 |
| `traffic-transfer-truncation.md` | `relevant` | US/EU 通过 `l200d_acc` 和跨区同步进入 SG query daily。 | 沿现有链路扩字段，避免新增跨区 enrichment。 |
| `sensor.md` | `needs_evidence` | 上游字段传播可能需要等待 `pv_detail` / DWI / l200d 分区 ready。 | G3 排期时确认是否补 Hive Partition Sensor。 |
| `terminal.md` | `not_relevant` | 本需求不走 Terminal 字段开发入口。 | 跳过。 |
| `datapi.md` / `etl.md` / `traffic-dataset-fabric-model.md` | `not_relevant_or_later` | 当前不新增 DataPi / 新 ETL 注册；dataset 模型变更后续处理。 | 不阻塞本轮 Tech Design。 |

## 4. Implementation Gate Status

`development_carriers`：

| Carrier | Status | Development scope |
| - | - | - |
| `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0` / task `303018446` | `READY_WITH_TBD` | 在 `user_search` 分支从 `session_sum` 透传 / 映射 `is_search_after_feed`、`is_realizable_search`、`is_search_person`、`video_play_cnt`、`play_time_total`、`video_play_cnt_uniq`、`enter_personal_detail_cnt`、`enter_music_detail_cnt`、`enter_tag_detail_cnt`、`enter_product_detail_cnt`，最终 detail 字段命名按目标口径映射为 `total_play_cnt`、`total_duration`、`distinct_video_played_cnt` 等。 |
| `ad_dwi.dwi_search_traffic_query_stats_di_utc0` | `USER_CONFIRMED_WITH_TBD` | US/EU 从本区域 `pv_detail` 聚合新增 19 个非 UV query 粒度指标；`search_uv` 不在该层新增普通差分字段，优先沿用现有 `uid_sketch -> detection_uv` 链路。 |
| `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` / task `304648550` | `READY_WITH_TBD` | 对 19 个可加和指标新增 `l200d_` / `l199d_` 两组累计字段；不新增 `search_uv` 的 `l200d/l199d` 直接差分字段。 |
| `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` / task `304651960` | `READY_WITH_TBD` | 目标底表新增 19 个物理指标；ROW 从 `pv_detail` 聚合，US/EU 从 `l200d_acc` 差分；`search_uv` 复用现有 `detection_uv`，`search_cnt` 复用 `search_pv`，`active_search_cnt` 在 dataset 层派生。 |
| Dataset `1252739` | `LATER` | 底表上线后透出 19 个新增物理指标，并新增 / 复用 `search_cnt = sum(search_pv)`、`active_search_cnt = sum(if(is_active_search = 1, search_pv, 0))`、`search_uv = detection_uv`。 |

`source_of_truth`：

| Metric group | Source of truth | Join / aggregation principle |
| - | - | - |
| 入口类指标 | `pv_detail.search_new_source`，字段原始来源为 `session_sum.new_source` | 不新增来源；在 query daily / DWI 中基于现有 `search_new_source` 枚举按目标粒度条件聚合。 |
| session 标记类指标 | `session_sum.is_search_after_feed`、`session_sum.is_realizable_search`、`session_sum.is_search_person` 经 `pv_detail` 透传 | `pv_detail` 先保持 search_id 粒度，ROW 和 US/EU 在既有聚合层转成 query 粒度计数。 |
| 行为消费类指标 | `session_sum.video_play_cnt`、`play_time_total`、`video_play_cnt_uniq`、`enter_*_detail_cnt` 经 `pv_detail` 透传 / 映射 | 避免新增 `doc_sum` join；`session_sum` 已是 `pv_detail` 当前直接上游，符合不新增来源约束。 |
| `search_cnt` | `query_daily.search_pv` | 不新增物理字段，dataset 层别名 / 指标复用。 |
| `active_search_cnt` | `query_daily.search_pv` + `is_active_search` | 不新增物理字段，dataset 层条件聚合。 |
| `search_uv` | 现有 `query_daily.detection_uv` / `l200d_acc` sketch 链路 | 不做 `l200d_search_uv - l199d_search_uv` 普通差分；dataset 层展示名可映射为 `search_uv`。 |

`validation_plan`：

| Check | Grain | Expected |
| - | - | - |
| 字段存在性 | `pv_detail` / DWI / `l200d_acc` / `query_daily` schema | 物理新增字段只出现在需要承接的层；dim 表不新增指标字段。 |
| 上游字段映射 | `session_sum -> pv_detail` at `p_date, zone, search_id` | 新增字段与 `session_sum` 对齐，空值率和过滤差异可解释。 |
| ROW 对数 | query daily 粒度 | ROW 分区目标表新增指标与 `pv_detail` 源聚合一致。 |
| US/EU 对数 | DWI / l200d / query daily 粒度 | DWI 源聚合、l200d 累计和 query daily 差分一致；UV 走现有 `detection_uv` 逻辑。 |
| 存量回归 | `p_date, zone` | `search_pv`、`ad_request_pv`、`show_valid_pv`、cost、show/click/convert 等存量指标不变。 |
| Dataset 验收 | dataset 查询粒度 | 19 个新增指标、`search_cnt`、`active_search_cnt`、`search_uv` 与底表 / 计算口径一致，brand / category join 不放大。 |

## 5. Draft Notes

<title>Tech Design - EUI Search 指标补齐到 TTSA Daily Query Dataset</title>

Author: <cite type="user" user-id="ou_5fd5176823da8e31ef63b16c7a38e5de" user-name="李卓芮"></cite>

Reviewer / Owner: TBD

Created Date: 2026-08-25

Last Modified Date: 2026-08-27

PRD: [https://bytedance.larkoffice.com/wiki/VHYXw5vjQiVl8ZkFUm3c0DXXnbe](https://bytedance.larkoffice.com/wiki/VHYXw5vjQiVl8ZkFUm3c0DXXnbe)

# BackGround

EUI Search 看板和 Daily Keyword Search 需要恢复稳定、可维护的 query 日粒度数据供给，当前缺口集中在搜索入口、看后搜、可变现 / 搜内容、播放消费和详情页进入等指标。基于现有 Search Ads&Organic Query / TTSA Daily Query Dataset 消费入口，本设计补齐 EUI 需要的指标暴露，并保持既有 query、国家、brand、category 等分析维度可用。

交付：

- 在 Search Ads&Organic Query / TTSA Daily Query Dataset 中补齐 EUI Search / Daily Keyword Search 所需指标。
- 保留现有 query、country、search tab、active search、app、brand、category 等维度分析能力。
- 敏感指标按 `search_uv > 1000` 阈值在暴露层遮蔽；底表不按 `search_uv > 1000` 全行过滤；本轮不做历史回溯。

# Research

| 飞书文档 | 简要说明 |
| - | - |
| [EUI 字段分析表](https://bytedance.larkoffice.com/wiki/Mk83wtAJKiaTZHkQVG2c2H8OnVb?sheet=wJgBzq) | 用于识别 PRD 维度覆盖情况和 EUI 缺失指标清单。 |
| [EUI Search 方案白板](https://bytedance.larkoffice.com/wiki/LyJRwBToXi3mBHk5ksxccgbenxg) | 用于补充“不新建数据源，复用现有 query traffic 链路”的方案背景。 |

# Data Models

## 血缘图

```mermaid
flowchart TD
    classDef modify fill:#FFF4E5,stroke:#EF6C00,stroke-width:1.5px,color:#111
    classDef source fill:#F5F5F5,stroke:#9E9E9E,stroke-width:1.2px,color:#111
    classDef dataset fill:#FFF4E5,stroke:#EF6C00,stroke-width:1.5px,color:#111

    session_sum["dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d（SLA:未知）"]:::source
    pv_detail["ad_dwd.dwd_overseas_search_pv_detail_daily_utc0（SLA:未知）"]:::modify
    dim_session["ad_dim.dim_search_session_info_di_utc0（SLA:未知）"]:::source
    query_info["ad_dwa.dwa_search_traffic_query_info_di_utc0（SLA:未知）"]:::source
    dwi_query["ad_dwi.dwi_search_traffic_query_stats_di_utc0（SLA:未知）"]:::modify
    l200d["ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0（3机房 + 同步任务，SLA:未知）"]:::modify
    query_daily["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0（SLA:未知）"]:::modify
    doc_sum["dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d（SLA:未知）"]:::source
    brand_mapping["ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0（SLA:未知）"]:::source
    category["brand_ads.ttsa_query_category_industry_cls_result（SLA:未知）"]:::source
    dataset["TTSA Daily Query Dataset(Global,UTC0) / dataset 1252739（SLA:T-2）"]:::dataset

    session_sum --> pv_detail
    session_sum --> dim_session
    dim_session --> query_info
    query_info --> dwi_query
    query_info --> query_daily
    pv_detail --> dwi_query
    pv_detail --> query_daily
    dwi_query --> l200d
    l200d --> query_daily
    doc_sum --> dwi_query
    doc_sum --> query_daily
    query_daily --> dataset
    brand_mapping --> dataset
    category --> dataset
```

说明：图中 `doc_sum` 只表示现有生产链路里的 `ai_search_*` 存量来源，不参与本需求新增 EUI 指标开发；本需求不新增 `doc_sum` 依赖。`dim_search_session_info -> query_info` 是现有 query label / intent 维度分支，不作为新增指标承载层。

## Tables&Datasets

### `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0`

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| ROW / US / EU | UTC0 | `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0` | [Dorado / Oceanus node t303018446](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/t303018446?project=global_1156)；SG local task `303018446` | 存量 DWD 明细表补充 EUI 原子字段 | 生产 SQL 已直接读取 `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`。本轮只在现有 `user_search` 分支透传 / 映射字段，不新增来源：`is_search_after_feed`、`is_realizable_search`、`is_search_person`、`video_play_cnt -> total_play_cnt`、`play_time_total -> total_duration`、`video_play_cnt_uniq -> distinct_video_played_cnt`、`enter_personal_detail_cnt`、`enter_music_detail_cnt`、`enter_tag_detail_cnt`、`enter_product_detail_cnt`。该表保持 search_id 粒度，字段新增需确认三机房 schema / replica / distcp 影响；当前未核到 DECC dataId，不构造 DECC 链接。 |

### `ad_dwi.dwi_search_traffic_query_stats_di_utc0`

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| US / EU local | UTC0 | `ad_dwi.dwi_search_traffic_query_stats_di_utc0` | 开发链接待 owner / 平台补证；本地已取得 US/EU SQL 快照，wiki 资产页为 partial | 存量 DWI query 统计承接层新增字段 | 从本区域 `pv_detail` 聚合新增 19 个 query 粒度可加和指标：`after_feed_search_cnt`、`recom_search_cnt`、`keyword_search_cnt`、`comment_related_search_cnt`、`comment_highlighted_search_cnt`、`feedbar_search_cnt`、`rs_search_cnt`、`cs_search_cnt`、`sug_search_cnt`、`normal_and_sug_search_cnt`、`realizable_search_cnt`、`search_content_search_cnt`、`total_play_cnt`、`total_duration`、`distinct_video_played_cnt`、`enter_personal_detail_cnt`、`enter_music_detail_cnt`、`enter_tag_detail_cnt`、`enter_product_detail_cnt`。`search_uv` 不在该层新增普通差分字段，沿用现有 `uid_sketch -> detection_uv` 链路；既有 `ai_search_*` 逻辑保持不变。 |

### `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0`

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| US / EU local + SG sync carrier | UTC0 | `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` | [Dorado / Oceanus node NizPw8d7e](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/NizPw8d7e?project=global_1156)；local task `304648550` | 存量累计表新增字段 | 为 DWI 新增的 19 个可加和指标增加 `l200d_` / `l199d_` 两组累计字段，供 SG `query_daily` 使用 `l200d - l199d` 产出 US/EU 当日值。不新增 `search_uv` 的 `l200d/l199d` 普通差分字段，因为去重 UV 需要沿用现有 sketch / detection 逻辑。字段新增需复核 cross-region union 和 schema 同步影响。 |

### `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| SG / Global table；分区 `zone=row/eu/us` | UTC0 | `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | [Dorado / Oceanus Global node N08nd4zd9](https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N08nd4zd9?project=global_1156)；regional task `304651960` | 存量 query daily 底表新增 EUI 指标字段 | 新增 19 个物理指标字段，与 DWI 非 UV 指标同名。ROW 分区从 `pv_detail` 按现有目标粒度聚合；US/EU 分区从 SG 已同步的 `l200d_acc` 做差分承接。`search_uv` 复用现有 `detection_uv`，`search_cnt` 复用 `search_pv`，`active_search_cnt` 留在 dataset 层由 `is_active_search + search_pv` 派生。底表不执行 `search_uv > 1000` 全行过滤。 |

### `TTSA Daily Query Dataset(Global,UTC0)` / dataset `1252739`

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| SG | UTC0 | `TTSA Daily Query Dataset(Global,UTC0)` / DataHub `Search Ads&Organic Query` | [Aeolus dataset 1252739](https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1252739?appId=801258&belong=1) | 存量 dataset 指标暴露与别名配置 | 底表上线后透出 19 个新增物理指标；新增 / 复用 3 个 dataset 指标：`search_cnt = sum(search_pv)`、`active_search_cnt = sum(if(is_active_search = 1, search_pv, 0))`、`search_uv = detection_uv`。PRD 维度当前 dataset 已覆盖，不新增底表维度；保留现有品牌维表和 category 维表。敏感指标在 dataset / dashboard 暴露层按 `search_uv > 1000` 遮蔽。 |

## 新增字段口径 / 指标口径

| Type | Name | Description | Data Source | Calculation Logic |
| - | - | - | - | - |
| metric | `search_cnt` | 搜索次数 | `query_daily.search_pv` | 不新增物理列；dataset 层复用 `sum(search_pv)`。 |
| metric | `active_search_cnt` | 主动搜索次数 | `query_daily.search_pv` + `is_active_search` | 不新增物理列；dataset 层用 `sum(if(is_active_search = 1, search_pv, 0))` 或等价过滤聚合。 |
| metric | `search_uv` | 搜索 UV | `query_daily.detection_uv` | 不新增物理 UV 差分链路；dataset 层将现有 `detection_uv` 暴露 / 别名为 `search_uv`，G3 验证与业务口径一致。 |
| metric | `after_feed_search_cnt` | 看后搜搜索次数 | `pv_detail.is_search_after_feed`，原始来源 `session_sum.is_search_after_feed` | `count(if(is_user_search = 1 and is_search_after_feed = 1, search_id, null))`，按 query daily 粒度聚合。 |
| metric | `recom_search_cnt` | 猜你想搜入口搜索次数 | `pv_detail.search_new_source`，原始来源 `session_sum.new_source` | `count(if(is_user_search = 1 and search_new_source = 'recom_search', search_id, null))`。 |
| metric | `keyword_search_cnt` | 默认词 / 关键词入口搜索次数 | `pv_detail.search_new_source` | 按 PRD / owner 确认的 keyword 入口枚举聚合，候选为 `default_search_keyword`。 |
| metric | `comment_related_search_cnt` | 评论相关词入口搜索次数 | `pv_detail.search_new_source` | `count(if(is_user_search = 1 and search_new_source = 'comment_related_search', search_id, null))`。 |
| metric | `comment_highlighted_search_cnt` | 评论高亮词入口搜索次数 | `pv_detail.search_new_source` | `count(if(is_user_search = 1 and search_new_source = 'comment_highlighted_words', search_id, null))`。 |
| metric | `feedbar_search_cnt` | Feedbar 入口搜索次数 | `pv_detail.search_new_source` | `count(if(is_user_search = 1 and search_new_source = 'related_search_anchor_v2', search_id, null))`。 |
| metric | `rs_search_cnt` | Related Search 入口搜索次数 | `pv_detail.search_new_source` | `count(if(is_user_search = 1 and search_new_source = 'related_search_keyword', search_id, null))`。 |
| metric | `cs_search_cnt` | Click Recommendation 入口搜索次数 | `pv_detail.search_new_source` | `count(if(is_user_search = 1 and search_new_source = 'click_recom', search_id, null))`。 |
| metric | `sug_search_cnt` | Sug 入口搜索次数 | `pv_detail.search_new_source` | `count(if(is_user_search = 1 and search_new_source = 'search_sug', search_id, null))`。 |
| metric | `normal_and_sug_search_cnt` | 普通搜索 + Sug 搜索次数 | `pv_detail.search_new_source` | `count(if(is_user_search = 1 and search_new_source in ('normal_search','search_sug'), search_id, null))`；是否包含 `search_history` 等现有 active source 枚举需 G3 与 owner 确认。 |
| metric | `realizable_search_cnt` | 可变现搜索次数 | `pv_detail.is_realizable_search`，原始来源 `session_sum.is_realizable_search` | `count(if(is_user_search = 1 and is_realizable_search = 1, search_id, null))`。 |
| metric | `search_content_search_cnt` | 搜内容搜索次数 | `pv_detail.is_search_person`，原始来源 `session_sum.is_search_person` | `count(if(is_user_search = 1 and coalesce(is_search_person, 0) = 0, search_id, null))`；搜内容边界以 PRD / owner 确认为准。 |
| metric | `total_play_cnt` | 搜索后播放次数 | `pv_detail.total_play_cnt`，原始来源 `session_sum.video_play_cnt` | 按 query daily 粒度 `sum(total_play_cnt)`。 |
| metric | `total_duration` | 搜索后播放时长 | `pv_detail.total_duration`，原始来源 `session_sum.play_time_total` | 按 query daily 粒度 `sum(total_duration)`。 |
| metric | `distinct_video_played_cnt` | 搜索后播放去重视频数 | `pv_detail.distinct_video_played_cnt`，原始来源 `session_sum.video_play_cnt_uniq` | 按 query daily 粒度 `sum(distinct_video_played_cnt)`；该字段在 `session_sum` 已是 search_id 下去重视频数。 |
| metric | `enter_personal_detail_cnt` | 搜索后进入个人主页次数 | `pv_detail.enter_personal_detail_cnt`，原始来源同名 `session_sum` 字段 | 按 query daily 粒度求和。 |
| metric | `enter_music_detail_cnt` | 搜索后进入音乐详情页次数 | `pv_detail.enter_music_detail_cnt`，原始来源同名 `session_sum` 字段 | 按 query daily 粒度求和。 |
| metric | `enter_tag_detail_cnt` | 搜索后进入 tag 详情页次数 | `pv_detail.enter_tag_detail_cnt`，原始来源同名 `session_sum` 字段 | 按 query daily 粒度求和。 |
| metric | `enter_product_detail_cnt` | 搜索后进入商品详情页次数 | `pv_detail.enter_product_detail_cnt`，原始来源同名 `session_sum` 字段 | 按 query daily 粒度求和。 |

敏感指标暴露规则：需要受阈值保护的指标在 dataset / dashboard 层使用 `CASE WHEN search_uv > 1000 THEN metric ELSE NULL END` 或等价配置遮蔽；该规则不改变底表粒度，也不删除低 UV query 行。

# Test Case

- 字段传播测试：按 `${date}` 分别检查 `session_sum -> pv_detail -> dwi_query_stats -> l200d_acc -> query_daily` 的新增字段存在性、类型和非空率；确认 `dim_search_session_info` 不新增指标字段。
- ROW 对数：用 `pv_detail` 在 `zone='row'` 按 `query, search_tab, is_active_search, country_code, app_code` 聚合新增指标，对比 `query_daily` ROW 分区结果。
- US/EU 对数：用 US/EU 本地 DWI 聚合值对比本地 `l200d_acc` 当日累计增量，再对比 SG `query_daily` 的 `zone='us'/'eu'` 差分结果。
- 粒度唯一性检查：新增指标源聚合结果与目标表均按 `p_date, zone, query, search_tab, is_active_search, country_code, app_code` 唯一，join / union 后行数不放大。
- 口径回归：上线前后对既有 `search_pv`、`ad_request_pv`、`show_valid_pv`、cost、show/click/convert、brand、category 字段做抽样和汇总回归，预期无变化。
- Dataset 验收：dataset 查询结果与 Hive 底表 / 计算口径一致；`search_cnt = search_pv`，`active_search_cnt` 只统计 `is_active_search = 1`，`search_uv` 与 `detection_uv` 一致或差异有 owner 确认。

```sql
-- 粒度唯一性检查
SELECT p_date, zone, query, search_tab, is_active_search, country_code, app_code, COUNT(*) AS row_cnt
FROM ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0
WHERE p_date = '${date}'
GROUP BY p_date, zone, query, search_tab, is_active_search, country_code, app_code
HAVING row_cnt > 1;

-- search_cnt 复用 search_pv；search_uv 复用 detection_uv
SELECT p_date, zone, SUM(search_pv) AS search_cnt, SUM(detection_uv) AS search_uv
FROM ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0
WHERE p_date = '${date}'
GROUP BY p_date, zone;
```

# Backfill

TBD

## 6. Review Checklist Result

| Check | Status | Result |
| - | - | - |
| Problem / goal / non-goal | `pass` | 问题、目标和非目标已明确：存量底表补指标，不新建业务数据集，不新建 enrichment 中间表，不新增 `doc_sum` 作为 EUI 指标来源。 |
| Owner | `warn` | Author 已按用户指定为 `@lizhuorui.7716`；最终 reviewer 可在 CR 前补齐。 |
| Architecture | `pass` | 已按 wiki / SQL 纠正为 `session_sum -> pv_detail -> ROW query_daily / US-EU DWI -> l200d -> query_daily -> dataset`；`dim -> query_info` 只作为现有标签维度分支。 |
| Interface / schema | `tbd` | `pv_detail` 新增 10 个 search_id 粒度字段，DWI / query daily 新增 19 个 query 粒度物理指标，l200d 新增 38 个累计字段；正式 DDL / schema 工单待 G3。 |
| Data / freshness | `tbd` | 多机房字段承接与 `l200d_acc` 字段同步需 G3 前确认。 |
| Failure / duplicate | `pass` | 通过先聚合到目标粒度再进入下游，避免明细 join 放大。 |
| Security / compliance | `pass` | `search_uv > 1000` 仅在暴露层遮蔽，不改底表过滤。 |
| Testing | `pass` | Test Case 已覆盖字段传播、ROW 对数、US/EU 对数、粒度唯一、存量回归和 dataset 验收。 |

## Final Tech Design Link / Write Verification

正式线上 Tech Design：https://bytedance.larkoffice.com/wiki/FbeuwVBRIiSzfIkI0F3cab2knec

线上写入校验：2026-08-27 已覆盖写入 revision `116`；线上正文已同步本轮复查后的“不新增数据源、`pv_detail` 直接承接 `session_sum` 原子字段、`doc_sum` 仅保留为存量 `ai_search_*` 背景、`search_uv` 复用现有 `detection_uv`”方案。

## Change Log

| Date | Change |
| - | - |
| 2026-08-25 | 按用户确认从“新建表/数据集”改为“存量 TTSA 底表补指标”；明确 `search_uv > 1000` 不执行、旧 SQL-only 5 指标不兼容；生成本地 G2 工作文档。 |
| 2026-08-25 | 更新本地 G2 状态为 READY；记录本地 checker 已通过，正式 G2 仍等待线上 Tech Design 目标与写入授权。 |
| 2026-08-25 | 用户提供线上 Tech Design 链接和作者；已写入线上文档并回填写入校验。 |
| 2026-08-26 | 按用户反馈合并 producer task 与输出 Hive 表表达：二者是同一套生产链路，不再在 checklist 和血缘图中画成两个独立节点。 |
| 2026-08-26 | 按用户多机房反馈重做方案：废弃 SG 任务直接读 `US./EU2.dw_ies_search.*` 的实现，改为区域 enrichment 本地聚合、US/EU 同步到 SG、query daily join SG 收口表。 |
| 2026-08-26 | 按用户最新白板方案再次收敛：不新建 enrichment 表，直接在 query daily producer 中聚合 join session / doc 上游；Tables & Datasets 补字段清单和开发链接，Test Case 按开发步骤重排。 |
| 2026-08-26 | 按用户确认补入 `ad_dwi.dwi_search_traffic_query_stats_di_utc0`：本地 wiki 已 partial ingest，Tech Design 将其作为存量 DWI query 承接层纳入血缘和开发步骤，同时保留平台 metadata / producer SQL 待补证 caveat。 |
| 2026-08-27 | 按用户要求精简 BackGround 交付为 PRD 业务可见结果；同步修改 `g2-tech-design` skill 和模板，要求 BackGround 不写实现资产 / 任务 / DDL / 同步方案。 |
| 2026-08-27 | 本轮对照 wiki 和线上 SQL 重新复查血缘：修正为 `pv_detail` 直接承接 `session_sum` 原子字段；`dim_search_session_info` 只保留为 `query_info` 维度分支；`doc_sum` 只保留为现有 `ai_search_*` 背景，不作为本需求新增指标来源；`search_uv` 复用现有 `detection_uv`。 |
