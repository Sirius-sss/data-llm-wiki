# P02 Handoff - G2 Tech Design 预跑

- requirement_id: `test`
- skill: `g2-tech-design`
- phase: `tech_design_prerun`
- status_suggestion: `NEEDS_HUMAN`
- artifact: `requirement/test/开发文档-eui-search-daily-keyword-search-codex.md`
- allow_waiting_prereqs: `true`

## 本轮执行结论

已按用户点名要求预跑 G2，并保持前置 G1 为等待人工确认状态。本轮没有写线上 Feishu/Lark Tech Design，也没有把 G1 gate 或 P01 plan step 改为通过。

## 已生成产物

- `requirement/test/开发文档-eui-search-daily-keyword-search-codex.md`

## G2 阻塞项

workflow_input_request:
  from: g2-tech-design
  needed_input:
    - demand_analysis_approval
    - online_doc_target
    - write_permission
    - author
    - reviewer_or_owner
    - production_sql_or_owner_link
    - backfill_scope
  reason: G2 正式输出必须写入线上 Feishu/Lark Tech Design，并且当前仍缺用户对 G1 方案的明确整体验收、线上文档目标、写入授权、作者/reviewer、生产 SQL / DECC / sourceRegionInfos 和回溯范围。继续直接标 G2 PASS 会误导后续 G3/G4。
  expected_artifact: 用户确认 G1、提供线上 Tech Design 链接或创建位置、明确写入授权和 reviewer/owner；owner 或平台只读证据补齐生产 SQL / DECC / 回溯范围。
  blocks_drafting: true

## 关键设计草案

- 不新建 Hive 表或 Dataset。
- 表层开发承载：`ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0`。
- Dataset 承载：`TTSA Daily Query Dataset(Global,UTC0)`。
- 消费入口：DataHub Common / `Search Ads&Organic Query`。
- 指标来源先按 G1 存量路线：doc 行为指标来自 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d`；看后搜和部分 UV 逻辑需核 session 侧来源是否已经属于现有 query daily pipeline。
- 正式 G2 前必须核生产 SQL、字段类型/comments、DECC/schema、跨区同步、UV 阈值和历史回溯范围。
