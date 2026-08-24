---
artifact_status: READY
artifact_type: tech_design_working_doc
requirement_id: "adgap 看板与 PV MinGap 数据集新增统一 search_intent 维度"
topic_slug: "adgap-pv-mingap-independent-intents"
---

# 开发文档-adgap-pv-mingap-independent-intents-codex

## Current Summary

G1 已由用户明确确认通过。本次是一个独立于旧 PV MinGap / 电商与生服维度需求的新需求：保留 `is_ecom_intent`、`is_local_service_poi_strong_intent`，新增 `is_travel_intent`、`is_auto_intent`、`is_gaming_intent`、`is_ent_intent` 四个独立 0/1 维度，不建设统一多值 `search_intent`，不使用 `intent_arr + ARRAY JOIN` 展开事实行。

目标线上 Tech Design：<https://bytedance.larkoffice.com/wiki/BcAXwyLljiHcrpk8ZMIczlDsn8f>。作者为李卓芮（open_id `ou_5fd5176823da8e31ef63b16c7a38e5de`）。

## 0. Project Skill Inventory

| Skill | Reason used / skipped | Action |
| - | - | - |
| `workflow-development-agent` | 维护 G1/G2 gate、工作区和最终校验。 | read / used |
| `g1-demand-analysis-and-clarification` | 已产出并获得用户确认的需求边界。 | read / input |
| `g2-tech-design` | 本次正式 Tech Design 的模板、证据门禁和写入流程。 | read / used |
| `pipeline-painting` | 生成只包含真实资产和已核实边的开发血缘图。 | read / used |
| `ncmd-dw-code-review` | 本次不修改或评审实际 SQL 代码，只输出设计。 | not_relevant |
| `datapi-metadata-query` | 四个垂类意图字段已存在于 query info 表，不涉及新增 DataPi/adlog 字段。 | not_relevant |
| `workflow-table-to-fields` | Aeolus model schema 与 Dorado producer 已提供足够字段证据。 | not_relevant |
| `workflow-dataset-to-fields` | 已直接通过 Aeolus model info 核验两个数据集。 | not_relevant |
| `diff-show` | 无两个用户指定版本需要展示。 | not_relevant |
| `grilling` | 当前无阻塞用户决策。 | not_relevant |

## 1. P0 Boundary Status

| Slot | Status | Resolution |
| - | - | - |
| `action_mode` | known | `online_tech_design` |
| `online_doc_target` | known | 用户指定空白 Wiki：<https://bytedance.larkoffice.com/wiki/BcAXwyLljiHcrpk8ZMIczlDsn8f>，document id `TaEudD8yAolokfxthYwl4eQggxc`。 |
| `write_permission` | known | 用户明确要求“你写在这里”。 |
| `topic` | known | adgap 看板与两个数据集新增 travel、app/gaming、auto、ent 独立意图维度。 |
| `business_scope` | known | `search`；只改 adgap DWA、两个目标数据集及目标看板，不改旧 Tech Design。 |
| `source_set` | known | 新 PRD、已通过 G1 checklist、本地 search wiki、Dorado producer、Aeolus model、Shuttle template、旧独立需求 Tech Design。G1 用户确认优先于 PRD 中统一 `search_intent` 的原方案。 |
| `author` | known | 李卓芮，open_id `ou_5fd5176823da8e31ef63b16c7a38e5de`。 |
| `reviewer_or_owner` | inferred_with_source | 方祺，open_id `ou_bbcfcfa8df5410d58a7be495f0ae6a44`；来源为 PRD PM/owner 信息。 |
| `lineage_diagram_requirement` | known | 需要，使用已核实资产边生成 Mermaid 白板。 |

## 2. Wiki Context Pack

`business_scope`: `search`。排除旧 PV MinGap 指标建设本身、统一多值 `search_intent`、DataPi/adlog 新字段开发和生产发布操作。

`source_set`:

