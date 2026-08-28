---
artifact_status: DRAFT
artifact_type: tech_design_working_doc
requirement_id: test
topic_slug: eui-search-daily-keyword-search
---

# 开发文档-eui-search-daily-keyword-search-codex

## Current Summary

本次是用户点名的 G2 预跑，按 `requirement/test` 现有 G1 材料和本地 wiki 证据推进；前置 G1 在 state 中仍保持等待人工确认，不记录为通过。

G2 当前结论：需求方向可以形成存量改造 Tech Design 骨架，核心路线是不新建 Hive 表或 Dataset，在现有 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`、`TTSA Daily Query Dataset(Global,UTC0)` 和 DataHub `Search Ads&Organic Query` 上补齐业务看数能力。但正式 G2 仍被 P0 阻塞：缺线上 Tech Design 目标、写入授权、作者、reviewer / owner，以及 G1 整体验收记录。

## 0. Project Skill Inventory

| Skill | Reason used / skipped | Action |
| - | - | - |
| workflow-agent-development | 当前主流程调度；用户点名跑 G2 时允许按现有材料预跑，前置保持 waiting_human。 | read / apply |
| g2-tech-design | 当前 G2 主 skill；用于维护本地工作文档并在 P0 闭合后写线上 Tech Design。 | read / apply |
| g1-demand-analysis-and-clarification | 提供已生成的需求路线、playbook list 和 checklist；当前未获用户整体验收。 | read |
| pipeline-painting | G2 正式写线上 Tech Design 前需要生成或 QA 血缘图；当前因 P0 未闭合未调度。 | skipped |
| datapi-metadata-query | 若后续需要 DataPi / dataset 字段真实口径可调度；当前先使用 G1 已沉淀的 Aeolus / Coral 摘要与 wiki。 | skipped |
| ncmd-dw-code-review | G3/G4 前审查 SQL / DDL / Dorado 改动时再调度。 | skipped |

## 1. P0 Boundary Status

| Slot | Status | Evidence / Source | Next action |
| - | - | - | - |
| action_mode | resolved | G2 skill 固定要求 `online_tech_design`。 | 后续必须写入线上 Feishu/Lark Tech Design，不能以本地文档完成 G2。 |
| demand_analysis_approval | missing | `state.json` 中 G1 gate 仍为 `NEEDS_HUMAN`；P01 已改为 plan step `WAITING_HUMAN`。G1 handoff 的 `status_suggestion=PASS` 不是用户整体验收。 | 需要用户明确确认 G1 checklist / 方案可以进入正式 G2。 |
| online_doc_target | missing | 当前工作区未提供线上 Tech Design 文档链接或创建位置。 | 需要用户给出要写入的 Feishu/Lark Tech Design 链接，或明确创建位置。 |
| write_permission | missing | 用户说“跑 G2 内容”，不足以授权写线上文档。 | 需要用户明确授权创建/更新线上 Tech Design。 |
| topic | resolved | `demand-analysis-checklist.md` 标题和 G1 handoff：EUI Search + Daily Keyword Search 合并重建。 | 使用 slug `eui-search-daily-keyword-search`。 |
| business_scope | resolved | `demand-analysis-checklist.md` frontmatter `business_direction: search`；`playbook-list.json` 只扫描 `wiki/search`。 | 业务边界为 `search`。 |
| source_set | partial | 已使用 `requirement/test/demand-analysis-checklist.md`、`playbook-list.json`、`P01-handoff.md` 和本地 `wiki/search` 相关页面。 | 需要正式 G2 前确认 PRD 链接仍以用户最初给出的 Lark wiki 为权威来源，并补线上 Tech Design 目标。 |
| author | missing | 当前工作区未记录正式作者。 | 需要用户给出作者或允许用当前用户身份。 |
| reviewer_or_owner | missing | Dataset owner 从 wiki 可见为 `gezhipeng` / Search Ads DE，但未等同于本次 reviewer。 | 需要用户确认 reviewer / owner / 验收负责人。 |
| lineage_diagram_requirement | required | G2 skill 默认要求血缘图；已有 pipeline wiki 可支撑草图。 | P0 闭合后调度 `pipeline-painting` 生成/QA 可发布血缘图。 |

## 2. Wiki Context Pack

| Item | Required content |
| - | - |
| business_scope | `search`。不进入其他业务方向，不读取 `row/` 或 `requirements/`。 |
| source_set | `requirement/test/demand-analysis-checklist.md`、`requirement/test/playbook-list.json`、`requirement/test/node-runs/P01-handoff.md`、下方 `Wiki Related Pages`。 |
| touched_assets | 表：`ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`；Dataset：`TTSA Daily Query Dataset(Global,UTC0)`；消费入口：DataHub Common / `Search Ads&Organic Query`。 |
| candidate_wiki_pages | See `Wiki Related Pages`; one row per wiki page. |
| missing_evidence | 线上 Tech Design 目标、写入授权、作者、reviewer、query daily 生产 SQL、字段类型与 comments、DECC / sourceRegionInfos、dataset 字段配置入口、DataHub 展示配置、回溯范围。 |
| assumptions | G1 已将路线收敛为存量开发，但 state 中尚未保存用户对整份 G1 的批准；因此本 G2 只能预跑，不能标 READY。 |

### Wiki Related Pages

| Wiki Page | Page Type | Relevance | Used For | Status |
| - | - | - | - | - |
| `wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md` | dataset | high | 目标 Dataset、Dataset ID `1252739`、SLA `T-2`、source nodes、DataHub 展示名。 | read |
| `wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md` | table | high | 主表承载点、粒度、分区 `p_date/zone`、Oceanus Global 开发节点 `N08nd4zd9`、直接下游 Dataset。 | read |
| `wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | pipeline | high | 现有 query daily -> TTSA Dataset 血缘；用于判断是否走存量链路。 | read |
| `wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md` | table | high | doc 行为指标来源，包含播放、跳转、搜人/搜内容等候选指标输入；粒度是 doc / `uniq_id`。 | read |
| `wiki/search/tables/dwm-impr-mt-search-session-1d.md` | table | high | session 侧 `is_search_after_feed`、`search_id`、query、入口、app、国家等来源；存在无 `zone` 分区和跨区 caveat。 | read |
| `wiki/search/tables/dwd-search-query-brand-di.md` | table | medium | 品牌维度补充来源；低 PV query 未命中时应保留主表行。 | read |
| `wiki/search/playbooks/fabric.md` | playbook | high | Dataset 字段/指标新增必须引用目标模型可见字段；缺字段先补底表/模型。 | read |
| `wiki/search/playbooks/traffic-dataset-fabric-model.md` | playbook | high | 将指标分为纯广告、流量、混合派生，防止把 Search PV / UV 误迁到广告侧。 | read |
| `wiki/search/playbooks/decc.md` | playbook | medium | 涉及跨 VGeo / DES-HDFS / DECC schema 字段变更时，需要核 sourceRegionInfos、DataVersion、审批和 apply。 | read |
| `wiki/search/playbooks/traffic-transfer-truncation.md` | playbook | medium | Query 类数据集在 TTP / EU 有 UV 阈值和截断风险，`search_uv` 需标明可信边界。 | read |

