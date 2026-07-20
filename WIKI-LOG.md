# Change Log

## 2026-07-14

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md` | [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](</Users/bytedance/Desktop/data-llm-wiki/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md>) |
| `adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md` | [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](</Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md>) |
| `adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md` | [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](</Users/bytedance/Desktop/data-llm-wiki/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md>) |
| `dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql` | [dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql](</Users/bytedance/Desktop/data-llm-wiki/raw/code/dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql>) |
| `dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql` | [dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql](</Users/bytedance/Desktop/data-llm-wiki/raw/code/dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql>) |
| `dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql` | [dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql](</Users/bytedance/Desktop/data-llm-wiki/raw/code/dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `adgap-pv-mingap-intent-filters.md` | [adgap-pv-mingap-intent-filters.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/topics/adgap-pv-mingap-intent-filters.md>) | 新建入口页，明确 source table / dim / dwa / dataset 的当前发布状态与最短开发路径。 |
| `dwm-log-cons-query-intents-di.md` | [dwm-log-cons-query-intents-di.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwm-log-cons-query-intents-di.md>) | 新建 source intent table 页面，标明两个 bool intent 维度的当前 source of truth。 |
| `dim-search-session-info-di-utc0.md` | [dim-search-session-info-di-utc0.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dim-search-session-info-di-utc0.md>) | 新建 session 维表页面，明确 published schema 有 local-service intent，但没有 bool ecom intent。 |
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 新建 consumer table 页面，明确 published schema 与 current draft SQL 的断点，以及 `pv_min_gap` 仍未验证。 |
| `ttsa-adgap-start-position-1292403.md` | [ttsa-adgap-start-position-1292403.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/ttsa-adgap-start-position-1292403.md>) | 新建 Aeolus dataset 页面，记录当前已暴露字段、required row filter 和仍缺失的需求字段。 |
| `pv-mingap-distribution.md` | [pv-mingap-distribution.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/pv-mingap-distribution.md>) | 新建指标页，把 `PV MinGap Distribution` 明确标成 PRD-only / 未验证 SQL 落地。 |
| `search-adgap-intent-lineage.md` | [search-adgap-intent-lineage.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/search-adgap-intent-lineage.md>) | 新建主干链路线页，说明 source intent -> dim -> dwa -> dataset 的实现现状与缺口。 |

### 本次修改的原因

`这次需求跨越 source intent、session dim、adgap aggregate 和 Aeolus dataset 四层。平台证据显示 published schema、draft SQL、PRD 之间不一致，如果不先把差异显式沉淀进 wiki，开发时最容易直接在错误层补字段，或者把 PRD 误当成现网事实。`

### 本次修改的冲突点和解决方式

`主要冲突点是“当前 Oceanus draft 已经出现两个 bool intent 字段，但 published DDL 和 Aeolus dataset 仍未同步”，以及“PRD 要求 pv min-gap，但平台侧没找到对应 field / token”。解决方式是：table / dataset / metric 页面统一降级表述，分别标明 published、draft、PRD-only 三种状态，不把任何未发布字段包装成 canonical 已上线结论。`

## 2026-07-15

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-ads-traffic-metrics-platform-check-2026-07-15.md` | [search-ads-traffic-metrics-platform-check-2026-07-15.md](</Users/bytedance/Desktop/data-llm-wiki/raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md>) |
| `search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql` | [search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql](</Users/bytedance/Desktop/data-llm-wiki/raw/code/search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql>) |
| `pseudo-soft-overlap-check-2026-07-15.sql` | [pseudo-soft-overlap-check-2026-07-15.sql](</Users/bytedance/Desktop/data-llm-wiki/raw/code/pseudo-soft-overlap-check-2026-07-15.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `search-ads-traffic-metrics-1276137.md` | [search-ads-traffic-metrics-1276137.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/datasets/search-ads-traffic-metrics-1276137.md>) | 新建 Aeolus dataset 页面，记录 hybrid backing nodes、join keys、required row filter，以及 `Inner Top4 Adload(User side)` 的归属。 |
| `dwa-search-traffic-metrics-di-utc0.md` | [dwa-search-traffic-metrics-di-utc0.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md>) | 新建主 traffic aggregate table 页面，明确 user-side Top4/4+ 字段、pseudo / soft / roi2 聚合字段，以及直接上游 detail table。 |
| `dwd-search-traffic-user-metrics-detail-di-utc0.md` | [dwd-search-traffic-user-metrics-detail-di-utc0.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md>) | 新建可访问上游 detail / intermediate table 页面，沉淀 pseudo-only / soft-only overlap 证据和下游去向。 |
| `dwd-overseas-search-stats-hourly.md` | [dwd-overseas-search-stats-hourly.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md>) | 新建 raw field definition table 页面，固定 `roi2_ad_type` 与 `is_soft_ad` 的 source table、枚举和口径差异。 |
| `inner-top4-adload-user-side.md` | [inner-top4-adload-user-side.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/metrics/inner-top4-adload-user-side.md>) | 新建指标页，明确公式、source table，以及为什么它不能直接拿来对比 overall inner adload。 |

### 本次修改的原因

`这次问题不是单纯查一个 dataset 名字，而是要同时回答 consumer dataset、主 backing table、上游 detail table、raw field definition 以及“pseudo ads 和 soft ads 是否同义”五个层级的问题。如果只写 dataset 页，会把字段口径问题继续留在口头判断里；必须把 source table 和 overlap 证据一起沉淀下来。`

### 本次修改的冲突点和解决方式

`主要冲突点是：consumer dataset 在 sg，但本次 sg Hive catalog 对部分 backing table 返回 404，而 raw hourly table 的 QE 又有列权限限制。解决方式是：dataset 元数据和 producer SQL继续用 sg，table schema / DDL 证据改用可访问的 va catalog mirror，numeric overlap proof 下沉到可访问的 dwd_search_traffic_user_metrics_detail_di_utc0 分区查询，不把权限缺口包装成“表不存在”或“字段无证据”。`

## 2026-07-15

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-ads-traffic-metrics-platform-check-2026-07-15.md` | [search-ads-traffic-metrics-platform-check-2026-07-15.md](</Users/bytedance/Desktop/data-llm-wiki/raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md>) |
| `search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql` | [search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql](</Users/bytedance/Desktop/data-llm-wiki/raw/code/search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql>) |
| `pseudo-soft-overlap-check-2026-07-15.sql` | [pseudo-soft-overlap-check-2026-07-15.sql](</Users/bytedance/Desktop/data-llm-wiki/raw/code/pseudo-soft-overlap-check-2026-07-15.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-metrics-di-utc0.md` | [dwa-search-traffic-metrics-di-utc0.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md>) | 按 `table-template.md` 补齐 frontmatter 的 `dorado_task_id / dorado_project_id / dorado_task_url`，并把开发入口从 SG local task 改成 Oceanus Global node `ch9djKZ1`。 |
| `dwd-search-traffic-user-metrics-detail-di-utc0.md` | [dwd-search-traffic-user-metrics-detail-di-utc0.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md>) | 补齐 Oceanus Global 开发任务信息、regional local task ids，以及模板要求的“开发任务定位规则 / 开发入口”结构。 |
| `dwd-overseas-search-stats-hourly.md` | [dwd-overseas-search-stats-hourly.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwd-overseas-search-stats-hourly.md>) | 补齐 raw source table 的 Oceanus Global node `fFzxGbNJ`，并显式澄清它与 `_view` 节点 `isT6SECz` 的区别，避免把错误开发入口写成 canonical。 |

### 本次修改的原因

`上一轮新建 table 页时，语义和 lineage 已经补上了，但 frontmatter 和正文里的开发入口仍然停留在 local task / catalog 视角，没有按 table 模板把 Oceanus Global node、project id、regional local task ids 和定位规则一起写全。这样会让后续排查的人看得到口径，却找不到正确的开发任务入口。`

### 本次修改的冲突点和解决方式

`主要冲突点有两个：第一，Oceanus Global node uid 和 regional local task id 容易被混写，导致 frontmatter 的 dorado_task_id 失真；第二，dwd_overseas_search_stats_hourly 同时搜到了 base table 和 _view 两个节点。解决方式是：统一把 frontmatter 的 dorado_task_id 改成 global node uid，把 regional local task ids 下沉到正文的“开发入口”里；同时用 node get 结果确认 fFzxGbNJ 才是 exact-name 命中的 raw table 本体，isT6SECz 只作为排除信息写进证据说明。`

## 2026-07-15

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql` | [dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql](</Users/bytedance/Desktop/data-llm-wiki/raw/code/dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql>) |
| `dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md` | [dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md](</Users/bytedance/Desktop/data-llm-wiki/raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 刷新这张 DWA 表的开发入口、SQL direct-read upstream、SG local online upstream、direct downstream 和关键 caveats，并纠正旧版把 `dwm_log_cons_query_intents_di` 写成 current direct SQL read 的过实表述。 |
| `search-adgap-intent-lineage.md` | [search-adgap-intent-lineage.md](</Users/bytedance/Desktop/data-llm-wiki/wiki/search/pipelines/search-adgap-intent-lineage.md>) | 重写主干血缘页，把当前链路拆成 SQL 直读层、调度依赖层和 downstream 消费 / 副本同步层，避免把 draft-unified dependency 写成 SG online fact。 |

### 本次修改的原因

用户这次要看的不是 PRD 口径，而是 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 这张表当前真实的上游表、调度依赖和下游去向。旧版 wiki 更偏需求差异说明，对“current SQL 直接读哪些表”和“current SG online 直接依赖哪些任务”区分不够，容易在开发和排查时把不同层级的血缘混成一层。

### 本次修改的冲突点和解决方式

主要冲突点有两个：第一，Oceanus unified payload 里的 SG-shaped config 带了 `dwm_log_cons_query_intents_di`，但当前 `dorado task get 304619927 -r sg` 的在线 direct dependency 只有两个 upstream；第二，SG Hive catalog 对目标表直查返回 `34013`。解决方式是：把 lineage 明确拆成 SQL 直读层、SG local online 调度层和 draft-unified signal 三层；同时放弃把 SG Hive catalog 当主证据，改用 Oceanus node code、Dorado task get、Dorado downstream graph 和 task outputs 作为本次 ingest 的一手锚点。
