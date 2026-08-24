---
description: 阅读规范文档并生成可立即执行的、按依赖排序的 code-todo.md
---

传递给你的用户输入可以由代理直接提供，或作为命令参数传入——如果不为空，你**必须**在继续提示前予以考虑。

用户输入：

$ARGUMENTS


根据作为参数提供的实施细节，执行以下步骤：
1. 设置feature分支相关环境：
   - 从当前分支检出到名为 FEATURE_NAME 的新分支；
   - 创建 `/specs/FEATURE_NAME` 目录用于存储生成的制品

2. 阅读并分析feature规范，理解：
   - feature需求与范围
   - 功能与非功能性要求
   - 成功标准与验收标准
   - 提及的任何技术约束或依赖
   - 分类判定：将本次 feature 归类为以下之一并设为全局变量 `FEATURE_CATEGORY`
     - 允许值：`add_field`（新增字段）、`create_table`（新增表）、`modify_field`（修改字段）、`other`（其他）
     - 判定逻辑（优先级从高到低）：
       1) 若 `$ARGUMENTS` 明确提供类别，则直接使用该值
       2) 从 `spec.md` 文本与标题中提取关键字与描述：
          - 包含“修改字段/字段类型变更/已有字段改口径/口径修改”等 → `modify_field`
          - 包含“新增字段/新增列/字段新增/口径新增”等 → `add_field`
          - 包含“新增表/新建hive表/创建表/CTAS”等 → `create_table`
          - 如果即包含已有字段改口径，又包含新增字段，则判定为 `modify_field`
          - 其余情况 → `other`
       3) 若存在结构化标签（如 `spec` 元数据中的类型字段），以该标签为准
     - 设定：`FEATURE_CATEGORY = <判定结果>`（全局变量，供后续步骤使用）
   - 使用 `FEATURE_CATEGORY`：在后续步骤中根据该变量选择对应 constitution 文件并生成任务
3. 阅读 `.speckit/memory/constitution.md` 以理解constitution要求并严格遵循
4. 根据 `FEATURE_CATEGORY` 选择对应的 constitution 与 workflow 要求，并设定全局变量与加载：
   - 设定全局变量：`FEATURE_CONSTITUTION_FILE`、`FEATURE_WORKFLOW_FILE`
     - `add_field` → constitution:`.speckit/memory/constitutions/sql.add-field.md`；workflow:`.speckit/templates/workflow/workflow.add-field.md`
     - `create_table` → constitution:`.speckit/memory/constitutions/sql.create-table.md`；workflow:`.speckit/templates/workflow/workflow.create-table.md`
     - `modify_field` → constitution:`.speckit/memory/constitutions/sql.modify-field.md`；workflow:`.speckit/templates/workflow/workflow.modify-field.md`
     - `other` → constitution:`.speckit/memory/constitutions/sql.other.md`；workflow:`.speckit/templates/workflow/workflow.other.md`
   - 加载：读取 `.speckit/memory/constitution.md`、`{{FEATURE_CONSTITUTION_FILE}}` 与 `{{FEATURE_WORKFLOW_FILE}}`；将其规则纳入 `research.md` 的“决策/依据/合规性”与 `code-todo.md` 的任务生成与校验

5. 执行实施计划（main）：
  - main() 基线执行：
    - 按“执行流（main）”第 1–3 步执行（上下文加载 → 阶段 0 生成 research.md → 阶段 1 生成 code-todo.md）
    - 强制产物与关卡：`research.md` 为阶段 0 的强制输出；`code-todo.md`为阶段 1 的强制输出；未生成时必须立即终止并返回 ERROR，不得进入下个阶段。
    - 严格阶段顺序：需求理解 → 预检查 → 核心 → 校验 → 复盘；若生成的任务顺序与 `{{FEATURE_WORKFLOW_FILE}}` 冲突，必须按 workflow 重排后再输出
    - 按指定的错误处理与关卡检查执行
    - 将参数中的用户提供细节并入技术上下文：$ARGUMENTS
    - 在完成每个阶段时更新进度跟踪
  - 类别增补（由 `FEATURE_CATEGORY`，`FEATURE_CONSTITUTION_FILE`，`FEATURE_WORKFLOW_FILE` 驱动）：
    - 载入类别工作流：读取 `{{FEATURE_WORKFLOW_FILE}}`；按其步骤生成任务（需求理解/预检查/核心/校验/复盘）


