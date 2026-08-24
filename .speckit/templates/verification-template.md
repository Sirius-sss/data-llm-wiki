# Verification Tasks: [FEATURE NAME]

## 格式：`[ ] [T###] 描述`

- [ ]：任务状态 
  - [ ] 未勾选 = 尚未开始
  - [X] 已勾选 = 已完成
  - [!] 问题发现 = 无法自动修复并补充具体原因

任务完成/失败时，需要更新任务状态并记录相关信息。

## TestTableReleasePackage 定义文件示例
```yaml
kind: FederatedReleasePackage
metadata:
  tenant: ${tenant} # 与 $TestTableName.table.yml 中 tenant 字段值保持一致
  namespace: ${TestDBName} # 与 $TestTableName.table.yml 中 namespace 字段值保持一致 （通常就是${TestDBName}）
  region: ${region} # 与 $TestTableName.table.yml 中 region 字段值保持一致
  name: ${TestTableName}-${date}-${timestamp} # 例如：dm_gnv_instant_content_ord_detail_df-20250101-1762465858
spec:
  region: ${region} # 与 $TestTableName.table.yml 中 region 字段值保持一致
  desiredState: SUCCESS
  owner: ${owner} # 与 $TestTableName.table.yml 中 owner 字段值保持一致
  projectName: ${projectName} # 与 $TaskName.task.yml 中 projectName 字段值保持一致
  releasePackageName: ${TestTableName}-${date}-${timestamp}
  resources:
    - kind: FederatedTable
      database: ${TestDBName}
      tableName: ${TestTableName}
      regions:
        - US-East
```

## 前置条件与约束
- `$TaskName.task.yml`、`$TaskName.sql`、`$ProdTableName.table.yml`、`$ProdTableName.ddl.sql` 皆已存在
- `$TestDBName` 与 `$ProdDBName` 不同
- 测试仅允许读取生产库，不得向生产库写入

## MCP工具与参数规范（必须遵循）
- otter_apply(resource_spec: string)
- otter_get_resource_by_uuid(uuid: string)
- otter_explain_file(code_path: string)
- otter_debug_file(code_path: string, task_yaml_path: string, schedule_times: string[])
- otter_debug_result(instance_uuid: string)

参数一致性要求（必须）：
- code 必须与 `$TaskName.verification.sql` 文件内容完全一致
- task_yaml 必须与 `$TaskName.task.yml` 文件内容完全一致
- region 与任务/表资源保持一致（例如 US-East）

## 阶段 0: nexde check快速验证
- [ ] T000 执行 `nexde check -l -p path/to/$TaskName.task.yml`
  - 确认任务YAML格式、权限、语法、上游表存在性

## 阶段 1：准备测试用的Hive表
- [ ] T001 生成 `$TestTableName.verification.ddl.sql`
  - 将生产DDL的库名替换为 `$TestDBName`
- [ ] T002 生成 `$TestTableName.table.yml`（内嵌 `spec.ddl: |` 与 T001 完全一致）
- [ ] T003 应用测试表资源（使用 otter_apply）

## 阶段 1.1：发布测试表
- [ ] T004 生成 `$TestTableReleasePackage-{date}-{retry}.yml`
  - `spec.region/projectName/owner` 与 `$TaskName.task.yml` 对齐
  - resources 仅包含 `{ kind: Table, database: $TestDBName, tableName: $TestTableName }`
- [ ] T005 应用发布包（使用 otter_apply）
- [ ] T006 等待发布成功（使用 otter_get_resource_by_uuid 轮询至 `SUCCESS`）

## 阶段 2：准备测试 SQL
- [ ] T007 生成 `$TaskName.verification.sql`
  - 仅替换 INSERT 目标库至 `$TestDBName`，禁止写生产库

## 阶段 3：SQL Explain
- [ ] T008 使用 otter_explain_file 校验
  - 参数：code_path
  - 前置：T006 完成

## 阶段 4：SQL Debug
- [ ] T009 使用 otter_debug_file 触发调试
  - 参数：code_path、task_yaml_path、schedule_times（建议当前日期-1）
  - 前置：Explain 通过，SQL不写生产库
  - 说明：SQL Debug 为异步、长耗时任务；提交成功后须立即在 `specs/$FeatureName/verification-report.md` 写入一次“submitted”摘要（包含 instance_uuid/instanceId、schedule_times、region/queue、提交时间、code/task_yaml 一致性确认），后续在 T010 完成后补充最终状态与输出摘要；若报告文件不存在，需在此步骤创建（无需等待 Debug 完成）。
- [ ] T010 使用 otter_debug_result 轮询至 `SUCCESS/FAILED`
  - 若未完成，报告需保留“待完成”的标识，并记录当前状态/时间