- PRD：<https://bytedance.larkoffice.com/wiki/H7fQwOUYXiqJCMk42BAcsae1nug>。
- G1：`demand-analysis-checklist.md`，用户已确认 `app = gaming` 且整份方案可以进入 G2。
- 旧独立需求 Tech Design：<https://bytedance.larkoffice.com/wiki/K6hBwBYV3inXszkPI1rc53U1nZc>，仅复用已有资产、Dorado 与 DECC 链接，不修改该文档。
- Dorado task `304619927`：当前 adgap producer 从 search stats、session intent、ad DIM 取数，在多个 `UNION ALL` 分支按现有维度聚合 `show_count/search_pv/dollar_cost/detection_uv`。
- Dorado task `304609852`：`ad_dwa.dwa_search_traffic_query_info_di_utc0` 按 `lower(query)` 产出 travel/auto/gaming/ent 的 intent 与 tag。
- Aeolus dataset `1292403`：单表模型，底表为 `ad_dwa.dwa_search_traffic_adgap_di_utc0`，当前已有电商与生服维度，指标含 `search_pv/show_count/dollar_cost/detection_uv`。
- Aeolus dataset `1760305`：Shuttle template `987430`，覆盖 SG、US、EU-TTP2，当前输出电商、生服、`search_pv`、`detection_uv`。

`touched_assets`:

- `ad_dwa.dwa_search_traffic_adgap_di_utc0`
- `TTSA Adgap&Start Position`，dataset `1292403`
- Shuttle template `987430` / `PV MinGap daily distribution`，dataset `1760305`
- `Adload & Adgap Analysis` DataHub portal `2419`
- US/EU DES-HDFS data `7308671517221536005` / `7308673720997069061`

`candidate_wiki_pages`:

- `wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md`
- `wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md`
- `wiki/search/datasets/ttsa-adgap-start-position.md`
- `wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md`
- `wiki/search/dimensions/core/{travel-intent,auto-intent,gaming-intent,ent-intent,is-ecom-intent,is-local-service-poi-strong-intent}.md`

`assumptions`:

- 四个新布尔字段沿用目标表现有意图标记的 `BIGINT` 0/1 形态；依据为 Aeolus model 中两个现有布尔字段的底表类型均为 `bigint`。
- query info 在单分区内按规范化 query 唯一；生产 SQL 以 `lower(query)` 为主键聚合。消费侧仍使用 `MAX(CASE...)` 再收敛一次，避免跨区或异常重复造成 join 放大。

## 3. Playbook Triage

状态全集为 `relevant / not_relevant / needs_evidence`；本次没有阻塞性的 `needs_evidence`。

| Playbook | Status | Reason | Action for this Tech Design |
| - | - | - | - |
| `datapi.md` | not_relevant | 不新增 adlog/DataPi 字段。 | skip |
| `decc.md` | relevant | DWA 表存在 US/EU DES-HDFS，同步 schema 要新增四列。 | 保留已有 data link；要求创建并 apply 新 DataVersion/字段工单。 |
| `etl.md` | relevant | DWA producer 新增 join、字段与 group by。 | 强制回卷校验与 `UNION ALL` 列顺序校验。 |
| `fabric.md` | not_relevant | 两个目标数据集分别是现有单表模型和 Shuttle 模型，不做 Fabric 迁移。 | skip |
| `sensor.md` | not_relevant | 不新增 sensor 或依赖任务。 | skip |
| `shuttle.md` | relevant | dataset `1760305` 来自 Shuttle template `987430`，且有三机房 DECC schema。 | 修改 SQL 输出、更新 schema、重新保存 routine dataset。 |
| `terminal.md` | not_relevant | `ad_dwa.dwa_search_traffic_adgap_di_utc0` 未命中 Terminal 清单。 | 使用 Dorado/Oceanus 开发入口。 |
| `traffic-dataset-fabric-model.md` | not_relevant | 不是四个 Traffic Fabric 改造数据集。 | skip |
| `traffic-transfer-truncation.md` | relevant | 多维组合会提高聚合基数，必须验证总量与 region diff，但本次不处理传输事故。 | 增加按 region、意图组合的总量回卷测试。 |

## 4. Implementation Gate Status

