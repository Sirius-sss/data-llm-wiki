---
artifact_status: DRAFT
artifact_type: test_report
requirement_id: "EUI Search 与 Daily Keyword Search 数据集合并重建"
---

# G4 测试报告

## 1. 测试输入

- G1 checklist：`demand-analysis-checklist.md`
- PRD：`Search - EUI Search+Daily Keyword Search数据集新建`
- 开发前基线目标：验证 session/query 粒度关系、DWA `zone` 覆盖、上游 join 粒度、对数入口。
- 已读生产任务代码：
  - `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` producer task `304651960`
  - `dw_ies_search.dwm_impr_mt_search_session_1d` producer task `304835768`
  - `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` producer task `304481002`

## 2. 测试环境与业务日期

- 计划执行平台：TQS / Hive，cluster=`sg`
- 当前执行状态：已完成 Coral/Hive 只读元数据与分区行数校验；未完成 TQS SQL 指标级执行。本机缺少 `TQS_APP_ID`，`bytedcli tqs execute` 返回 `缺少 TQS AppID 凭证`；Dorado ad-hoc 也缺少可用临时查询 task，线上 HSQL task 作为 debug 载体被 Dorado 拦截。
- 推荐样例日期：先用 `20260823` 或近 7 天内 DWA 三个 `zone` 都有数据的最新 `p_date`；不要直接用当前自然日。

## 3. 必需测试

| 测试项 | Query / 方法 | 预期 | 实际 | 状态 | 证据 |
|---|---|---|---|---|---|
| DWA producer 粒度 | 读取 task `304651960` 生产 SQL。 | DWA 按 `p_date + zone + query + search_tab + is_active_search + country_code + app_code` 产出。 | 生产 SQL 第一段 `GROUP BY lower(main.query), search_tab, is_active_search, country_code, app_code`；`p_date, zone` 为分区。 | PASS | Dorado task code |
| session 表字段覆盖 | 读取 task `304835768` 生产 SQL。 | session 表含 `search_id/device_id/query/channel/new_source/app_id/country_code/is_active_search/is_search_after_feed`。 | 字段均在 INSERT SELECT 中出现。 | PASS | Dorado task code |
| doc 表字段覆盖 | 读取 task `304481002` 生产 SQL。 | doc 表含 `search_id/doc_id/channel/new_source/app_id/country/device_id/query/video_play_cnt/play_time_total/enter_*_detail_cnt/is_active_search`。 | 字段均在 INSERT SELECT 中出现；未见 `is_search_after_feed`。 | PASS | Dorado task code |
| DWA zone 覆盖 | Coral 分区行数 + SQL-1。 | 样例日期应至少覆盖 `row/eu/us`，且每个 zone 有非零行。 | Coral `rows` 元数据确认 `20260823` 存在 `zone=us/row/eu` 三个分区，行数分别约 5,970,784 / 1,654,008,461 / 5,410,862；`20260822` 等日期同样有三 `zone`。SQL-1 尚未执行。 | WARN | CoralNG Partitions；待 TQS 执行链接 |
| session 唯一性 | 执行 SQL-2。 | `dup_search_id = 0` 或可解释；若有重复，需用 `COUNT(DISTINCT search_id)` 计算次数。 | 未执行：缺 TQS 凭证。 | NEEDS_HUMAN | 待 TQS 执行链接 |
| DWA vs session join key 对齐 | 执行 SQL-3。 | session 聚合到 DWA join key 后，覆盖率和差异可解释。 | 未执行：缺 TQS 凭证。 | NEEDS_HUMAN | 待 TQS 执行链接 |
| 无 `zone` CTE 语义 | Coral 表结构搜索 + 代码审查 + SQL-4。 | doc/session/brand 若只有日期分区，不写 `zone` 是合理的；若存在跨机房重复，需增加区域约束或去重。 | Coral 显示 session/doc/brand 均为 `date` 分区表；session 元数据主键为 `search_id`，doc 表说明为单 session 下单 doc 粒度，brand 表字段为 `query/country/date` 等。仍需 SQL-4 做国家覆盖和重复风险验证。 | WARN | CoralNG Search；待 SQL-4 |

