---
artifact_status: DRAFT
artifact_type: sql_logic
requirement_id: "EUI Search 与 Daily Keyword Search 数据集合并重建"
---

# 新增表 SQL 完整逻辑草案

本文按当前已确认方案编写：不做三机房完整 final 表；各区域产 session/doc 指标侧聚合中间表，并在本区域产 brand 维度侧聚合表；US/EU 将聚合结果同步到 SG；SG final 表以 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` 为主表 LEFT JOIN 指标侧聚合与 brand 维度侧聚合。

## 0. 参数与待替换命名

```sql
-- Dorado / HSQL 参数：
-- ${date}       业务日期，格式 yyyyMMdd
-- ${zone}       区域值，区域指标侧任务分别传 row / us / eu
-- ${target_db}  待 G2 确认，建议使用 ad_dwa 或需求归属库

-- 待 G2 确认正式表名：
-- ${region_metric_table} = 区域 session/doc 指标侧聚合中间表
-- ${region_brand_table}  = 区域 brand 维度侧聚合中间表
-- ${final_table}         = SG 统一搜索 query 日聚合 final 表

-- 关键口径：
-- 1. 区域中间表只读本区域 session/doc 表，不读 SG query_daily。
-- 2. 区域中间表粒度保持 p_date + zone + query + country_code + search_tab + is_active_search + app_code。
-- 3. SG final 表以 query_daily_global 为主表，保留主表 query 行；指标侧未命中时指标为空。
-- 4. brand 表若确认三机房均有同名表，则各区域本地聚合到 p_date + zone + query + country_code 后同步到 SG；final 按 zone/query/country LEFT JOIN。
-- 5. 指标侧聚合参照 dwa_search_traffic_intent_user_metrics_di_utc0 的截断思路：区域中间表只保留 search_uv > 1000 的指标侧行；final 表不再额外 WHERE 过滤主表行。
```

## 1. 区域指标侧聚合中间表 DDL

```sql
CREATE TABLE IF NOT EXISTS ${target_db}.${region_metric_table} (
  query STRING COMMENT 'lowercase query',
  country_code STRING COMMENT 'country code',
  search_tab STRING COMMENT 'search tab / channel',
  is_active_search STRING COMMENT 'active search flag',
  app_code STRING COMMENT 'app code, mapped from app_id on session/doc side',

  search_uv BIGINT COMMENT 'distinct device_id after compliance threshold',
  after_feed_search_cnt BIGINT COMMENT 'search after feed count from session side',

  total_play_cnt BIGINT COMMENT 'sum video_play_cnt',
  total_duration DOUBLE COMMENT 'sum play_time_total',
  distinct_video_played_cnt BIGINT COMMENT 'distinct doc_id with video_play_cnt > 0',
  enter_personal_detail_cnt BIGINT COMMENT 'sum enter_personal_detail_cnt',
  enter_music_detail_cnt BIGINT COMMENT 'sum enter_music_detail_cnt',
  enter_tag_detail_cnt BIGINT COMMENT 'sum enter_tag_detail_cnt',
  enter_product_detail_cnt BIGINT COMMENT 'sum enter_product_detail_cnt'
)
PARTITIONED BY (
  p_date STRING COMMENT 'yyyyMMdd',
  zone STRING COMMENT 'row / us / eu'
)
STORED AS PARQUET
TBLPROPERTIES (
  'ttl'='365'
);
```

## 2. 区域指标侧聚合中间表 INSERT

该 SQL 在 SG/ROW、US、EU 区域分别运行。每个区域只读本区域 `dw_ies_search.dwm_impr_mt_search_session_1d` 和 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`，不读 SG `query_daily`。

字段标准化逻辑直接内联在 `session_agg` / `doc_agg` 聚合 CTE 里，不单独拆 base CTE；这样区域中间表 SQL 只保留两段聚合和最终 join，便于 review 真实写入逻辑。

