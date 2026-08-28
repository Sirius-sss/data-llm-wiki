---
name: g4-test-report
description: "G4 测试报告阶段 Skill：用于 workflow-agent-development 按动态计划汇总开发前基线、发布前和发布后的 SQL/DDL、字段传播、粒度、指标回归、区域和残余风险验证，并产出或更新 test-report.md。"
packageType: data-dev
---

# G4 Test Report

`g4-test-report` 是 `workflow-agent-development` 的 G4 测试阶段 atomic skill。它负责把当前计划节点需要的验证转化为可审计的测试结论，并按开发前基线 / 发布前 / 发布后三类时点说明哪些风险已经被实际测试证明，哪些只能留给 CR CI、发布包 dry-run、Dorado 回溯审计或人工验收继续跟踪。

G4 默认只做验证和报告，不执行线上回溯、生产发布、终止实例、置成功、权限变更、生产 DDL 或测试表建表 DDL。

## 触发条件

- 用户明确调用 `g4-test-report`。
- `workflow-agent-development` 判断 G3 前必须先确认现状数据、上游分区、样例可用性、基线指标或测试方法，生成 `G4/baseline_before_dev`。
- `workflow-agent-development` 在 G3 开发完成后进入 G4 发布前测试阶段。
- 用户通过 G3 merge check 且真实发布发生后，`workflow-agent-development` 再次进入 G4 发布后测试阶段，更新同一个 `test-report.md`。

## 输入要求

- `requirement/<需求名>/state.json` 中存在当前 G4 plan step；如果是开发前基线测试，G3 可以尚未开始；如果是发布前或发布后测试，G3 应已经为 `PASS` 或可接受 `WARN`。
- 已有 G1 checklist、G2 Tech Design 工作文档。
- 已有 `requirement/<需求名>/code-diff.md`，且 G3 已记录开发范围和测试输入。
- 如存在实际开发 diff、SQL、DDL、Dorado 任务变更、CI 输出、查询结果或数据验证结果，应作为证据输入。

## 输出文件

固定输出：

```text
requirement/<需求名>/test-report.md
```

如果文件不存在，使用 G4 本 skill 模板 `skills/atomic/g4-test-report/references/test-report.md` 初始化。G4 完成前必须记录：

- 测试输入：G2 方案、G3 code diff、测试环境、样例业务日期、适用区域。
- 必需测试：实际 Query / 方法、预期、实际、状态、证据。
- 粒度、唯一性、Join 放大、NULL、枚举、边界场景。
- 指标核对和回归结论。
- 历史 / 区域 / 性能相关测试是否执行，以及不能执行时的原因。
- 对 G3 merge / CR ready 和后续 G5 回溯审计的影响。
- 残余风险和是否需要用户接受。

`test-report.md` frontmatter 中 `artifact_status` 只能在测试结论足以支撑下一阶段后改为 `READY`。

## 线上只读测试执行规则

当测试目标是表字段存在性、字段值覆盖、粒度回归、指标聚合校验、源表与目标表口径对齐等只读验证，并且 SQL 不会修改线上任务、表结构、实例状态、权限或回溯计划时，G4 可以直接调用 Aeolus / Hive / Coral 等只读接口执行测试，不需要额外向用户确认。

必须遵守：

