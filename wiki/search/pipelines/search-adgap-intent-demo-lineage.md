---
business: search
type: pipeline
title: "search adgap intent demo lineage"
created: "2026-07-22"
updated: "2026-07-22"
description: "search adgap 展示链路页，沉淀 DWD 明细与 session intent 维表到 DWA adgap 表，再到 Aeolus dataset 的 SQL 血缘、调度、同步和刷新边界。"
owner: "liuhaotian.leeyx"
status: "verified"
tags:
  - pipeline
  - lineage
  - adgap
---

# Pipeline: `search adgap intent demo lineage`

## 血缘图

```mermaid
flowchart TD
    dwd_stats["ad_dwd.dwd_overseas_search_stats_hourly"]
    dim_session["ad_dim.dim_search_session_info_di_utc0"]
    dim_ad["ad_dim.dim_overseas_ad"]
    us_source["US.ad_dwa.dwa_search_traffic_adgap_di_utc0"]
    eu_source["EU2.ad_dwa.dwa_search_traffic_adgap_di_utc0"]
    dwa_adgap["ad_dwa.dwa_search_traffic_adgap_di_utc0\njoin intent fields\nadgap and start position aggregation\np_date and zone partitions"]
    aeolus_dataset["TTSA Adgap and Start Position\nAeolus dataset 1292403"]

    dwd_stats --> dwa_adgap
    dim_session --> dwa_adgap
    dim_ad --> dwa_adgap
    us_source --> dwa_adgap
    eu_source --> dwa_adgap
    dwa_adgap --> aeolus_dataset
```

## SQL 血缘

- SQL 直接读表：`ad_dwd.dwd_overseas_search_stats_hourly`、`ad_dim.dim_search_session_info_di_utc0`、`ad_dim.dim_overseas_ad`。
- 关键转换：`main` CTE 读 hourly 明细并按 `search_id` join session intent；adgap part 用 `lag(g_pos, 1)` 计算前一广告位置，横滑卡 `search_format_type=5` 时对 `g_pos` 做 `-1` 修正；start_position part 按 `search_id` 取首次广告位置。
- 输出表 / 中间表：[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)。
- SQL caveat：本页只把 producer SQL 中的 direct read 写成一级 SQL 血缘；Coral lineage 返回的广泛 downstream 不写成一级关系。

## 调度依赖

- 调度入口：Dorado local task `304619927` / `dwa_search_traffic_adgap_di_utc0`。
- 调度频率：DWA producer 频率本次未核到；Aeolus dataset sync frequency 为 daily，schedule time `00:00`。
- 直接上游：SQL 直读表同上；scheduler direct upstream 未完整核到。
- 直接下游：[TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position.md)；US / EU outbound transfer tasks 也消费目标表对应远端分区。
- 监控 / 基线：Aeolus model info 中有自动 alarm rule `auto_aeolus_rule_1292403_1763706347173`，failed retry 通知 `liuhaotian.leeyx`；Dorado producer 监控未核到。

## 同步链路

- 同步类型：DES-HDFS outbound / global_hsql。
- 源：`US.ad_dwa.dwa_search_traffic_adgap_di_utc0(zone=us)`；`EU2.ad_dwa.dwa_search_traffic_adgap_di_utc0(zone=eu)`。
- 目标：`ad_dwa.dwa_search_traffic_adgap_di_utc0`。
- 同步 / 传输任务链接：本次只核到 local task id，未核到 Oceanus Global URL；US task `304571270`，EU task `304570265`。
- 同步 caveat：DECC Link / Job ID 来自 task code 注释；未进一步查询 DECC detail，因此不写成 DECC 平台二次核验结论。

## 刷新链路

- 正常刷新：DWA 表按 producer task 写日分区；Aeolus dataset model 以 `p_date=${date}` 为 required row filter 并 daily sync。
- 手动刷新：未授权，不执行；本次只记录 model info 中 sync 配置。
- 状态检查：后续可查 Aeolus dataset sync job 和 Dorado task instance；本次未运行任何 refresh / sync / backfill。

## 回填链路

- 回填入口：Dorado backfill / Aeolus dataset sync 均未执行；dataset model `backtrackingConf.enable=0`。
- 回填参数：理论上至少需要 `p_date` 和 `zone`，US / EU 还要注意 outbound transfer 分区。
- 回填风险：重算可能影响看板 `search_pv`、`adgap`、`start_position` 以及意图拆分；跨区分区如果只回填 ROW，会造成 US/EU 看板缺口。
- 回填状态检查：应查 Dorado instance、task logs、Aeolus sync job 和目标分区；没有用户明确授权时不跑回填。
