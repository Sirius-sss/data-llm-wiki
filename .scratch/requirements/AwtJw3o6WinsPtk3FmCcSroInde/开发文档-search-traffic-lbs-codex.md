---
artifact_status: READY
artifact_type: tech_design_working_doc
requirement_id: AwtJw3o6WinsPtk3FmCcSroInde
topic_slug: search-traffic-lbs
---

# 开发文档-search-traffic-lbs-codex

## Current Summary

本次需求来自 PRD `NCMD TTSA DataRequest PRD - traffic看板新增lbs指标`，线上 wiki 为 `https://bytedance.larkoffice.com/wiki/AwtJw3o6WinsPtk3FmCcSroInde`，当前可读 revision 为 `137`。需求是在现有 `Search Ads Traffic Metrics` / DataHub traffic 看板中新增维度 `search_local_service_location_match_type`，用于判断广告 L2 位置与用户位置信息是否匹配，枚举 `0=匹配`、`5=不匹配`，Metrics 为无。

用户已确认 G1 P0：正式 Tech Design 写入 `https://bytedance.larkoffice.com/wiki/PGHXw0sT4iRonHke17kcs17Hngl`；首期只让主表 `ad_dwa.dwa_search_traffic_metrics_di_utc0` 进行开发，不扩展 ecom / delivery source nodes；回溯计划按照 PRD 写 `2025-01-01` 至上线日 / 当前；上游承接为 DataPi。DataPi adlog detail 当前显示 field id `38294`，owner `chengdachuan`，ticket `46865086` 已完成，`isHiveField=否`，ByteIO / ETL / asset lineage 为空，因此 Tech Design 写成 DataPi source-of-truth + DWA 主表新增字段 + Aeolus/DataHub 暴露。

## 0. Project Skill Inventory

| Skill | Reason used / skipped | Action |
| - | - | - |
| `workflow-development` | 用户显式要求按 workflow-development 进行需求开发；负责 G0/G1/G2 编排和状态机。 | read / invoked |
| `g1-demand-analysis-and-clarification` | 已完成需求分类、资产识别、确认项与 grilling 合同。 | read / invoked |
| `grilling` | G1 后有 P0 确认项；用户已确认写入目标文档、主表开发、PRD 回溯、DataPi 承接。 | read / completed |
| `g2-tech-design` | 当前阶段正式生成 Tech Design。 | read / invoked |
| `pipeline-painting` | Tech Design 需要实现链路图；本次用 Mermaid 画已核实主链路，不画 ecom / delivery 开发边。 | read / applied |
| `datapi-metadata-query` | 需求 source-of-truth 为 DataPi adlog，需要查询 adlog / dimension 元数据。 | read / invoked |
| `lark-doc` | 用户明确要求写入 Lark wiki 文档。 | read / invoked |
| `diff-show` | 用户未要求版本 diff。 | not_relevant |
| `dorado-backfill-audit` | 当前只写 Tech Design，不实际发起回溯审计。 | not_relevant |
| `ncmd-dw-code-review` | 当前不是代码 review。 | not_relevant |

## 1. P0 Boundary Status

| Slot | Status | Source / Reason | Next action |
| - | - | - | - |
| `action_mode` | known | 用户确认“写在这个文档”，目标文档 `PGHXw0sT4iRonHke17kcs17Hngl`。 | 写入线上 Tech Design。 |
| `online_doc_target` | known | 目标文档可读，document_id `BdeCdOuavoZ4hgx6NQsl3QTygoe`，revision `1`，内容为空。 | overwrite 全文。 |
| `topic` | known | PRD 和 G1：`Search Ads Traffic Metrics 新增 LBS 匹配类型维度`，slug `search-traffic-lbs`。 | 使用该标题。 |
| `business_scope` | known | PRD 业务方 Global Monetization - Search Ads，wiki/search 有资产覆盖。 | 仅 search。 |
| `source_set` | known | PRD revision 137、本地 raw PRD、DataPi adlog detail、Aeolus model、Hive detail、wiki/search pages、用户确认。 | 写入 Research / Tables&Datasets / Test Case。 |
| `author` | known | 当前 lark user 为李卓芮，open_id `ou_5fd5176823da8e31ef63b16c7a38e5de`；旧本地 Tech Design 作者也是李卓芮。 | 在线文档用 `<cite type="user">`。 |
| `write_permission` | known | 用户明确“写在这个文档”。 | 允许写入目标 Lark 文档。 |
| `lineage_diagram_requirement` | known | G2 默认需要；用户未要求省略。 | 在线文档插入 Mermaid/whiteboard。 |

