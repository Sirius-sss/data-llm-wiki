---
artifact_status: NEEDS_HUMAN
artifact_type: test_report
requirement_id: "g4_stats_hourly_xxx_field_test"
---

# G4 测试报告

## 1. 测试输入

- 测试目标：验证 `g4-test-report` 对 `ad_dwd.dwd_overseas_search_stats_hourly` 的只读测试执行方式，并沉淀“新增 `xxx` 字段，且直接上游已有”时的 G4 测试方法。
- 目标表：`ad_dwd.dwd_overseas_search_stats_hourly`
- 直接上游示例：`ad_dwd.dwd_adengine_ad_log_hi_utc0_view`
- 示例字段：用已存在字段 `user_side_g_pos` 模拟 `xxx` 字段。producer SQL 中该字段来自 `CAST(dimension_data['user_side_g_pos'] AS BIGINT)`，适合验证“上游已有 -> 目标表透传”链路。
- 关键历史风险：Search Terminal 表字段新增时必须检查 `union all` 两侧列顺序。历史 case 中 `user_side_g_pos` 新增后曾因内流 / 外流列位置不一致导致指标异常下跌。

## 2. 测试环境与业务日期

- 执行平台：Aeolus / 风神 Query Editor
- Region：`sg`
- Queue：`root.virtual_ad_dw`
- 测试分区：`p_date=20260827/hour=05/zone=row`
- 分区来源：Coral 最新分区查询显示 `p_date=20260827/hour=05/zone=row` 存在，`numRows=1125272567`。

## 3. 影子测试表建表交接

如果真实需求是“在 `stats_hourly` 新增 `xxx` 字段”，G4 不能只查线上现有表。必须先建影子测试表，再对影子表做 schema、写入样例、字段覆盖和核心指标回归验证。

当前影子测试表：

- Database：`addrd_test`
- Table：`dwd_overseas_search_stats_hourly_xxx_20260827201542`
- DDL 文件：`requirement/g4_stats_hourly_xxx_field_test/test-ddl/dwd_overseas_search_stats_hourly_xxx_20260827201542.sql`
- DDL 说明：基于 `ad_dwd.dwd_overseas_search_stats_hourly` 的线上 DDL 生成，新增 `xxx BIGINT` 字段；已移除生产表专用的 Bytelake、加密、核心表和复制类属性，仅保留测试表需要的基础属性和短 TTL。
- 执行入口：`https://aeolus-sg.tiktok-row.net/aeolus/pages/queryEditor`
- 执行方式：请用户在风神 Query Editor 中选择 `sg`、队列 `root.virtual_ad_dw`，粘贴 DDL 并运行；运行成功后把 Query Editor 链接或 taskId 返回给 G4。

当前状态：`NEEDS_HUMAN / PENDING_USER_CREATE_TABLE`。在用户手动完成建表前，不能把真实新增字段测试标记为 PASS。

## 4. 已完成的只读 smoke 测试

| 测试项 | Query / 方法 | 预期 | 实际 | 状态 | 证据 |
|---|---|---|---|---|---|
| 目标表 smoke query | `SELECT p_date, hour, zone, req_id, creative_id, show_count, click_count FROM ad_dwd.dwd_overseas_search_stats_hourly WHERE p_date = '20260827' AND hour = '05' AND zone = 'row' LIMIT 10` | 最新分区可读，返回少量样例行。 | 返回 10 行；字段可解析；分区可读。 | PASS | https://aeolus-sg.tiktok-row.net/aeolus/pages/queryEditor/files/7260056?appId=1001655&folderId=2591224&taskId=281474985826201 |
| `xxx` 字段目标表 smoke 示例 | 用 `user_side_g_pos` 模拟新增后的 `xxx`：`SELECT p_date, hour, zone, req_id, creative_id, user_side_g_pos FROM ad_dwd.dwd_overseas_search_stats_hourly WHERE p_date = '20260827' AND hour = '05' AND zone = 'row' AND user_side_g_pos IS NOT NULL LIMIT 10` | 新字段上线后应可解析，并能返回非空样例。 | 返回 10 行；`user_side_g_pos` 有非空值，样例值包括 `0/3/7/8`。 | PASS | https://aeolus-sg.tiktok-row.net/aeolus/pages/queryEditor/files/7260158?appId=1001655&folderId=2591224&taskId=281474985826373 |
| 上游字段存在性示例 | `SELECT req_id, creative_id, CAST(dimension_data['user_side_g_pos'] AS BIGINT) AS src_user_side_g_pos FROM ad_dwd.dwd_adengine_ad_log_hi_utc0_view WHERE p_date = '20260827' AND hour = '05' AND req_id IN (...) LIMIT 20` | 直接上游字段可取到，证明取数路径可用。 | 返回 20 行；`src_user_side_g_pos` 有值，样例值包括 `0/3/6/10`。 | PASS | https://aeolus-sg.tiktok-row.net/aeolus/pages/queryEditor/files/7260219?appId=1001655&folderId=2591224&taskId=281474985826462 |
| 源目标 join 对账 | 用目标表样例 `req_id + creative_id` join 上游 view，比较 `target.xxx <=> source.xxx`。 | `compare_result` 应为 `MATCH`，不允许系统性 DIFF。 | 试跑超过 2 分钟仍 0% 进度，已停止等待；该 join 对大表较重，建议发布后选更小样本或用中间样本表再跑。 | WARN | 本次未保留成功链接；建议作为正式 G4 的发布后补充测试。 |

