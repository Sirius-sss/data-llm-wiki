---
artifact_status: READY
artifact_type: tech_design_working_doc
requirement_id: "intent 看板新增剔除 pseudo ads 外流 PVR 指标"
topic_slug: "intent-pseudo-outer-pvr"
---

# 开发文档-intent-pseudo-outer-pvr-codex

## Current Summary

G1 已由用户确认：按“先补 / 暴露两个 outer + excluding pseudo ads 分子字段，再新增 `Search Intent Analysis` / `Search Intent Dataset New SG` 的两个 PVR 指标”的路线继续。G2 已完成线上 Feishu/Lark Tech Design 写入，目标文档为 `https://bytedance.larkoffice.com/wiki/XVsXwW1FuilQLUkvNkBczfujnab`，回读 revision `3` 已确认标题、Author / Reviewer @人、关键指标、测试和回溯章节均已在线上可见。

关键技术判断：PRD 要新增的两个指标是混合派生 PVR 指标，分母沿用 dataset 的 `Search PV`，分子需要 outer + excluding pseudo ads 口径。最新只读核验显示 dataset / Hive 表已有首位 outer 剔 pseudo、Top4 outer 未剔 pseudo、Top4 剔 pseudo 但非 outer、Top6 shop outer 剔 pseudo等相邻字段，但未命中 `outer_ad_show_valid_pv_without_pseudo_ads` 与 `g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads` 两个完整分子。

## 0. Project Skill Inventory

| Skill | Reason used / skipped | Action |
| - | - | - |
| workflow-agent-development | 主流程调度，维护 `state.json`、plan step 和 gate 状态。 | read / update state via CLI |
| g1-demand-analysis-and-clarification | 已产出并经用户确认 G1 checklist。 | read |
| g2-tech-design | 当前 G2 主 skill；要求线上 Tech Design 目标与授权齐备后才能起草 / 写入评审正文。 | read / started |
| grilling | 如需统一提问，由 workflow 主流程承接；当前按用户“继续执行”先记录 P0 问题。 | skipped |
| pipeline-painting | Tech Design 最终需要血缘图；P0 未闭合前暂不调用。 | pending |
| datapi-metadata-query | 当前证据未指向必须查询 DataPi；若后续确认从 adlog / ETL 补字段，需要再查字段注册。 | pending / conditional |
| g3-simple-development | G2 通过前不进入开发实现。 | skipped |
| g4-test-report | G3 前后测试节点待动态计划后续生成。 | skipped |
| g5-dorado-backfill-audit | 发布 / 回溯审计阶段使用，当前未进入。 | skipped |

## 1. P0 Boundary Status

| Slot | Status | Evidence / Source | Next action |
| - | - | - | - |
| action_mode | resolved: online_tech_design | `g2-tech-design` entry gate 固定要求。 | closed |
| demand_analysis_approval | resolved: PASS | 用户回复“待确认1: 是的”；`state.json` G1 gate 已 PASS。 | closed |
| online_doc_target | resolved | 用户指定写入 `https://bytedance.larkoffice.com/wiki/XVsXwW1FuilQLUkvNkBczfujnab`。 | closed |
| write_permission | resolved | 用户明确说“写这里”，且后续反馈“我没有看到线上的tech design啊”，要求补齐线上写入。 | closed |
| topic | resolved | 需求名：`intent 看板新增剔除 pseudo ads 外流 PVR 指标`；topic slug：`intent-pseudo-outer-pvr`。 | closed |
| business_scope | resolved | G1 判定 `search`；目标资产均在 `wiki/search/`。 | closed |
| source_set | resolved for pre-draft evidence | PRD、嵌入交付表、Aeolus dataset fields、Coral DDL、相关 wiki 和 playbooks。 | 线上写入前可继续补 producer / DECC 证据 |
| author | resolved | 用户指定需要名字的地方都使用 `@lizhuorui.7716`；回读为 `<cite type="user" user-id="ou_5fd5176823da8e31ef63b16c7a38e5de" user-name="李卓芮">`。 | closed |
| reviewer_or_owner | resolved | 用户指定需要名字的地方都使用 `@lizhuorui.7716`；Author 和 Reviewer / Owner 均已写入同一 @人。 | closed |
| lineage_diagram_requirement | resolved | 已在在线 Tech Design 中插入 Mermaid whiteboard 血缘图；回读获得 whiteboard token `WUFQw2U6BhHJ4ObQmAIl0Y6Cgog`。 | closed |

