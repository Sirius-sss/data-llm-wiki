---
artifact_status: READY
artifact_type: code_diff
requirement_id: "EUI Search 与 Daily Keyword Search 数据集合并重建"
---

# G3 开发实现记录

## 1. 输入范围

| 输入 | 结论 |
|---|---|
| G1 checklist | 存量迭代；先开发底表指标，不新建数据表 / 数据集。 |
| G2 Tech Design | 当前方案改为沿现有链路承接：`pv_detail -> dwi_query_stats -> l200d_acc -> query_daily`，ROW 分支直接从 `pv_detail` 聚合，EU/US 分支通过现有 l200d 同步链路进入 SG。 |
| 线上 SQL base | 已按 Dorado task 重新拉取/复核；涉及任务与 `code/online/` before 快照一致。 |
| 用户约束 | 不执行 `search_uv > 1000`；不新增物理维度；不开发旧 SQL-only 5 指标；不在 SG 目标任务里裸 join EU/US 明细表。 |

## 2. 代码产物

| 本地文件 | 说明 |
|---|---|
| `code/dev/dwd_overseas_search_pv_detail_daily_utc0.sql` | 在 `pv_detail` 增加 session 标记透传和 search_id 粒度 doc 指标聚合。 |
| `code/dev/dwi_search_traffic_query_stats_di_utc0.sql` | 从 `pv_detail` 聚合 20 个新增 query 粒度指标；同一逻辑用于 EU/US DWI 生产任务。 |
| `code/dev/dwa_search_traffic_query_l200d_acc_di_utc0_source.sql` | 在区域侧 l200d 累计表追加 20 个 `l200d_` 和 20 个 `l199d_` 指标。 |
| `code/dev/dwa_search_traffic_query_l200d_acc_di_utc0_sync.sql` | 跨机房同步任务保持 `SELECT * FROM EU2/US` 逻辑不变；新增列依赖源端和 SG 目标表先完成 DDL。 |
| `code/dev/dwa_search_traffic_query_daily_stats_global_di_utc0.sql` | ROW 从 `pv_detail` 直接聚合，EU/US 从 SG l200d 同步表差分，最终输出 20 个新增指标。 |
| `code/dev/ddl_add_columns.sql` | 四张链路表的新增字段 DDL。 |

## 3. 线上 Diff

| 项 | 值 |
|---|---|
| Diff repo | `ad/search_nexde` |
| Base branch | `diff-show/eui-search-ttsa-query-metrics-20260827144253-base` |
| Review branch | `diff-show/eui-search-ttsa-query-metrics-20260827144253-review` |
| Draft MR | `https://code.byted.org/ad/search_nexde/merge_requests/7` |
| Changed files | `code/sql/eui-search-ttsa-query-metrics/*.sql` |

## 4. 实现闭包

| 资产 | 变更内容 | 三机房处理 | 状态 |
|---|---|---|---|
| `ad_dwd.dwd_overseas_search_pv_detail_daily_utc0` | 补 `is_search_after_feed`、`is_realizable_search`、`is_search_person`；按 `search_id` left join doc 聚合指标。 | 三机房各自运行本地分区，不跨机房读明细。 | `READY_FOR_REVIEW` |
| `ad_dwi.dwi_search_traffic_query_stats_di_utc0` | 按 query daily 粒度聚合 20 个新增指标。 | EU/US 使用各自区域任务同 SQL。 | `READY_FOR_REVIEW` |
| `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` | 区域侧新增 l200d/l199d 累计字段；SG 同步任务保持原 `SELECT *`。 | EU/US 先在本地累计，再由现有同步任务同步到 SG。 | `READY_FOR_REVIEW` |
| `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | 目标表新增 20 个物理指标字段；ROW 直接聚合，EU/US 用 l200d 差分。 | SG 任务只读 ROW 本地 `pv_detail` 与已同步到 SG 的 l200d 表。 | `READY_FOR_REVIEW` |

## 5. 本地校验

| 检查项 | 结果 |
|---|---|
| `pv_detail` SELECT 列数 | 线上 190 列，开发版 200 列，新增 10 列。 |
| `dwi_query_stats` SELECT 列数 | 线上 208 列，开发版 228 列，新增 20 列。 |
| `l200d_acc` source SELECT 列数 | 线上 337 列，开发版 377 列，新增 40 列。 |
| `query_daily` UNION 分支列数 | 开发版 ROW / EU-US 两个分支均为 209 列；相对线上均新增 20 列。 |
| 跨机房裸读 | 未新增；SG `query_daily` 不直接读 EU/US 明细表。 |

## 6. 待后续确认

| 项 | 说明 |
|---|---|
| DDL 顺序 | 需先改 `pv_detail`、`dwi_query_stats`、EU/US `l200d_acc` 源端和 SG `l200d_acc`/`query_daily` 目标表 schema，再发布对应 SQL。 |
| 同步任务 | `dwa_search_traffic_query_l200d_acc_di_utc0` 跨机房同步 SQL 未改；依赖源端和 SG 端列顺序一致。 |
| G4 对数 | 发布前需要按 `p_date + zone` 验证新增指标与 `pv_detail`/DWI/l200d 差分对齐，并验证行数不放大。 |
