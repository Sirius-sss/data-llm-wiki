---
artifact_type: nexde_g3_smoke_table
artifact_status: PENDING_USER_REVIEW
generated_at: "2026-08-24 16:31:00 +0800"
---

# NexDE G3 Smoke Table Review

## 1. 目标

在 `ad/search_nexde` 中准备一个最小测试表，用来验证 G3 线上 diff、reviewer、pipeline 和 G6 受控发布流程。

本次只创建线上 MR 供用户审查，不执行 merge、发布、生产回溯、权限变更或真实 NexDE release。

## 2. Codebase 信息

| 项 | 值 |
|---|---|
| Repo | `ad/search_nexde` |
| Source branch | `added-test-smoke-table-1` |
| Target branch | `search-nexde-bootstrap-2` |
| Commit | `0a8ee82c0473405f0171da035cadd93c20f4d7a3` |
| MR | `https://code.byted.org/ad/search_nexde/merge_requests/2` |
| Reviewers | `gezhipeng`, `xiangfeng.2025`, `aime` |

## 3. 测试表

| 项 | 值 |
|---|---|
| Database | `added_test` |
| Table | `search_nexde_smoke_test_df` |
| Grain | `request_id` + `p_date` |
| Partition | `p_date` |
| Rows written by test SQL | 2 synthetic rows |

## 4. MR Diff 文件

| 文件 | 说明 |
|---|---|
| `specs/added-test-smoke-table/req_spec.md` | 测试表需求说明 |
| `specs/added-test-smoke-table/design_spec.md` | 表结构和粒度设计 |
| `specs/added-test-smoke-table/impl_spec.md` | 实现文件清单 |
| `specs/added-test-smoke-table/verif_spec.md` | 发布后验证口径 |
| `src/code/ddl/added_test/search_nexde_smoke_test_df_Global.ddl.sql` | Hive DDL |
| `src/code/sql/test/search_nexde_smoke_test_df_Global.sql` | 写入 2 条合成数据的 HSQL |
| `src/config/table/added_test/search_nexde_smoke_test_df_Global.table.yml` | 表配置 |
| `src/config/task/test/search_nexde_smoke_test_df_Global.task.yml` | 任务配置 |
| `test/added-test-smoke-table/row_count_check.sql` | 发布后行数验证 SQL |

## 5. Pipeline 状态

| Pipeline / Check | 状态 | 结论 |
|---|---|---|
| `path-governance` | completed | succeeded |
| `nexde-release` | completed | succeeded；dry-run only，未发布 |
| `nexde-binding-check` | completed | failed；因为 `.codebase/nexde-project-mapping.yml` 仍有 `pending_confirmation` |
| MR review | passed | reviewers 已添加，但仍需要用户审查 |

## 6. 发布前阻塞

- NexDE project binding 尚未完成。
- `.codebase/nexde-project-mapping.yml` 中的 tenant、namespace、region project mapping 仍是 `pending_confirmation`。
- MR #2 目标分支是 `search-nexde-bootstrap-2`，依赖 MR #1 先完成 review / merge。
- 用户未明确说出 `确认发布` / `确认执行 pipeline` / `确认 merge`，因此不得执行合入或发布。

## 7. 用户 Check 请求

请先审查 MR diff：`https://code.byted.org/ad/search_nexde/merge_requests/2`。

如果你确认要继续发布链路，需要先确认 NexDE mapping，然后明确说出要执行的动作，例如：

```text
确认 merge MR #1
确认 merge MR #2
确认执行 nexde-release pipeline
```

