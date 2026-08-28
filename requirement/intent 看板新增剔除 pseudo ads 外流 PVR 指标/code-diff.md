---
artifact_status: READY
artifact_type: code_diff
requirement_id: "intent 看板新增剔除 pseudo ads 外流 PVR 指标"
---

# G3 开发实现记录

## 1. 输入范围

| 输入 | 结论 | 证据 |
|---|---|---|
| G1 checklist | 用户已确认“先补 / 暴露两个 outer 剔 pseudo numerator，再新增 dataset 指标”。 | `demand-analysis-checklist.md` |
| G2 Tech Design | 线上 Tech Design 已写入 revision `3`；残余 WARN 是 DECC/sourceRegionInfos、看板入口和 owner 发布动作。 | `开发文档-intent-pseudo-outer-pvr-codex.md`；线上文档 `https://bytedance.larkoffice.com/wiki/XVsXwW1FuilQLUkvNkBczfujnab` |
| 本轮授权 | 用户要求“根据这个方案进行本地开发”；后续澄清本地开发就是使用 `diff-show` 模式。 | 当前对话 |
| Skill 更新 | G3 skill 已新增硬约束：开发前必须拉取线上最新代码 / DDL / 配置 baseline，再基于最新 baseline 生成 after 和 diff。 | `skills/atomic/g3-simple-development/SKILL.md` |
| 范围边界 | 仅做本地候选 SQL/DDL/配置/测试输入和 diff-show Draft MR；不创建生产 MR、不发布、不回溯。 | G3 local_development |

### Latest Baseline

| 资产 | 最新 baseline 快照 | 读取方式 / 时间 | 结论 |
|---|---|---|---|
| Dorado task `304619354` | `code/latest-baseline/dorado_task_304619354.latest.sql` | `bytedcli --json dorado task code --task-id 304619354 --region sg`；2026-08-27 22:01 +08:00 | 最新 SQL 未透传两个目标字段。 |
| DM DDL `ad_dm.dm_search_traffic_intent_metrics_di_utc0` | `code/latest-baseline/ad_dm.dm_search_traffic_intent_metrics_di_utc0.latest.ddl.sql` | `bytedcli --json coral hive table ddl --region sg --db-name ad_dm --table-name dm_search_traffic_intent_metrics_di_utc0`；2026-08-27 22:01 +08:00 | 最新 DDL 未包含两个目标字段。 |
| DWA DDL `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` | `code/latest-baseline/ad_dwa.dwa_search_traffic_ad_metrics_di_utc0.latest.ddl.sql` | `bytedcli --json coral hive table ddl --region sg --db-name ad_dwa --table-name dwa_search_traffic_ad_metrics_di_utc0`；2026-08-27 22:01 +08:00 | 最新 DDL 未包含两个目标字段；需要上游 owner 先实现。 |
| Aeolus dataset `1284482` | `code/latest-baseline/aeolus_dataset_1284482.latest.fields.json` | `bytedcli --json aeolus dataset-fields --region sg 1284482`；2026-08-27 22:02 +08:00 | 当前有首位剔 pseudo PVR 和 Top4 未剔 pseudo PVR；没有两个 PRD 新指标。 |

## 2. 开发模式、仓库 / 分支与提交

| 项目 / 仓库项 | 值 | 证据 |
|---|---|---|
| G3 开发实现方式 | `local_development` | 用户要求本地开发 |
| NexDE project id / name | `not_applicable_for_local_development` | 未进入 NexDE 开发 |
| Codebase repo / repo id | `not_applicable_for_local_development` | 未创建生产 MR |
| 默认分支 | `not_applicable_for_local_development` | 未创建生产 MR |
| 开发分支 | `not_applicable_for_local_development` | 未创建生产 MR |
| 分支命名依据 | `not_applicable_for_local_development` | 未创建生产 MR |
| 当前用户权限 | `not_checked_for_write` | 本轮无线上写授权 |
| MR / CR | `not_created` | local_development 不创建生产 MR |
| Source / target / base commit | `not_applicable_for_local_development` | 本地候选产物 |
| Pipeline 入口 | `not_applicable_for_local_development` | 未进入发布链路 |
| 发布平台模式 | `local_development` | 不发布 |
| 本地 / 平台证据链接 | 本地候选文件见第 3 节 | 只读 Coral / Dorado 核验，未写线上 |
| diff-show 状态 | `ready` | Current Draft MR: `https://code.byted.org/ad/search_nexde/merge_requests/9` |

