---
artifact_status: READY
artifact_type: tech_design_working_doc
requirement_id: EUI Search 与 Daily Keyword Search 数据集合并重建-独立重跑
topic_slug: eui-search-daily-keyword-search
---

# 开发文档-EUI Search 与 Daily Keyword Search-codex

## Current Summary

G2 已完成线上 Tech Design 写入，目标文档为 `https://bytedance.larkoffice.com/wiki/FbeuwVBRIiSzfIkI0F3cab2knec`，写入后 revision 为 `114`。本轮采用 G1 已确认的存量迭代路线：只以 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` 和 `TTSA Daily Query Dataset(Global,UTC0)` / dataset `1252739` 作为开发承载，不默认新建 Hive 表或 Dataset；`search_cnt` 复用 `search_pv`；`search_uv > 1000` 只用于敏感指标遮蔽；本轮不做历史回溯。G2 当前以 WARN 交付，剩余风险是 reviewer/owner、DECC / sourceRegionInfos、DWI / l200d 中间层和 `search_uv` 具体去重字段需在 G3/G4 由 owner 按生产 SQL 补证。

本轮未读取旧本地 requirement 目录 `requirement/EUI Search 与 Daily Keyword Search 数据集合并重建/`，仅使用独立重跑目录、当前 G1 产物、wiki/search 已有知识和线上目标 Tech Design。

## 0. Project Skill Inventory

| Skill | Reason used / skipped | Action |
| - | - | - |
| g2-tech-design | 当前 G2 主 skill；读取 skill、online template、local working doc template 和 checker 要求。 | read / apply |
| lark-doc | 用户提供线上 Tech Design 链接并授权写入；使用 `docs fetch` 获取 revision `112`，使用 `docs update --command overwrite` 写入，写后 fetch 验证 revision `114`。 | read / write |
| lark-shared | 确认 user 身份 ready，作者 open_id 为 `ou_5fd5176823da8e31ef63b16c7a38e5de`。 | read |
| pipeline-painting | 未调用；线上文档使用内联 Mermaid whiteboard，复杂画板不是阻塞项。 | skipped |
| datapi-metadata-query | 不涉及 DataPi / adlog ETL 新增字段，本轮不调用。 | skipped |
| ncmd-dw-code-review | 本轮为 Tech Design，不提交 SQL / DDL 实现；G3 可按实际 SQL 再审。 | skipped |

## 1. P0 Boundary Status

| Slot | Status | Evidence / Source | Next action |
| - | - | - | - |
| action_mode | resolved | G2 skill 要求线上 Tech Design；用户提供目标文档链接并授权写入。 | closed |
| demand_analysis_approval | PASS | `demand-analysis-checklist.md` frontmatter `artifact_status: READY`、`pending_confirmations: 0`，G1 gate 为 PASS。 | closed |
| online_doc_target | resolved | `https://bytedance.larkoffice.com/wiki/FbeuwVBRIiSzfIkI0F3cab2knec`，fetch 得到 document_id `HQHGdxgxioDwfUxlvvYlRLesgtf`。 | closed |
| write_permission | resolved | 用户当前消息明确授权更新该线上 Tech Design。 | closed |
| topic | resolved | `EUI Search 与 Daily Keyword Search 数据集合并重建-独立重跑` / `eui-search-daily-keyword-search`。 | closed |
| business_scope | resolved | 用户确认业务方向 `search`；G1 checklist 也是 `business_direction: search`。 | closed |
| source_set | resolved | 本地 G1 checklist、目标线上 Tech Design revision `112`、PRD 链接、wiki/search table/dataset/pipeline/playbook 证据、Lark auth status。 | closed |
| author | resolved | 目标文档已有作者 cite，Lark auth user 为 李卓芮，open_id `ou_5fd5176823da8e31ef63b16c7a38e5de`。 | closed |
| reviewer_or_owner | WARN | PRD / 当前线上文档 / wiki 证据未确认正式 reviewer；用户指示无证据则写 `TBD`。 | G3/G4 前由 owner 回填 reviewer/owner |
| lineage_diagram_requirement | resolved | G2 template 默认需要血缘图；线上文档已写内联 Mermaid whiteboard。 | closed |

## 2. Wiki Context Pack