workflow_input_request:
  status: closed
  closed_by: 用户指定线上写入目标、授权写入，并要求所有姓名使用 @lizhuorui.7716。
  online_doc_target: https://bytedance.larkoffice.com/wiki/XVsXwW1FuilQLUkvNkBczfujnab
  write_verification: revision `3` 回读通过。

## 2. Wiki Context Pack

| Item | Required content |
| - | - |
| business_scope | `search`；本次不跨到其他业务方向，不修改 `wiki/` 或 `WIKI-LOG.md`。 |
| source_set | PRD `NCMD TTSA DataRequest PRD- intent看板新增剔除pseudo ads的外流pvr指标`；嵌入表 `EUeBspnNqhLPyitLPYGm2F5YyDd` / `bpbE4v`；Aeolus dataset `1284482` 字段清单；Coral DDL `ad_dm.dm_search_traffic_intent_metrics_di_utc0`；本地 wiki dataset/table/pipeline/playbooks。 |
| touched_assets | 目标 dataset：`Search Intent Analysis` / `Search Intent Dataset New SG`；目标看板：Intent 看板；候选生产承载：`ad_dm.dm_search_traffic_intent_metrics_di_utc0`；可能涉及 Fabric ad-side view `ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view`。 |
| candidate_wiki_pages | See `Wiki Related Pages`; one row per wiki page. |
| missing_evidence | 线上 Tech Design target / author / reviewer；producer SQL 对 outer + pseudo 字段的可补路径；DECC / DES-HDFS / sourceRegionInfos；三机房同步细节；回溯 owner 和执行入口。 |
| assumptions | 已按用户确认假设：不使用非 outer 字段、shop-only 字段或 Top6 字段替代 PRD 指标；分母沿用现有 `Search PV`；新增指标沿用 dataset 现有维度。 |

### Wiki Related Pages

| Wiki Page | Page Type | Relevance | Used For | Status |
| - | - | - | - | - |
| `wiki/search/datasets/search-intent-dataset-new-sg.md` | dataset | high | dataset ID、App ID、SLA T-2、模型来源、join key、下游 DataHub 入口、字段数量。 | read |
| `wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md` | table | high | 主源表、Dorado / Oceanus Global 开发入口、分区、上游 / 下游、同步 caveat。 | read |
| `wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md` | pipeline | high | 从 ad core / search impression / query BMQ 到 DM 表和 dataset 的生产血缘。 | read |
| `wiki/search/playbooks/fabric.md` | playbook | high | Aeolus / Fabric 字段新增、表达式必须引用 dataset 可见字段、验数和 DECC caveat。 | read |
| `wiki/search/playbooks/traffic-dataset-fabric-model.md` | playbook | high | PVR 属于混合派生指标，必须拆分分子 / 分母并按 dataset join 粒度验数。 | read |
| `wiki/search/playbooks/traffic-transfer-truncation.md` | playbook | medium | Intent New 截断 caveat、内外流 PVR / 绝对值判断风险、跨机房排查关注点。 | read |
| `wiki/search/playbooks/decc.md` | playbook | medium | 涉及底表新增字段 / 跨区同步时必须核 sourceRegionInfos、DECC data、DataVersion。 | read |
| `wiki/search/playbooks/etl.md` | playbook | medium | 若从 adlog / ETL 补字段，需要核 DataPi 字段注册、ETL 绑定和 SQL 取数字段形式。 | read |
| `wiki/search/playbooks/datapi.md` | playbook | low | 当前未明确要查 DataPi，但可作为补字段时的只读元数据路径。 | read |
| `wiki/search/playbooks/sensor.md` | playbook | low | 当前未直接定位到 Hive Partition Sensor；回溯排查时可能用于等待分区问题。 | read |
| `wiki/search/playbooks/shuttle.md` | playbook | low | 当前交付物不是 Shuttle dataset；PRD 覆盖 TTP 时如涉及合规查询可参考。 | read |
| `wiki/search/playbooks/terminal.md` | playbook | low | 目标表未命中本页 Search Terminal 清单；若后续字段承载换到 Terminal 表再进入。 | read |
| `wiki/search/playbooks/index.md` | playbook-index | low | 校验 search playbook 注册范围。 | read |

## 3. Playbook Triage