## 3. 变更文件

| 文件 | 变更类型 | 对应 Tech Design 章节 | 说明 |
|---|---|---|---|
| `code/ad_dwa.dwa_search_traffic_ad_metrics_di_utc0.required_columns.sql` | 新增本地候选 | Data Models / Upstream contract | 上游 ad-side 表需要先提供两个完整 outer + excluding pseudo ads numerator。 |
| `code/dm_search_traffic_intent_metrics_di_utc0.add_columns.sql` | 新增本地候选 | Tables / Physical schema | 目标 DM 表追加两个 BIGINT 字段。 |
| `code/dm_search_traffic_intent_metrics_di_utc0.dorado_sql.patch.sql` | 新增本地候选 | Producer SQL | Dorado task `304619354` 透传两个新增字段；顶层 SELECT 按 ALTER 追加列序放在分区字段前。 |
| `code/search_intent_dataset_new_sg.metrics.yml` | 新增本地候选 | Dataset metrics | `Search Intent Dataset New SG` 新增 2 个 PVR 指标草稿。 |
| `code/validation_intent_pseudo_outer_pvr.sql` | 新增本地候选 | Test Case | G4 验数 SQL：字段覆盖、公式、子集关系、回溯区间覆盖。 |
| `code/latest-baseline/*` | 新增线上最新 baseline | Latest baseline | 本轮重新拉取的 Dorado SQL、DM DDL、DWA DDL、Aeolus fields。 |
| `code/generated-from-latest/dorado_task_304619354.after.sql` | 新增完整 after SQL | Producer SQL | 由最新 Dorado SQL 派生，新增两个顶层输出和两个 ad_tb 透传字段。 |
| `code/generated-from-latest/ad_dm.dm_search_traffic_intent_metrics_di_utc0.after.ddl.sql` | 新增完整 after DDL | Physical schema | 由最新 DM DDL 派生，追加两个目标字段。 |
| `code/generated-from-latest/ad_dwa.dwa_search_traffic_ad_metrics_di_utc0.after.ddl.sql` | 新增完整 after DDL | Upstream contract | 由最新 DWA DDL 派生，追加两个上游必需字段。 |
| `code/generated-from-latest/search_intent_dataset_new_sg.after.metrics.yml` | 新增 after 指标配置 | Dataset metrics | 由最新 Aeolus 相关字段快照派生，新增两个目标指标草稿。 |
| `diffshow/before_dm_schema_and_sql.sql` | 新增 diff 输入 | Diff Review | 当前状态聚焦 baseline。 |
| `diffshow/after_dm_schema_and_sql.sql` | 新增 diff 输入 | Diff Review | 本地候选 after-state。 |

## 4. NexDE 项目映射（仅 nexde_development 必填）

| Region | Project id | Project name | Tenant | Namespace | 说明 |
|---|---|---|---|---|---|
| sg | `not_applicable` | `not_applicable` | `not_applicable` | `not_applicable` | 本轮为 local_development。 |

## 5. 逐资产实现闭包