## 3. Playbook Triage

| Playbook | Status | Reason | Action for this Tech Design |
| - | - | - | - |
| `wiki/search/playbooks/fabric.md` | relevant | 目标消费层是 Aeolus / DataHub Dataset，新增字段表达式不能引用模型外字段。 | 正式设计中先补主表或 dataset source node，再配置 dataset 字段。 |
| `wiki/search/playbooks/traffic-dataset-fabric-model.md` | relevant | 本需求包含 Search PV / UV、入口类流量和 Dataset 指标暴露；需按来源拆分。 | 流量指标保留在 query daily / search traffic 链路，不迁到广告 view。 |
| `wiki/search/playbooks/decc.md` | needs_evidence | 主表是 `p_date + zone` Global DWA 表，新增字段可能触发跨机房 / schema / DECC。 | 正式 G2 前核 producer `sourceRegionInfos` 和是否需要 DECC schema ticket。 |
| `wiki/search/playbooks/traffic-transfer-truncation.md` | relevant | `search_uv` / Query 数据集在跨机房与 UV 阈值下存在截断风险。 | Tech Design 要把 UV 绝对值可信度、阈值和回卷验证写清楚。 |
| `wiki/search/playbooks/shuttle.md` | needs_evidence | 如果输出走 Shuttle / routine dataset / TTP 合规取数，要检查 `detection_uv` 与 DECC schema。 | 当前未直接设计 Shuttle；如后续要用 Shuttle 做 ground truth 或跨区输出，需要再核。 |
| `wiki/search/playbooks/etl.md` | relevant | 存量 ETL 字段新增需要核字段来源、聚合和回卷。 | G3/G4 前必须拿到生产 SQL / DDL / 字段 comments。 |

