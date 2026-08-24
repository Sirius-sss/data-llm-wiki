# 新建表 SQL 开发 Constitution (不可协商)

## 核心准则（不可协商）
- 需求一致性：表结构与 `spec.md` 定义严格一致，不得擅自增加或减少字段。
- DDL 与 SELECT 顺序对齐：最终 `INSERT` 的非分区列顺序必须与目标 DDL 的非分区列顺序完全一致；分区列通过 `PARTITION (date='${date}')` 指定；分区列不出现在 `SELECT` 中。
- 明确的列定义：所有列必须提供业务注释，类型采用标准类型（`BIGINT`、`STRING`、`DOUBLE`）。
- 幂等性与分区：落表使用 `INSERT OVERWRITE TABLE ... PARTITION`，脚本末尾执行；默认分区策略为 `PARTITION (date='${date}')`；分区列写法为 `date='${date}'`，禁止将列名用引号包裹（`'date'='${date}'` 为错误）。
- 字段严格按 `spec.md` 执行：当 `spec.md` 明确列出目标表字段时，严禁增删；字段类型与上游保持一致，禁止在落表处使用 `CAST` 改类型。
- 字段继承与排除：当 `spec.md` 规定“包含上游字段但排除若干”，预检查需汇总所有上游表字段全集，目标表字段 = 字段全集 − 明确排除项；若同名字段类型不一致，以上游主表类型为准，不在写入处做类型改造。

## SQL 语法与实现规则
- CTE 分层：脚本开头使用单一 `WITH` 块集中定义所有 CTE，遵循“源数据筛选 → 维度归一 → 指标聚合 → 最终输出”的层次；每个 CTE 仅包含纯 `SELECT`，后续 CTE 仅引用已定义的前置 CTE；使用语义化 `snake_case` 命名。
- 幂等性写入规则：`INSERT` 语句位于所有 CTE 之后且为脚本末尾；写入所用 `SELECT` 必须直接读取最终输出 CTE；禁止 `INSERT INTO`、非分区写入或在 CTE 与写入之间落临时表。
- 分区过滤与类型一致：在任何 `FROM`/`JOIN` 涉及的上游分区表上，必须在 `WHERE` 显式添加分区过滤；若为 `JOIN`，两侧表都声明分区条件。
  - 正确示例：`... FROM upstream_table WHERE date='${date}'`；`... FROM a JOIN b ON a.id=b.id WHERE a.date='${date}' AND b.date='${date}'`
  - 常见错误：缺少分区过滤；对分区列做函数转换（如 `to_date(dt)`）；使用 `LIKE` 破坏裁剪。
- 计数口径与去重：统计数量时使用 `COUNT(DISTINCT order_id)` 等显式去重；对非订单实体需明确去重键（如 `user_id`、`shop_id`）。
- CASE 子句限制：`CASE WHEN` 中禁止使用 `IN`/`EXISTS` 谓词子查询。
- 去重与性能：优先使用 `GROUP BY` 保证结果唯一性并配合聚合；仅在无法通过分组表达时使用 `SELECT DISTINCT`。
- **优先使用 LEFT JOIN**：组合数据时应优先使用 `LEFT JOIN`，以确保主表数据的完整性。
  - 常见实现提示：关联维度表时，使用 `LEFT JOIN` 以主表为基准，防止主表数据丢失。
- **表别名规范**：查询中的表别名统一使用 `t1`、`t2` 等编号别名。
