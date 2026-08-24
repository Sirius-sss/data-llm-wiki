---
description: 根据用户输入的任务（Task）定义文件和测试用Hive数据库名，生成可立即执行的检验任务SQL代码的任务列表
---

## 用户输入解析
用户输入可以由Agent直接提供，或作为命令参数传入——如果不为空，你必须在继续提示前予以考虑。

解析输入变量
- 任务资源定义文件路径：`$TaskName.task.yml`
- 测试时使用的Hive数据库名：`$TestDBName`

## 路径与代码结构约定
```
spec.md # 需求描述文件
specs/
└── $FeatureName/
│   └── verification.md # 目标输出文件
src/
├── code/
│   └── ddl/
│       └── $ProdTableName.ddl.sql
│       └── $TestTableName.verification.ddl.sql # 待创建
├── code/
│   └── sql/
│       └── $TaskName.sql
│       └── $TaskName.verification.sql # 待创建
└── config/
    └── release/
    │   └── $TestDBName/
    │       └── $TestTableReleasePackage-{date}-{timestamp}.yml # 待创建
    └── table/
    │   └── $ProdDBName/
    │   │   └── $ProdTableName.table.yml
    │   └── $TestDBName/
    │       └── $TestTableName.table.yml # 待创建
    └── task/
        └── $TaskName.task.yml
```
- 一般情况下，`$TaskName`, `$ProdTableName`, `$TestTableName`,  `$TestTableReleasePackage` 均相同
- `$ProdDBName` 为生产库名，`$TestDBName` 为测试库名
- `$ProdTableName`, `$TestTableName` 为生产表名与测试表名, 测试表名通常与生产表同名，只是在库名上有差异，一般不需要添加`test_`前缀
- 注意：在实际使用中，`$ProdDBName`, `$TestDBName` 不能相同

## ReleasePackageResource 定义文件示例
```yaml
kind: FederatedReleasePackage
metadata:
  tenant: ${tenant} # 与 $TestTableName.table.yml 中 tenant 字段值保持一致
  namespace: ${namespace} # 与 $TestTableName.table.yml 中 namespace 字段值保持一致 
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
        - ${localRegion}
```


## TableResource 定义文件示例
```yaml
kind: FederatedTable
metadata:
  tenant: ${tenant} # 与 $ProdTableName.table.yml 中 tenant 字段值保持一致
  namespace: ${namespace} # 与 $ProdTableName.table.yml 中 namespace 字段值保持一致 （通常就是${ProdDBName}）
  region: ${region} # 与 $ProdTableName.table.yml 中 region 字段值保持一致
  name: ${TestDBName}.${TestTableName} # 与 $ProdTableName.table.yml 文件中表名保持一致
spec:
  region: ${region}
  database: ${TestDBName}
  tableName: ${TestTableName}
  isConsistentWithOtherRegions: true
  ddl: | # 与 $TestTableName.verification.ddl.sql 文件保持一致
    CREATE TABLE ${TestDBName}.${TestTableName} (
      # 将完整DDL内容内嵌于此，并与 $TestTableName.verification.ddl.sql 文件保持一致
    )
  regionalTables:
  - region: ${localRegion}
    typeName: "HiveTable"
    database: ${TestDBName}
    tableName: ${TestTableName}
```
注意事项
- 删除 `spec.ddlPath` 字段（如存在），统一改为 `spec.ddl` 内嵌完整 DDL 内容
- `spec.ddl` 的文本需与 `$TestTableName.verification.ddl.sql` 文件完全一致，避免发布校验不通过

## 执行流程（生成并更新验证任务列表文件 verification.md）

1. 解析用户输入
   - 任务资源定义文件路径：`$TaskName.task.yml`
   - 测试时使用的Hive数据库名：`$TestDBName`
