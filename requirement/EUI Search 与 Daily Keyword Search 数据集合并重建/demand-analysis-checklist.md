---
artifact_status: DRAFT
development_type: "新增"
business_direction: "search"
pending_confirmations: 6
---

# EUI Search 与 Daily Keyword Search 数据集合并重建 G1 需求确认 Checklist

基于线上 PRD、本地 `wiki/search` 现有表/数据集/链路证据做的预评估。本文件只用于用户确认；尚未执行建表、数据集写入、发布、回溯、旧资产下线或线上文档更新。

## 一、目标开发资产

| 目标开发资产 | 资产类型 | 新增 / 存量 | 本次处理 |
|---|---|---|---|
| 统一搜索 query 日聚合表（正式表名待确认） | Hive 表 | 新增 | 汇总全球 Search query、类目、品牌、入口和搜索后行为，按日产出。 |
| `Search Query Global Dataset`（正式名称待确认） | 数据集 | 新增 | 暴露 EUI 与 Daily Keyword Search 共用维度/指标，T+1 刷新。 |
| `TTSA Daily Query Dataset(Global,UTC0)` | 数据集 | 存量 | 仅作为复用能力和口径参考；本方案默认不直接修改，避免影响现有 50 个维度、173 个指标的稳定消费。 |
| EU Categorised Search / Kering Search / Puig Search / Daily Keyword Search Dataset | 数据集 | 存量 | 新数据集验收并完成消费者迁移后再下线；本阶段不执行下线。 |

## 二、指标 / 维度与口径

| 名称 | 类型 | 口径 | 公式 |
|---|---|---|---|
| `date`、`country_code`、`query` | 维度 | 日、国家二字码、原始搜索词。 | 直接取源字段。 |
| `label_level1`、`label_level1_industry`、`label_level2/3/4` | 维度 | 搜索词类目层级；一级行业英文名从 `label_level1` 的 `#` 分段中提取。 | `trim(substring_index(label_level1,'#',-1))`；其余层级直接取值。 |
| `brand_name`、`parent_brand_name`、`is_brand` | 维度 | query 对应品牌、母品牌和品牌词标记；品牌表不覆盖 PV&lt;100 的 query。 | 按 query 关联品牌映射，未命中保留为空/非品牌。 |
| `search_uv` | 指标 | 分组内去重搜索设备数，并作为隐私阈值候选判断项。 | `count(distinct device_id)` |
| `search_cnt` | 指标 | 分组内搜索 PV。 | `sum(search_pv)` |
| `active_search_cnt`、`after_feed_search_cnt`、`realizable_search_cnt`、`search_content_search_cnt` | 指标 | 有效搜索、看后搜、可变现、搜内容的搜索次数。 | 对对应标记条件计数/求和。 |
| `recom_search_cnt`、`keyword_search_cnt`、`comment_related_search_cnt`、`comment_highlighted_search_cnt` | 指标 | 按 `new_source` 区分猜你想搜、框词、评论吸顶词、评论实体词入口 PV。 | 按各 `new_source` 枚举条件计数。 |
| `feedbar_search_cnt`、`rs_search_cnt`、`cs_search_cnt`、`sug_search_cnt`、`normal_and_sug_search_cnt` | 指标 | 按 `new_source` 区分 Feedbar、RS、CS、Sug 及 Sug+普通搜索入口 PV。 | 按各 `new_source` 枚举条件计数。 |
| `total_play_cnt`、`total_duration`、`distinct_video_played_cnt`（建议名） | 指标 | 搜索结果关联视频的有效播放次数、时长、去重播放视频数。 | `sum(video_play_cnt)`；`sum(play_time_total)`；`count(distinct if(video_play_cnt>0,doc_id,null))`。 |
| `enter_user_profile_cnt`、`enter_song_detail_cnt`、`enter_tag_detail_cnt`、`enter_product_detail_cnt` | 指标 | 搜索 session 内进入个人主页、音乐、话题、商品详情页的次数。 | 按 `search_id + date` 关联 session summary 后求和。 |

## 三、涉及的数据链路

```mermaid
flowchart LR
    A["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0(SLA未知)"] --> B["（新）统一搜索 query 日聚合表(T+1)"] --> C["（新）Search Query Global Dataset(T+1)"]
```

| Step | 链路动作 | 载体 / 资产 |
|---|---|---|
| Step 1 | 复用现有全球 query 日表的 query、国家、类目和已有搜索指标；对 session/doc 来源先按搜索会话预聚合，再补齐看后搜、搜索入口、播放和跳转指标，避免 doc 粒度直接 join 放大。 | 表：`ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` |
| Step 2 | 新建统一日聚合表，关联品牌映射并按确认后的最终粒度产出字段；默认不改现有全球 query 表。 | 表：统一搜索 query 日聚合表（待命名） |
| Step 3 | 新建 EUI 专用数据集暴露统一口径，完成旧数据集对账和消费者迁移后再进入下线流程。 | 数据集：`Search Query Global Dataset`（待定名） |