## 2. Wiki Context Pack

| Item | Content |
| - | - |
| `business_scope` | `search`；不纳入 ecom / delivery source node 的字段开发，不修改 wiki。 |
| `source_set` | PRD `AwtJw3o6WinsPtk3FmCcSroInde` revision `137`；`raw/prds/lbs-XD7ldWMGBomtsgxFTYKmhARhyQc.md`；`raw/references/开发文档-search-traffic-lbs-codex.md`；DataPi adlog id `38294`；Aeolus dataset `1276137` model info；Hive detail checks；用户确认。 |
| `touched_assets` | DataPi adlog source `38294`；Hive `ad_dwa.dwa_search_traffic_metrics_di_utc0`；DES-HDFS / DECC schema path for this table；Aeolus dataset `Search Ads Traffic Metrics` appId `801258` datasetId `1276137`; DataHub traffic portal `id=2443` / `dataset-query-id=667828714`。 |
| `candidate_wiki_pages` | `wiki/search/datasets/search-ads-traffic-metrics.md`; `wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md`; `wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md`; `wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md`; `wiki/search/playbooks/datapi.md`; `wiki/search/playbooks/etl.md`; `wiki/search/playbooks/decc.md`; `wiki/search/playbooks/fabric.md`; `wiki/search/playbooks/traffic-transfer-truncation.md`。 |
| `missing_evidence` | DataPi field 已登记但 `isHiveField=否` 且 `etlLineage=[]`；实现时仍需 DataPi / upstream owner 确认字段如何进入 DWA producer 可读输入。DECC / schema 工单未创建，文档写“待创建，创建后回填真实工单链接”。 |
| `assumptions` | 用户确认 DataPi 是上游承接，因此 Tech Design 不再要求另选 upstream carrier；用户确认按 PRD 回溯，因此写 `2025-01-01` 至上线日，但保留 DataPi 创建时间 caveat。 |

## 3. Playbook Triage

| Playbook | Status | Reason | Action for this Tech Design |
| - | - | - | - |
| `datapi.md` | relevant | 上游承接为 DataPi adlog，需区分字段登记、依赖检测、ETL 绑定、工单状态。 | 应用：写 DataPi id / owner / ticket / `isHiveField=否` / lineage caveat。 |
| `etl.md` | relevant | DataPi adlog 已登记不等于下游 Hive 可用，主表仍需新增透传字段。 | 应用：写 DataPi -> DWA 的物理字段和回卷校验。 |
| `decc.md` | relevant | PRD 覆盖 SG / US-TTP / EU-TTP，主表已有 DES-HDFS / replica sync caveat。 | 应用：写 schema / DECC 工单待创建、同步后验 schema。 |
| `fabric.md` | relevant | 目标是 Aeolus dataset / DataHub，dataset model 当前有 3 个 source nodes，但用户确认只改主表。 | 应用：写 dataset 维度只绑定主 traffic source node。 |
| `traffic-transfer-truncation.md` | relevant | Search Ads Traffic Metrics 是 traffic 类数据集，适合内外流 / Adload / Adgap 分析。 | 应用：说明本需求不新增指标，只增加诊断维度并做回卷。 |
| `terminal.md` | not_relevant | 目标主 DWA 表未命中 Terminal 清单；`dwd_adengine_ad_log_hi_utc0_view` 是 Terminal 表但本次不作为直接开发承载。 | 跳过 Terminal 字段开发入口。 |
| `shuttle.md` | not_relevant | 本需求不走 Shuttle template / routine dataset。 | 跳过。 |
| `sensor.md` | not_relevant | 本需求不是 sensor 排障。 | 跳过。 |
| needs_evidence | not_relevant | 本次 G2 没有需要按 playbook 继续阻塞补证的项；DECC 工单属于 Implementation Gate `tbd`，不阻塞文档成稿。 | 无。 |

## 4. Implementation Gate Status