## 4. Implementation Gate Status

| Slot | Status | Evidence / Source | Next action |
| - | - | - | - |
| development_carriers | partial | G1 指向存量主表 + 存量 Dataset + DataHub 入口；主表 wiki 给出 Oceanus Global node `N08nd4zd9`。 | 正式 G2 前补 dataset / DataHub 配置入口和 owner 确认。 |
| source_of_truth | partial | G1 checklist 将 doc 表作为播放/跳转/搜人/搜内容指标来源，将 session 表作为看后搜来源，将 query daily 主表作为最终承载。 | 核 query daily 生产 SQL 是否已经在现有 pipeline 内可读到 session 侧 `is_search_after_feed`；否则该指标会触发“是否新增来源”的约束冲突。 |
| validation_plan | draft | G1 要求 G2 对生产 SQL、join key、跨区同步、UV 阈值和回溯做只读核验。 | G4 前落 SQL：字段存在性、join 唯一性、回卷 search_pv、UV 阈值、dataset 暴露一致性。 |
| touched_assets | resolved | 主表、TTSA Dataset、DataHub Common / Search Ads&Organic Query。 | 不新建 Hive 表或 Dataset。 |
| physical_schema_change | missing | 需要新增指标字段，但当前没有最终字段名、类型、comments、DDL 片段。 | 正式 G2 前补字段清单和表结构变更策略。 |
| decc_schema_ticket | missing | 主表 wiki 未核到 DECC 工单；DECC playbook 要求字段变更核 sourceRegionInfos / DataVersion。 | 正式 G2 前只读核 producer task / sourceRegionInfos；若需要 schema ticket，由 owner 创建并回填链接。 |
| cross_region_sync | TBD | 主表有 `zone=row/eu/us`；doc/session/brand 来源存在不同 region caveat。 | 需要核新增字段在 ROW / EU / US 的可用性和同步路径。 |
| downstream_exposure | partial | Dataset wiki 记录 Dataset ID `1252739`，DataHub 展示名 `Search Ads&Organic Query`。 | 正式 G2 需补 dataset 字段配置、DataHub 展示/别名和验收入口。 |
| backfill_rollout | TBD | 需求是数据集合并重建，历史可用性通常需要回溯，但当前未给出日期范围。 | 需要用户/PRD 确认回溯区间；上线后如需补数进入 G5。 |

## 5. Draft Notes

### 预跑设计骨架，非最终 reviewer-facing Tech Design

#### BackGround draft

EUI Search 和 Daily Keyword Search 需要统一到现有 Search query daily 看数入口，让业务能够在 DataHub Common / `Search Ads&Organic Query` 中按 query、国家、入口、app、分类和品牌维度观察搜索次数、UV、主动搜索、看后搜、播放和跳转类指标。

交付：

- 在现有 `TTSA Daily Query Dataset(Global,UTC0)` / DataHub `Search Ads&Organic Query` 中补齐 EUI Search 与 Daily Keyword Search 需要的核心查询指标和展示字段。
- 保持现有 query / country / search tab / app / category / brand 等维度可用，不新增业务 Dataset 或新看板入口。

#### Data Models draft

```mermaid
flowchart TD
    doc["dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d（SLA:未知）"]
    session["dw_ies_search.dwm_impr_mt_search_session_1d（SLA:未知）"]
    brand["ad_search.dwd_search_query_brand_di（SLA:未知）"]
    category["brand_ads.ttsa_query_category_industry_cls_result（SLA:未知）"]
    main["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0（SLA:未知）"]
    dataset["TTSA Daily Query Dataset(Global,UTC0)（SLA:T-2）"]
    datahub["DataHub Common / Search Ads&Organic Query（SLA:未知）"]
    doc --> main
    session --> main
    brand --> dataset
    category --> dataset
    main --> dataset --> datahub
```

