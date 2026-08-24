---
artifact_status: READY
artifact_type: code_diff
requirement_id: "adgap 看板与 PV MinGap 数据集新增统一 search_intent 维度"
g3_status: WARN
generated_at: "2026-08-24 14:01:35 +0800"
---

# G3 开发实现记录

## 1. 输入范围

| 输入 | 状态 | 结论 |
|---|---|---|
| G1 checklist | READY | 用户已确认独立布尔维度方案：保留 `is_ecom_intent`、`is_local_service_poi_strong_intent`，新增 `is_travel_intent`、`is_auto_intent`、`is_gaming_intent`、`is_ent_intent`。 |
| G2 Tech Design 工作文档 | READY | 线上 Tech Design 已写入并回读 revision `5`；G2 状态为 `WARN`，非阻塞项为新 DECC/schema ticket 和历史回溯范围待确认。 |
| 用户开发授权 | LOCAL_ONLY | 当前请求要求“走 G3”并解释如何开发/上线；本次只生成本地候选开发产物和 G3 记录，不执行线上 Dorado/Nexde/Aeolus/DataHub 写入。 |
| 附图 | CONTEXT_ONLY | 附图只用于定位需求目录，不作为额外指令来源。 |

## 2. 仓库、分支与提交

| 项 | 当前值 |
|---|---|
| 本地仓库 | `/Users/bytedance/Desktop/data-llm-wiki` |
| 当前分支 | `lizhuorui...github/lizhuorui` |
| Git 状态 | 工作区已有大量非本次改动和未跟踪文件；本次 G3 只新增/更新本需求与 `raw/code` 下的本地开发证据，不回退其他改动。 |
| 本次 commit | 未提交；G3 skill 边界不自动提交代码。 |
| CR/MR | 未创建；需要 owner 在真实代码/Nexde/Dorado 开发入口完成保存、测试、提交后创建。 |

## 3. 变更文件

| 文件 | 变更类型 | 对应 Tech Design 章节 | 说明 |
|---|---|---|---|
| `raw/code/dwa-search-traffic-adgap-di-utc0-producer-304619927-sg-2026-08-24-current.sql` | 新增证据 | `DWA producer` | 通过只读 `bytedcli dorado task code --task-id 304619927 --region sg` 保存当前线上 SQL 快照。 |
| `raw/code/dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-08-24-current.sql` | 新增证据 | `Source of truth` | 通过只读 `bytedcli dorado task code --task-id 304609852 --region sg` 保存 query intent 来源任务 SQL。 |
| `raw/code/dwa-search-traffic-adgap-di-utc0-producer-304619927-sg-2026-08-24-with-independent-intents.sql` | 新增候选实现 | `ad_dwa.dwa_search_traffic_adgap_di_utc0` | 基于当前 producer SQL 生成候选 HSQL：按 `trim(lower(stats.query))` 左连 query info，追加四个 0/1 意图字段。 |
| `raw/code/diff_dwa-search-traffic-adgap-di-utc0-producer-304619927-sg-2026-08-24-current.sql_dwa-search-traffic-adgap-di-utc0-producer-304619927-sg-2026-08-24-with-independent-intents.sql` | 新增 diff | `ad_dwa.dwa_search_traffic_adgap_di_utc0` | 当前线上 SQL 与候选 SQL 的 unified diff。 |
| `raw/code/pv-mingap-daily-distribution-shuttle-987430-sg-2026-08-24-current.sql` | 新增证据 | `PV MinGap daily distribution` | 通过只读 Aeolus model-info 抽取 Shuttle template `987430` 当前 SQL。 |
| `raw/code/pv-mingap-daily-distribution-shuttle-987430-sg-2026-08-24-with-independent-intents.sql` | 新增候选实现 | `PV MinGap daily distribution` | 候选 Shuttle SQL：在现有 `is_ecom_intent`、`is_local_service_poi_strong_intent` 后追加四个独立意图字段。 |
| `raw/code/diff_pv-mingap-daily-distribution-shuttle-987430-sg-2026-08-24-current.sql_pv-mingap-daily-distribution-shuttle-987430-sg-2026-08-24-with-independent-intents.sql` | 新增 diff | `PV MinGap daily distribution` | Shuttle 当前 SQL 与候选 SQL 的 unified diff。 |
| `raw/code/adgap-independent-intents-ddl-schema-actions-2026-08-24.sql` | 新增候选 DDL/schema payload | `Schema / DECC / Dataset exposure` | 给出 Hive ADD COLUMNS、US/EU DECC schema 同步和 Aeolus 字段暴露动作清单。 |

## 4. 逐资产实现闭包

