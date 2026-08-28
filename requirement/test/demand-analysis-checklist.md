---
artifact_status: READY
development_type: "存量"
business_direction: "search"
pending_confirmations: 0
---

# Search - EUI Search+Daily Keyword Search 存量开发 G1 需求确认 Checklist

基于 PRD、用户补充约束、`TTSA Daily Query Dataset(Global,UTC0)`、Search query pipeline、Hive/Aeolus 只读字段核验和 search playbooks 重新评估。本版结论：不新建 Hive 表或 Dataset，不引入现有 Search query 链路以外的数据源；业务所有看数指标通过存量主表增强 + 存量 Dataset 暴露承接。

## 一、目标开发资产

| 目标开发资产 | 资产类型 | 新增 / 存量 | 本次处理 |
|---|---|---|---|
| ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 | 表 | 存量 | 作为唯一表层承载口径；在现有 query daily 主表内补齐 PRD 必需指标，来源限定为该表 wiki pipeline 已记录的 doc/session/category/brand 上游。 |
| TTSA Daily Query Dataset(Global,UTC0) | 数据集 | 存量 | 继续作为业务看数 Dataset；已有字段直接复用，缺口字段在主表补齐后透传/暴露，不新建 Dataset。 |
| DataHub Common / Search Ads&Organic Query | 看板 / 消费入口 | 存量 | 继续作为业务入口；只做字段展示、别名、指标配置和看数迁移，不切换到新消费资产。 |

## 二、指标 / 维度与口径

| 名称 | 类型 | 口径 | 公式 |
|---|---|---|---|
| p_date | 维度 | 日分区，沿用 TTSA Daily Query daily / UTC0 口径。 | 不涉及 |
| country_code | 维度 | 国家/地区代码，主表和 Dataset 已有。 | 不涉及 |
| query / search_keyword | 维度 | 搜索词；业务侧 `search_keyword` 用现有 `query` 展示名承接。 | 不涉及 |
| search_tab / app_code / is_active_search | 维度 | 搜索入口、应用编码、主动搜索标识；均在主表和 Dataset 现有字段内。 | 不涉及 |
| label_level1-5 / Industry / Category / Sub_Category / Detail / full_category | 维度 | 五级 query 分类已在 Dataset；EUI 命名字段由 label_level* 解析或展示别名承接。 | full_category = concat(label_level1, '/', label_level2, '/', label_level3, '/', label_level4, '/', label_level5) |
| is_brand / brand_name / parent_brand_name | 维度 | 品牌词、品牌名、母品牌名；Dataset 已由品牌映射链路提供，保留低 PV query 未命中时主表行不丢失。 | 不涉及 |
| search_cnt | 指标 | 搜索次数/PV，沿用主表 `search_pv` 聚合。 | sum(search_pv) |
| search_uv | 指标 | 分组内去重搜索设备数；按 PRD 业务口径在存量 doc/session 上游聚合后由主表承载，不用 Dataset 现有 `detection_uv` 偷换。 | count(distinct device_id) |
| active_search_cnt / launch_30s_active_search_cnt | 指标 | 主动搜索及 30s 内主动搜索次数，按 session/doc 上游标识聚合并保留阈值规则。 | sum(active_search flag) |
| after_feed_search_cnt / after_feed_active_search_cnt | 指标 | 看后搜搜索次数及看后搜中的主动搜索次数，从存量 session 上游 `is_search_after_feed` 聚合。 | sum(is_search_after_feed flag) |
| recom_search_cnt / keyword_search_cnt / comment_related_search_cnt / comment_highlighted_search_cnt / feedbar_search_cnt / rs_search_cnt / cs_search_cnt / sug_search_cnt / normal_and_sug_search_cnt | 指标 | 搜索入口类 PV，按存量 doc/session 上游 `new_source` 枚举聚合，不新增入口来源。 | sum(if(new_source in (...), 1, 0)) |
| realizable_search_cnt / search_person_search_cnt / search_content_search_cnt / is_search_person_launch_30s_active_device / is_search_content_launch_30s_active_device | 指标 | 可变现搜索、搜人、搜内容搜索次数，以及 30s 手搜下的搜人/搜内容拆分，按存量上游标识聚合并保留阈值规则。 | sum/count(filtered session) |
| total_play_cnt / total_duration / distinct_video_played_cnt | 指标 | 搜索结果关联播放量、播放时长、去重播放视频量，由存量 doc 粒度表先聚合到 query daily 粒度。 | sum(video_play_cnt), sum(play_time_total), count(distinct doc_id) |
| enter_user_profile_cnt / enter_song_detail_cnt / enter_tag_detail_cnt / enter_product_detail_cnt | 指标 | 搜索后进入用户主页、音乐、话题、商品详情页次数，由存量 doc 行为字段聚合。 | sum(enter_*_detail_cnt) |