注意：这是本地预跑草图；正式线上 Tech Design 需要通过 `pipeline-painting` / painting-blood 生成或 QA 可发布血缘图，并确认 session 是否属于既有 query daily pipeline 内来源。

#### Tables&Datasets draft

### `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| Global / `zone=row,eu,us` | UTC0 | `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N08nd4zd9?project=global_1156` | 修改存量主表生产逻辑，新增/补齐 EUI / Daily Keyword Search 所需指标字段。 | 以现有 query daily 主表作为唯一表层承载；doc 行为指标需从 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 先聚合到 query daily 粒度；看后搜与 search UV 需确认 session 侧来源是否属于既有 pipeline，避免违反“不引入新数据源”。字段类型、comments、DDL、DECC / schema 票据待补。 |

### `TTSA Daily Query Dataset(Global,UTC0)`

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| SG / DataHub | UTC0 | `TTSA Daily Query Dataset(Global,UTC0)` / Dataset ID `1252739` | `https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1252739?appId=801258&belong=1` | Dataset 字段透传、指标配置、展示名 / 别名配置。 | 复用现有 Dataset；`search_keyword` 用 `query` 展示名承接，`full_category` 由 `label_level1-5` 拼接或展示别名承接；新增指标只引用主表已上线字段或 Dataset source node 可见字段。 |

### `DataHub Common / Search Ads&Organic Query`

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| DataHub | UTC0 | `Search Ads&Organic Query` | `https://ttads-datahub-lark.tiktok-row.net/native/portal/19?id=2446` | 下游展示与验收入口配置。 | 不新建看板入口；字段上线后在现有 DataHub Common 节点中暴露 EUI / Daily Keyword Search 所需字段。 |

#### 新增字段口径 / 指标口径 draft

| Type | Name | Description | Data Source | Calculation Logic |
| - | - | - | - | - |
| dimension | `search_keyword` | 业务侧搜索词展示名。 | `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0.query` / TTSA Dataset `query` | Dataset 展示名/别名承接，不新增底表字段优先。 |
| dimension | `full_category` | EUI 分类完整路径。 | TTSA Dataset `label_level1-5` | `concat(label_level1, '/', label_level2, '/', label_level3, '/', label_level4, '/', label_level5)`；空值拼接规则待 G2 正式确认。 |
| metric | `search_cnt` | 搜索次数 / PV。 | 主表 `search_pv` | `sum(search_pv)`；用于回卷旧指标。 |
| metric | `search_uv` | 搜索设备 UV。 | session / doc 上游设备标识，最终落主表。 | 预期 `count(distinct device_id)`；需确认设备字段、UV 阈值、跨区策略，不能用 `detection_uv` 偷换。 |
| metric | `active_search_cnt` | 主动搜索次数。 | doc/session 上游主动搜索标识。 | `sum(if(is_active_search condition, 1, 0))`；字段来源待生产 SQL 复核。 |
| metric | `after_feed_search_cnt` | 看后搜搜索次数。 | `dw_ies_search.dwm_impr_mt_search_session_1d.is_search_after_feed` 或既有 query info/session 来源。 | session 粒度先聚合后回到 query daily；需要确认是否属于既有 pipeline 内来源。 |
| metric | `after_feed_active_search_cnt` | 看后搜中的主动搜索次数。 | session + active_search 标识。 | `sum(if(is_search_after_feed=1 and active_search condition, 1, 0))`；阈值/去重待核。 |
| metric | `recom_search_cnt` / `keyword_search_cnt` / `comment_related_search_cnt` / `comment_highlighted_search_cnt` / `feedbar_search_cnt` / `rs_search_cnt` / `cs_search_cnt` / `sug_search_cnt` / `normal_and_sug_search_cnt` | 入口类搜索 PV。 | doc/session 上游 `new_source` 或既有入口字段。 | 按枚举映射 `sum(if(new_source in (...), 1, 0))`；枚举清单待 PRD/生产 SQL 确认。 |
| metric | `realizable_search_cnt` / `search_person_search_cnt` / `search_content_search_cnt` | 可变现、搜人、搜内容搜索次数。 | `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 或 query daily 已有上游。 | 先在 doc/session 粒度聚合到 query daily 粒度，再透传 Dataset。 |
| metric | `total_play_cnt` / `total_duration` / `distinct_video_played_cnt` | 搜索结果播放行为。 | `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` | `sum(video_play_cnt)`、`sum(play_time_total)`、`count(distinct doc_id)`；doc 粒度需先聚合。 |
| metric | `enter_user_profile_cnt` / `enter_song_detail_cnt` / `enter_tag_detail_cnt` / `enter_product_detail_cnt` | 搜索后跳转详情次数。 | `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` | `sum(enter_*_detail_cnt)`；字段名和空值规则待核生产 SQL。 |

#### Test Case draft

- 字段存在性：核主表新增字段在 `p_date + zone` 三机房分区均可读，Dataset 字段配置只引用可见字段。
- 粒度安全：doc 表按 `search_id/query/country/app/search_tab/is_active_search/date` 等目标键先聚合，session 表按 `search_id` 或目标维度先聚合，避免 join 放大。
- 回卷验证：按同一天同维度回卷旧 `search_pv` / `search_cnt`，确认新增逻辑不改变已有核心指标。
- UV 可信度：对 `search_uv` 与 `detection_uv` 分开解释；按 `zone` 检查 TTP / EU 阈值、截断或 DP noise 风险。
- 下游验收：在 TTSA Dataset / DataHub `Search Ads&Organic Query` 中按 query、country、search_tab、app、category、brand 查询新增指标。

```sql
-- 示例骨架；正式 G4 前需替换成生产字段和业务日期
select
  p_date,
  zone,
  country_code,
  search_tab,
  app_code,
  sum(search_pv) as search_cnt,
  sum(search_uv) as search_uv
from ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0
where p_date = '<yyyymmdd>'
group by p_date, zone, country_code, search_tab, app_code;
```

#### Backfill draft

| 表名 | 运维链接（尽量提供） | 需要回溯多久 |
| - | - | - |
| `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/N08nd4zd9?project=global_1156` | 待确认：需用户/PRD 明确历史回溯范围 |
| `TTSA Daily Query Dataset(Global,UTC0)` | `https://aeolus-sg.tiktok-row.net/pages/dataManage/detail/1252739?appId=801258&belong=1` | 待确认：字段上线后是否需要历史刷新 |

### workflow_input_request

```text
workflow_input_request:
  from: g2-tech-design
  needed_input:
    - demand_analysis_approval
    - online_doc_target
    - write_permission
    - author
    - reviewer_or_owner
    - production_sql_or_owner_link
    - backfill_scope
  reason: G2 正式输出必须写入线上 Feishu/Lark Tech Design，并且当前设计存在 session 来源是否属于现有 query daily pipeline、DECC/schema、字段类型/comments 和回溯范围未闭合的问题；继续直接标 G2 PASS 会误导后续 G3/G4。
  expected_artifact: 用户确认 G1、提供线上 Tech Design 链接或创建位置、明确写入授权和 reviewer/owner；owner 或平台只读证据补齐生产 SQL / DECC / 回溯范围。
  question_payload:
    - slot: demand_analysis_approval
      question: 是否确认 `requirement/test/demand-analysis-checklist.md` 当前 G1 方案可以作为正式 G2 输入？
    - slot: online_doc_target
      question: G2 Tech Design 要写入哪个 Feishu/Lark 文档链接，或应该创建到哪个位置？
    - slot: write_permission
      question: 是否授权我创建/更新该线上 Tech Design？
    - slot: author
      question: Tech Design 作者写谁？
    - slot: reviewer_or_owner
      question: reviewer / owner / 验收负责人写谁？
    - slot: production_sql_or_owner_link
      question: 请提供 query daily 生产 SQL / MR / Dorado 节点 owner 线索，或确认允许我继续只读核验生产 SQL、DECC 和 sourceRegionInfos。
    - slot: backfill_scope
      question: 历史回溯范围是否有 PRD 指定日期；如果没有，是否只做上线后增量？
  blocks_drafting: true
```

## Final Tech Design Link / Write Verification

- Online Tech Design: TBD
- Write verification: 未写入线上文档；本次仅按用户点名预跑生成本地 G2 工作文档。

## Change Log

- 2026-08-27: 用户点名 G2 预跑；基于 G1 工作区和本地 wiki 证据生成 DRAFT 工作文档，列出正式 G2 的 P0 缺口和预跑设计骨架。