```sql
SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET spark.sql.sources.partitionOverwriteMode = dynamic;

INSERT OVERWRITE TABLE ${target_db}.${region_metric_table}
PARTITION (p_date = '${date}', zone = '${zone}')
WITH session_agg AS (
  SELECT
    LOWER(query) AS query,
    country_code,
    channel AS search_tab,
    CAST(is_active_search AS STRING) AS is_active_search,
    CAST(app_id AS STRING) AS app_code,

    COUNT(DISTINCT device_id) AS search_uv,
    COUNT(DISTINCT CASE WHEN COALESCE(is_search_after_feed, 0) = 1 THEN search_id END) AS after_feed_search_cnt
  FROM dw_ies_search.dwm_impr_mt_search_session_1d
  WHERE date = '${date}'
    AND query IS NOT NULL
    AND country_code IS NOT NULL
    AND COALESCE(is_spam_user, 0) = 0
  GROUP BY
    LOWER(query),
    country_code,
    channel,
    CAST(is_active_search AS STRING),
    CAST(app_id AS STRING)
),
doc_agg AS (
  SELECT
    LOWER(query) AS query,
    country AS country_code,
    channel AS search_tab,
    CAST(is_active_search AS STRING) AS is_active_search,
    CAST(app_id AS STRING) AS app_code,
    SUM(COALESCE(video_play_cnt, 0)) AS total_play_cnt,
    SUM(COALESCE(play_time_total, 0)) AS total_duration,
    COUNT(DISTINCT CASE WHEN video_play_cnt > 0 THEN doc_id END) AS distinct_video_played_cnt,
    SUM(COALESCE(enter_personal_detail_cnt, 0)) AS enter_personal_detail_cnt,
    SUM(COALESCE(enter_music_detail_cnt, 0)) AS enter_music_detail_cnt,
    SUM(COALESCE(enter_tag_detail_cnt, 0)) AS enter_tag_detail_cnt,
    SUM(COALESCE(enter_product_detail_cnt, 0)) AS enter_product_detail_cnt
  FROM dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d
  WHERE date = '${date}'
    AND query IS NOT NULL
    AND country IS NOT NULL
  GROUP BY
    LOWER(query),
    country,
    channel,
    CAST(is_active_search AS STRING),
    CAST(app_id AS STRING)
)
SELECT
  COALESCE(s.query, d.query) AS query,
  COALESCE(s.country_code, d.country_code) AS country_code,
  COALESCE(s.search_tab, d.search_tab) AS search_tab,
  COALESCE(s.is_active_search, d.is_active_search) AS is_active_search,
  COALESCE(s.app_code, d.app_code) AS app_code,

  s.search_uv,
  s.after_feed_search_cnt,

  d.total_play_cnt,
  d.total_duration,
  d.distinct_video_played_cnt,
  d.enter_personal_detail_cnt,
  d.enter_music_detail_cnt,
  d.enter_tag_detail_cnt,
  d.enter_product_detail_cnt
FROM session_agg s
FULL OUTER JOIN doc_agg d
  ON s.query = d.query
 AND s.country_code = d.country_code
 AND s.search_tab = d.search_tab
 AND s.is_active_search = d.is_active_search
 AND s.app_code = d.app_code
-- 参照 intent_user_metrics 的阈值思路：指标侧中间表仅保留合规 UV 组。
-- final 表仍以 query_daily 为主表 LEFT JOIN，因此低 UV query 主行不会被这里直接删除。
WHERE COALESCE(s.search_uv, 0) > 1000;
```

## 3. 区域 brand 维度侧聚合表 DDL

brand 维度不放进 session/doc 指标侧中间表，原因是 brand 本身是 `date + query + country` 维度补充；如果绑在指标侧表中，低 UV 被截断或指标侧未命中时会导致 final 行拿不到 brand。更稳妥做法是把 brand 做成独立区域维度侧聚合，和指标侧一样同步到 SG 后再在 final 层 LEFT JOIN。

```sql
CREATE TABLE IF NOT EXISTS ${target_db}.${region_brand_table} (
  query STRING COMMENT 'lowercase query',
  country_code STRING COMMENT 'country code',
  is_brand INT COMMENT 'brand flag',
  brand_name STRING COMMENT 'comma-separated brand names',
  parent_brand_name STRING COMMENT 'comma-separated parent brand names'
)
PARTITIONED BY (
  p_date STRING COMMENT 'yyyyMMdd',
  zone STRING COMMENT 'row / us / eu'
)
STORED AS PARQUET
TBLPROPERTIES (
  'ttl'='365'
);
```

## 4. 区域 brand 维度侧聚合表 INSERT

该 SQL 在 SG/ROW、US、EU 区域分别运行。每个区域只读本区域 `ad_search.dwd_search_query_brand_di`。