## 阶段 5：验证报告
- [ ] T011 汇总 `otter_debug_result` 输出摘要（实例ID、时间、状态、错误信息）
  - 若仍在运行，保持“submitted/运行中”的阶段性报告条目，待完成后追加最终结果
- [ ] T012 生成报告（Explain/Debug 结论、数据校验、建议）至 `specs/$FeatureName/verification-report.md`

## 阶段 6：清理（可选）
- [ ] T013 删除 `sql/**_verification.sql`
- [ ] T014 删除 `ddl/**.verification.ddl.sql`

## 子任务清单（Action/Output 模板）
- T001 Action: 基于生产 DDL 生成验证 DDL；Output: `/src/code/ddl/$TestTableName.verification.ddl.sql`。
- T002 Action: 生成测试表资源 YAML（内嵌完整 DDL）；Output: `/src/config/table/$TestDBName/$TestTableName.table.yml`。
- T003 Action: otter_apply 该表资源；Output: 在 verification.md 记录 apply 结果（uuid/状态/时间）。
- T004 Action: 生成发布包 YAML；Output: `/src/config/release/$TestDBName/$TestTableName-{date}-{retry}.yml`。
- T005 Action: otter_apply 发布包；Output: 在 verification.md 记录结果。
- T006 Action: otter_get_resource_by_uuid 轮询发布包至 SUCCESS；Output: 在 verification.md 记录 releasePackage uuid、table uuid、commitId、deployId、deployTime。
- T007 Action: 生成/确认验证 SQL；Output: `/src/code/sql/$TaskName.verification.sql`（仅更换目标库为 `$TestDBName`）。
- T008 Action: otter_explain_file（参数：code_path）；Output: 在 verification.md/verification-report.md 写入解析结论。
- T009 Action: otter_debug_file（参数：schedule_times、task_yaml_path、code_path）；Output: 生成/更新 `specs/$FeatureName/verification-report.md`，并立即写入 submitted 摘要（instance_uuid/instanceId、schedule_times、region/queue、提交时间、一致性确认）。
- T010 Action: otter_debug_result 轮询至 SUCCESS/FAILED；Output: 在 verification.md/verification-report.md 更新状态与时间。
- T011 Action: 汇总 Debug 结果摘要；Output: 在 verification.md 记录实例ID、start/end、状态、errorMsg。
- T012 Action: 生成最终验证报告；Output: `/specs/$FeatureName/verification-report.md`（Explain/Debug/数据校验/建议）。
- T013/T014 Action: 清理调试用 SQL/DDL；Output: 删除 `sql/**_verification.sql` 与 `ddl/**.verification.ddl.sql`（可选）。

## LLM 执行指南（严格）
- 仅使用 otter_xxx MCP 工具完成 Apply/Explain/Debug/轮询；禁止使用非列出的工具。
- 在每个任务完成后，立即更新 `specs/$FeatureName/verification.md` 的状态与关键产物（uuid/状态/时间戳）。
- Debug 提交后即刻生成（如不存在）并写入 `verification-report.md` 的 submitted 摘要；未完成时必须保留“待完成”标识。
- Region/Queue 与任务/资源保持一致（默认 US-East；队列沿用 Task YAML）。

## 追加：可实施性保障（严格约束）
- 变量解析：
  - `$FeatureName` 来源于当前 specs 子目录名（如 `005-add-column-leaf-cate`）。
  - `$TaskName` 取 `spec.taskName`（若为空则取 `metadata.name`）。
  - `$tenant`/`$owner`/`$projectName`/`$region` 来自 `$TaskName.task.yml` 与生产表资源；region 默认 `US-East`。
  - `$ProdDBName` 来自生产表资源路径；`$TestDBName` 由用户输入，必须与 `$ProdDBName` 不同。
- DDL 规范：
  - 中文注释合并单行；与生产结构一致；目标库 `CREATE TABLE $TestDBName.$TestTableName`。
- YAML 规范：
  - 删除 `spec.ddlPath`；使用 `spec.ddl: |` 严格嵌入与文件一致的 DDL 文本。
  - `metadata.namespace=$TestDBName`；`spec.database=$TestDBName`；`spec.tableName=$TestTableName`。
- ReleasePackage 规范：
  - 路径 `/src/config/release/$TestDBName/$TestTableName-{date}-{retry}.yml`；`{date}`=yyyyMMdd；`{retry}`=001 起递增。
  - `metadata.name` 与 `spec.releasePackageName` 一致。
  - `spec.desiredState=SUCCESS`；resources 仅目标测试表。
- 记录更新：
  - 每步写入 Action/Output；失败用 `[!]` 并记录 error/traceId；轮询未完成保留“待完成”。
- 完成准则：
  - T003/T005：apply 返回 uuid 并成功态；T006：轮询至 SUCCESS；T008：Explain 通过；T009：拿到 instance_uuid 并写 submitted；T010：到最终态；T011/T012：完成汇总与报告。