| Item | Required content |
| - | - |
| business_scope | `search`；未跨到非 search 业务 wiki。 |
| source_set | PRD 和现有线上 Tech Design 仅作为业务需求 / 文档承载；wiki/search 已有表、数据集、pipeline、playbook 作为本轮方案证据；用户 G1 确认覆盖 PRD 中“新建表 / 新建 dataset / 2024-01-01 回溯 / 底表 search_uv 过滤”的旧表述。 |
| touched_assets | 开发承载：`ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`、`TTSA Daily Query Dataset(Global,UTC0)` / dataset `1252739`。上下文来源：`dw_ies_search.dwm_impr_mt_search_session_1d`、`dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`、`ad_dwd.dwd_overseas_search_pv_detail_daily_utc0`、`ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0`、`brand_ads.ttsa_query_category_industry_cls_result`。待补证承载：`ad_dwi.dwi_search_traffic_query_stats_di_utc0` / `l200d` 中间层是否实际要改动。 |
| candidate_wiki_pages | See `Wiki Related Pages`; one row per wiki page. |
| missing_evidence | reviewer/owner 未确认；DECC / sourceRegionInfos / schema ticket 未确认；`search_uv` 具体 production dedup 字段未确认；DWI / l200d 生产链接和是否作为必改承载未确认；字段枚举映射需 G3 按 SQL / owner 确认。 |
| assumptions | 存量迭代优先于 PRD 旧措辞；低 UV query 行保留，敏感指标在暴露层遮蔽；不做历史 backfill；BackGround 只写业务可见交付，不写实现链路。 |

### Wiki Related Pages