2. 通过上下文，用户输入，`$TaskName.task.yml`文件路径及内容，解析出
   - `$TaskName.sql` （`codePath` 字段对应的值）
   - `$ProdTableName.table.yml` （生产表资源定义文件）
   - `$TestTableName.table.yml` （测试表资源定义文件）
   - `$TestTableName.verification.ddl.sql` （测试表DDL文件）
   - `$TestTableReleasePackage-{date}-{timestamp}.yml` （测试表ReleasePackageResource定义文件）
   - `$TaskName.verification.sql` （测试任务SQL文件）
   - `$FeatureName/verification.md` （验证任务列表文件）
   - `$FeatureName/verification-report.md` （验证报告文件）
3. 加载 `nexde-spec-kit/templates/verification-template.md`，并根据其格式，按以下任务完善并更新至 `specs/$FeatureName/verification.md`。
   3.1. 加载并分析任务资源定义文件
      - 解析 metadata 中的 `tenant`, `namespace`, `region`, `name`
      - 解析 spec 中的 `taskName`, `projectName`, `codePath`, `owner`
   3.2. 加载 `codePath` 对应的 HSQL 文件
      - 解析 INSERT 语句的目标表名、数据库名
      - 确认该表的资源定义文件存在（生产库）
   3.3. 从用户输入 `$ARGUMENTS` 中提取测试用 Hive 数据库名 `$TestDBName`
      - 示例：`测试Hive DB使用coral_ng_test_new` 提取 `coral_ng_test_new`
   3.4. 创建测试表 DDL
      - 基于 `$ProdTableName.ddl.sql` 创建 `$TestTableName.verification.ddl.sql`
      - 仅替换数据库名为 `$TestDBName`
      - 修复中文注释中的换行符，避免解析失败（例如将多行注释合并为单行）
   3.5. 创建任务使用的测试 SQL
      - 基于 `$TaskName.sql` 创建 `$TaskName.verification.sql`
      - 仅替换数据库名为 `$TestDBName`
   3.6. 创建测试表 YAML
      - 基于 `$ProdTableName.table.yml` 创建 `$TestTableName.table.yml`
      - 仅替换数据库名为 `$TestDBName`，并将 `metadata.namespace` 与测试库一致
      - 删除 `$TestTableName.table.yml` 中的 `spec.ddlPath` 字段（如存在）
      - 添加 `$TestTableName.table.yml` 中的 `spec.ddl` 字段，值为 `$TestTableName.verification.ddl.sql` 文件的完整内容（确保与文件一致）
      - 保持其余 `metadata` 与 `spec` 字段与生产一致，不修改表结构与逻辑
   3.7. 应用（apply）测试表资源
      - 前置：确保 `$TestTableName.verification.ddl.sql` 已生成，且内容与 `$TestTableName.table.yml` 中的 `spec.ddl` 字段一致
      - 使用 otter_apply 工具提交 `$TestTableName.table.yml`
   3.8. 创建发布测试表的release package yaml
      - 按release package 模板创建 `$TestTableReleasePackage-{date}-{timestamp}.yml`
      - 确保 `metadata.tenant`, `metadata.namespace`, `metadata.region`, `metadata.name` 与 `$TestTableName.table.yml` 中的对应字段一致
      - 确保 `spec.region`, `spec.projectName`, `spec.owner` 与 `$TaskName.task.yaml` 中的对应字段一致
      - 显式设置 `spec.resources[0].tableName = $TestTableName`
      - 显式设置 `spec.resources[0].database = $TestDBName`
      - 资源列表仅包含上述目标表（避免混入无关资源），并确认 `spec.desiredState = SUCCESS`
   3.9. 发布（apply release package yaml）
      - 使用 otter_apply 工具提交该 `$TestTableReleasePackage-{date}-{timestamp}.yml`
   3.10. 等待发布完成
      - 轮询 otter_get_resource_by_uuid 接口，直到 Release Package Resource 的状态为 `SUCCESS`
   3.11. 进行 SQL 解析（Explain）
      - 使用 `otter_explain_file` 工具校验语法、上游存在性、字段匹配与权限
      - MCP工具参数：`code_path`（必须与 `$TaskName.verification.sql` 文件path一致）
      - 更新`$FeatureName/verification-report.md`，添加 Explain 结果
      - 前置：测试表已发布完成（通过 uuid 查询确认）
      - 前置：确保 `INSERT OVERWRITE` 的目标库为 `$TestDBName`，且不存在写入生产库的语句
   3.12. 进行 SQL 调试（Debug）
      - 使用 `otter_debug_file` 工具执行调试 SQL（异步、长耗时任务）
      - MCP工具参数：`schedule_times`, `task_yaml_path`（必须与 `$TaskName.task.yml` 文件path一致）, `code_path`（必须与 `$TaskName.verification.sql` 文件path一致）
      - 计划时间：当前日期-1
      - 立即更新`$FeatureName/verification-report.md`写入“submitted”摘要：`instance_uuid/instanceId`, `schedule_times`, `region/queue`, 提交时间，code/task_yaml一致性确认；如果报告文件不存在，须在此步骤创建，无需等待 Debug 完成。
      - 前置：测试表已发布完成（通过 uuid 查询确认）
      - 前置：确保调试 SQL 不包含对生产库/表的写操作（仅允许读取生产库）
      - 前置： SQL解析成功（Explain 通过）
   3.13. 检查调试结果
      - 使用 `otter_debug_result` 工具查看结果（参数：`instance_uuid`）
      - 如果调试没有完成，更新已完成任务状态，提示用户等待以后再继续
   3.14. 验证报告
      - 分步骤更新，汇总 otter_explain_file 与 otter_debug_file 的结论
      - 如果需要，补充数据验证（如分区行数、字段分布等）
   3.15. 清理调试用代码（可选）
      - 删除 `ddl/**.verification.ddl.sql` 与 `sql/**_verification.sql`
      - 保留生产 DDL/SQL 与正式资源定义文件