| Playbook | Status | Reason | Action for this Tech Design |
| - | - | - | - |
| `wiki/search/playbooks/fabric.md` | relevant | 目标是 Aeolus / DataHub dataset 指标新增；表达式依赖字段需已在 dataset 可见。 | apply |
| `wiki/search/playbooks/traffic-dataset-fabric-model.md` | relevant | 本需求是 Search Intent Analysis 的 PVR 新增，PVR 是混合派生指标。 | apply |
| `wiki/search/playbooks/traffic-transfer-truncation.md` | relevant | Intent New 在垂搜 / US 等场景存在截断 caveat，验收需注明趋势 / 绝对值边界。 | apply |
| `wiki/search/playbooks/decc.md` | needs_evidence | PRD 要 SG / US-TTP / EU-TTP 与 2025-01-01 至今回溯；底表新增字段可能涉及跨区同步 / DES-HDFS。 | check sourceRegionInfos / DECC before final design |
| `wiki/search/playbooks/etl.md` | needs_evidence | 如需在生产链路新增 outer 剔 pseudo 分子字段，可能要追 adlog / ETL 绑定。 | check only if field is implemented via ETL / DataPi |
| `wiki/search/playbooks/datapi.md` | needs_evidence | 当前未核 DataPi 字段 ID；若补字段来源需从 adlog / DataPi 来，需要补证。 | optional helper later |
| `wiki/search/playbooks/sensor.md` | not_relevant | 当前不是 Sensor 问题；只在回溯实例等待分区时使用。 | skip for draft |
| `wiki/search/playbooks/shuttle.md` | not_relevant | 当前交付物不是 Shuttle template / routine dataset。 | skip unless TTP合规查询路径出现 |
| `wiki/search/playbooks/terminal.md` | not_relevant | 目标主表不在本页 Search Terminal 清单；开发入口以表页 Oceanus / dataset 配置为主。 | skip unless asset changes |
| `wiki/search/playbooks/index.md` | relevant | 用于确认本次已遍历 search playbook 注册项。 | read |

## 4. Implementation Gate Status

| Slot | Status | Evidence / Source | Next action |
| - | - | - | - |
| development_carriers | partially resolved | Dataset `Search Intent Dataset New SG` 是确定消费承载；`ad_dm.dm_search_traffic_intent_metrics_di_utc0` 可能需要新增 / 暴露两个分子；Intent 看板需配置展示。 | 线上 TD 前补 producer / schema / dataset 配置入口 |
| source_of_truth | conflict / missing | PRD 指向 `outer_ad_show_valid_pv_without_pseudo_ads` 和 `g_pos_0_3_outer_ad_show_valid_pv_without_pseudo_ads`；平台未命中完整字段。 | 设计中必须明确补字段路线，不可直接替代 |
| validation_plan | partially resolved | 应对比分子字段、dataset 公式、Search PV 分母、按现有 join key 聚合的指标结果、2025-01-01 至今可用性。 | G2 正文起草时补 SQL / 验数范围 |
| touched_assets | partially resolved | PRD / sheet / wiki 指向 dataset、看板、DM 表；Fabric ad-side view 是否需要改取决于分子来源。 | 补 producer / owner 证据 |
| physical_schema_change | likely required / needs_evidence | 目标完整分子未在 Hive DDL 精确命中；若不是现有表达式可计算，则需要新增 BIGINT 字段。 | 确认字段承载和 DDL / schema 方案 |
| decc_schema_ticket | TBD | 表页显示 DECC 工单未核到；PRD 覆盖 SG / US-TTP / EU-TTP。 | 核 sourceRegionInfos / DECC 后决定是否建工单 |
| cross_region_sync | TBD | 交付表要求 SG / US-TTP / EU-TTP；表页仅记录 SG 和 `zone` 分区，未核完整同步链路。 | 补三机房链路证据 |
| downstream_exposure | partially resolved | dataset 新增两个指标；看板 / 周报消费新增指标。 | 线上 TD 中列出 dataset 字段与看板验收 |
| backfill_rollout | partially resolved | PRD 要 `2025/01/01` 至今，对齐原数据集时间口径；dataset SLA T-2。 | G4 / G5 阶段核 Dorado 回溯条件与 Aeolus refresh |

## 5. Draft Notes

线上 Tech Design 已按 simple Tech Design 模板写入，正文覆盖背景、Research、Data Models、Tables & Datasets、字段 / 指标口径、Test Case 和 Backfill。关键设计事实如下：