## 四、数据来源

| 名称 | 类型 | 数据来源 | 来源说明 |
|---|---|---|---|
| query / 国家 / 类目 / `search_cnt` | 维度 / 指标 | `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | 现有全球日表已按 query、入口、主动搜索、国家、app 聚合，并过滤低于隐私阈值的行。 |
| 搜索 UV / 入口 / 播放指标 | 指标 | `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 及 session summary | 必须先按 `search_id` 归并，再汇总到目标粒度，不能把 doc 明细直接 join 到 query 聚合表。 |
| `after_feed_search_cnt` | 指标 | `dw_ies_search.dwm_impr_mt_search_session_1d.is_search_after_feed` | PRD 明确要求补充看后搜字段；最终是否改用 merge session 口径待确认。 |
| 品牌维度 | 维度 | `ad_search.dwd_search_query_brand_di` / 现有 `ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0` | 现有 TTSA Daily Query 数据集已使用品牌映射表；需确认本需求复用哪一层。 |

## 五、风险与确认项

> **待确认 1：新建独立表和数据集，还是直接扩展现有 TTSA Daily Query 链路？**  
> 当前判断：PRD 明确写“新建并替代旧 USDS”，但现有 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` 和 `TTSA Daily Query Dataset` 已覆盖高度相似的全球 query、类目、品牌能力。  
> 建议口径：新建下游统一聚合表和 EUI 专用数据集，复用现有全球 query 日表，不直接改现有 TTSA 数据集。需要你确认该路线，以及目标库/正式表名和数据集名由谁确定。

> **待确认 2：最终数据粒度和字段命名以哪一版为准？**  
> 当前判断：PRD 同时出现 `date × country_code × search_keyword × label_level2~5`、`country_code + query_category + query + full_category`，而现有主表还包含 `search_tab + is_active_search + app_code`；维度表中没有 `label_level5`。  
> 建议口径：输出粒度采用 `date + country_code + query + label_level1~4`，入口类字段做指标、不进入主键；请确认是否还要保留 `search_tab`、`is_active_search`、`app_code`，以及 `query/search_keyword`、`label_level5` 的最终定义。

> **待确认 3：隐私阈值到底是整行过滤还是单指标置空？**  
> 当前判断：PRD 总则要求 `search_uv > 1000` 才产出整行，但多项指标又写成“指标值 >1000 才展示，否则 NULL”，两种规则会产生不同数据集。  
> 建议口径：统一采用分组级 `search_uv > 1000` 整行过滤，避免同一行部分指标可见、部分为空；请确认是否接受。

> **待确认 4：播放去重指标的正式 Hive 字段名是什么？**  
> 当前判断：PRD 中 “Distinct video played count” 的 Hive 字段误写成 `total_duration`，与播放时长字段冲突。  
> 建议口径：使用 `distinct_video_played_cnt`；请确认正式名称。

> **待确认 5：是否仍要求从 2024-01-01 开始回溯？**  
> 当前判断：PRD 要求回溯至 2024-01-01，但本地证据显示现有全球 query 日表最早分区约为 2025-08-19，无法据此证明 2024 年数据可恢复。  
> 需要你回答：2024-01-01 是否为硬要求；若是，需要 DE/上游 owner 确认各 region 原始 session/doc 数据保留期和可回溯范围。

> **待确认 6：四个旧数据集的迁移/下线范围及 PRD 权威性如何确定？**  
> 当前判断：我推断四个旧数据集为 EU Categorised Search、Kering Search、Puig Search、Daily Keyword Search Dataset；PRD 引用的字段分析表、Hive 对照表、原始 Data Request 和现状链路文档当前无查看权限。  
> 需要你回答：是否就是这四个资产；并选择“以当前 PRD 为权威继续”或为上述引用文档补访问权限。

## 六、执行前置条件

只有在你回答上述 P0，并明确确认更新后的整份 checklist 后，才进入 G2 Tech Design。

- 必须确认：开发路线、最终粒度/命名、隐私规则、播放去重字段名、回溯范围、旧资产迁移范围与权威证据。
- 不允许默认决定：不直接修改现有 TTSA 数据集，不创建线上表/数据集，不下线旧资产，不写线上 Tech Design。
- 下一步动作：吸收你的回答更新同一份 checklist，再请你明确批准 G1；批准后才准备 G2 的线上文档目标和写入授权。