## 文档输出与更新要求（严格）

- 产出文件：`specs/$FeatureName/verification.md`
  - 包含 T001–T014 的可执行子任务清单
  - 每个子任务明确：所用 MCP 工具（otter_xxx）、必需参数、前置条件与完成标准
  - 避免冗余文字，聚焦操作与记录（如 uuid、commitId、deployId、时间戳、状态）
- 产出文件：`specs/$FeatureName/verification-report.md`
  - Explain 阶段写入语法校验摘要；Debug 阶段在提交后立即写入 “submitted” 摘要（无需等待完成），并在结果完成后补充最终状态与输出摘要
  - 明确失败场景的错误摘要（errorMsg/TraceID）与修复建议
- 执行与记录规范：
  - 所有 Apply/Explain/Debug 必须由 `otter_xxx` MCP 工具完成
  - code/task_yaml 的字符串必须与文件内容完全一致后再调用 MCP 工具
  - Region/Queue 等参数与任务/资源保持一致（默认 US-East；队列沿用 Task YAML）

## 补充：变量与参数绑定规范（必须遵循）
- 变量来源映射：
  - `$FeatureName`：当前规格目录名（示例：`specs/005-add-column-leaf-cate/` → `005-add-column-leaf-cate`）。
  - `$TaskName`：优先取 `$TaskName.task.yml` 的 `spec.taskName`，如为空则使用 `metadata.name`。
  - `$ProdDBName`：生产表资源目录名（示例：`/src/config/table/${ProdDBName}/${ProdTableName}.table.yml`）。
  - `$TestDBName`：来自用户输入的测试 Hive 数据库名（必须与 `$ProdDBName` 不同）。
  - `$ProdTableName`：生产 DDL/YAML 文件名的主名称（不含扩展名）。
  - `$TestTableName`：与 `$ProdTableName` 相同（仅库名不同，不加 `test_` 前缀）。
  - `$region`：与任务/表资源保持一致
  - `$tenant`：取生产表资源 YAML 的 `metadata.tenant`。
  - `$namespace`：设置为 `metadata.namespace`（与测试库一致）。
  - `$owner`、`$projectName`：来自 `$TaskName.task.yml` 的 `spec.owner` 与 `spec.projectName`。
  - `$codePath`：来自 `$TaskName.task.yml` 的 `spec.codePath`。
  - `$schedule_times`：建议设为“当前日期-1”的 00:00:00（格式 `yyyy-MM-dd HH:mm:ss`），仅用于 `otter_debug_file`。