- 写入或提交测试前，先判断操作风险；只读查询可以直接跑，任何 DDL、生产 DML、未授权测试表写入、任务重跑、回溯、置成功、发布、权限变更都必须停止并要求用户确认或转交对应阶段。
- 如果验证链路需要先新建测试表 / 影子表，G4 不得通过风神、Coral、Hive CLI 或其他接口执行 `CREATE TABLE`。必须先生成建表 SQL 和风神 Query Editor 入口，返回给用户粘贴运行，并把当前节点状态建议设为 `NEEDS_HUMAN`。
- 用户确认测试表已建好，或回传建表 Query Editor 链接 / task id / 执行状态后，G4 才能继续执行后续非 DDL 测试。
- 测试分区不能机械使用“当前最近一小时”。应选择相对较近但不紧贴当前时刻、且已经确认有数据的分区；如果用户指定分区，优先使用用户指定分区。
- 选择分区时必须结合表的分区粒度：小时表按 `p_date/hour/zone` 或实际小时分区测试，天表按 `p_date` 或实际天分区测试；不能用小时粒度套天表，也不能忽略必要的 `zone` 等分区字段。
- 对上线后验证，必须选择线上代码发布后的分区；发布前分区只能用于历史对照，不能作为新字段有数结论。
- 如果测试 SQL 可能扫描很大分区，应优先写成聚合覆盖检测，避免 `SELECT *` 和无意义大结果；可以不加业务 `LIMIT`，但要让输出是可检查的聚合结果。
- 每条正式测试必须在报告中记录：测试 SQL、样例分区、执行平台、测试链接、状态、结果摘要和结论。

## 风神测试执行与链接返回

G4 可以自行通过风神 / Aeolus 执行非 DDL 测试 SQL，并必须把运行链接回传给用户和 `test-report.md`：

- 优先使用 `bytedcli aeolus query-editor query one` 或 `query run` 执行验证 SQL；如果返回 `taskUrl`，直接记录该链接。
- 如果走 `aeolus viz-query` 或 `report query`，响应里的 `queryHistoryId` 可按 `<region baseUrl>/pages/dataQuery?appId=<appId>&id=<queryHistoryId>&sid=<datasetId>` 拼出可打开链接；`region baseUrl` 按 Aeolus region 映射选择，例如 `sg` 是 `https://aeolus-sg.tiktok-row.net`，`va` 是 `https://aeolus-va.tiktok-row.net`，`cn` 是 `https://data.bytedance.net`。
- 如果 CLI 只返回 task id / file id / folder id 而没有直接链接，报告中必须记录这些 id，并给出对应 region 的 Query Editor 入口，让用户能在风神页面搜索或打开任务。
- 任何已经执行的测试 SQL 都要在测试项下记录：执行命令或平台、SQL 正文、链接 / task id、状态、结果摘要。
- 如果风神查询失败，应记录失败链接 / task id、错误摘要和替代 SQL；不能把失败测试写成通过。

## 测试 SQL 与链接回填

G4 生成测试报告时，不能只写“已跑测试”或只贴结果截图。必须把可复跑的 SQL 正文写入 `test-report.md` 或在线 Tech Design 的测试章节，并把 Aeolus Query Editor / Hive / Coral 等测试链接放到同一测试项下。

推荐记录格式：

| 项 | 必填内容 |
|---|---|
| 测试目标 | 要证明的风险点，例如字段存在、字段有数、源表到目标表是否丢值。 |
| 测试分区 | 明确写出 `p_date/hour/zone` 或表实际分区。 |
| 测试 SQL | 可直接复跑的 SQL，保留反引号、CAST、有效值判断。 |
| 测试链接 | Aeolus Query Editor 或对应平台链接。 |
| 结果摘要 | 不粘贴海量明细，只写关键行数、差异、异常字段。 |
| 结论 | `PASS` / `WARN` / `BLOCK` / `NEEDS_HUMAN`，并说明下一步。 |

## 影子测试表 / 新建测试表流程

当用户明确要求创建测试表、影子表，或指定测试库执行开发前验证时，G4 可以准备测试表建表 SQL；但由于风神测试方式不能可靠代跑建表 SQL，G4 不得自行执行 `CREATE TABLE`，必须把建表动作交给用户在风神页面手动完成。没有用户明确授权时仍按“线上只读测试执行规则”处理，不主动准备建表或写数。

默认命名规则：

```text
<测试库>.<原表名>_<需求短标识>_<yyyyMMddHHmmss>
```

例如用户指定测试库 `addrd_test`，需求短标识为 `eui`，原表为 `dwd_overseas_search_pv_detail_daily_utc0`，则测试表命名为：

```text
addrd_test.dwd_overseas_search_pv_detail_daily_utc0_eui_20260827150530
```