## 4. 粒度 / 唯一性 / Join 放大

当前结论：

- session 不是 query 粒度；session 是一次搜索请求 / `search_id` 粒度。
- session 可以聚合到 query 粒度，作为新表的 `search_uv`、入口次数、`after_feed_search_cnt` 等搜索行为指标来源。
- DWA 已经是 query 维度下的聚合表，但它的真实 grain 还包含 `zone/search_tab/is_active_search/app_code`。
- doc 表是 search result doc 粒度；不能在 doc 行上直接累加 session 级标记，否则一条搜索返回 N 个结果时会放大 N 倍。

建议目标口径：

- 如果业务不需要下钻 `search_tab/is_active_search/app_code`，新表应让 DWA、session、doc 各自先直接聚合到最终可见粒度后再 join。
- 如果业务需要这些维度筛选或下钻，就把它们作为正式维度暴露给数据集。

## 5. NULL / 枚举 / 边界场景

待执行 SQL-4 后判断：

- `zone` 是否只在 DWA 主表存在，doc/session/brand 表是否为单 `date` 分区。
- `new_source` 枚举是否覆盖参考 SQL 中的 `recom_search/default_search_keyword/comment_related_search/comment_highlighted_words/related_search_anchor_v2/related_search_keyword/click_recom/search_sug/normal_search`。
- `is_search_after_feed` 是否在样例日期有非零值，并按国家分布合理。

## 6. 指标核对与回归

对数应至少包含：

- 新表 `search_cnt` vs DWA 主表同粒度聚合。
- 新表 `search_uv` vs session 表 `COUNT(DISTINCT device_id)`。
- 新表入口指标 vs session 表 `new_source` 条件计数。
- 新表播放/详情指标 vs doc 表同粒度聚合。
- 新数据集 vs 旧 `Daily Keyword Search Dataset`、`[EUI rPCS] EU Categorised Search`、`Kering Search`、`Puig Search` 在交集国家、日期、query 或品牌上的趋势对齐。

## 7. 历史 / 区域 / 性能

- 区域重点风险：DWA producer SQL 第一段只显式生成 `zone='row'`；`eu/us` 依赖第二段 `ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` 的 `zone` 透传。Coral 分区元数据已经证明近期待测日期存在三 `zone`，但仍需 SQL-1 做指标级 `search_pv` 对数。
- session 表已由用户确认是多机房表；Coral 元数据确认其最新分区为 `date=20260823`、主键为 `search_id`、仅 `date` 分区。仍需 SQL-4 证明样例日期有多区域国家数据。
- 当前不做历史回溯测试；后续回溯计划进入 G5。

## 8. 回溯与上线前置影响

当前用户确认暂不回溯。上线前必须先补齐：

- TQS 或等价 Hive 查询执行凭证。
- SQL-1 至 SQL-4 的执行结果和链接。
- 新表 DDL / SQL 版本确定后，再做发布前完整 join 放大和指标回归。

## 9. 残余风险

- `TQS_APP_ID` 缺失导致本轮未能实际跑数；本报告当前是开发前测试计划 + 生产 SQL 证据，不是完整 PASS 测试报告。
- 如果 DWA 样例日期只存在 `row`，则不能把该表直接当全球 query 主上游，需要改查上游 acc 表或跨区同步任务。
- 如果 session/doc 无法用一个 SG 任务完整读取 EU/US 数据，需要分机房生产或改用已汇总到全球的上游。
- 参考 SQL 后几个 CTE 不限制 `zone` 本身不一定错，因为这些表未必有 `zone` 分区；真正风险是是否会把多个机房副本混在一起或漏取机房，需要 SQL-4 实测。

## 10. G4 结论

当前状态：NEEDS_HUMAN。

原因：生产 SQL 和 Coral 元数据已支持若干结构性结论，且 DWA 最新分区已确认存在 `row/eu/us` 三个 `zone`；但 session 唯一性、join key 对齐、指标级 `search_pv/search_uv` 对数尚未跑数。需要补齐 TQS 凭证或提供可用临时查询 task 后执行以下 SQL。