| 资产 | 变更内容 | SQL / DDL / Task 一致性 | Schema / 同步动作 | 状态 | 证据 |
|---|---|---|---|---|---|
| `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` | 本地候选追加 `outer_ad_show_valid_pv_without_pseudo_ads`、`g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads`。 | 只定义字段契约；真实 upstream producer 仍需 owner 实现。 | 需要 owner 补上游 DDL、生产 SQL 和跨区同步。 | WARN | 2026-08-27 Coral DDL 只读核验未命中两个完整字段。 |
| `ad_dm.dm_search_traffic_intent_metrics_di_utc0` | 本地候选追加同名两个 BIGINT 字段。 | Dorado patch 直接从 `ad_tb` 透传；顶层 SELECT 放在分区字段前以匹配 ALTER 追加列序。 | 需要生产 DDL / Schema 生效和可能的 DECC/sourceRegionInfos 核验。 | READY_WITH_WARN | `code/dm_search_traffic_intent_metrics_di_utc0.add_columns.sql`、`code/dm_search_traffic_intent_metrics_di_utc0.dorado_sql.patch.sql` |
| Dorado task `304619354` | 本地候选新增两个输出表达式和 ad_tb 透传字段。 | 依赖上游字段先存在；不做非 outer / shop-only / Top6 替代。 | 本轮不写线上任务。 | READY_WITH_WARN | `code/dm_search_traffic_intent_metrics_di_utc0.dorado_sql.patch.sql` |
| `Search Intent Dataset New SG` / `Search Intent Analysis` | 本地候选新增两个 PVR 指标。 | 分母沿用 `Search PV`；分子依赖目标表新增字段。 | 本轮不写 Aeolus；发布后需刷新 dataset field registry。 | READY_WITH_WARN | `code/search_intent_dataset_new_sg.metrics.yml` |
| Intent 看板 | 暴露或引用两个新增 dataset 指标。 | 数据集指标发布后配置。 | 看板配置入口未补证，本轮不写线上。 | PENDING_OWNER_ACTION | G2 residual WARN |

## 6. 线上 Diff 检视

| 检查项 | 状态 | 证据 |
|---|---|---|
| local_development 已生成 diff-show 线上审查链接，或 nexde_development 已读取 MR diff | READY | Current Draft MR: `https://code.byted.org/ad/search_nexde/merge_requests/9`；内部 MR id `793373795444467`。 |
| nexde_development 已提供线上 MR diff / Codebase diff | NOT_APPLICABLE | 本轮未进入 NexDE 开发。 |
| 已处理 TooLarge / Truncated 文件 | NOT_APPLICABLE | 无 MR diff。 |
| 已核对 MR status / checks | NOT_APPLICABLE | 无 MR。 |

本地 diff-show 输入已准备：

- `diffshow/before_dm_schema_and_sql.sql`
- `diffshow/after_dm_schema_and_sql.sql`

线上 diff-show 结果：

- Current MR: `https://code.byted.org/ad/search_nexde/merge_requests/9`
- Superseded initial focused MR: `https://code.byted.org/ad/search_nexde/merge_requests/8`
- Base branch: `diff-show/intent-pseudo-outer-pvr-latest-20260827220519-base`
- Review branch: `diff-show/intent-pseudo-outer-pvr-latest-20260827220519-review`
- Source commit: `45b4e4054df329f00dcd817c48ee8e6270416ec9`
- Target/base commit: `7626304f832387a02804468e9346ac6d72b5391f`
- Changed files:
  - `code/sql/dm_search_traffic_intent_metrics_di_utc0/dorado_task_304619354.sql`
  - `code/sql/dm_search_traffic_intent_metrics_di_utc0/ad_dm.dm_search_traffic_intent_metrics_di_utc0.ddl.sql`
  - `code/sql/dwa_search_traffic_ad_metrics_di_utc0/ad_dwa.dwa_search_traffic_ad_metrics_di_utc0.ddl.sql`
  - `code/yaml/search_intent_dataset_new_sg/metrics.yml`
- Verified files: 4 modified files, 51 insertions, 22 deletions, all patches `TooLarge=false`。
- MR status: `open` + `draft`；mergeability false because draft, as expected for diff-only review.
- Check caveat: `path-governance` and `nexde-binding-check` failed because `ad/search_nexde` is a diff-only review workspace, not the real production NexDE GitOps project; privacy check passed, review status passed.

## 7. 范围检查

本地候选实现只覆盖 G2 审过的范围：