## 补充：DDL 内容规范（确保可被 Apply/Explain/Debug 正确解析）
- 中文注释需合并为单行；避免换行导致解析错误。
- 统一使用 `\n` 作为换行；避免混入 `\r`。
- 不添加多余分号或非法属性；分区、字段定义与生产保持一致。
- `CREATE TABLE` 目标为 `$TestDBName.$TestTableName`；其余内容与生产一致。

## 补充：YAML 编写规范（确保 otter_apply 不报 400）
- 缩进使用 2 空格，禁止 Tab。
- 删除 `spec.ddlPath`（如存在）；改为 `spec.ddl: |` 内嵌完整 DDL，内容需与 `$TestTableName.verification.ddl.sql` 文件完全一致（包括换行与空格）。
- `spec.database`/`spec.tableName` 分别设置为 `$TestDBName` 与 `$TestTableName`。
- `metadata.region` 与 `spec.region` 与任务/资源一致。

## 补充：ReleasePackage 命名与一致性规范
- 文件路径：`/src/config/release/$TestDBName/$TestTableName-{date}-{timestamp}.yml`。
- `{date}` 采用 `yyyyMMdd`；`{timestamp}` 为 13 位时间戳（如 `1762465858`）。
- `metadata.name` 与 `spec.releasePackageName` 保持一致：`$TestTableName-{date}-{timestamp}`。
- `spec.desiredState=SUCCESS`；`resources` 仅包含目标测试表：`{ kind: Table, database: $TestDBName, tableName: $TestTableName }`。
- `tenant/namespace/region/owner/projectName` 与表资源/任务严格一致。

## 补充：记录格式与更新规范（保障可实施性）
- verification.md 每个子任务以 Action/Output 记录：
  - Action：使用的 MCP 工具与关键参数（例如：`otter_apply(resource_yaml=... )`）。
  - Output：记录 `uuid/状态/时间戳/错误摘要(如有)/traceId(如有)`；Explain/Debug 额外记录 `analysis/instance_uuid/schedule_times/queue`。
- Debug 提交（T009）后，必须立即在 `verification-report.md` 写入一次 “submitted” 摘要，包含：`instance_uuid/instanceId`、`schedule_times`、`region/queue`、提交时间、`code/task_yaml` 一致性确认。
- 轮询（T006/T010）未完成时，标记“待完成”，并记录最近一次状态与时间戳。

## 补充：故障排查与重试策略（典型 400/500）
- `otter_apply 400`：
  - 检查 YAML 缩进、键名、字段是否多余；删除 `spec.ddlPath`，确认 `spec.ddl` 与文件逐字一致。
  - 校验 `tenant/namespace/region/name` 与任务/资源一致；`namespace` 必须等于 `metadata.namespace`。
- `otter_get_resource_by_name 500`：
  - 资源可能未创建成功或命名不一致；优先通过 `apply` 返回的 uuid 进行轮询；如无 uuid，先修复 `apply`。

## 补充：实施顺序与完成准则
- 每完成一个子任务，立即在 `verification.md` 打勾并更新 Action/Output；失败则标记 `!` 与错误摘要。
- 完成准则：
  - T003/T005：`apply` 返回 uuid，状态为 `APPLIED/CREATED` 或相应成功态。
  - T006：release package 轮询至 `SUCCESS`，记录 `commitId/deployId/deployTime`（如返回）。
  - T008：Explain 返回通过（含语法/权限/上游校验结论）。
  - T009：返回 `instance_uuid` 并在报告写入“submitted”。
  - T010：轮询至 `SUCCESS/FAILED` 并记录状态/时间。
  - T011/T012：汇总完整报告并给出建议。