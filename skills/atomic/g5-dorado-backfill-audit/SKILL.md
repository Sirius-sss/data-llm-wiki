---
name: g5-dorado-backfill-audit
description: "审计 Dorado/DataLeap 回溯条件、实例覆盖和跨机房依赖。用于判断任务在指定业务日期范围内是否满足回溯条件，核验实例状态、失败/等待原因、回溯进度、上游任务和 cross-region 顺序；用户提到回溯、补数、实例缺失、实例查询、上游是否满足、三机房、跨机房传输或回溯误判时使用。"
packageType: data-dev
---

# G5 Dorado Backfill Audit

用于只读核验 Dorado 回溯与实例覆盖。目标是回答：指定业务日期范围内，哪些日期已经有成功实例、哪些仍 pending/failed、哪些没有实例、哪些上游阻断了下游，以及最终数据分区是否可用。

## 核心原则

- “查询不到”不是“没有实例”。必须先区分 API error、查询过滤、空记录、pending、failed 和 succeed。
- `schedule` 或显式业务日期参数代表数据业务日期；`startTime`、`endTime`、`scheduleRunTime` 是执行时间，不能替代业务日期。
- `instance list` 适合范围扫描；确认某个业务日期时，优先使用 `instance record`。
- API error、超时、限流、权限失败、响应结构异常不能转换成“无实例”。
- 实例覆盖和数据可用性是两层结论：成功实例证明任务执行过，表分区查询才证明下游可以读取数据。
- 用户提供具体反例时，立即按业务日期重查，并重新计算所有依赖该结论的汇总。
- 默认只读。未获得明确授权，不执行 `backfill create`、`rerun`、`abort`、`set-success` 等写操作。
- 获得执行授权后，先选择与目标匹配的回溯命令。对已经存在系统实例、需要用最新线上版本重算历史分区的场景，默认使用 `dorado task rerun` 的 deep backfill 形态，不把 `dorado backfill create` 作为默认执行路径。
- 任何线上回溯写操作前，必须先按下方 `Grilling Invocation Contract` 关闭 P0 合同边界，并完成 `Final Backfill Plan Confirmation`；未闭合前不得调用 Dorado / Aeolus 的回溯、重跑、同步或终止接口。
- 对阶段化回溯计划，阶段覆盖默认只认“本轮回溯计划内提交并验收的实例”。曾经存在的历史 rerun/backfill、别人拉起的成功实例、未知来源的成功实例，只能作为背景证据，不能自动抵扣本轮阶段范围；除非用户在看到提交人/时间/版本/上游一致性后明确授权复用，否则必须按本轮计划重新回溯该日期段。

## Grilling Invocation Contract

本 Skill 拥有 Dorado 回溯审计与执行边界；`grilling` 只负责关闭 P0 合同边界。调用方式参照 `g2-tech-design` 的 P0 合同写法：发现 P0 缺失或冲突时，必须调用本地 `grilling`，把当前 P0 Boundary Status 交给它，让它用一轮 checklist 询问当前可问的用户拥有决策。

执行任何线上写操作前，必须构造并关闭 `Backfill Execution P0 Contract`。如果某一项可以从当前用户消息、已有本地回溯文档、Dorado 任务定义、Tech Design 或平台证据中可靠推断，可以标记 `inferred_with_source`；否则标记 `missing` 并进入 `grilling`。

用户说“拉起 / 执行 / 开始 / 直接跑 / 不用纠结”等，只能关闭 `execution_intent`，不能关闭 `final_plan_confirmation`。所有回溯启动前都必须先展示完整回溯计划并让用户确认；没有这个确认时，硬停止。

允许一次性向用户展示完整默认合同并询问“是否确认按这个回溯计划执行，或需要修改哪一项”。这仍然只算一个 P0 确认问题；用户在看到该计划后明确确认，才能执行。用户没有确认时，硬停止。

### Backfill Execution P0 Contract

