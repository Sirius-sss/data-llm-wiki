---
artifact_status: READY
development_type: "存量底表迭代"
business_direction: "search"
pending_confirmations: 0
---

# EUI Search 与 Daily Keyword Search 存量迭代 G1 Checklist

当前方案：**不新建数据集、不新建中间表；直接在现有 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` producer 中聚合 join 上游 session / doc 表，补齐 PRD 需要的新增指标。**

本 checklist 只做 G1 范围确认；生产 SQL、字段 DDL、测试 SQL 在 G3/G4 产出。

## 一、目标开发资产

| 资产 | 类型 | 新增 / 存量 | 本次处理 |
|---|---|---|---|
| `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | Hive 底表 + producer task `304651960` | 存量修改 | 新增 EUI 缺失指标字段；producer 保持现有 query daily 主粒度，在 final select 前聚合 join session / doc 上游结果。 |
| `TTSA Daily Query Dataset(Global,UTC0)` / dataset `1252739` | BI / Aeolus 数据集 | 存量，后续修改 | 底表上线验数后，在现有主事实节点透出新增指标；品牌、category 维表继续复用现有模型。 |
| 品牌与 Category 维表节点 | 数据集维表 | 存量不改 | 不写入 query daily 底表，不扩大底表维度。 |

## 二、指标与维度范围

| 范围 | 结论 |
|---|---|
| PRD 维度 | 当前 TTSA Daily Query Dataset 已覆盖，不新增底表维度。 |
| `search_cnt` | 不新增物理列，数据集层复用 `search_pv`。 |
| `active_search_cnt` | 不新增物理列，数据集层基于 `is_active_search` 和 `search_pv` 派生。 |
| Session 指标 | 新增到底表：`search_uv`、`after_feed_search_cnt`、`recom_search_cnt`、`keyword_search_cnt`、`comment_related_search_cnt`、`comment_highlighted_search_cnt`、`feedbar_search_cnt`、`rs_search_cnt`、`cs_search_cnt`、`sug_search_cnt`、`normal_and_sug_search_cnt`、`realizable_search_cnt`、`search_content_search_cnt`。 |
| Doc 指标 | 新增到底表：`total_play_cnt`、`total_duration`、`distinct_video_played_cnt`、`enter_personal_detail_cnt`、`enter_music_detail_cnt`、`enter_tag_detail_cnt`、`enter_product_detail_cnt`。 |

## 三、数据链路

```mermaid
flowchart TD
    pv["ad_dwd.dwd_overseas_search_pv_detail_daily_utc0"]
    l200d["ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0"]
    qinfo["ad_dwa.dwa_search_traffic_query_info_di_utc0"]
    session["dw_ies_search.dwm_impr_mt_search_session_1d"]
    doc["dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d"]
    target["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0"]
    dataset["TTSA Daily Query Dataset(Global,UTC0) / dataset 1252739"]
    brand["现有品牌维表节点"]
    category["现有 Category 维表节点"]

    pv --> target
    l200d --> target
    qinfo --> target
    session --> target
    doc --> target
    target --> dataset
    brand --> dataset
    category --> dataset
```

| Step | 说明 |
|---|---|
| Step 1 | 保持 query daily 现有主链路、分区和主粒度不变。 |
| Step 2 | 在 query daily producer 内分别把 session / doc 上游先聚合到目标粒度。 |
| Step 3 | final select 以 query daily base rows 为主表，left join 聚合后的 session / doc 指标。 |
| Step 4 | 底表字段上线并验数后，再在 TTSA Daily Query Dataset 透出新增指标。 |

## 四、数据来源

| 指标 / 维度 | 来源 | 说明 |
|---|---|---|
| query / 国家 / 类目 / 存量搜索指标 | query daily 现有主链路 | 不改现有口径。 |
| 搜索 UV / 入口 / 看后搜 / 可变现 / 搜内容 | `dw_ies_search.dwm_impr_mt_search_session_1d` | 先按 `query + search_tab + is_active_search + country_code + app_code + zone` 聚合，再 join query daily。 |
| 播放 / 时长 / 去重播放视频 / 进详情页 | `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` | 按最新确认，`enter_*_detail_cnt` 也从 doc 表取；doc 侧必须先聚合后 join。 |
| 品牌 / Category | 现有数据集维表 | 数据集层复用，不写入底表。 |

## 五、风险与确认项

| 风险 / 问题 | 当前结论 |
|---|---|
| 是否新建表或新建数据集？ | 不新建。只做存量 query daily 底表迭代，数据集后续透出字段。 |
| 是否新增维度？ | 不新增。PRD 维度现有数据集已覆盖。 |
| 是否改品牌 / category 口径？ | 不改。继续复用现有数据集维表。 |
| `search_uv > 1000` 是否在底表执行？ | 不执行。按现有底表逻辑生产；如后续合规或数据集层有过滤，再在对应层处理。 |
| 三机房可行性 | checklist 仅保留高层方案；G3 开发前需要由 owner 确认 producer 对 session/doc 上游的跨机房读取或收口方式可用。 |
| Join 放大风险 | session/doc 必须先聚合到 query daily 主粒度，再 left join；G4 做 join key 唯一性和行数不放大测试。 |
| 旧 SQL-only 5 个指标 | 不开发：`launch_30s_active_search_cnt`、`after_feed_active_search_cnt`、`search_person_search_cnt`、`is_search_person_launch_30s_active_device`、`is_search_content_launch_30s_active_device`。 |

## 六、G3 前置检查

- 确认 `dwm_impr_mt_search_session_1d` 和 `dwm_flow_mt_merge_search_core_doc_sum_1d` 字段覆盖新增指标。
- 确认 query daily producer 可以读取所需上游或已有可用收口方式。
- 确认新增字段 DDL、字段命名和类型。
- 验证 session/doc 聚合结果在 join key 上唯一，join 后不放大 query daily base rows。
- 暂不回溯；如后续需要回溯，再单独走 G5。
