---
artifact_status: READY
development_type: "存量"
business_direction: "search"
pending_confirmations: 0
---

# EUI Search 与 Daily Keyword Search 数据集合并重建-独立重跑 G1 需求确认 Checklist

基于 PRD、search wiki、Hive/Aeolus 平台只读证据做的预评估。用户已确认 G1 方案边界；尚未执行字段写入、发布、回溯或线上文档更新。

## 一、目标开发资产

| 目标开发资产 | 资产类型 | 新增 / 存量 | 本次处理 |
|---|---|---|---|
| `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | 表 | 存量 | 作为主承接表补齐 EUI 需要的 query daily 搜索指标，沿现有 `p_date + zone` 分区和 `query/search_tab/is_active_search/country_code/app_code` 粒度扩展。 |
| `TTSA Daily Query Dataset(Global,UTC0)` / `Search Ads&Organic Query` | 数据集 | 存量 | 在现有 Aeolus dataset 上暴露 EUI 需要的维度/指标，优先复用已有 `query/country_code/search_tab/is_active_search/label_level1-5/brand_name/parent_brand_name/is_brand`。 |
| `ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0` | 维表 | 存量 | 优先沿现有 dataset 模型使用品牌维表；不直接用品牌表替换主事实，避免低 PV query 被品牌表覆盖范围截断。 |
| `dw_ies_search.dwm_impr_mt_search_session_1d` | 上游来源表 | 存量 | 仅作为 session 侧指标补充来源，先在 session/search_id 或 query 粒度预聚合，再进入主承接表。 |
| `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` | 上游来源表 | 存量 | 仅作为 doc/跳转/播放类指标来源，必须先按 `search_id` 或目标 query 粒度聚合，不能明细 join 主表。 |

## 二、指标 / 维度与口径

| 名称 | 类型 | 口径 | 公式 |
|---|---|---|---|
| `country_code` | 维度 | 国家/地区二字码，PRD 的核心分组维度之一。 | 不涉及 |
| `query` | 维度 | 用户搜索输入或纠错后的搜索词，作为 EUI / Daily Keyword 核心分析对象。 | 不涉及 |
| `label_level1-5` / `label_level1_industry` | 维度 | 搜索词类目层级，现有 query daily 表和 dataset 已有 `label_level1-5`，`label_level1_industry` 可由 `label_level1` 末段派生。 | `TRIM(SUBSTRING_INDEX(label_level1, '#', -1))` |
| `brand_name` / `parent_brand_name` / `is_brand` | 维度 | query + country 品牌识别属性；已有 query daily 表和 dataset 暴露，需确认低 PV query 未命中品牌表时默认空值/非品牌。 | 不涉及 |
| `search_uv` | 指标 | 分组内去重搜索设备数；本轮按用户确认用于敏感指标遮蔽，不在底表做全行过滤。 | 以现有链路可用去重字段为准，优先参考 `COUNT(DISTINCT device_id)` |
| `search_cnt` | 指标 | 分组内搜索次数/PV；现有表字段名为 `search_pv`，PRD 别名为 `search_cnt`。 | `SUM(search_pv)` 或复用 `search_pv` |
| `active_search_cnt` / 入口类 PV | 指标 | 手动搜索、猜你想搜、框词、评论吸顶词、评论实体词、Feedbar、RS、CS、Sug、Sug+normal、可变现搜索等入口拆分 PV。 | `SUM(IF(new_source in (...), 1, 0))` 后按 PRD 阈值遮蔽 |
| `after_feed_search_cnt` | 指标 | 看后搜搜索次数。 | `SUM(is_search_after_feed)` |
| `total_play_cnt` / `total_duration` / `distinct_video_played_cnt` | 指标 | 搜索结果关联内容的播放次数、播放时长、被播放去重视频量。 | `SUM(video_play_cnt)`、`SUM(play_time_total)`、`COUNT(DISTINCT CASE WHEN video_play_cnt > 0 THEN doc_id END)` |
| `search_content_search_cnt` | 指标 | 搜内容搜索 PV。 | `COUNT(CASE WHEN is_search_person = 0 THEN 1 END)` |
| `enter_personal/music/tag/product_detail_cnt` | 指标 | 搜索 session 内进入个人主页、音乐、话题、商品详情页次数。 | `SUM(enter_*_detail_cnt)` |

## 三、涉及的数据链路

```mermaid
flowchart LR
    A["dw_ies_search.dwm_impr_mt_search_session_1d(SLA未知)"] --> B["ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0(SLA未知)"] --> C["TTSA Daily Query Dataset(Global,UTC0)(T-2)"]
