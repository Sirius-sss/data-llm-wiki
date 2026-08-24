# 新增字段工作流（Add Field Workflow）

- 阶段 1｜需求理解（必须）
  - 阅读并结构化提炼 `/specs/[###-feature-name]/spec.md`：新增字段名、插入位置（默认非分区列末尾）、默认值/回填策略、上游表与目标表名、改动逻辑、口径定义、参考 SQL、异常边界
  - 构建血缘拓扑图 (Topology Mapping)
    - **动作**：在 `research.md` 中构建从源表到目标表的完整 CTE 链路图。
    - **要求**：必须识别 SQL 中所有中间层（CTE），并为每一层回答以下三个问题：
      1. **Pass-through?**: 该层是否需要透传新增字段？
      2. **Logic?**: 业务口径（计算/过滤）是否发生在该层？
      3. **Aggregation?**: 该层是否有 GROUP BY？如果有，新字段是否作为 Key 或 Measure？
    - **输出格式（必需）**：
      ```text
      [Source: table_A] --> [CTE: filter_layer] --> [CTE: agg_layer] --> [Final: INSERT]
      - Layer: filter_layer
        - Action: 透传字段 (Pass-through)
        - Logic: 此时字段值为 null (等待回填)
      - Layer: agg_layer
        - Action: 聚合 (Aggregation)
        - Check: 需加入 GROUP BY 列表
      ```
  - 将上述结果记录到 `code-todo.md` 的“前置条件”清单，作为阶段 2 预检查输入；对缺失或不明确的项标记 `[!]` 并写明原因与解决路径

- 阶段 2｜预检查（MCP）（必须）
  - 上游表 DDL 预检查：在开始 SQL 编写前，必须使用 MCP DataLeap 的 `coral_hive_table_ddl`、`coral_hive_table`、`coral_hive_tables` 拉取并校验所有上游表的 DDL 与字段列表（字段名/类型/顺序）；未完成此校验不得进入实现
  - 目标表 DDL 预检查：在开始 SQL 编写前，必须使用上述接口校验目标表的 DDL 与字段列表（字段名/类型/顺序）；未完成此校验不得进入实现
  - 记录所有上游表的分区字段，确保后续查询不丢失分区条件
  - 记录校验结果，作为实施前置条件

- 阶段 3｜核心sql实施（必须）
  - 输出目标表 DDL：新增非分区字段必须追加到非分区列的末尾，禁止重排；分区列单独定义
  - **结构完整性确认 (Skeleton Integrity)**：
    - 识别并锁定现有 SQL 的 CTE 骨架（Start/End Lines）。
    - 针对嵌套查询，明确新增字段需透传的所有 CTE 节点。
  - 输出目标表 SQL（生产语句，添加修改字段逻辑）并落盘到规范路径（如 `src/code/sql/`）
  - 复杂逻辑：复杂查询优先使用 CTE 提升可读性；函数与风格与既有代码保持一致
  - 回填策略：明确新增列的默认值/空值策略与回填计划，并记录在 `research.md`
  - **聚合与透传检查（Aggregation Check）**：如果新增字段涉及聚合计算，则必须检查并更新相关 CTE 的 `GROUP BY` 子句：如果新字段是维度（Dimension），必须将其加入 `GROUP BY` 列表；如果是指标（Metric），必须确保其被聚合函数（如 `SUM()`, `COUNT()`）包裹。

- 阶段 4｜校验（MCP）（必须）
  - 校验范围与输入：使用 `dorado_parse_hsql` 对最终生产 SQL 进行语法与 schema 校验；SQL 必须包含所有 CTE 与最终 `INSERT/SELECT`，并从规范路径 `src/code/sql/**.sql` 读取
  - 错误处理：
    - 分类与动作：
      - 透传字段缺失/不存在错误：修复 SQL 中的字段引用与来源；重复校验后直至通过
        example：Column 'order_priv_tag_map' not found in table 'afs_info'
      - 其他语法/解析错误：依据报错定位修复 SQL；重复校验直至通过
      - 字段列数不匹配错误：确保仅新增需求指定字段且分区列不在 SELECT 中，经核对后无需调整 SQL 语法，即可通过。
      - 仅表权限错误：视为 SQL 语法与解析已通过，无需修改 SQL 语法；
    - 规则与门禁：
      - FAIL-FAST：一旦出现除“仅表权限错误或列数不匹配”外的任何错误，立即停止后续阶段，先修复并重试校验
      - 未通过校验不得进入下一阶段或视为完成；必须循环修复直至校验通过
  - 结果入账：在 `code-todo.md` 标记校验进度；通过标记为 `[X]`，失败标记为 `[!]` 并附具体原因与指向 `research.md` 的记录

- 阶段 5｜复盘（必须）
  - 对照数据模型与宪章进行双重检查
  - 文档与跟踪：更新 `research.md` 的决策/依据与合规性；在 `code-todo.md` 标记任务 `[X]/[!]`
  - 交付门禁（GATE）：完成门禁清单后方可视为完成