## 三、涉及的数据链路

```mermaid
flowchart LR
    A["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0(SLA未知)"]
    B["TTSA Daily Query Dataset(Global,UTC0)(T-2)"]
    C["DataHub Common / Search Ads&Organic Query(SLA未知)"]
    A --> B --> C
```

| Step | 链路动作 | 载体 / 资产 |
|---|---|---|
| Step 1 | 在现有主表粒度内承载全量看数口径：保留已有 `query/country_code/search_tab/is_active_search/app_code/label_level*` 与 `search_pv/detection_uv`，并补齐 `search_uv`、入口类 PV、看后搜、播放、跳转类指标。 | 表：ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 |
| Step 2 | 将主表新增/已有字段映射到现有 Dataset：`search_keyword` 用 `query` 别名，`full_category` 与 EUI 分类展示名用 label_level* 派生，全部指标按 Dataset 可见字段暴露。 | 数据集：TTSA Daily Query Dataset(Global,UTC0) |
| Step 3 | 下游继续使用 DataHub Common 的 `Search Ads&Organic Query` 入口承接 EUI / Daily Keyword Search 看数，不新建业务 Dataset 或新 Dashboard 入口。 | 看板：DataHub Common / Search Ads&Organic Query |

## 四、数据来源

| 名称 | 类型 | 数据来源 | 来源说明 |
|---|---|---|---|
| country_code / query / search_tab / is_active_search / app_code / search_cnt | 维度 / 指标 | ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 | 主表和 TTSA Dataset 已存在；直接复用，不重复接源。 |
| label_level1-5 / full_category / EUI 分类展示名 | 维度 | brand_ads.ttsa_query_category_industry_cls_result -> TTSA Daily Query Dataset(Global,UTC0) | 分类输入已是现有 Dataset source node；只做解析、拼接或展示名映射。 |
| is_brand / brand_name / parent_brand_name | 维度 | ad_search.dwd_search_query_brand_di -> ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0 -> TTSA Daily Query Dataset(Global,UTC0) | 品牌链路已接入 Dataset；低 PV query 未命中品牌表时不应过滤主表行。 |
| search_uv / active_search_cnt / 入口类搜索PV / realizable_search_cnt / 搜人搜内容类指标 | 指标 | dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d -> ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 | doc 表已在 query daily pipeline 上游；先聚合到主表粒度，再由主表/Dataset 暴露。 |
| after_feed_search_cnt / after_feed_active_search_cnt | 指标 | dw_ies_search.dwm_impr_mt_search_session_1d -> ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 | session 表是本需求已核存量 Search session 资产；只取 `is_search_after_feed` 并先聚合，避免 session 明细放大。 |
| total_play_cnt / total_duration / distinct_video_played_cnt / enter_*_detail_cnt | 指标 | dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d -> ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 | doc 行为字段从既有 doc 粒度上游聚合到 query daily 粒度，不新增外部行为源。 |

## 五、风险与确认项

当前没有阻塞下一步的用户待确认项；实现细节不在 G1 展开。

## 六、执行前置条件

只有在你明确回复确认后，才进入下一步：按存量链路 G2 Tech Design 展开。

- 必须确认：无阻塞项；本轮已按“不能引入新的数据源、满足业务所有看指标需求”收敛为存量开发。
- 不允许默认决定：新建 Hive 表、新建 Dataset、引入 TTSA Daily Query / query daily 既有 pipeline 以外的来源、用 `detection_uv` 替代 PRD 的 `search_uv` 业务口径。
- 下一步动作：G2 对主表生产 SQL、doc/session 上游字段、join key、跨区同步/DECC、UV 阈值和历史回溯做只读核验，并设计最小存量改造方案。
