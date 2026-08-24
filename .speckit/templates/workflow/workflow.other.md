# 其他工作流（Other Workflow）

- 阶段 1｜预置（可选）
  - 设置 SQL lint（如 sqlfluff）

- DDL 预检查：使用 `coral_hive_table_ddl`、`coral_hive_table`、`coral_hive_tables` 校验上游表字段（名称/类型/顺序）
- 语法与解析：使用 `dorado_parse_hsql` 校验完整 SQL（包含所有 CTE 与最终 `INSERT/SELECT`）
- 错误处理：语法/解析错误迭代修复；列数不匹配按需求与 DDL 调整；仅表权限错误视为语法/解析通过