| Wiki Page | Page Type | Relevance | Used For | Status |
| - | - | - | - | - |
| `wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md` | dataset | high | dataset ID `1252739`、app ID `801258`、DataHub `Search Ads&Organic Query`、现有维度、SLA T-2、底表关系。 | read |
| `wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md` | table | high | 目标事实表、分区 `p_date + zone`、开发入口 `N08nd4zd9`、字段样例、dataset 下游。 | read |
| `wiki/search/tables/dwm-impr-mt-search-session-1d.md` | table | high | session 粒度、`device_id`、入口、主动搜索、看后搜、可变现和搜内容字段来源。 | read |
| `wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md` | table | high | doc / search_id 粒度、播放和详情页进入类指标来源。 | read |
| `wiki/search/tables/dwd-overseas-search-pv-detail-daily-utc0.md` | table | medium | PV detail、`p_date + zone`、主 producer、同步 / DECC 未核到 caveat。 | read |
| `wiki/search/tables/dwd-search-query-brand-di.md` | table | medium | 品牌识别来源和低 PV query 覆盖 caveat。 | read |
| `wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md` | table | medium | 现有 dataset brand mapping DIM。 | read |
| `wiki/search/tables/ttsa-query-category-industry-cls-result.md` | table | medium | 现有 dataset category source / sensor caveat。 | read |
| `wiki/search/tables/dwi-search-traffic-query-stats-di-utc0.md` | table | low | DWI query stats 仅用户确认存在，平台链接 / DDL 未核到；仅作为 TBD 风险，不作为已确认开发承载。 | read |
| `wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | pipeline | high | 现有 query daily 到 TTSA Daily Query Dataset 链路和 DWI / l200d caveat。 | read |
| `wiki/search/playbooks/fabric.md` | playbook | high | dataset / Fabric 字段暴露、表达式、diff 验证和不替代底表链路规则。 | read |
| `wiki/search/playbooks/traffic-dataset-fabric-model.md` | playbook | medium | 指标新增时需区分流量指标、纯广告指标、混合派生指标；本轮为流量 / query 指标。 | read |
| `wiki/search/playbooks/decc.md` | playbook | high | 字段新增和跨区同步需确认 sourceRegionInfos / DECC data，不构造未核链接。 | read |
| `wiki/search/playbooks/traffic-transfer-truncation.md` | playbook | high | Query 数据集 UV 阈值、跨机房和截断风险；支撑 `search_uv > 1000` 只做遮蔽的风险记录。 | read |
| `wiki/search/playbooks/sensor.md` | playbook | medium | category / brand 外部结果表或 sensor 节点不能当 producer。 | read |
| `wiki/search/playbooks/terminal.md` | playbook | low | 目标表未命中 Terminal search 清单；本轮不走 AIME。 | read |
| `wiki/search/playbooks/datapi.md` | playbook | low | 非 DataPi / adlog ETL 字段开发。 | read |
| `wiki/search/playbooks/etl.md` | playbook | low | 本轮不直接新增 ad_core_etl / stats_etl 字段。 | read |
| `wiki/search/playbooks/shuttle.md` | playbook | low | 本轮不使用 Shuttle routine dataset。 | read |
| `wiki/search/playbooks/index.md` | playbook-index | low | playbook 注册索引。 | read |

## 3. Playbook Triage

| Playbook | Status | Reason | Action for this Tech Design |
| - | - | - | - |
| `wiki/search/playbooks/fabric.md` | relevant | 目标 dataset 是 Aeolus / DataHub 消费入口，需要字段表达式、字段暴露和 diff 验证。 | apply |
| `wiki/search/playbooks/traffic-dataset-fabric-model.md` | relevant | 指标新增需确认不是纯广告指标迁移；本轮归为 search traffic / query 指标。 | apply selected rules |
| `wiki/search/playbooks/decc.md` | relevant | 目标表含 `zone=row/eu/us` 和潜在字段新增 / 跨区 schema 风险。 | mark DECC link TBD, require G3 sourceRegionInfos check |
| `wiki/search/playbooks/traffic-transfer-truncation.md` | relevant | Query 数据集和 UV 阈值 / 低 PV 截断风险影响遮蔽设计。 | apply threshold / truncation caveat |
| `wiki/search/playbooks/sensor.md` | relevant | category / brand 边界包含 sensor / 外部结果表，不应当作主 producer。 | apply caveat |
| `wiki/search/playbooks/terminal.md` | not_relevant | 目标表不在 Terminal Search 清单；不走 AIME 字段开发入口。 | skip |
| `wiki/search/playbooks/datapi.md` | not_relevant | 不是 DataPi / DataService / adlog ETL 需求。 | skip |
| `wiki/search/playbooks/etl.md` | not_relevant | 未要求新增 `ad_core_etl` / `ad_stats_etl` 字段。 | skip |
| `wiki/search/playbooks/shuttle.md` | not_relevant | 未使用 Shuttle template / routine dataset。 | skip |
| `wiki/search/playbooks/index.md` | needs_evidence | 索引本身不产生方案结论，仅用于确认 playbook 完整性。 | no action |

## 4. Implementation Gate Status

| Slot | Status | Evidence / Source | Next action |
| - | - | - | - |
| development_carriers | resolved | 用户 G1 确认 + dataset/table wiki：存量 query daily 表和 TTSA Daily Query Dataset。 | closed |
| source_of_truth | WARN | `search_cnt = search_pv` 已确认；session / doc 字段来源由 wiki DDL 支撑；`search_uv` 具体去重字段仍需 owner 按生产链路确认。 | G3 确认 dedup 字段和入口枚举 |
| validation_plan | resolved | 线上 Tech Design Test Case 已列 schema、粒度唯一性、口径对数、阈值、存量回归。 | G4 执行并记录 SQL |
| touched_assets | WARN | 已确认主表和 dataset；DWI / l200d 是否需要实际改动未由平台链接确认。 | G3 读取生产 SQL 后决定是否扩展承载清单 |
| physical_schema_change | WARN | 主表可能新增 20 个指标字段；实际字段类型 / 注释 / DWI 中间层字段待 G3。 | G3 输出 DDL / code diff |
| decc_schema_ticket | TBD | wiki decc playbook 要求查 sourceRegionInfos；当前未核到目标需求对应 DECC data / ticket。 | owner / G3 补 sourceRegionInfos 和工单链接 |
| cross_region_sync | TBD | query daily 有 `zone=row/eu/us`；PV detail / DWI / l200d 跨区路径存在 caveat。 | G3/G4 按 actual code path 校验 |
| downstream_exposure | resolved | dataset `1252739` / DataHub `Search Ads&Organic Query` 是既有消费入口。 | 字段发布时保留旧字段兼容 |
| backfill_rollout | resolved | 用户明确本轮不回溯；线上 Backfill 写 `TBD`。 | 后续若要求回溯，单独走 G5 |

## 5. Draft Notes

线上 Tech Design 使用 `simple-tech-design-template.md` 结构，保留 Author cite、Created Date、PRD 链接，新增 `Reviewer / Owner: TBD`。BackGround 只写业务可见交付，不包含任务、DDL、sync、DWI/l200d 实现细节。Tables&Datasets 只列两个已确认开发承载：`ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` 与 `TTSA Daily Query Dataset(Global,UTC0)`；DWI / l200d / DECC / UV dedup 字段全部作为 G3/G4 待补证风险，不在 G2 承诺为已核开发资产。线上写入源文件为 `requirement/EUI Search 与 Daily Keyword Search 数据集合并重建-独立重跑/online-tech-design.xml`。

## Final Tech Design Link / Write Verification

- Online Tech Design: https://bytedance.larkoffice.com/wiki/FbeuwVBRIiSzfIkI0F3cab2knec
- Document ID: `HQHGdxgxioDwfUxlvvYlRLesgtf`
- Pre-write revision: `112`
- Write command: `bytedcli lark docs update --command overwrite --revision-id 112 --content @requirement/EUI Search 与 Daily Keyword Search 数据集合并重建-独立重跑/online-tech-design.xml --doc-format xml --as user`
- Write result: success, revision `114`, new whiteboard block `H5bawSs6ThcsKSbx9okl8CS7g2e`
- Post-write verification: `bytedcli lark docs fetch --doc https://bytedance.larkoffice.com/wiki/FbeuwVBRIiSzfIkI0F3cab2knec --doc-format xml --detail simple --as user --json` returned revision `114` and verified key content including `Reviewer / Owner: TBD`, `Tables&Datasets`, `search_uv > 1000` masking, and `Backfill: TBD`.

## 7. Final Tech Design Link / Write Verification

- Online Tech Design: https://bytedance.larkoffice.com/wiki/FbeuwVBRIiSzfIkI0F3cab2knec
- Verified revision: `114`

## Change Log

- 2026-08-27: 完成 G2 online Tech Design overwrite，写入存量 query daily + TTSA Daily Query Dataset 方案；本地工作文档标记 READY，待 workflow gate 记录 WARN。