```sql
SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET spark.sql.sources.partitionOverwriteMode = dynamic;

INSERT OVERWRITE TABLE ${target_db}.${region_brand_table}
PARTITION (p_date = '${date}', zone = '${zone}')
SELECT
  LOWER(query) AS query,
  country AS country_code,
  MAX(CASE WHEN is_brand = 1 THEN 1 ELSE 0 END) AS is_brand,
  CONCAT_WS(',', SORT_ARRAY(COLLECT_SET(CASE WHEN brand_name IS NOT NULL AND brand_name <> '' THEN brand_name END))) AS brand_name,
  CONCAT_WS(',', SORT_ARRAY(COLLECT_SET(CASE WHEN parent_brand_name IS NOT NULL AND parent_brand_name <> '' THEN parent_brand_name END))) AS parent_brand_name
FROM ad_search.dwd_search_query_brand_di
WHERE date = '${date}'
  AND query IS NOT NULL
  AND country IS NOT NULL
GROUP BY
  LOWER(query),
  country;
```

## 5. US/EU 到 SG 同步任务逻辑

US/EU 同步建议使用 DES-HDFS / Oceanus Global 的跨机房同步任务，角色类似现有 `dwa_search_traffic_intent_user_metrics_di_utc0` 的 US/EU outbound。同步对象是区域聚合表分区，不是 session/doc/brand 明细。

```sql
-- 伪 SQL / 同步配置语义，不是普通 Hive SQL：
-- Metric Source:
--   US.${target_db}.${region_metric_table} PARTITION (p_date='${date}', zone='us')
--   EU.${target_db}.${region_metric_table} PARTITION (p_date='${date}', zone='eu')
-- Metric Target:
--   SG.${target_db}.${region_metric_table} PARTITION (p_date='${date}', zone='us')
--   SG.${target_db}.${region_metric_table} PARTITION (p_date='${date}', zone='eu')
--
-- Brand Source:
--   US.${target_db}.${region_brand_table} PARTITION (p_date='${date}', zone='us')
--   EU.${target_db}.${region_brand_table} PARTITION (p_date='${date}', zone='eu')
-- Brand Target:
--   SG.${target_db}.${region_brand_table} PARTITION (p_date='${date}', zone='us')
--   SG.${target_db}.${region_brand_table} PARTITION (p_date='${date}', zone='eu')
--
-- ROW / SG 本地区域中间表直接写 SG.${target_db}.${region_metric_table} PARTITION (p_date='${date}', zone='row')
-- ROW / SG 本地 brand 中间表直接写 SG.${target_db}.${region_brand_table} PARTITION (p_date='${date}', zone='row')
```

同步完成后的 SG 校验：

```sql
SELECT
  p_date,
  zone,
  COUNT(*) AS rows,
  SUM(search_uv) AS sum_search_uv,
  SUM(total_play_cnt) AS sum_total_play_cnt
FROM ${target_db}.${region_metric_table}
WHERE p_date = '${date}'
  AND zone IN ('row', 'us', 'eu')
GROUP BY p_date, zone
ORDER BY p_date, zone;
```

brand 同步完成后的 SG 校验：

```sql
SELECT
  p_date,
  zone,
  COUNT(*) AS rows,
  SUM(CASE WHEN is_brand = 1 THEN 1 ELSE 0 END) AS brand_rows
FROM ${target_db}.${region_brand_table}
WHERE p_date = '${date}'
  AND zone IN ('row', 'us', 'eu')
GROUP BY p_date, zone
ORDER BY p_date, zone;
```

## 6. SG final 表 DDL

```sql
CREATE TABLE IF NOT EXISTS ${target_db}.${final_table} (
  query STRING COMMENT 'lowercase query',
  country_code STRING COMMENT 'country code',
  search_tab STRING COMMENT 'search tab from query_daily',
  is_active_search STRING COMMENT 'active search flag from query_daily',
  app_code STRING COMMENT 'app code from query_daily',

  query_lang STRING COMMENT 'query language from query_daily',
  label_level1 STRING COMMENT 'query category level1',
  label_level1_industry STRING COMMENT 'industry name parsed from label_level1',
  label_level2 STRING COMMENT 'query category level2',
  label_level3 STRING COMMENT 'query category level3',
  label_level4 STRING COMMENT 'query category level4',
  label_level5 STRING COMMENT 'query category level5, kept if source has value',

  is_brand INT COMMENT 'brand flag from brand table; default 0 when not matched in current draft',
  brand_name STRING COMMENT 'brand names from brand table',
  parent_brand_name STRING COMMENT 'parent brand names from brand table',

  search_cnt BIGINT COMMENT 'search PV from query_daily.search_pv',
  search_uv BIGINT COMMENT 'search UV from regional session aggregation',
  after_feed_search_cnt BIGINT COMMENT 'after feed search count from regional session aggregation',

  total_play_cnt BIGINT,
  total_duration DOUBLE,
  distinct_video_played_cnt BIGINT,
  enter_personal_detail_cnt BIGINT,
  enter_music_detail_cnt BIGINT,
  enter_tag_detail_cnt BIGINT,
  enter_product_detail_cnt BIGINT
)
PARTITIONED BY (
  p_date STRING COMMENT 'yyyyMMdd',
  zone STRING COMMENT 'row / us / eu'
)
STORED AS PARQUET
TBLPROPERTIES (
  'ttl'='365'
);
```