## 执行流（main）

1. 从上下文加载feature规范
   → 若未找到：ERROR "在上下文中未找到feature规范"
2. 执行阶段 0 → 生成 `research.md`
  - 关卡要求：本阶段结束时仓库当前 spec 文件夹中必须存在 `research.md`；若不存在，流程以 ERROR 结束并提示优先生成 `research.md`
      1. **读取并理解constitution要求**：
      ```
      阅读 `.speckit/memory/constitution.md`
      读取 `{{FEATURE_CONSTITUTION_FILE}}`
      ```
      2. **生成假设并派发研究代理**：
      ```
      对于 spec.md 中每个未知或不清晰点：
      任务："为 {feature context} 研究 {unknown}，并提出明确假设"
      对于每个技术选型：
      任务："在 {domain} 中寻找 {tech} 的最佳实践"
      ```
      3. **constitution合规性检查**：
      ```
      对于每个技术决策：
      检查："该决策是否符合constitution要求？"
      对于`add_field`（新增字段）需求：
      检查："是否完整分析了SQL的嵌套层级结构？"
      检查："是否创建了嵌套层级清单（Layer1→Layer2→...→LayerN）？"
      检查："新增字段是否在所有嵌套SELECT层级中正确透传？"
      检查："新增字段是否跟需求口径描述相符？"
      检查："新增字段的GROUP BY处理是否与现有同类字段一致？"
      检查："是否验证了字段在各层级的完整性？"
      ```
      4. **合并研究发现** 到 `research.md`，使用如下格式：
         - 决策： [选择了什么]
         - 依据： [为何选择，包括constitution合规性]
         - 备选方案： [还评估了什么]
         
      5. **输出**：research.md
3. 执行阶段 1 → 生成 `code-todo.md`
   1. 载入模板：`.speckit/templates/code-todo-template.md`
   2. 载入设计：`research.md`（抽取决策→建立任务）。缺失则 ERROR "未在当前spec文件夹中找到research.md文档"；严禁在缺少 `research.md` 的情况下生成或返回 `code-todo.md`
   3. 载入类别工作流：读取 `{{FEATURE_WORKFLOW_FILE}}`；按其步骤生成任务（需求理解/预检查/核心/校验/复盘），并强制阶段顺序：
     - 若发现任务顺序或依赖违反 workflow 要求，必须自动重排并补齐依赖
   4. 写入全局变量：`FEATURE_CATEGORY`、`FEATURE_CONSTITUTION_FILE`、`FEATURE_WORKFLOW_FILE`
   5. 应用任务规则（编号 T001…、依赖、去重、按文件串行）：
      - 阶段优先级：需求理解 < 预检查 < 核心 < 校验 < 复盘；核心任务必须依赖所有相关的预检查任务；校验任务必须依赖核心任务
      - 预检查关卡：未完成预检查不得输出任何 DDL/SQL 变更任务到核心实施阶段
   6. 生成依赖图（按阶段优先级生成 precedence 边：需求理解→预检查→核心→校验→复盘）
   7. 校验任务完整度：若发现核心任务未被预检查阻塞或校验任务未依赖核心，返回 ERROR 并重排
   8. **输出**：code-todo.md
4. 验证执行已完成：
   - 检查进度跟踪显示所有阶段完成
   - 确保在当前spec文件夹中生成了所有必需artifacts(code-todo.md, research.md)
   - 确认执行中无 ERROR 状态
5. 报告结果包含文件路径与生成的制品。特别引导用户查看当前spec文件夹下生成的 `code-todo.md` 与 `research.md`
所有文件操作请使用以仓库根目录为起点的绝对路径，以避免路径问题。