| Slot | Mode | Closure rule |
|---|---|---|
| `execution_intent` | must_ask | 用户必须明确表达想执行本次线上写操作；历史授权不能自动延续到新阶段或新日期。该项不等于最终计划确认。 |
| `backfill_time_range` | must_ask if not explicit | 回溯业务日期。若已有日期，必须展示并确认，例如 `2026-08-14` 到 `2026-08-14`。 |
| `target_task_or_asset` | must_discover | task ID / 表 / dataset / app id / project id / region 必须明确。 |
| `dataset_sync_node_scope` | must_ask if target is dataset | 如果目标是 Aeolus/Fabric 数据集或 dataset sync，必须先发现并展示可同步节点，再询问用户本次要回溯/同步哪些节点。不得默认全量同步所有节点；用户确认节点范围前不得提交 dataset sync。 |
| `dataset_partition_format_check` | must_discover if target is dataset | 如果目标是 Aeolus/Fabric 数据集或 dataset sync，必须抽查目标节点源表的真实分区格式和分区层级，例如 `p_date=20260624` 或 `p_date=2026-06-24`、是否还有 `zone` 等二级分区。dataset sync 的日期入参和分区检查说明必须与真实源分区格式对齐；不得机械套用 `YYYY-MM-DD`。若目标节点存在多级动态分区，必须同时检查 `partitionConfList`、`syncConf.upstreamSettings.partitionConfList` 和 `lineageInfo.tableDependencies.partitions` 是否仍残留二级动态分区；必须确认同步接口能表达全部必需分区或平台会按日期覆盖所有二级分区。不能确认时标记为能力限制并停止。 |
| `input_params` | must_discover then must_ask if ambiguous | 任务参数必须明确；SQL 或任务定义出现 `{{zone}}` 时必须确认 `zone` 值。 |
| `max_parallelism` | must_ask | 默认 `5`，但必须展示并让用户确认或修改。 |
| `execution_checks` | must_ask | 回溯执行检查必须逐项展示并让用户确认：`表分区检查`、`上游实例状态检查`、`回溯不影响例行调度`、`回溯不影响例行数据`。默认勾选 `表分区检查` 和 `上游实例状态检查`，且这两项为必选检查，不允许关闭。 |
| `dependency_check` | must_ask | 调度依赖检查默认 `遵循依赖设置，上游完成后再开始执行`；必须展示并确认。禁止默认使用 `--skip-check`。 |
| `backfill_reason` | must_ask | 默认 `数据回刷`，但必须展示并确认或修改。 |
| `command_capability` | must_discover | 必须确认当前 CLI/API 能设置或验证上述关键字段。若不能设置 `execution_checks` 或 `dependency_check`，不得声称已设置；必须报告限制并停止，除非用户明确授权用受限能力执行。 |
| `duplicate_active_check` | must_discover | 同任务、同日期、同关键参数不得已有活跃 backfill/rerun；发现重复必须停止并报告。 |
| `plan_lineage_coverage` | must_discover then must_ask if reusing history | 阶段化回溯必须区分本轮计划实例和历史实例。历史成功实例只有在确认属于本轮计划，或用户明确确认复用后，才能作为本阶段覆盖；否则不得用它缩短本轮回溯范围。 |
| `final_plan_confirmation` | must_ask_after_discovery | 必须在展示完整回溯计划、命令形态、受限能力、重复检查结论之后询问用户确认。只有用户在该计划之后明确回复确认，才允许执行。不得用用户最初的“拉起/执行”请求替代。 |

推荐展示格式：

```text
请确认本次回溯配置：
- 回溯时间：<start> 至 <end>
- 目标：<region>/<project_id>/<task_id>/<table>
- 参数：<inputParams>
- 最大并行数：5
- 回溯执行检查：
  - 表分区检查：勾选（必选）
  - 上游实例状态检查：勾选（必选）
  - 回溯不影响例行调度：不勾选
  - 回溯不影响例行数据：不勾选
- 调度依赖检查：遵循依赖设置，上游完成后再开始执行
- 回溯理由：数据回刷
- 命令形态：<task rerun / backfill create / native api / dataset sync>
- 数据集节点范围：<仅 dataset sync 必填；列出 nodeId、节点名、源表/SQL、Dorado 托管任务、主要字段/指标摘要>
- 数据集分区格式：<仅 dataset sync 必填；列出源表实际分区样例、日期入参格式和是否存在二级分区>
- 能力限制：<如检查项无法设置，必须明确写出>
- 重复检查：<同任务同日期同参数是否已有活跃回溯>
- 本轮覆盖判断：<是否只使用本轮计划实例；若复用历史成功实例，列明来源并请求用户确认>

是否确认按以上回溯计划执行？如需修改，请指出字段和值。
```

