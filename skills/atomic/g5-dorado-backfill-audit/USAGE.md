# g5-dorado-backfill-audit 使用说明

## 1. 输入参数

开始审计前必须明确：

| 参数 | 示例 | 说明 |
|---|---|---|
| `region` | `sg`、`us-ttp`、`eu-ttp2` | 任务所在机房 |
| `project_id` | `150000021` | Dorado 项目 ID |
| `task_id` | `307016318` | 任务 ID，不是实例 ID |
| `start_date` | `2026-01-01` | 起始业务日期 |
| `end_date` | `2026-05-31` | 结束业务日期 |
| `ignore_tasks` | `306334093` | 明确忽略的任务，可为空 |
| `check_level` | `instance` / `partition` | 实例层或实例加分区层 |

日期范围按完整业务日期集合处理。不能用接口返回总数直接推断覆盖情况。

## 2. 标准审计流程

### 第一步：读取任务定义

```bash
bytedcli --json dorado task get <task_id> --region <region>
```

记录以下信息：

- 任务名称、任务 ID、项目 ID、机房。
- `status`、`deployed`、`lookbackNoteType`。
- 直接依赖及依赖 offset。
- `outerDependencies`、remote view 和 cross-region 配置。

任务资格判定：

```text
task_eligible
= task exists
  AND deployed = true
  AND status 可运行
  AND lookbackNoteType = allow
```

任务详情接口返回权限错误时，标记 `NOT_VERIFIED`，不能标记为任务不存在。

### 第二步：范围扫描实例

```bash
bytedcli --json dorado instance list \
  --region <region> \
  --project-id <project_id> \
  --task-id <task_id> \
  --page 1 \
  --page-size 200
```

如果 `total > page_size`，继续查询后续页。范围扫描只能用于发现候选实例，不作为单日最终证据。

禁止使用以下字段筛选历史业务日期：

- `start-task-time`
- `end-task-time`
- `startTime`
- `endTime`

回溯实例可能在数月后执行，但其 `schedule` 仍然是历史业务日期。

### 第三步：按业务日期复核

```bash
bytedcli --json dorado instance record <task_id> \
  --region <region> \
  --project-id <project_id> \
  --schedule 'YYYY-MM-DD+00:00:00'
```

必须校验返回实例自身的：

```text
instance.schedule == 请求的业务日期
```

如果不一致，标记 `QUERY_MISMATCH`，不能把实例计入当前日期。

同一个业务日期有多个实例时：

1. 保留所有实例。
2. 只要存在成功实例，实例覆盖判定为 `SUCCEED`。
3. 如果最新实例失败但历史实例成功，分别报告历史成功和本次失败。
4. 如果目标是确认数据可读，继续核验表分区。

### 第四步：校验上游回溯条件

对每个非忽略上游任务、每个业务日期检查：

```text
upstream_ready(u, d)
= task_eligible(u)
  AND (successful_instance(u, d) OR readable_partition(u, d))
  AND all_ancestors_ready(u, d)
```

必须递归检查：

- 直接依赖。
- 间接依赖。
- 任务依赖 offset，例如 `-23` 小时到 `0` 小时。
- global task 的远端依赖。
- remote view 实际引用的远端表。

权限不足、机房不可访问或接口结构异常时，使用 `NOT_VERIFIED`，不能当作满足。

### 第五步：核验三机房顺序

对于 cross-region 链路，按业务日期计算：

```text
cross_region_ready(d)
= SG_local_ready(d)
  AND US_local_ready(d)
  AND EU_local_ready(d)
  AND cross_region_instance_succeed(d)
```

顺序必须是：

```text
SG / US / EU 本地任务完成
    -> cross-region 任务执行
    -> SG 下游任务执行
```

不能因为 cross-region 实例已经创建，就推断远端 US/EU 数据已经可读。

### 第六步：可选的分区核验

如果用户问的是“能否继续跑下游”或“数据是否补齐”，必须核验表分区：

```text
成功实例 != 分区一定存在
```

最终报告分开写：

```text
实例覆盖：151/151
成功实例：148/151
目标表分区：待核验 / 已核验
```

## 3. 结果汇总方式

不要只输出“缺 N 天”。至少输出四类集合：

1. `满足`：存在成功实例且资格条件满足。
2. `阻断`：pending、running、failed、no record 或上游阻断。
3. `未确认`：权限、接口、机房或分区证据不足。
4. `已忽略`：用户明确要求不参与判定的链路。

下游可回溯日期取所有未忽略上游就绪日期的交集：

```text
downstream_ready_dates
= intersection(upstream_ready_dates[u])
```

## 4. 推荐报告模板

```markdown
## 回溯条件审计结论

- 检查时间：YYYY-MM-DD HH:mm:ss
- 目标任务：<task_name> / <task_id>
- 机房：<region>
- 项目：<project_id>
- 业务日期：<start_date> ～ <end_date>
- 查询口径：按实例 `schedule` 判断，日期级异常用 `instance record` 复核

### 明确阻断

| 日期 | 任务 | Task ID | 状态 | 实例 ID | 阻断原因 |
|---|---|---:|---|---:|---|

### 未确认

| 任务 | Task ID | 未确认原因 | 影响范围 |
|---|---:|---|---|

### 已满足任务

| 机房 | 任务 | Task ID | 成功覆盖 |
|---|---|---:|---:|

### 已忽略链路

| 任务 | Task ID | 忽略原因 |
|---|---:|---|

### 最终判断

- 已验证可回溯日期：<N>/<total>
- 明确阻断日期：<date list>
- 未确认项：<N>
- 分区层是否核验：是 / 否
```

## 5. 失败实例继续诊断

先固定业务日期和实例 ID，再查看详情：

```bash
bytedcli --json dorado instance get <instance_id> --region <region>

bytedcli --json dorado instance log-summary <instance_id> \
  --project-id <project_id> \
  --region <region>
```

只读审计阶段不要执行：

- `rerun`
- `backfill create`
- `abort`
- `set-success`
- 任务配置修改

## 6. 常见误判

- 用实例结束时间筛选业务日期。
- 用实例列表总数推断日期覆盖。
- 将 API error 当成 `NO_RECORD`。
- 只看最新失败实例，忽略历史成功实例。
- 只看目标任务，不递归核验上游。
- 只看本地 SG 任务，不检查 US/EU 和 cross-region 顺序。
- 把实例成功直接等同于表分区可读。