- 补齐两个 numerator 字段：`outer_ad_show_valid_pv_without_pseudo_ads`、`g_pos_0_to_3_outer_ad_show_valid_pv_without_pseudo_ads`。
- 新增两个 dataset PVR 指标，分母沿用 `Search PV`。
- 不新增维度，不替换既有相邻字段，不新增表，不修改 wiki，不执行线上发布。

明确未越界：

- 未使用 `g_pos_0_to_3_ad_show_valid_pv_without_pseudo_ads` 替代 Top4 outer。
- 未使用 shop-only / Top6 / promote-only 字段替代 PRD 口径。
- 未做生产 DDL、Dorado task update、Aeolus dataset update、dashboard update、MR merge 或回溯。

## 8. Helper 审查

| Helper | 状态 | 说明 |
|---|---|---|
| diff-show | READY | 已创建基于线上最新 baseline 的 diff-only Draft MR：`https://code.byted.org/ad/search_nexde/merge_requests/9`。 |
| ncmd-dw-code-review | NOT_RUN | 当前是本地候选片段；进入 NexDE/MR 前建议跑数仓 SQL review。 |
| g4-test-report | PENDING | `code/validation_intent_pseudo_outer_pvr.sql` 可作为 G4 输入。 |
| g5-dorado-backfill-audit | PENDING | PRD 要 2025-01-01 至今，发布后需要审计回溯。 |

## 9. 发布交接

| 动作类型 | 候选命令 / 入口 | 前置条件 | 状态 |
|---|---|---|---|
| PRODUCTION_DDL | `code/*.sql` 中的 ALTER 草稿 | owner review、上游字段实现、schema/DECC 核验、G4 测试计划确认 | NOT_EXECUTED |
| DORADO_TASK_UPDATE | `code/dm_search_traffic_intent_metrics_di_utc0.dorado_sql.patch.sql` | 上游字段已上线、目标表 schema 已生效、owner 确认列序 | NOT_EXECUTED |
| AEOLUS_DATASET_UPDATE | `code/search_intent_dataset_new_sg.metrics.yml` | 目标表字段可见，Aeolus field registry 刷新，owner 平台操作 | NOT_EXECUTED |
| DASHBOARD_UPDATE | Intent 看板 / DataHub Common | dataset 指标发布后配置展示 | NOT_EXECUTED |
| BACKFILL | 2025-01-01 至今 | 生产发布后 G5 审计实例、依赖和分区可读性 | NOT_EXECUTED |

## 10. 阻塞项与非阻塞风险

阻塞上线但不阻塞本地开发完成：

- 上游 `ad_dwa.dwa_search_traffic_ad_metrics_di_utc0` 未命中两个完整字段，需要 upstream owner 实现真实口径，DM 任务才可直接透传。
- DECC / sourceRegionInfos 仍未闭合，PRD 涉及 SG / US-TTP / EU-TTP 和历史回溯，生产上线前必须核。
- 看板配置入口未补证，本轮只给 dataset metric 草稿。
- diff-show 线上审查链接已创建，但该 MR 仅用于审查，不可 merge / publish。

非阻塞风险：

- `ALTER TABLE ADD COLUMNS` 会追加列，Dorado 顶层 SELECT 必须按追加列序在分区字段前新增表达式。
- 指标分母 `Search PV` 为 dataset 层字段名，实际 Aeolus 配置时需按平台字段 ID / 展示名绑定。

## 11. G3 结论

建议 G3 状态：`WARN`。

原因：G3 已按更新后的 skill 重新执行，先拉线上最新 Dorado SQL、Coral DDL 和 Aeolus dataset fields，再生成完整 after SQL/DDL/指标配置、G4 验证 SQL和基于最新 baseline 的 diff-show Draft MR；范围与 G2 一致。但上游真实字段实现、DECC/sourceRegionInfos、生产发布和回溯均未执行或未获授权。下一步可切换到 `nexde_development` 做真实 Codebase MR，或先进入 G4 细化测试报告。