### Final Backfill Plan Confirmation

所有线上写操作都必须经过最终计划确认，包括但不限于：`dorado task rerun`、`dorado backfill create`、Native backfill API、Aeolus dataset sync、终止回溯、set-success。

确认规则：

1. 先完成所有可发现事实：任务、project、region、日期、参数、队列、并发、命令能力、重复活跃回溯检查。
2. 如果目标是 Aeolus/Fabric 数据集，先读取 dataset model/settings，列出所有候选同步节点，并说明每个节点的：
   - `nodeId`、节点名、节点类型；
   - 源表、SQL 或托管 Dorado task；
   - 该节点主要产出的维度/指标或热字段摘要；
   - 是否和当前变更/本轮回溯目标相关。
3. 对 dataset sync，必须抽查用户确认节点的源表分区样例。若 `SHOW PARTITIONS` 或等价查询显示真实分区为 `p_date=20260624`，则 sync 计划应优先使用 compact 日期入参 `20260624`；若真实分区为 `p_date=2026-06-24`，则使用带横线日期。若存在 `zone` 等二级分区，必须继续读取 dataset model 的 `partitionConfList` / `upstreamSettings.partitionConfList` 和托管 Dorado task 的 `partitionInfo` / SQL 参数，确认：
   - 源表实际分区层级，例如 `p_date=20260624/zone=us|row|eu`；
   - dataset sync 接口是否能显式传入或覆盖这些二级分区；
   - 托管任务写入配置是否只写 `p_date`，还是同时写入 `p_date` 和二级分区。
   如果 CLI/API 只能传日期，且平台分区检查无法确认会自动覆盖二级分区，必须把 `command_capability` 标记为 `conflict`，停止提交并要求用户先修数据集同步配置、抓 UI payload 或明确授权绕过分区检查风险；不得把“源表有 p_date 数据”当作 dataset sync 一定可执行的依据。
   如果已经从 `partitionConfList` / `upstreamSettings.partitionConfList` 移除了二级分区，但 `lineageInfo.tableDependencies.partitions` 仍残留类似 `p_date=/zone=${dynamic}` 的表达式，不得认为配置已完全修复；必须先确认血缘缓存或数据集模型已刷新到一致状态，再重新提交 dataset sync。
4. 对 dataset sync，必须让用户明确选择本次同步节点。命令必须使用 `--node-id <nodeId>` 显式限定用户确认的节点；只有用户明确要求“全量节点/所有节点”时，才允许不传 `--node-id` 或传入全部节点。
5. 对阶段化回溯，先确认本阶段依赖的上游和同阶段日期覆盖是否来自本轮计划。历史成功 rerun/backfill 不得默认视为本轮完成范围；若想复用，必须把历史 triggerId、创建时间、任务版本、上游一致性和复用风险展示给用户并获得明确确认。
6. 再向用户展示完整回溯计划和风险/限制。展示必须包含最终将执行的命令形态或 API 形态。
7. 必须调用 `grilling` 询问一个最终确认问题：`是否确认按以上回溯计划执行？`
8. 用户必须在该问题之后明确确认，例如 `确认`、`按这个执行`、`可以执行`。用户在计划展示前说过的 `拉起`、`开始`、`直接跑`、`不用纠结` 不能作为最终确认。
9. 如果计划、参数、能力限制、重复检查结论、dataset 节点范围、dataset 分区格式或历史实例复用结论发生变化，之前的最终确认失效，必须重新展示计划并再次确认。
10. 若用户要求“以后都不用确认”，只能视为无效授权；本 Skill 仍必须逐次确认。