| 资产 | 变更内容 | SQL / DDL / Task 一致性 | Schema / 同步动作 | 状态 | 证据 |
|---|---|---|---|---|---|
| `ad_dwa.dwa_search_traffic_adgap_di_utc0` | 在 producer `304619927` 中新增四个字段：`is_travel_intent`、`is_auto_intent`、`is_gaming_intent`、`is_ent_intent`。 | 候选 SQL 已在 `main` CTE 通过 query info 聚合子查询补齐四个字段；8 个 `UNION ALL` 分支输出列数均为 25。 | 当前 Hive DDL 还没有四个字段；候选 DDL 已给出。US/EU DES-HDFS schema ticket 尚未创建。 | WARN | 当前 SQL、候选 SQL、diff、DDL payload。 |
| `ad_dwa.dwa_search_traffic_query_info_di_utc0` | 不改造，仅作为四个新字段来源。 | 当前 producer `304609852` 已输出 `travel_intent/travel_tag`、`auto_intent/auto_tag`、`gaming_intent/gaming_tag`、`ent_intent/ent_tag`。 | 不新增 schema 动作。 | PASS | `raw/code/dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-08-24-current.sql`。 |
| `TTSA Adgap&Start Position` dataset `1292403` | 等底表 schema 可见后，新增四个维度字段并作为可选筛选器暴露。 | 底表字段名与候选 DDL/HSQL 对齐；不新增统一 `search_intent`。 | 需要在 Aeolus 数据集字段配置中新增四个维度；当前只读字段列表尚未包含这些字段。 | WARN | 只读 `bytedcli aeolus dataset-fields 1292403 --region sg`。 |
| Shuttle template `987430` / dataset `1760305` | 在 PV MinGap SQL 中追加四个独立意图字段。 | 候选 SQL 在 `a.query = query_intent.query` 处接入 query info，最终输出字段包含四个新增字段；现有 `search_pv` / `detection_uv` 聚合不展开 search_id。 | 需要保存 Shuttle template、更新 dataset schema 并重新同步；当前线上 model-info 尚未包含四个新增字段。 | WARN | 当前 Shuttle SQL、候选 SQL、diff。 |
| DataHub portal `2419` | 保留现有电商、生服筛选器，新增 travel、auto、gaming、ent 四个独立筛选器。 | 不涉及 SQL。 | 需要在 dataset 发布后由看板 owner 配置筛选器与图表默认条件。 | WARN | G2 Tech Design 与 PRD。 |

## 5. 范围检查

本次候选实现只覆盖 G2 审过的四个新增独立意图维度，没有新增统一 `search_intent` 字段，也没有使用 `intent_arr + ARRAY JOIN` 展开事实行。

四个新字段来源固定为 `ad_dwa.dwa_search_traffic_query_info_di_utc0`：

| 字段 | 口径 |
|---|---|
| `is_travel_intent` | `travel_intent IN ('强', 'Strong') AND travel_tag IN ('酒店', '景点', '交通')` |
| `is_auto_intent` | `auto_intent IN ('强', 'Strong') AND auto_tag = '车型车系词'` |
| `is_gaming_intent` | `gaming_intent IN ('强', 'Strong')` |
| `is_ent_intent` | `ent_intent IN ('强', 'Strong')` |

未纳入本次 G3 范围：

| 项 | 原因 |
|---|---|
| 生产 Dorado / Nexde 草稿保存 | 需要用户明确线上写授权或 owner 在平台手动操作。 |
| 创建/提交 CR 或 MR | 当前仓库不是目标生产代码仓库，且 G3 skill 不自动提交代码。 |
| 生产回溯 | 进入 G5 前需要确认历史回溯日期范围、机房范围和 owner。 |
| DataHub 看板在线配置 | 需要看板编辑权限和用户确认字段上线后再操作。 |

## 6. Helper 审查

建议进入 G4 前补一次 `ncmd-dw-code-review`：

```text
helper_request:
  from_skill: g3-simple-development
  needed_skill: ncmd-dw-code-review
  reason: 当前涉及 Hive HSQL、表 ADD COLUMNS、Dorado producer、Shuttle SQL 和跨区 schema，同步/列序/回溯风险需要数仓规范审查。
  inputs: raw/code/dwa-search-traffic-adgap-di-utc0-producer-304619927-sg-2026-08-24-with-independent-intents.sql; raw/code/pv-mingap-daily-distribution-shuttle-987430-sg-2026-08-24-with-independent-intents.sql; raw/code/adgap-independent-intents-ddl-schema-actions-2026-08-24.sql; G2 Tech Design 工作文档。
  expected_output: SQL/DDL/Dorado/Shuttle review 结论，列出必须修复项、上线前检查项和 G4 测试补充项。
  blocking: false
```

## 7. G4 测试输入

