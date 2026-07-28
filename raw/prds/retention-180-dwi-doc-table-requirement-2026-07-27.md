---
source_url: "codex-current-thread:user-message-2026-07-27"
source_platform: "codex-chat"
source_type: "prd"
document_id: "retention-180-dwi-doc-table-requirement-2026-07-27"
revision_id: null
imported_at: "2026-07-27 16:10:22 +0800"
import_reason: "User requested to write MT-provided requirement about 180 retention data table landing into raw as requirement evidence."
---

<title>180留存数据落DWI中间实体表需求</title>

# Background | 需求背景

## 基础信息

- **需求主题**：180留存数据落表。
- **需求来源**：用户在当前 Codex 对话中转述 MT 的信息。
- **导入阶段**：import only，仅作为原始需求证据落入 `raw/prds/`，未编译到 `wiki/`。

## 需求背景

- 需要为 180 留存数据落一个 `dwi` 中间表。
- 同样的 doc 表，在电商侧落的是 view；电商侧 DDL 足够长，可以承载 view 方案。
- 明远这边的 doc 表只能落到实体表，因此本次需要以实体表方式承接。

# Request Detail | 需求详情

## 交付细节

- **目标交付物**：`dwi` 中间实体表。
- **涉及数据**：180 留存数据使用到的 doc 表。
- **实现约束**：明远侧 doc 表只能落实体表，不能沿用电商侧 view 方案。

## 已知消费任务 / 表

本次明确提到使用 doc 表的任务共 5 个：

1. `ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0`
2. `ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0`
3. `ad_dwa.dwa_search_traffic_intent_vertical_user_metrics_di_utc0`
4. `ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0`
5. `ad_dwi.dwi_search_traffic_query_stats_di_utc0`

## 待确认事项

- 目标 `dwi` 中间实体表的最终表名。
- doc 表的具体源表、字段范围、分区口径与保留周期。
- 180 留存口径与上述 5 个消费任务之间的字段映射关系。
- 是否需要历史回刷、回刷区间和多机房同步范围。

# Raw Evidence | 原始证据

用户原文：

> 180留存数据落表
> 我们落个dwi中间表吧。 同样的doc表，在电商那边我们落的是view，因为他们ddl也足够长。明远这个doc表 只能落到实体表了。
> 我们用到doc表的任务就是 四个流量链路+query：
> 1. ad_dwa.dwa_search_traffic_ecom_intent_user_metrics_di_utc0
> 2. ad_dwa.dwa_search_traffic_intent_user_metrics_di_utc0
> 3. ad_dwa.dwa_search_traffic_intent_vertical_user_metrics_di_utc0
> 4. ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0
> 5. ad_dwi.dwi_search_traffic_query_stats_di_utc0
>    我希望你把这个上面mt跟我说的事情写成一个需求落到row中