- PRD 目标指标：
  - `PVR (Excluding Pseudo Ads) Outer Flow` = `sum([outer_ad_show_valid_pv_without_pseudo_ads]) / sum([Search PV])`
  - `Top4 Position PVR (Excluding Pseudo Ads) Outer Flow` = `sum([g_pos_0_3_outer_ad_show_valid_pv_without_pseudo_ads]) / sum([Search PV])`
- 平台最新只读发现：
  - Aeolus dataset 已有 `Search PV`、`g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads`、`g_pos_0_to_3_outer_ad_show_valid_pv`、`g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads`、`First Position PVR (Excluding Pseudo Ads) Outer Flow`、`Top4 Positions PVR Outer Flow`、`Top6 Positions Shop PVR (Excluding Pseudo Ads) Outer Flow` 等相邻字段 / 指标。
  - Coral DDL 已有 `ad_show_pv_without_pseudo_ads`、`g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads`、`outer_show_valid_pv`、`g_pos_0_to_3_outer_ad_show_valid_pv`、`g_pos_0_outer_ad_show_valid_pv_without_pseudo_ads`。
  - 未命中 `outer_ad_show_valid_pv_without_pseudo_ads`、`g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads`、PRD 写法 `g_pos_0_3_outer_ad_show_valid_pv_without_pseudo_ads`。
- 初步设计倾向：先在生产 / 模型层补齐或暴露两个完整分子，再在 dataset 层新增两个 PVR 指标，最后配置 Intent 看板并做 2025-01-01 至今历史可用性验证。

## Final Tech Design Link / Write Verification

- Online Tech Design: https://bytedance.larkoffice.com/wiki/XVsXwW1FuilQLUkvNkBczfujnab
- Write command: `lark-cli docs +update --command overwrite`
- Write result: success; online revision `3`; generated whiteboard token `WUFQw2U6BhHJ4ObQmAIl0Y6Cgog`，后续已补充血缘图颜色：橙色为本次存量修改资产，灰色为上下文资产 / 只读依赖，蓝色图例表示新增数据资产（本需求暂无新增数据资产）。
- Write verification: `lark-cli docs +fetch` 回读 revision `3`，确认标题、Author / Reviewer @人、两个新增 PVR 指标、测试 SQL 和 Backfill 表均已上线；`lark-cli whiteboard +export --output-type source` 确认画板包含 `classDef newAsset/modified/context`。
- Residual WARN: DECC / sourceRegionInfos、看板配置入口、owner 实际发布动作仍需在 G3 / G4 / G5 前由 owner 或平台证据补齐。

## 7. Final Tech Design Link / Write Verification

- Online Tech Design: https://bytedance.larkoffice.com/wiki/XVsXwW1FuilQLUkvNkBczfujnab
- Write command: `lark-cli docs +update --command overwrite`
- Write result: success; online revision `3`; generated whiteboard token `WUFQw2U6BhHJ4ObQmAIl0Y6Cgog`，后续已补充血缘图颜色：橙色为本次存量修改资产，灰色为上下文资产 / 只读依赖，蓝色图例表示新增数据资产（本需求暂无新增数据资产）。
- Write verification: `lark-cli docs +fetch` 回读 revision `3`，确认标题、Author / Reviewer @人、两个新增 PVR 指标、测试 SQL 和 Backfill 表均已上线；`lark-cli whiteboard +export --output-type source` 确认画板包含 `classDef newAsset/modified/context`。
- Residual WARN: DECC / sourceRegionInfos、看板配置入口、owner 实际发布动作仍需在 G3 / G4 / G5 前由 owner 或平台证据补齐。

## Change Log

- 2026-08-27: 启动 G2；完成本地工作文档 pre-draft 证据、P0 边界和实现门初判；未执行线上写入。
- 2026-08-27: 用户指定线上写入文档和 @人账号后，已写入线上 Tech Design 并回读 revision `3` 验证通过；G2 以 WARN 进入后续开发，WARN 仅记录 DECC / sourceRegionInfos 和看板入口仍需补证。
- 2026-08-27: 修正线上血缘图颜色，补充 Mermaid `classDef`：橙色标记本次存量修改资产，灰色标记上下文依赖，蓝色仅作为新增数据资产图例；已导出预览图做视觉检查。
