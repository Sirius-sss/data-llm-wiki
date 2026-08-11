---
name: dorado-backfill-audit
description: "审计 Dorado/DataLeap 回溯条件、实例覆盖和跨机房依赖。用于判断任务在指定业务日期范围内是否满足回溯条件，核验实例状态、失败/等待原因、回溯进度、上游任务和 cross-region 顺序；用户提到回溯、补数、实例缺失、实例查询、上游是否满足、三机房、跨机房传输或回溯误判时使用。"
packageType: data-dev
---

# Dorado Backfill Audit

用于只读核验 Dorado 回溯与实例覆盖。目标是回答：指定业务日期范围内，哪些日期已经有成功实例、哪些仍 pending/failed、哪些没有实例、哪些上游阻断了下游，以及最终数据分区是否可用。

## 核心原则

- “查询不到”不是“没有实例”。必须先区分 API error、查询过滤、空记录、pending、failed 和 succeed。
- `schedule` 或显式业务日期参数代表数据业务日期；`startTime`、`endTime`、`scheduleRunTime` 是执行时间，不能替代业务日期。
- `instance list` 适合范围扫描；确认某个业务日期时，优先使用 `instance record`。
- API error、超时、限流、权限失败、响应结构异常不能转换成“无实例”。
- 实例覆盖和数据可用性是两层结论：成功实例证明任务执行过，表分区查询才证明下游可以读取数据。
- 用户提供具体反例时，立即按业务日期重查，并重新计算所有依赖该结论的汇总。
- 默认只读。未获得明确授权，不执行 `backfill create`、`rerun`、`abort`、`set-success` 等写操作。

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