| Slot | Status | Resolution / next action |
| - | - | - |
| `development_carriers` | known | DWA producer/table、dataset 1292403、Shuttle template 987430 + dataset 1760305、DataHub portal 2419。 |
| `source_of_truth` | known | 电商/生服来自 session DIM；travel/auto/gaming/ent 来自 query info 的 intent/tag；用户确认 app 对应 gaming。 |
| `physical_schema_change` | known | DWA 新增四个 `BIGINT` 0/1 字段；两个旧字段保留。 |
| `decc_schema_ticket` | tbd_non_blocking | US/EU 现有 DECC data 已核；新字段 DataVersion/工单尚未创建，设计中写“待创建，创建后回填真实工单链接”。Shuttle US/EU schema id 已核，SG 当前无 schema id。 |
| `cross_region_sync` | known | DWA 覆盖 SG/ROW、US-TTP、EU-TTP2；Shuttle template 覆盖 SG、US、EU-TTP2。 |
| `downstream_exposure` | known | 两个 dataset 新增四个独立维度，DataHub 保留旧筛选并新增四个筛选器。 |
| `validation_plan` | known | search_id 唯一性、布尔值域、来源口径、可加指标总量回卷、`detection_uv` 非可加性检查、region schema、dataset/filter 验收。 |
| `backfill_rollout` | tbd_non_blocking | PRD 未给历史范围；正式文档按模板写 `TBD`，上线前由 owner 确认。 |

## 5. Draft Notes

- 标题：`Tech Design - adgap 看板与 PV MinGap 新增 travel、app（gaming）、auto、ent 独立意图维度`。
- 核心设计：每个 search 保留一行，用六个独立布尔字段形成标签向量；多标签只表现为多个字段同时为 1，不复制事实行。不同标签人群仍有集合重叠，不能把多个筛选结果直接相加当作去重总量。
- 非目标：不删除电商/生服字段，不新增统一枚举 `search_intent`，不使用 `ARRAY JOIN`。
- DWA producer 的所有 `UNION ALL` 分支必须保持相同列序、类型和 group by 维度。
- PV MinGap 先在 `search_id` 层收敛四个新字段，再做最终预聚合；Shuttle 输出字段变化后要同步 schema 并重新保存 dataset。
- 正式 XML 草稿暂存于同目录 `tech-design-adgap-pv-mingap-independent-intents.xml`，线上写入验证后删除。

## 6. Review Checklist Result

| Check | Result | Notes |
| - | - | - |
| Problem / goal / non-goal | PASS | 明确解释统一多值展开会复制预聚合指标，独立布尔维度保持事实粒度。 |
| Architecture / interface | PASS | 每个开发资产单独成节；四个新字段统一 `BIGINT 0/1`。 |
| Data / grain / dedupe | PASS | query 粒度先归并，search_id 不展开；可加指标做总量回卷，`detection_uv` 单独按非可加指标验收。 |
| DECC / cross-region | PASS with TBD | 现有 US/EU links 和 Shuttle schema id 已保留；新 DataVersion/ticket 待创建。 |
| Testing | PASS | 覆盖值域、唯一性、来源口径、总量、三机房 schema、数据集和看板。 |
| Backfill | TBD | PRD 未指定日期范围，正式文档按模板保留 `TBD`。 |
| Lineage QA | PASS | 真实资产、实线边、开发节点同色，无 CTE/临时表节点。 |

## 7. Final Tech Design Link / Write Verification

已写入并回读验证：<https://bytedance.larkoffice.com/wiki/BcAXwyLljiHcrpk8ZMIczlDsn8f>

- 写入身份：user / 李卓芮。
- 最终 revision：`5`。
- 作者校验：页面包含真实用户 mention，open_id `ou_5fd5176823da8e31ef63b16c7a38e5de`，回读名称为“李卓芮”。
- 内容校验：标题、BackGround、Research、血缘图、四个开发资产块、六个字段口径、Test Case、Backfill 均已回读；白板 token 为 `Vvn1wmBKyhV8W9bVVBolKm9WgwE`。

## Change Log

- 2026-08-24：创建 G2 工作文档；完成 G1 方案、Dorado producer、Aeolus model、Shuttle template、DECC 与 playbook 核验。
- 2026-08-24：写入指定 Wiki 并回读 revision `5`；确认作者 mention、独立布尔维度方案、血缘图和回卷测试均已生效。