### P0 Hard Stop

只要 `Backfill Execution P0 Contract` 中任一 P0 slot 为 `missing`、`conflict`，或 `command_capability` / `final_plan_confirmation` 未确认，唯一允许的动作是：

- 只读发现任务、实例、表分区、CLI/API 参数能力；
- 构造或更新 P0 Boundary Status；
- 调用 `grilling` 以一轮 checklist 询问当前可问的未闭合用户决策；
- 向用户报告阻塞项。

不得执行 `dorado task rerun`、`dorado backfill create`、Aeolus dataset sync、终止回溯、set-success 或任何线上写操作。

## 输入标准化

开始前确认以下字段：

| 字段 | 要求 |
|---|---|
| `region` | 目标机房，例如 `sg`、`us-ttp`、`eu-ttp2` |
| `project_id` | Dorado 项目 ID |
| `task_id` | 任务 ID；不要把 instance ID 当成 task ID |
| 业务日期范围 | 明确起止日期，按 `YYYY-MM-DD` 处理 |
| 判定目标 | 实例覆盖、回溯进度、上游满足性或最终分区可用性 |

日期范围必须转换为完整业务日期集合，不能只根据接口返回的总数推断覆盖情况。

## 标准流程

### 1. 获取任务定义

先读取任务详情，确认项目、机房、任务类型、回溯策略和依赖任务：

```bash
bytedcli -j dorado task get <task_id> --region <region>
```

记录：

- `taskId`、`projectId`、`region`
- 任务名和任务类型
- `lookbackNoteType` / 回溯策略
- 直接依赖的 task ID
- global task 的 remote view、跨机房引用和 SQL 依赖

### 1.5 选择回溯执行命令（仅执行授权后）

如果目标是“已有历史业务日期已经存在 system 实例，但因代码 / 口径 / 字段更新需要重算历史分区”，默认使用 `task rerun` 的 deep backfill 形态：

```bash
bytedcli -j dorado task rerun <task_id> \
  --region <region> \
  --project-id <project_id> \
  --start-biz-date <YYYY-MM-DD> \
  --end-biz-date <YYYY-MM-DD> \
  --scope single_task_backfill \
  --trigger-type backfill \
  --max-parallelism <n> \
  --queues <queue> \
  --input-params '[{"name":"zone","paramValue":"us","type":"task_custom"}]'
```

命令选择规则：

1. `single_task_backfill + trigger-type backfill` 是历史分区重算的默认选择。
2. 需要传任务参数时，使用 `--input-params`，元素包含 `name`、`paramValue`、`type`；例如 `zone=us` 用 `[{"name":"zone","paramValue":"us","type":"task_custom"}]`。
3. `--max-parallelism` 默认建议 `5`，但必须经用户确认；`--queues`、日期范围、回溯理由、执行检查和依赖策略也必须显式确认。
4. `dorado backfill create` 不作为已有成功实例重算的默认路径；它可能不展开已存在 system 实例，导致空计划或误判。只有当用户明确要求创建回溯计划、补缺失实例，或已经验证该接口适合当前任务时才使用。
5. `trigger-type rerun` / `single_task_rerun` 只在用户明确要求普通重跑，或确认不需要 deep backfill 语义时使用。
6. 当前 `bytedcli dorado task rerun` CLI 不能暴露全部执行检查参数，且会把 `checkTypes` 写成空数组。若用户要求 `表分区检查` / `上游实例状态检查`，不得降级提交不带检查项的 CLI 命令。
7. 当前命令或接口如果无法设置 `表分区检查` / `上游实例状态检查` / `回溯不影响例行调度` / `回溯不影响例行数据`，必须在执行前报告限制；其中 `表分区检查` 和 `上游实例状态检查` 为必选检查，无法设置或无法验证时不得按“完整默认配置”执行。

### 1.6 执行检查参数能力状态

在没有抓到 Dorado UI 的真实提交 payload 并完成单日验证前，不得声称已经能设置 `表分区检查` / `上游实例状态检查`。必须把该能力标记为 `UNVERIFIED`，并停止正式范围回溯。

已知候选字段和验证状态：