命名必须包含日期和时间，不能只使用 `_test`，避免多人并行测试重名。若用户已指定更具体的命名规则，以用户指定为准。

创建测试表的通用步骤：

1. 从 Coral / Hive 获取原表最新 DDL；优先使用可审计接口，例如 `bytedcli coral hive table ddl --db-name <db> --table-name <table> --region <region>`。
2. 替换 DDL 中的库名和表名为测试库与测试表名；库名和表名都必须替换，不能把测试表建回原库。
3. 如开发方案新增物理字段，在 DDL 最后追加必要字段，字段类型和 comment 应与 G3 DDL / Tech Design 一致。
4. 将建表 SQL 写入当前需求工作区，例如 `requirement/<需求名>/test-ddl/<测试表名>.sql`；如果 `test-ddl/` 不存在再创建。
5. 返回给用户：目标测试表名、完整建表 SQL、推荐风神 Query Editor 入口、需要选择的 region / queue / engine、以及“请粘贴并运行，完成后把链接或 task id 回传”的明确指令。
6. 当前 G4 节点必须停在 `NEEDS_HUMAN`；`test-report.md` 中把建表测试项标为 `PENDING_USER_CREATE_TABLE`，不能标为 PASS。
7. 用户确认建表完成后，G4 先做 schema smoke test，例如 `DESCRIBE <测试库>.<测试表>` 或 `SELECT * FROM <测试库>.<测试表> LIMIT 1`，并把风神查询链接写入报告。
8. 如果需要写入测试表数据，G4 不能默认执行生产口径 DML。只有当用户明确授权“可以写测试表数据”时，才可以用 G3 开发后的 SQL 作为 DML 主体，保留原 SQL 的 Spark / Hive 参数，仅替换写入目标表和必要的上游影子表名，并通过 Query Editor 执行；否则只提供 DML SQL 和执行入口让用户手动运行。
9. DML 完成后至少执行字段存在、行数、join 放大、核心指标回归和新增指标源目标对数；这些非 DDL / 已授权测试查询可以由 G4 通过风神自行执行。
10. 在 `test-report.md` 或在线 Tech Design 测试章节回填：测试表名、DDL SQL 文件、用户执行的建表链接 / task id、后续验证 SQL、查询链接、结果摘要、残余风险。

建表交接给用户时，必须使用如下格式：

```text
workflow_input_request:
  from_skill: g4-test-report
  reason: 本次测试需要先新建测试表，G4 不能通过风神代跑 CREATE TABLE。
  target_table: <测试库>.<测试表名>
  ddl_file: requirement/<需求名>/test-ddl/<测试表名>.sql
  query_editor_url: <region 对应风神 Query Editor 入口>
  user_action: 请打开风神 Query Editor，粘贴 ddl_file 中的 SQL，选择指定 region / queue / engine 后运行。
  expected_return: 请回传建表 Query Editor 链接、task id 或确认表已创建。
```

`query_editor_url` 不能空缺。若无法从平台返回具体 Query Editor file 链接，至少按 region 给出风神入口：

| region | query_editor_url |
|---|---|
| `sg` | `https://aeolus-sg.tiktok-row.net` |
| `va` | `https://aeolus-va.tiktok-row.net` |
| `cn` | `https://data.bytedance.net` |
| `euttp` | `https://aeolus-eu-ttp.tiktok-eu.net` |
| `euttp2` | `https://aeolus-no.tiktok-eu.net` |
| `usttpusts` | `https://aeolus-tx.tiktok-usts.net` |

如果 region 不在上表或无法判断，先把 region 作为 `workflow_input_request` 的缺失项交给 workflow，不要编造链接。

## 字段覆盖与异常追查

字段透传或新增字段测试不能停在 `SELECT * LIMIT 1` 或 `IS NOT NULL`：