```

| Step | 链路动作 | 载体 / 资产 |
|---|---|---|
| Step 1 | 在 session/doc 来源层按 `date/query/channel/is_active_search/country/app_id` 预聚合补齐 `search_uv`、入口 PV、看后搜、播放、跳转类指标，避免 doc/session 明细直接放大主表粒度。 | 表：`dw_ies_search.dwm_impr_mt_search_session_1d` / `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` |
| Step 2 | 在现有 query daily 主表上新增或重算 EUI 需要的指标列，保留 `p_date + zone` 分区和现有 query daily 粒度；已有类目/品牌维度优先复用。 | 表：`ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` |
| Step 3 | 在现有 TTSA Daily Query Dataset 中暴露/命名 EUI 需要的维度与指标，必要时通过分析主题或字段别名给 EUI 使用。 | 数据集：`TTSA Daily Query Dataset(Global,UTC0)` |

## 四、数据来源

| 名称 | 类型 | 数据来源 | 来源说明 |
|---|---|---|---|
| `country_code` / `query` / `label_level1-5` | 维度 | `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` | 现有 query daily 表与 TTSA Daily Query Dataset 已暴露，PRD 作为 EUI 粒度基础。 |
| `label_level1_industry` | 维度 | `label_level1` 派生 | PRD 写明从 `label_level1` 最后一个 `#` 分段取英文行业名。 |
| `brand_name` / `parent_brand_name` / `is_brand` | 维度 | `ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0` / `ad_search.dwd_search_query_brand_di` | Dataset 已有 brand mapping DIM；源品牌表 DDL 存在 `query/country/is_brand/brand_name/parent_brand_name`。 |
| `search_cnt` | 指标 | `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0.search_pv` | 现有主表已有 `search_pv`，建议 dataset 层以 EUI 别名暴露为搜索次数。 |
| `search_uv`、入口类 PV、看后搜、可变现、搜内容 | 指标 | `dw_ies_search.dwm_impr_mt_search_session_1d` | session 表 DDL 含 `device_id/new_source/is_search_after_feed/is_realizable_search/is_search_person` 等字段。 |
| 播放、去重视频、进入详情页指标 | 指标 | `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` | doc 表 DDL 含 `doc_id/video_play_cnt/play_time_total/enter_*_detail_cnt` 等字段，需先聚合再 join。 |

## 五、用户确认结论与残余风险

> **已确认 1：按存量资产迭代，不新建 Hive 表或 Dataset。**  
> 用户确认接受把 PRD 的“新增 Hive 表 + Dataset”调整为“存量 query daily 表 + 存量 TTSA Daily Query Dataset 迭代”。  
> G2 落地口径：本轮只在现有 query daily 表补齐或重算 EUI 所需指标，并在现有 dataset 暴露/命名 EUI 指标。

> **已确认 2：`search_uv > 1000` 用于敏感指标遮蔽。**  
> 用户确认阈值对应敏感指标遮蔽用途。  
> G2 落地口径：敏感指标按 PRD 要求在指标层做 `>1000` 阈值遮蔽；不再默认把 `search_uv > 1000` 作为整行产出过滤，除非后续 owner 明确要求。

> **已确认 3：`search_cnt` 复用现有 `search_pv`，`search_uv` 做去重。**  
> 用户确认 `search_cnt` 复用现有 `search_pv`，`search_uv` 做去重，具体去重字段以现有链路可用字段为准。  
> G2 落地口径：`search_cnt = search_pv`；`search_uv` 优先按 session 链路可用的设备标识去重，若 G2/G4 发现 `device_id` 与现有生产 UV 字段存在合规或口径差异，则以 owner 确认的生产字段为准，并记录 `detection_uv/search_uv` 差异验证。

> **已确认 4：本需求先不回溯。**  
> 用户确认本轮不做 2024-01-01 起历史回溯。  
> G2 落地口径：仅设计增量开发与发布后验证；G5 回溯审计不作为本轮必跑节点，除非后续重新提出补数/回溯/跨区实例覆盖要求。

> **残余风险 1：PRD 原文和用户确认存在资产建设方式差异。**  
> PRD 标题和部分内容偏向新建资产；当前方案按用户确认改为存量迭代。G2 必须在 Tech Design 中明确这是需求范围调整，避免评审时被误认为漏建资产。

> **残余风险 2：session/doc 来源与 query daily 粒度对齐仍需 G2/G4 验证。**  
> `dwm_impr_mt_search_session_1d` 和 `dwm_flow_mt_merge_search_core_doc_sum_1d` 必须先聚合到目标粒度再进入主表；否则会造成搜索 PV、播放、详情页入口类指标放大。

> **残余风险 3：跨机房增量链路仍需 owner 确认发布路径。**  
> 本轮先不回溯，但仍需确认 row/eu/us 增量发布路径、schema 同步方式和 dataset 字段发布顺序。

## 六、执行前置条件

G1 已按用户确认闭合；下一步是 G2 线上 Tech Design 输入门禁。

- 已确认：上述 4 个 G1 方案级问题。
- 仍不允许默认决定：线上 Tech Design 写入位置、写入授权、正式作者、reviewer/owner。
- 下一步动作：补齐线上 Tech Design 文档链接/创建位置、写入授权、正式作者、reviewer/owner，然后进入 G2 写入。