| UI 参数 | 候选字段 | 状态 |
|---|---|---|
| 表分区检查 | `checkTypes` 包含 `hive-table-partition` | `UNVERIFIED`：`/task/lookBack` 带该字段曾返回平台未知错误；`/backfill/v1/backfills` 带该字段可创建空计划但未展开实例，不能证明生效。 |
| 上游实例状态检查 | `checkTypes` 包含 `upstream-instance-status` | `UNVERIFIED`：同上。 |
| 回溯不影响例行调度 | `notAffectSysDownstreamSchedule` |
| 回溯不影响例行数据 | `notAffectSysDownstreamData` |
| 调度依赖检查：遵循依赖 | `skipCheck: false` |
| 最大并行数 | `maxParallelism` |
| 回溯理由 | `message` |

已验证失败路径：

1. `bytedcli dorado task rerun`：可成功发起 deep backfill，但 `checkTypes: []`，控制台显示 `表分区检查：不检查`、`上游实例状态检查：不检查`。
2. `/task/lookBack` 直传 `checkTypes: ["hive-table-partition", "upstream-instance-status"]`：曾返回 Dorado 平台未知错误，未创建回溯。
3. `/task/lookBack` 直传 `instanceChecks` / `tablePartitionCheckState`：OG 网关拒绝，提示这些字段未 schema tagging，未创建回溯。
4. `/dorado-api/backfill/v1/backfills` 直传 `checkTypes`：可返回 backfill ID，但对已有 system 实例重算场景可能 `totalInstanceCount=0`，不能验证检查项生效。

只有在抓取 UI HAR 或平台文档证明真实提交字段，并完成单日回溯后用 `backfill get` 验证 `instanceChecks` 不再是 `not_check`，才可把能力状态改为 `VERIFIED`。

目标 verified 配置应至少满足：

```json
{
  "backfillScope": "single_task_backfill",
  "triggerType": "backfill",
  "maxParallelism": 5,
  "message": "数据回刷",
  "skipCheck": false,
  "checkTypes": ["hive-table-partition", "upstream-instance-status"],
  "notAffectSysDownstreamSchedule": false,
  "notAffectSysDownstreamData": false,
  "enableInstanceStatusMonitor": true
}
```

注意：`checkTypes` 不能为空；否则控制台会显示 `表分区检查：不检查`、`上游实例状态检查：不检查`，不能视为安全默认配置。但仅构造出 `checkTypes` 不等于平台已接受并生效，必须以计划详情中的 `instanceChecks` 为准。

### 2. 选择实例查询方式

确认单个业务日期时，使用：

```bash
bytedcli -j dorado instance record <task_id> \
  --region <region> \
  --project-id <project_id> \
  --schedule 'YYYY-MM-DD+00:00:00'
```

读取返回结果后，必须再次校验实例对象自身的 `schedule` 是否与请求业务日期完全一致。若接口返回了其他日期的实例，不得把它计入当前日期；应标记为 `QUERY_MISMATCH` 并重试或换用其他查询方式。

`instance list` 只能用于初步扫描：

```bash
bytedcli -j dorado instance list \
  --region <region> \
  --project-id <project_id> \
  --task-id <task_id> \
  --page 1 --page-size 200
```

不要使用 `start-task-time/end-task-time` 来判断历史业务日期是否有回溯实例，除非已经确认该接口字段按业务日期过滤。回溯实例可能在数月后执行，执行时间与 `schedule` 通常不在同一时间段。

若列表接口与日期级查询冲突，以成功的日期级 `instance record` 和最终分区检查为准，并在报告中说明冲突来源。

### 3. 保存原始响应并分类

每个业务日期必须保存或至少记录：

- 查询时间和查询参数
- 顶层 API 状态与错误信息
- `schedule`
- instance ID
- `statusAlias` / `statusDesc`
- `runTypeAlias`
- `submitTime`、`startTime`、`endTime`
- `triggerId`

使用以下状态分类，不得合并：

