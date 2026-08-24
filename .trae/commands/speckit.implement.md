---
description: 通过处理并执行 code-todo.md 中定义的所有任务来执行实施计划
---

用户输入可以由Agent直接提供，或作为命令参数传入——如果不为空，你**必须**在继续提示前予以考虑。

用户输入：

$ARGUMENTS

**全局变量（记忆，只读）**：
- FEATURE_CATEGORY: {{FEATURE_CATEGORY}}
- FEATURE_CONSTITUTION_FILE: {{FEATURE_CONSTITUTION_FILE}}
- FEATURE_WORKFLOW_FILE: {{FEATURE_WORKFLOW_FILE}}


1. 加载并分析实施上下文：
   - **必须**：读取 code-todo.md 获取完整任务列表与执行计划
   - **必须**：读取 research.md 获取技术决策与约束
   - **必须**：读取全局变量 `FEATURE_CATEGORY`、`FEATURE_CONSTITUTION_FILE`、`FEATURE_WORKFLOW_FILE`；加载 `.speckit/memory/constitution.md`、`{{FEATURE_CONSTITUTION_FILE}}` 与 `{{FEATURE_WORKFLOW_FILE}}` 作为实施规范与约束

2. 解析 code-todo.md 的结构并提取：
   - **任务阶段**：需求理解、预检查、核心 SQL 实施（Core SQL Implementation）、校验（MCP）、复盘（Reflection）
   - **任务依赖**：串行与并行的执行规则
   - **任务详情**：ID、描述、文件路径
   - **执行流**：顺序与依赖要求

3. 按任务计划执行实施：
   - **通用执行约束**：
     - 严格阶段顺序：需求理解 → 预检查 → 核心 → 校验 → 复盘
     - 分阶段执行；阶段完成后再进入下一阶段
     - 遵守依赖；影响同一文件的任务必须串行
     - 校验检查点：进入下一阶段前验证当前阶段完成情况
   - **MCP 集成与错误处理**：
      - DDL 预检查：如果需要使用mcp，仅使用 `coral_hive_table_ddl`、`coral_hive_table`、`coral_hive_tables` 校验上游表字段（名称/类型/顺序）
     - 语法与解析（必须）：使用 `dorado_parse_hsql` 校验完整 SQL，未通过校验（或允许的错误）不得进入下一阶段
     - 错误处理（必须）：按照`FEATURE_WORKFLOW_FILE`中对错误的定义和解决方法进行处理。
     - 缺失任务补全：若 `code-todo.md` 未包含预检查或校验任务，实施过程应根据 `workflow` 自动补全并按顺序执行
     - 认证处理：若 MCP 返回认证错误，按提示处理后重试
   - **任务进度标记**：通过标记为 `[X]`，失败标记为 `[!]` 并附具体原因

4. 进度跟踪与错误处理：
   - 在每个任务完成后报告进度
   - 若任一不可并行的任务失败则停止执行
   - 提供带上下文的清晰错误信息以便调试
   - 若无法继续实施，给出下一步建议
   - **重要**：已完成的任务请在 tasks 文件中标记为 [X]；若发现问题且无法自动修复，标记为 [!]，并在task description后面给出具体原因
   - **MCP 工具故障**：当 MCP 工具失败时，分析错误并修复问题或提供替代方案

5. 完成度校验：
   - 验证所有必需任务均已完成
   - 检查实现的功能是否符合原始规范
   - 确认实施过程遵循技术方案
   - 提供最终状态报告，总结已完成工作


备注：此命令假定 code-todo.md 中存在完整的任务拆解。若任务不完整或缺失，请先运行 `/speckit.code-todo` 以重新生成任务列表。