| Slot | Status | Evidence / Decision | Next verification action |
| - | - | - | - |
| `touched_assets` | known | DataPi adlog `38294`; `ad_dwa.dwa_search_traffic_metrics_di_utc0`; DECC / DES-HDFS schema path; Aeolus dataset `1276137`; DataHub portal `2443`。 | Owner 创建 schema / DECC / dataset 配置后回填链接。 |
| `development_carriers` | known | 主开发表只包含 `ad_dwa.dwa_search_traffic_metrics_di_utc0`; dataset / dashboard 是消费暴露承载；ecom / delivery 不开发。 | 按主表增列和 dataset 维度发布执行。 |
| `source_of_truth` | known | DataPi adlog id `38294`，owner `chengdachuan`，ticket `46865086` 已完成；PRD 提供业务含义和回溯要求。 | DataPi owner 确认字段进入 DWA 输入。 |
| `physical_schema_change` | known | DWA 新增 `search_local_service_location_match_type BIGINT`。 | 提交 schema / DECC 工单。 |
| `decc_schema_ticket` | tbd | 表页记录字段新增仍需另走 DECC / schema 工单，当前未创建。 | `待创建，创建后回填真实工单链接`。 |
| `cross_region_sync` | tbd | PRD 覆盖 SG / US-TTP / EU-TTP；DWA 表页已有 US/EU outbound 和 replica_sync caveat。 | schema approved 后分别验证 SG / US / EU 分区字段。 |
| `downstream_exposure` | known | Aeolus dataset `1276137` 当前未暴露目标字段；用户确认只改主 source node。 | 在 dataset 增加维度绑定主表字段，DataHub 增加筛选 / 下钻。 |
| `validation_plan` | known | 字段存在性、枚举分布、按维度回卷、dataset 查询和 DataHub 验收。 | 上线后执行 SQL 和 DataHub query。 |
| `backfill_rollout` | known | 用户确认按 PRD：`2025-01-01` 至上线日 / 当前。 | 由 owner 按 PRD 范围回溯 DWA 和 dataset refresh。 |

## 5. Draft Notes

以下为写入线上文档的 Tech Design 正文摘要，完整正文已生成到目标文档。

```text
Tech Design - Search Ads Traffic Metrics 新增 LBS 匹配类型维度

Author: 李卓芮
Created Date: 2026-08-19
Last Modified Date: 2026-08-19
PRD: https://bytedance.larkoffice.com/wiki/AwtJw3o6WinsPtk3FmCcSroInde

目标是在 Search Ads Traffic Metrics / traffic 看板中新增维度 search_local_service_location_match_type。上游 source of truth 为 DataPi adlog id 38294；主表 ad_dwa.dwa_search_traffic_metrics_di_utc0 新增 BIGINT 字段；Aeolus dataset 1276137 暴露为维度；DataHub traffic 看板增加筛选 / 下钻。首期不改 ecom / delivery source nodes。回溯按 PRD 从 2025-01-01 至上线日。
```

## 6. Review Checklist Result

| Check | Status | Note |
| - | - | - |
| Problem / goal / non-goal | pass | 已说明不做 ecom / delivery、不新增指标、不建新 dataset。 |
| Owner / source_of_truth | pass | DataPi id `38294` / owner `chengdachuan`；Author 为李卓芮。 |
| Architecture / development_carriers | pass | 主表 DWA + dataset + DataHub；DECC schema ticket tbd。 |
| Interface / schema | pass | 新增 BIGINT 字段，DDL 已写。 |
| Data / validation_plan | pass | 枚举分布、回卷、dataset / dashboard 验收。 |
| Cross-region / DECC | tbd | 工单未创建，文档写“待创建，创建后回填真实工单链接”。 |
| Backfill / rollout | pass | 用户确认按 PRD `2025-01-01` 至上线日。 |
| Online write | pass | 目标 Lark 文档已由用户指定，写入后重新 fetch 验证。 |

## 7. Final Tech Design Link / Write Verification

- Online Tech Design target: `https://bytedance.larkoffice.com/wiki/PGHXw0sT4iRonHke17kcs17Hngl`
- Document id: `BdeCdOuavoZ4hgx6NQsl3QTygoe`
- Local checker: `python3 skills/atomic/g2-tech-design/scripts/tech_design_check.py .scratch/requirements/AwtJw3o6WinsPtk3FmCcSroInde/开发文档-search-traffic-lbs-codex.md --require-online-link`
- Write verification: `lark-cli docs +update --command overwrite` succeeded, returned revision `3`, URL `https://bytedance.sg.larkoffice.com/docx/BdeCdOuavoZ4hgx6NQsl3QTygoe`。随后用 `docs +fetch --scope outline` 验证线上目录包含 `BackGround`、`Research`、`Data Models`、`Tables&amp;Datasets`、`Test Case`、`Backfill`；用 keyword fetch 验证 `search_local_service_location_match_type` 和 Backfill 正文可读。

## Change Log

- 2026-08-19: Created G2 working doc after user confirmed P0 decisions; prepared online Tech Design for target Lark wiki document.
- 2026-08-19: Wrote Tech Design to target Lark wiki document and verified revision `3` by outline / keyword fetch.