这些查询只证明线上现有表和上游样例可读，不能替代真实新增字段的影子表验证。

## 5. 粒度 / 唯一性 / Join 放大

`stats_hourly` 的表粒度按本地 wiki 和 Coral 元数据记录为 `req_id, creative_id`。新增 `xxx` 字段如果只是从上游同粒度透传，不应改变行数、主键粒度或 join 行数。

发布后建议执行：

```sql
WITH tgt AS (
  SELECT req_id, creative_id
  FROM ad_dwd.dwd_overseas_search_stats_hourly
  WHERE p_date = '${p_date}' AND hour = '${hour}' AND zone = '${zone}'
  LIMIT 10000
)
SELECT
  COUNT(*) AS rows,
  COUNT(DISTINCT concat(req_id, '#', cast(creative_id AS string))) AS distinct_pk,
  COUNT(*) - COUNT(DISTINCT concat(req_id, '#', cast(creative_id AS string))) AS duplicate_pk_rows
FROM tgt;
```

## 6. NULL / 枚举 / 边界场景

新增 `xxx` 字段后，字段覆盖测试不能只用 `IS NOT NULL`。按字段类型选择有效值判断：

- 字符串：`xxx IS NOT NULL AND trim(xxx) <> ''`。
- 数值 ID / count：通常用 `xxx > 0`，除非 0 是有效枚举。
- 0/1 标识位：输出 0/1 分布，不能只看非空。

发布后建议执行：

```sql
SELECT
  COUNT(*) AS total_rows,
  SUM(CASE WHEN xxx IS NOT NULL THEN 1 ELSE 0 END) AS non_null_rows,
  SUM(CASE WHEN xxx IS NOT NULL AND CAST(xxx AS string) <> '' THEN 1 ELSE 0 END) AS effective_rows,
  COUNT(DISTINCT xxx) AS distinct_values
FROM ad_dwd.dwd_overseas_search_stats_hourly
WHERE p_date = '${p_date}' AND hour = '${hour}' AND zone = '${zone}';
```

## 7. 指标核对与回归

新增字段不应影响既有核心指标。至少对比同一分区发布前后或新旧 SQL 输出的核心指标：

```sql
SELECT
  COUNT(*) AS row_count,
  SUM(show_count) AS show_count,
  SUM(click_count) AS click_count,
  SUM(convert_count) AS convert_count,
  SUM(dollar_cost) AS dollar_cost
FROM ad_dwd.dwd_overseas_search_stats_hourly
WHERE p_date = '${p_date}' AND hour = '${hour}' AND zone = '${zone}';
```

如果是 Terminal / AIME 生成 SQL，还必须做代码侧检查：

- `INSERT OVERWRITE ... SELECT` 的列数必须等于目标表非分区字段数。
- 新增字段在所有 `union all` 分支中的列顺序、类型和 alias 必须一致。
- 若 `xxx` 来自 `dimension_data['xxx']`、`metric_data_int['xxx']`、`metric_data_double['xxx']` 或 `external_json`，必须确认类型转换和默认值处理正确。

## 8. 历史 / 区域 / 性能

- 历史风险：`dwd_overseas_search_stats_hourly` 曾出现新增字段后 `union all` 列错位导致指标异常下跌，因此本类需求必须把列序检查设为发布前阻塞项。
- 区域：本次只测 `zone=row`；如果需求影响 `zone=us` 或跨 region 同步，必须补充对应分区测试。
- 性能：`stats_hourly` 单小时分区行数超过 10 亿，join 对账不要无界扫描。正式 G4 应先抽取小样本 req_id，或把 source/target 样本分别落临时结果再对账。

## 9. 回溯与上线前置影响

本次是只读 G4 演示，没有执行 DDL、DML、回溯或发布。若 `xxx` 是真实新增物理字段：

- 发布前：G3 应提供 DDL / producer SQL diff，G4 检查 SQL parse、列序、取数路径、核心指标回归。
- 发布后：G4 必须选择发布后的分区验证字段有数和源目标一致性。
- 回溯：如需要历史分区补齐 `xxx`，转 G5 做 Dorado 回溯审计。

## 10. 残余风险

- 影子测试表 DDL 已生成但尚未由用户在风神执行，因此真实新增字段测试当前不能闭环。
- 本次没有真实新增 `xxx` 字段，因此无法对真实 `xxx` 做目标表 schema 生效和发布后覆盖率结论。
- 源目标 join 对账在大表上运行慢，本次未完成；正式需求应优化样本或拆分查询。
- 只验证了 `zone=row`，未覆盖 `zone=us`。

## 11. G4 结论

演示结论：`PASS` for existing-table smoke。`ad_dwd.dwd_overseas_search_stats_hourly` 可通过风神执行真实只读查询并返回 Query Editor 链接。

对真实 `xxx` 字段新增需求的结论：当前应停在 `NEEDS_HUMAN / PENDING_USER_CREATE_TABLE`。用户需要先在风神手动执行影子表 DDL；建表完成并返回 Query Editor 链接后，G4 才能继续执行影子表 schema、写入样例、字段覆盖率、源目标一致性、列序和核心指标回归测试。
