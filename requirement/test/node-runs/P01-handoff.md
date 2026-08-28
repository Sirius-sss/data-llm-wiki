# P01 Handoff - G1 需求分析与澄清

- requirement_id: `test`
- skill: `g1-demand-analysis-and-clarification`
- mode: `revision_mode`
- business_direction: `search`
- status_suggestion: `PASS`
- pending_confirmations: `0`

## 本轮用户反馈

用户明确纠偏：

1. 不能引入新的数据源。
2. 必须满足业务所有看指标需求。
3. 需要按 G1 skill，从目标资产倒推，沿血缘向上找现有维度/指标，不能过分信任 PRD 的“新建”结论。

## 修订后路线

G1 结论改为存量开发：不新建 Hive 表或 Dataset，不引入 TTSA Daily Query / query daily 既有 pipeline 以外的新来源。

最小开发载体：

1. 表层：`ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`
   - 作为唯一表层承载口径。
   - 已有 `query/country_code/search_tab/is_active_search/app_code/label_level*` 和 `search_pv/detection_uv` 直接复用。
   - PRD 必需但 Dataset 未暴露的入口类、看后搜、播放、跳转、UV 指标，在此表按存量 doc/session 上游聚合补齐。
2. 数据集层：`TTSA Daily Query Dataset(Global,UTC0)`
   - 作为现有业务看数 Dataset。
   - 字段补齐后透传/暴露；`search_keyword` 用 `query` 展示名，`full_category`/Industry/Category/Sub_Category/Detail 用 `label_level*` 派生或别名承接。
3. 消费层：`DataHub Common / Search Ads&Organic Query`
   - 继续作为业务入口，不新建消费入口。

## 关键证据

- PRD 已读取，只采纳业务目标、指标/维度清单和旧链路线索，不采纳其“新建”作为最终路线。
- `wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md`：现有 Dataset，ID `1252739`，daily，SLA `T-2`，模型 source node 包括 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`、品牌映射和分类结果。
- `wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md`：已有血缘记录 doc/session/category/brand/query daily 到 TTSA Dataset 的链路，其中 doc 表进入 query daily pipeline。
- `wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md`：现有 query daily 主表，直接下游是 TTSA Daily Query Dataset。
- `wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md`：doc 粒度上游，含 `new_source`、播放、跳转、搜人/搜内容、可变现等指标字段。
- `wiki/search/tables/dwm-impr-mt-search-session-1d.md`：session 粒度上游，含 `is_search_after_feed`，但需注意无 `zone` 分区和跨区 caveat。
- `wiki/search/tables/dwd-search-query-brand-di.md`：品牌维表来源，低 PV query 覆盖不足时主表行应保留。
- Aeolus 只读字段核验：TTSA Dataset 当前已暴露 `query/search_tab/is_active_search/country_code/app_code/label_level1-5/brand_name/parent_brand_name/search_pv/detection_uv`，未直接暴露 `new_source/is_search_after_feed/enter_*`。
- Coral 只读字段核验：主表已有基础 query 维度和 `search_pv/detection_uv`；doc 表有 `new_source/device_id/video_play_cnt/play_time_total/enter_*_detail_cnt/is_search_person/is_realizable_search/is_active_search`；session 表有 `is_search_after_feed`。

## 风险和下一步

- G1 不保留用户待确认项；用户两条约束已经足够决定路线。
- G2 必须核：主表生产 SQL 与 doc/session 聚合 join key、跨区字段可用性、DECC/同步、`search_uv` 的 device 口径与阈值、历史回溯可用区间。
- 不允许 G2 擅自新增外部来源；若某指标无法由现有 pipeline 上游闭合，应回到 workflow 报告约束冲突，而不是另接新源。

## 产物

- `requirement/test/playbook-list.json`
- `requirement/test/demand-analysis-checklist.md`