| 分类 | 含义 | 是否满足实例覆盖 |
|---|---|---|
| `API_ERROR` | 请求失败、403、超时、限流或响应结构异常 | 未确认 |
| `QUERY_MISMATCH` | 返回了实例，但实例自身 `schedule` 与请求业务日期不一致 | 未确认 |
| `NO_RECORD` | API 成功且明确返回该业务日期无实例 | 不满足 |
| `PENDING` | 实例存在但等待依赖或运行未完成 | 不满足 |
| `FAILED` | 实例执行失败 | 不满足 |
| `BACKFILL_POLICY_BLOCKED` | 任务不存在、未部署、不可运行或回溯策略不允许 | 不满足 |
| `UPSTREAM_BLOCKED` | 该任务的祖先依赖在同一业务日期未满足 | 不满足 |
| `NOT_VERIFIED` | 无权限或无法取得足够证据 | 未确认 |
| `SUCCEED` | 至少有成功实例 | 满足实例覆盖 |
| `PARTITION_MISSING` | 实例成功但目标分区仍不存在 | 不满足数据可用性 |

批量查询必须使用有限并发和重试。脚本不得把 `status=error`、`data=null` 或解析异常转换成 `NO_RECORD`。

### 4. 处理同一业务日期的多个实例

同一 `schedule` 可能存在 `system`、`backfill`、`rerun` 等多个实例。处理规则：

1. 先保留所有实例记录，不按 `runTypeAlias` 过滤。
2. 判断是否存在成功实例。
3. 如果最新实例失败但历史存在成功实例，分别报告“历史数据曾成功生成”和“本次回溯尝试失败”。
4. 若最终目标是确认可读数据，继续检查目标表分区；不能只看最新失败实例。

### 5. 校验上游是否满足回溯条件

“上游有成功实例”不等于“上游满足下游回溯条件”。对目标日期范围内的每个非忽略上游任务，逐日期检查以下条件：

1. **任务资格**：任务存在，处于可运行/已部署状态，且 `lookbackNoteType` 为允许回溯或有明确授权。
2. **日期覆盖**：该业务日期存在成功实例，或者目标上游表的对应分区已确认可读。
3. **祖先依赖**：上游任务的直接和间接依赖在对应日期也满足同样条件；需要应用任务依赖 offset，不能只比较同一天的日期。
4. **数据落盘**：如果该上游是表或 remote view，确认下游实际读取的分区已经存在；实例成功但分区不可读时，标记为 `PARTITION_MISSING`。
5. **证据完整**：权限不足、接口异常或无法访问对应机房时，标记为 `NOT_VERIFIED`，不能当作满足。

如果用户明确要求忽略某个上游（例如不可补齐的 ROI2 链路），必须在报告中单独列出“已忽略上游”和忽略原因，不得从总数中静默删除。

单个上游任务的日期级判定可以表示为：

```text
upstream_ready(u, d)
= task_eligible(u)
  AND (successful_instance(u, d) OR readable_partition(u, d))
  AND all_ancestors_ready(u, d)
```

下游可回溯日期必须取所有未忽略上游的交集：

```text
downstream_ready_dates
= intersection(upstream_ready_dates[u])
```

结果必须按“满足、阻断、未确认、已忽略”分别汇总，不能只输出一个成功率。

### 6. 核验表分区

当用户问的是“能否继续跑下游”或“数据是否已补齐”，必须增加分区层核验。实例成功只能作为任务层证据，不能替代表分区证据。

报告中明确区分：

```text
任务实例覆盖：151/151
成功实例覆盖：151/151
目标表分区可读：待核验 / 151/151
```

### 7. 核验上游和跨机房顺序

对下游任务逐级检查依赖，不只看直接依赖的总数。三机房链路按业务日期遵守：

```text
SG 本地任务 + US-TTP 本地任务 + EU-TTP2 本地任务
    -> cross-region 传输
    -> SG 下游任务
```

cross-region 使用 remote view 或跨机房表引用时，即使任务元数据只展示部分依赖，也必须检查被引用机房的本地表是否已经完成。

对于每个业务日期计算依赖交集：

```text
cross_region 可执行日期
= SG 本地成功日期
  ∩ US 本地成功日期
  ∩ EU 本地成功日期
```