## 7. SG final 表 INSERT

该 SQL 只在 SG 运行。`query_daily` 是主表，final 表不反向依赖 US/EU 的 query_daily。标准化逻辑同样直接写在各聚合 CTE 中，不再额外拆标准化 CTE。

```sql
SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;
SET spark.sql.sources.partitionOverwriteMode = dynamic;

INSERT OVERWRITE TABLE ${target_db}.${final_table}
PARTITION (p_date = '${date}', zone)
WITH query_daily AS (
  SELECT
    p_date,
    zone,
    LOWER(query) AS query,
    country_code,
    search_tab,
    CAST(is_active_search AS STRING) AS is_active_search,
    CAST(app_code AS STRING) AS app_code,

    MAX(query_lang) AS query_lang,
    MAX(label_level1) AS label_level1,
    TRIM(SUBSTRING_INDEX(MAX(label_level1), '#', -1)) AS label_level1_industry,
    MAX(label_level2) AS label_level2,
    MAX(label_level3) AS label_level3,
    MAX(label_level4) AS label_level4,
    MAX(label_level5) AS label_level5,

    SUM(search_pv) AS search_cnt
  FROM ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0
  WHERE p_date = '${date}'
    AND zone IN ('row', 'us', 'eu')
    AND query IS NOT NULL
    AND country_code IS NOT NULL
  GROUP BY
    p_date,
    zone,
    LOWER(query),
    country_code,
    search_tab,
    CAST(is_active_search AS STRING),
    CAST(app_code AS STRING)
),
metric_side AS (
  SELECT
    p_date,
    zone,
    LOWER(query) AS query,
    country_code,
    search_tab,
    CAST(is_active_search AS STRING) AS is_active_search,
    CAST(app_code AS STRING) AS app_code,

    SUM(search_uv) AS search_uv,
    SUM(after_feed_search_cnt) AS after_feed_search_cnt,
    SUM(total_play_cnt) AS total_play_cnt,
    SUM(total_duration) AS total_duration,
    SUM(distinct_video_played_cnt) AS distinct_video_played_cnt,
    SUM(enter_personal_detail_cnt) AS enter_personal_detail_cnt,
    SUM(enter_music_detail_cnt) AS enter_music_detail_cnt,
    SUM(enter_tag_detail_cnt) AS enter_tag_detail_cnt,
    SUM(enter_product_detail_cnt) AS enter_product_detail_cnt
  FROM ${target_db}.${region_metric_table}
  WHERE p_date = '${date}'
    AND zone IN ('row', 'us', 'eu')
  GROUP BY
    p_date,
    zone,
    LOWER(query),
    country_code,
    search_tab,
    CAST(is_active_search AS STRING),
    CAST(app_code AS STRING)
),
brand AS (
  SELECT
    p_date,
    zone,
    LOWER(query) AS query,
    country_code,
    MAX(CASE WHEN is_brand = 1 THEN 1 ELSE 0 END) AS is_brand,
    CONCAT_WS(',', SORT_ARRAY(COLLECT_SET(CASE WHEN brand_name IS NOT NULL AND brand_name <> '' THEN brand_name END))) AS brand_name,
    CONCAT_WS(',', SORT_ARRAY(COLLECT_SET(CASE WHEN parent_brand_name IS NOT NULL AND parent_brand_name <> '' THEN parent_brand_name END))) AS parent_brand_name
  FROM ${target_db}.${region_brand_table}
  WHERE p_date = '${date}'
    AND zone IN ('row', 'us', 'eu')
  GROUP BY
    p_date,
    zone,
    LOWER(query),
    country_code
)
SELECT
  q.query,
  q.country_code,
  q.search_tab,
  q.is_active_search,
  q.app_code,

  q.query_lang,
  q.label_level1,
  q.label_level1_industry,
  q.label_level2,
  q.label_level3,
  q.label_level4,
  q.label_level5,

  COALESCE(b.is_brand, 0) AS is_brand,
  b.brand_name,
  b.parent_brand_name,

  q.search_cnt,
  m.search_uv,
  m.after_feed_search_cnt,

  m.total_play_cnt,
  m.total_duration,
  m.distinct_video_played_cnt,
  m.enter_personal_detail_cnt,
  m.enter_music_detail_cnt,
  m.enter_tag_detail_cnt,
  m.enter_product_detail_cnt,

  q.zone AS zone
FROM query_daily q
LEFT JOIN metric_side m
  ON q.p_date = m.p_date
 AND q.zone = m.zone
 AND q.query = m.query
 AND q.country_code = m.country_code
 AND q.search_tab = m.search_tab
 AND q.is_active_search = m.is_active_search
 AND q.app_code = m.app_code
LEFT JOIN brand b
  ON q.p_date = b.p_date
 AND q.zone = b.zone
 AND q.query = b.query
 AND q.country_code = b.country_code;
```

