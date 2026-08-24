# Tasks: [FEATURE NAME]

**输入**：来自 `/specs/[###-feature-name]/` 的spec文档 or 上下文中的spec文档
**前置条件**：spec.md（必需）

**全局变量（记忆）**：
- FEATURE_CATEGORY: {{FEATURE_CATEGORY}}（允许值：add_field｜create_table｜modify_field｜other）
- FEATURE_CONSTITUTION_FILE: {{FEATURE_CONSTITUTION_FILE}}（根据 FEATURE_CATEGORY 选定的规范文件路径）
- FEATURE_WORKFLOW_FILE: {{FEATURE_WORKFLOW_FILE}}（根据 FEATURE_CATEGORY 选定的工作流文件路径）

## 格式：`[ ] [T###] 描述`
- [ ]：任务状态 
  - [ ] 未勾选 = 尚未开始
  - [X] 已勾选 = 已完成
  - [!] 问题发现 = 无法自动修复并补充具体原因
- 在描述中包含绝对文件路径

## 路径约定
- **单项目**：仓库根目录的 `src/`



## 阶段 1｜需求理解（必须）
- [ ] T100 阅读并结构化提炼 `/specs/[###-feature-name]/spec.md` 的需求：明确需求类型 `{{FEATURE_CATEGORY}}`、口径定义、输入/输出字段、关键逻辑与异常边界
- [ ] T101 在 `{{FEATURE_WORKFLOW_FILE}}` 中逐项确认并勾选该需求的前置条件（依赖数据源、DDL/分区要求、运行环境、权限）；对缺失或不满足的项标记 `[!]` 并补充原因与解决路径

## 阶段 2｜预检查（必须）
- [ ] T200 上游表 DDL 预检查
- [ ] T201 目标表 DDL 预检查（如适用）
- [ ] T202 记录所有上游表的分区字段，确保后续查询不丢失分区条件

## 阶段 3｜核心 SQL 实施 
- [ ] T300 在 ddl/**.ddl.sql 中更新 SQL 表模式以新增字段
- [ ] T301 为复杂变换添加行内 SQL 注释
- [ ] T302 在 sql/**.sql 中为已有表添加新字段并按 xxx 约束处理

## 阶段 4｜校验（MCP）（必须）
- [ ] T400 核心 SQL 进行语法与 schema 校验
- [ ] T401 错误处理
- [ ] T402 将校验结果纳入任务进度：通过标记为 `[X]`，失败标记为 `[!]` 并附具体原因

## 阶段 5｜复盘（必须）
- [ ] T500 验证多层嵌套 SELECT 中新增字段的完整透传（逐层检查每一层 SELECT 语句）
- [ ] T501 验证新增字段的 GROUP BY 处理与现有同类字段保持一致

## 依赖
根据任务描述补充依赖关系

## 备注
- 避免：描述含糊、同一文件冲突

## 任务生成规则
*在 main() 执行期间应用*

1. **来自 DDL 契约**：
   - 每个表 DDL → DDL 创建任务
   - 每个分区规范 → 分区设置任务

2. **来自数据模型**：
   - 每个来源表 → 暂存层 SQL 任务
   - 每个维度 → SCD 实现任务

3. **排序**：
   - DDL → SQL 实施 → 复盘

## 校验清单
*GATE：由 main() 在返回前检查*

- [ ] 已创建完整的SQL嵌套层级清单
- [ ] DDL 已更新，字段顺序正确
- [ ] SQL 代码中的 SELECT 字段顺序与 DDL 对齐
- [ ] 所有嵌套层级都包含新增字段（逐层验证）
- [ ] 复杂逻辑已添加行内注释
- [ ] MCP 终检通过（或仅允许出现的错误）
- [ ] 禁止使用 `SELECT *`（显式列出所有列名）
