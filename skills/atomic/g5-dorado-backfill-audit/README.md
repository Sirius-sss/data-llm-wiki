# g5-dorado-backfill-audit

## 定位

`g5-dorado-backfill-audit` 用于判断 Dorado/DataLeap 任务在指定业务日期范围内是否满足回溯条件，并在用户完成计划确认后按已验证方式拉起直接数据回溯。

它先回答：

- 目标任务和上游任务是否允许回溯。
- 指定业务日期是否有成功实例。
- 哪些日期处于 `pending`、`running`、`failed` 或无实例状态。
- 三机房本地任务是否先于 cross-region 完成。
- cross-region 和下游任务是否被某个上游日期阻断。
- 实例成功和最终数据分区可读性是否一致。

用户明确要求“拉起数据回溯 / 实例回溯”时，执行路径固定为 Dorado native `/task/lookBack`，并显式勾选：

- `表分区检查`：`checkTypes` 包含 `hive-table-partition`
- `上游实例状态检查`：`checkTypes` 包含 `upstream-instance-status`
- `调度依赖检查`：`skipCheck=false`

已验证：当前 `bytedcli dorado task rerun` 可传 `--input-params`，但会固定提交 `checkTypes: []`；后续普通单任务回刷不要重复查该实现，也不要用它替代 native `/task/lookBack`。

单任务、非跨机房回溯不传复查人。若平台策略强制要求复查人，必须停止并让用户提供账号，不使用任何默认个人账号。

## 文件

- `SKILL.md`：运行规则、状态分类和判断标准。
- `README.md`：能力概览和快速入口。
- `USAGE.md`：详细使用流程、命令模板和报告格式。

## 触发场景

出现以下需求时使用：

- “这个表能不能回溯某段日期”。
- “上游哪些任务不满足回溯条件”。
- “某天为什么查不到实例”。
- “三机房数据和 cross-region 是否满足”。
- “回溯缺了多少天，之前的结论是否准确”。
- “实例成功后，目标表分区是否真的可读”。

## 核心原则

1. `schedule` 是业务日期，不能用 `startTime`、`endTime` 或 `scheduleRunTime` 代替。
2. `instance list` 用于范围扫描，具体日期优先用 `instance record` 复核。
3. API 错误、权限失败、超时和响应异常必须标记为 `API_ERROR` 或 `NOT_VERIFIED`，不能转换为“无实例”。
4. 同一业务日期存在多个实例时，保留所有实例，判断是否至少有一个成功实例。
5. 成功实例只证明任务执行过；表分区查询才证明下游可以读取数据。
6. 上游任务必须递归检查，不能只看目标任务的一层依赖。
7. 跨机房链路必须遵循：

   ```text
   SG 本地任务 + US-TTP 本地任务 + EU-TTP2 本地任务
       -> cross-region
       -> SG 下游任务
   ```

8. 用户指定忽略的链路必须单独记录，不能静默从结论中删除。

## 输出状态

| 状态 | 含义 | 结论 |
|---|---|---|
| `SUCCEED` | 存在成功实例 | 满足实例覆盖 |
| `PENDING` | 等待依赖或执行未完成 | 不满足 |
| `RUNNING` | 实例仍在执行 | 不满足当前回溯条件 |
| `FAILED` | 实例执行失败 | 不满足 |
| `NO_RECORD` | API 成功且明确没有该业务日期实例 | 不满足 |
| `API_ERROR` | 接口错误、超时、限流或响应异常 | 未确认 |
| `QUERY_MISMATCH` | 返回实例的 `schedule` 与请求日期不一致 | 未确认 |
| `NOT_VERIFIED` | 权限不足或证据不完整 | 未确认 |
| `PARTITION_MISSING` | 实例成功但目标分区不可读 | 不满足数据可用性 |
| `IGNORED` | 用户明确要求忽略的链路 | 单独列出 |

## 快速入口

详细操作请看 [USAGE.md](./USAGE.md)。核心命令如下：

```bash
# 读取任务定义
bytedcli --json dorado task get <task_id> --region <region>

# 范围扫描实例
bytedcli --json dorado instance list \
  --region <region> \
  --project-id <project_id> \
  --task-id <task_id> \
  --page 1 \
  --page-size 200

# 按业务日期确认实例
bytedcli --json dorado instance record <task_id> \
  --region <region> \
  --project-id <project_id> \
  --schedule 'YYYY-MM-DD+00:00:00'
```

## 边界

这个 Skill 默认只读；只有用户确认最终回溯计划后，才允许执行线上写操作。它不负责：

- 重跑、终止或置成功实例。
- 修改任务配置或 SQL。
- 自动申请项目、Dorado、Hive 或跨机房权限。
- 用发布包链路代替直接数据回溯。

实例根因分析可以在本 Skill 固定业务日期和实例 ID 后，交给通用 Dorado 运维 Skill 继续处理。