- 先做 schema / SELECT smoke test，证明字段存在且执行层可解析。
- 再做字段值覆盖测试，对每个字段分别输出 `non_null_rows` 和 `effective_rows`。
- 有默认值的数值字段不能用 `IS NOT NULL` 证明有业务数据；ID / count 类字段默认使用 `> 0` 作为有效值，除非 Tech Design 明确说明 0 是有效枚举。
- 字符串字段默认使用 `col IS NOT NULL AND TRIM(col) <> ''`；类似 `shop_id` 这种上游字符串 ID，如业务约定 `'0'` 是默认值，应额外排除。
- 0/1 标识位如果 0 和 1 都是有效业务值，默认以非空作为有效；如果非空为 0，应进一步输出 0/1 分布。
- 对明确异常字段，必须追加源表 vs 目标表对比测试，判断是源表未产出、目标表映射/透传丢失，还是样例分区没有对应业务流量。
- 对低覆盖字段，不直接判失败；标记为 `WARN` 并建议按业务过滤条件、更多小时/日期或用户验收样例继续测试。

## 用户 Check 后的二次分析

当用户说已经 check 了测试链接或测试结果已出，G4 应主动读取对应测试任务结果，完成二次分析并回写测试报告：

- 如果任务成功：提取关键结果，更新在线 Tech Design 或 `test-report.md` 的测试报告段落，列出通过字段、异常字段、低覆盖字段和推荐的进一步测试。
- 如果任务仍在运行：返回测试链接和当前状态，不要长时间轮询；说明用户可自行查看，后续用户确认有结果后再分析。
- 如果任务失败：记录失败原因、失败链接和下一步替代测试 SQL，不能把失败测试写成通过。
- 每次回写报告后，必须给用户返回测试链接和本次新增/更新的报告位置。

## 最小测试集

测试深度按风险决定，但不能低于当前变更能被证明安全所需的最小集合：

| 场景 | 必需验证 |
|---|---|
| 字段透传 / 简单维度传播 | SQL / DDL parse、SELECT / GROUP BY 完整性、Union / 列序一致、适用区域源字段可用、一个代表业务日期按旧粒度回卷核心指标。 |
| 新增或调整 Join | Join key 唯一性、行数放大、NULL 命中、重复 key、指标回归。 |
| 指标口径变化 | 新旧公式对比、样例日期 diff、核心维度切片、边界枚举、下游展示一致性。 |
| Schema / DECC / 同步变化 | 字段类型、comment、列序、分区、同步配置、外部 Schema 动作状态。 |
| 多区域 / 跨机房 | 每个适用区域的源可用性、任务 / 分区状态、不能覆盖区域的证据化 `NOT_APPLICABLE`。 |
| 回溯相关 | 不在 G4 执行回溯，但要写清需要 G5 审计的任务、日期、参数、依赖和分区检查。 |

Draft explain、完整 mirror、性能对比、全量指标回归不是所有需求的固定阻塞项；当环境不可用或成本不匹配时，必须写成 CR CI 检查、G5 审计输入或 residual risk，不能假装已执行。

## 输出口径

被 workflow 调用时，返回阶段状态建议：

- `PASS`：当前时点测试结论可支持进入下一阶段；发布前测试通过时回到 G3 做 merge 前用户 check，发布后测试通过时可进入 G5 或最终交付说明。
- `WARN`：测试通过但存在非阻塞风险，需在 G3/G5 持续跟踪。
- `NEEDS_HUMAN`：验收标准、测试范围、样例日期、owner 决策缺失，或需要用户先在风神 Query Editor 手动执行建表 SQL。
- `BLOCK`：关键校验失败、数据 diff 不可接受、指标口径不一致或无法证明变更安全。

## 边界

- 不执行线上回溯、重跑、发布或置成功。
- 不替代 `ncmd-dw-code-review`；需要代码或数仓规范审查时返回 helper request。
- 不替代 `g5-dorado-backfill-audit`；涉及 Dorado 回溯计划、实例覆盖或跨机房顺序时交给 G5。
- 不把“CI 待跑”“环境不可用”写成通过；只能写为后续检查或残余风险。