不能因为某个机房整体有数据，就推断所有业务日期都可传输。

### 8. 检查回溯触发器

已知回溯 ID 时查看触发器进度：

```bash
bytedcli -j dorado backfill triggers \
  --backfill-id <backfill_id> \
  --region <region>
```

触发器进度只用于判断回溯计划推进情况，不能替代逐日实例和分区检查。

### 9. 提交后的展开与重复检查

仅当用户明确授权执行回溯后适用；未授权时仍保持只读审计。

提交 `backfill create`、`task rerun` 或 Aeolus dataset sync 后，必须立刻记录本次提交的最小身份：

- 提交命令和时间
- 返回的 `backfillId` / `triggerId` / sync job id
- `task_id`、`project_id`、`region`、业务日期范围
- 回溯类型：`rerun`、`backfill`、`single_task_backfill`、`multi_task_backfill`、dataset sync 等
- 关键参数：`inputParams`（例如 `zone=us`）、queue、max parallelism、skip-check / 依赖策略、检查项

提交后必须执行一轮展开核验和重复核验，再判断是否继续下游：

1. 用计划级接口查询本次回溯 ID：

   ```bash
   bytedcli -j dorado backfill get \
     --region <region> \
     --project-id <project_id> \
     --backfill-id <backfill_id>
   ```

2. 对业务日期范围抽查首日、尾日和至少一个中间日期；范围较长或准备继续下游时，逐日查询：

   ```bash
   bytedcli -j dorado instance record <task_id> \
     --region <region> \
     --project-id <project_id> \
     --schedule 'YYYY-MM-DD+00:00:00'
   ```

3. 对每个业务日期保留所有 `runTypeAlias in (rerun, backfill)` 的未完成实例，按 `triggerId` / `backfillId` 分组。
4. 如果同一 `task_id + schedule + key inputParams` 同时存在多个未完成的 `rerun` / `backfill` 计划，标记为 `DUPLICATE_ACTIVE_BACKFILL`。
5. 发现重复时，不得继续拉下游；必须报告重复的 ID、创建时间、执行状态、实例数和建议保留对象，并请求用户明确授权后才可 `abort` / 终止其中一个。

若刚提交后的计划级接口暂时返回空、实例接口尚未展开，不得立刻判定“没有提交成功”。先等待短间隔重试；仍无实例时，必须同时说明“计划级证据”和“日期级证据”的不一致，并优先检查是否使用了正确的 deep backfill 命令形态。

### 9.5 本轮计划覆盖与历史实例复用

阶段化回溯计划的验收粒度是“本轮计划链路”，不是“平台上曾经有过成功实例”。检查覆盖时必须把每个成功实例分成三类：

| 分类 | 含义 | 能否抵扣本轮阶段覆盖 |
|---|---|---|
| `CURRENT_PLAN_INSTANCE` | 由本轮回溯计划提交，且 triggerId/backfillId、提交时间、任务版本、参数和阶段顺序均匹配 | 可以 |
| `EXPLICITLY_REUSED_HISTORY` | 历史实例不属于本轮提交，但用户在看到来源、版本、上游一致性和风险后明确授权复用 | 可以，但报告中必须标注“复用历史” |
| `UNOWNED_HISTORY` | 别人或未知来源曾经拉起的 rerun/backfill，或无法证明属于本轮计划 | 不可以 |

默认规则：`UNOWNED_HISTORY` 只能说明“平台曾经算过这段日期”，不能说明“本轮阶段已回溯”。不得因为它成功就自动收窄本轮回溯日期范围。若发现本轮计划外的历史实例覆盖了部分日期，必须向用户说明并询问：

```text
这段日期已有历史成功实例，但无法证明属于本轮回溯计划。是否明确复用这批历史实例？如果不复用，我将按本轮计划重新回溯这段日期。
```

判断是否可建议复用历史实例时，至少检查：

- 历史 triggerId/backfillId、创建时间和提交时间；
- 任务版本是否与本轮目标版本一致；
- 上游阶段是否已经按本轮计划完成；
- 参数、region、project、queue、triggerType/backfillScope 是否一致；
- 用户是否明确接受复用历史结果带来的审计风险。