## 8. 必跑验数 SQL

### 8.1 final 主表行数与 query_daily 对齐

```sql
WITH q AS (
  SELECT p_date, zone, COUNT(*) AS rows, SUM(search_pv) AS search_cnt
  FROM ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0
  WHERE p_date = '${date}'
    AND zone IN ('row', 'us', 'eu')
  GROUP BY p_date, zone
),
f AS (
  SELECT p_date, zone, COUNT(*) AS rows, SUM(search_cnt) AS search_cnt
  FROM ${target_db}.${final_table}
  WHERE p_date = '${date}'
    AND zone IN ('row', 'us', 'eu')
  GROUP BY p_date, zone
)
SELECT
  q.p_date,
  q.zone,
  q.rows AS query_daily_rows,
  f.rows AS final_rows,
  q.search_cnt AS query_daily_search_cnt,
  f.search_cnt AS final_search_cnt,
  f.rows - q.rows AS row_diff,
  f.search_cnt - q.search_cnt AS search_cnt_diff
FROM q
LEFT JOIN f
  ON q.p_date = f.p_date
 AND q.zone = f.zone
ORDER BY q.p_date, q.zone;
```

### 8.2 指标侧 join 覆盖率

```sql
SELECT
  p_date,
  zone,
  COUNT(*) AS final_rows,
  SUM(CASE WHEN search_uv IS NOT NULL THEN 1 ELSE 0 END) AS metric_matched_rows,
  SUM(search_cnt) AS search_cnt,
  SUM(COALESCE(search_uv, 0)) AS search_uv_sum_of_keys,
  SUM(COALESCE(after_feed_search_cnt, 0)) AS after_feed_search_cnt
FROM ${target_db}.${final_table}
WHERE p_date = '${date}'
  AND zone IN ('row', 'us', 'eu')
GROUP BY p_date, zone
ORDER BY p_date, zone;
```

### 8.3 brand join 覆盖率

```sql
SELECT
  p_date,
  zone,
  COUNT(*) AS final_rows,
  SUM(CASE WHEN brand_name IS NOT NULL OR is_brand = 1 THEN 1 ELSE 0 END) AS brand_matched_rows,
  SUM(CASE WHEN is_brand = 1 THEN 1 ELSE 0 END) AS brand_rows
FROM ${target_db}.${final_table}
WHERE p_date = '${date}'
  AND zone IN ('row', 'us', 'eu')
GROUP BY p_date, zone
ORDER BY p_date, zone;
```

## 9. G2 必须确认后才能固化的点

| 项 | 当前草案写法 | 需要确认 |
|---|---|---|
| 正式库表名 | `${target_db}.${region_metric_table}`、`${target_db}.${region_brand_table}`、`${target_db}.${final_table}` | G2 确认库名、表名、owner、TTL、project。 |
| `app_id` 到 `app_code` 映射 | `CAST(app_id AS STRING)` | 若 query_daily 的 `app_code` 不是 app_id 字符串，需要补正式映射维表或 CASE。 |
| brand 未命中默认值 | `is_brand=0`，品牌名 NULL | 需业务确认保留 NULL、空串、unknown 或默认非品牌。 |
| 合规阈值 | 区域中间表 `WHERE search_uv > 1000`；final 保留 query_daily 主行 | 需确认是否完全符合过核规与现有 intent_user_metrics 口径。 |