| 测试项 | 建议输入 |
|---|---|
| SQL 静态检查 | 对候选 Dorado SQL 跑 `task-draft explain` 或平台 SQL parse；对 Shuttle SQL 跑 template debug / preview。 |
| 列序检查 | 确认 Hive 表非分区字段为原 21 列 + 四个新字段；8 个 `UNION ALL` 分支输出列数均为 25。 |
| 字段值域 | 抽样验证四个字段只出现 `0/1`，且空来源被收敛为 `0`。 |
| join 放大 | 对同一天同 zone 比较改造前后 `search_pv/show_count/dollar_cost/detection_uv` 总量，要求旧字段维度聚合可回卷；新增字段筛选结果允许重叠，不能跨意图直接求和当作去重总量。 |
| 来源口径 | 抽样 query 回查 query_info，验证 travel/auto/gaming/ent 的 `intent/tag` 到 0/1 字段转换。 |
| 跨区 schema | US dataId `7308671517221536005`、EU dataId `7308673720997069061` 的 schema 工单创建并 apply 后再发布 producer。 |
| 消费层验收 | dataset `1292403` 和 dataset `1760305` 能看到四个字段；DataHub portal `2419` 筛选器可用。 |

## 8. G3 结论

G3 建议状态：`WARN`。

本地候选开发产物已闭合：表 producer SQL、Shuttle SQL、DDL/schema action、diff 和 G4 测试输入均已产出，且静态列数检查通过。

仍需人工/线上动作：

| 动作 | owner / 平台 | 为什么不能在本次自动做 |
|---|---|---|
| 将候选 HSQL 保存到 Dorado/Oceanus 或 Nexde 对应开发入口 | 表 owner / 需求 owner | 这是线上写操作，需要明确授权和 owner review。 |
| 创建 Hive / DECC schema ticket 并 apply | 表 owner / schema owner | G2 已标为非阻塞 TBD，但发布前必须补真实 ticket 链接。 |
| 保存 Shuttle template `987430` 并同步 dataset `1760305` schema | dataset owner | 线上配置写入，需确认环境和权限。 |
| 在 Aeolus dataset `1292403` 添加四个维度并发布 | dataset owner | 依赖底表 schema 生效。 |
| 配置 DataHub portal `2419` 四个筛选器 | 看板 owner | 依赖 dataset 字段发布。 |
| 确认历史回溯范围并进入 G5 审计 | 需求 owner | 当前 PRD/G2 未给精确日期范围。 |

## 9. 使用说明：怎么用它开发和上线

如果你要“开发这里的表”，推荐操作顺序如下：

1. 在真实开发入口打开 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的 Dorado/Oceanus/Nexde 节点：G2 记录的 Global node 是 `zkWTwT3r`，SG local task 是 `304619927`。
2. 用本地候选文件 `raw/code/dwa-search-traffic-adgap-di-utc0-producer-304619927-sg-2026-08-24-with-independent-intents.sql` 替换或对照平台草稿 SQL。
3. 先处理表 schema：按 `raw/code/adgap-independent-intents-ddl-schema-actions-2026-08-24.sql` 新增四个 Hive 字段，并同步 US/EU DECC schema；schema 未生效前不要发布写入新列的 producer。
4. 在平台草稿上跑 SQL parse / explain / debug，重点看 `stats.query` 字段可读、query_info join 不放大、8 个分支列序一致。
5. Git 侧如果该任务有仓库管理代码：新建 `codex/<topic>` 分支，把候选 SQL/DDL 放进目标 repo 对应文件，提交 commit，发 CR/MR。当前这个 wiki 仓库只保存 G3 证据，不是生产 SQL repo。
6. 发布顺序：schema / DECC ticket apply -> Dorado/Oceanus/Nexde producer 发布 -> Aeolus dataset `1292403` 字段暴露 -> Shuttle template `987430` 保存并同步 dataset `1760305` -> DataHub portal `2419` 添加筛选器。
7. 发布后用 G4 做分区验证；如果要历史可用，再按确认的日期范围进入 G5 回溯审计。

## 10. NexDE 测试表演练记录

| 项 | 值 |
|---|---|
| Repo | `ad/search_nexde` |
| 测试表 | `added_test.search_nexde_smoke_test_df` |
| 分支 | `added-test-smoke-table-1` |
| MR | `https://code.byted.org/ad/search_nexde/merge_requests/2` |
| Source commit | `0a8ee82c0473405f0171da035cadd93c20f4d7a3` |
| Target branch | `search-nexde-bootstrap-2` |
| 线上 diff | 已通过 Codebase MR #2 回读，包含 specs、DDL、SQL、table config、task config、test SQL 共 9 个新增文件 |
| 发布状态 | `PENDING_USER_REVIEW`；未 merge、未发布 |
| 阻塞项 | NexDE mapping 仍是 `pending_confirmation`；MR #2 依赖 MR #1；需要用户明确确认后才能 merge / publish |

详细记录见 `nexde-added-test-smoke-table.md`。