### 10. 阶段推进门禁

每拉起一轮回溯后，进入下一阶段前必须完成以下门禁：

1. 本阶段所有目标日期都存在本轮 `rerun` / `backfill` 实例，或明确说明哪些日期无需重跑。
2. 若目标日期只存在历史成功实例，必须已被标记为 `EXPLICITLY_REUSED_HISTORY`；否则仍视为本轮未覆盖。
3. 本阶段没有 `DUPLICATE_ACTIVE_BACKFILL`。
4. 本阶段没有 `FAILED`、`API_ERROR`、`QUERY_MISMATCH`、`NOT_VERIFIED`。
5. 本阶段实例全部成功；如目标是数据可读，还要完成目标表分区核验。
6. 下游阶段涉及写操作时，仍需用户明确授权；不得因为上一阶段授权而自动提交下一阶段。

## 结果报告模板

报告至少包含：

1. 检查时间、区域、项目、任务和业务日期范围。
2. 查询方法和字段语义说明。
3. 按机房/任务列出成功、pending、failed、无实例、API error 的数量。
4. 所有异常日期的完整列表。
5. 关键日期的实例 ID、状态、运行类型和结束时间。
6. 上游依赖阻断关系。
7. 实例覆盖与分区可用性的区别。
8. 下一步执行顺序；如涉及写操作，单独请求用户授权。

推荐表格：

| 机房 | 任务/表 | Task ID | 业务日期 | 实例 ID | 状态 | run type | 结论 |
|---|---|---:|---|---:|---|---|---|

## 本地回溯文档报告

当用户需要沉淀回溯计划、阶段执行状态、验收证据或后续推进方案时，在本地 `raw/references/` 下生成 Markdown 报告，命名形态建议为：

```text
raw/references/回溯计划_<YYYYMMDD>_<需求或链路简称>.md
```

文档至少包含：

- 来源文档、截图或用户上下文。
- 导入时间、导入原因、业务日期范围、上线日期。
- 阶段顺序、任务 ID、表名、region、project id、资产 ID；能够同步执行的任务放在同一阶段，不能同步执行的任务拆成连续阶段，不使用 A/B 子阶段；一个阶段的回溯计划写在同一行中。
- 已拉起回溯的 backfill ID、链接、命令形态和关键参数。
- 阶段门禁：计划级成功、异常检查、重复检查、分区抽查、下游参数确认。
- 下一阶段继续方式，以及是否需要用户再次授权。

除非用户已经明确要求生成文档，否则在完成回溯计划说明、状态检查或最终验收报告后，收尾时询问：

```text
是否需要我把这次回溯计划/检查结果生成一份本地回溯文档报告，落到 raw/references/？
```

## 本次误判的反模式

- 用执行时间范围筛选业务日期范围。
- 用 `instance list` 的总数直接推断分区覆盖。
- 将接口错误或空响应归类为“无实例”。
- 并发查询不做重试，且静默丢弃 stderr。
- 先输出“缺 N 天”，后续才验证具体日期。
- 发现用户反例后只解释旧结论，不重新查询。
- 只看任务状态，不看最终表分区。
- 把 cross-region 的任务调度实例和远端本地源数据视为同一层证据。

## 失败实例诊断

当状态为 `FAILED`，先读取实例详情和日志摘要：

```bash
bytedcli -j dorado instance get <instance_id> --region <region>
bytedcli -j dorado instance log-summary <instance_id> \
  --project-id <project_id> --region <region>
```

需要根因时再下载实例日志并扫描错误。只读诊断阶段不要执行 `rerun`、`set-success`、`abort` 或其他写操作。

## 与通用 Dorado Skill 的边界

`bytedance-dorado` 负责通用任务、实例、日志、回溯和运维命令；本 Skill 负责“如何正确判断回溯是否满足”的证据链和判定方法。涉及具体实例根因时，先按本 Skill 固定业务日期和实例 ID，再转入通用 Dorado 故障诊断流程。