### SQL-1：DWA `zone` 覆盖

```sql
SELECT
  p_date,
  zone,
  COUNT(*) AS rows,
  SUM(search_pv) AS search_pv
FROM ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0
WHERE p_date BETWEEN '${start_date}' AND '${end_date}'
GROUP BY p_date, zone
ORDER BY p_date DESC, zone;
```

### SQL-2：session 表是否一条 `search_id` 一行

```sql
SELECT
  date,
  COUNT(*) AS rows,
  COUNT(DISTINCT search_id) AS distinct_search_id,
  COUNT(*) - COUNT(DISTINCT search_id) AS dup_search_id,
  COUNT(DISTINCT device_id) AS distinct_device_id,
  SUM(CASE WHEN is_search_after_feed = 1 THEN 1 ELSE 0 END) AS after_feed_rows
FROM dw_ies_search.dwm_impr_mt_search_session_1d
WHERE date = '${date}'
  AND COALESCE(is_spam_user, 0) = 0
GROUP BY date;
```

### SQL-3：DWA 与 session 聚合到 join key 后对齐

```sql
WITH dwa AS (
  SELECT
    p_date,
    lower(query) AS query,
    search_tab,
    CAST(is_active_search AS STRING) AS is_active_search,
    country_code,
    CAST(app_code AS STRING) AS app_code,
    zone,
    SUM(search_pv) AS dwa_search_cnt
  FROM ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0
  WHERE p_date = '${date}'
    AND zone IN ('row', 'eu', 'us')
  GROUP BY p_date, lower(query), search_tab, CAST(is_active_search AS STRING), country_code, CAST(app_code AS STRING), zone
),
session_agg AS (
  SELECT
    date AS p_date,
    lower(query) AS query,
    channel AS search_tab,
    CAST(is_active_search AS STRING) AS is_active_search,
    country_code,
    CAST(app_id AS STRING) AS app_code,
    COUNT(DISTINCT search_id) AS session_search_cnt,
    COUNT(DISTINCT device_id) AS session_search_uv,
    COUNT(DISTINCT CASE WHEN is_search_after_feed = 1 THEN search_id END) AS after_feed_search_cnt
  FROM dw_ies_search.dwm_impr_mt_search_session_1d
  WHERE date = '${date}'
    AND COALESCE(is_spam_user, 0) = 0
  GROUP BY date, lower(query), channel, CAST(is_active_search AS STRING), country_code, CAST(app_id AS STRING)
)
SELECT
  d.zone,
  COUNT(*) AS dwa_keys,
  COUNT(s.query) AS matched_keys,
  SUM(d.dwa_search_cnt) AS dwa_search_cnt,
  SUM(COALESCE(s.session_search_cnt, 0)) AS session_search_cnt,
  SUM(COALESCE(s.session_search_uv, 0)) AS session_uv_sum_of_keys,
  SUM(COALESCE(s.after_feed_search_cnt, 0)) AS after_feed_search_cnt
FROM dwa d
LEFT JOIN session_agg s
  ON d.p_date = s.p_date
 AND d.query = s.query
 AND d.search_tab = s.search_tab
 AND d.is_active_search = s.is_active_search
 AND d.country_code = s.country_code
 AND d.app_code = s.app_code
GROUP BY d.zone
ORDER BY d.zone;
```

### SQL-4：doc/session/brand 区域与字段覆盖

```sql
SELECT 'session' AS src, country_code, COUNT(*) AS rows
FROM dw_ies_search.dwm_impr_mt_search_session_1d
WHERE date = '${date}'
GROUP BY country_code
UNION ALL
SELECT 'doc' AS src, country AS country_code, COUNT(*) AS rows
FROM dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
WHERE date = '${date}'
GROUP BY country
UNION ALL
SELECT 'brand' AS src, country AS country_code, COUNT(*) AS rows
FROM ad_search.dwd_search_query_brand_di
WHERE date = '${date}'
GROUP BY country;
```
