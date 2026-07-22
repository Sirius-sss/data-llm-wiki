# Change Log

## 2026-07-22-1117

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-adgap-di-utc0-sync-platform-check-2026-07-21.md` | [dwa-search-traffic-adgap-di-utc0-sync-platform-check-2026-07-21.md](</raw/references/dwa-search-traffic-adgap-di-utc0-sync-platform-check-2026-07-21.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 修正 US / EU DES-HDFS outbound 传输任务的主开发入口：最终页只保留 Oceanus Global 任务链接，链接文字直接使用 `des_hdfs_us_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0` / `des_hdfs_eu_outbound_ad_dwa_dwa_search_traffic_adgap_di_utc0`。 |

### 本次修改的原因

用户指出 `US_TTP -> SG` 传输表应该使用 Oceanus Global 开发链接 `N4Bv1f9mj`，而不是 local 机房的 Dorado Transfer Task Link。平台复核显示 `N4Bv1f9mj` 映射到 SG local task `304571270`，`Nx4LmB2aP` 映射到 SG local task `304570265`；因此需要把表页主链接改回 Global first，并同步更新模板规则。

### 本次修改的冲突点和解决方式

冲突点是旧取证记录里只沉淀了 task code 注释中的 local Dorado Transfer Task Link，容易让页面把 local 机房任务当成 canonical 开发入口。解决方式是：新增 Oceanus Global node 复核记录，最终 wiki 页的传输任务链接只写 Global URL，local task id / local transfer task link 留在 raw 证据页；模板也补充“表相关开发链接一律 Global first”和“缺失表页先建同目录 stub”的规则。

## 2026-07-14

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md` | [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](</raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md>) |
| `adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md` | [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](</raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md>) |
| `adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md` | [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](</raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md>) |
| `dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql` | [dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql](</raw/code/dwm-log-cons-query-intents-di-intent-fields-NeGn6Qw89.sql>) |
| `dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql` | [dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql](</raw/code/dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql>) |
| `dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql` | [dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql](</raw/code/dwa-search-traffic-adgap-di-utc0-intent-draft-zkWTwT3r.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `adgap-pv-mingap-intent-filters.md` | [adgap-pv-mingap-intent-filters.md](</wiki/search/topics/adgap-pv-mingap-intent-filters.md>) | 新建入口页，明确 source table / dim / dwa / dataset 的当前发布状态与最短开发路径。 |
| `dwm-log-cons-query-intents-di.md` | [dwm-log-cons-query-intents-di.md](</wiki/search/tables/dwm-log-cons-query-intents-di.md>) | 新建 source intent table 页面，标明两个 bool intent 维度的当前 source of truth。 |
| `dim-search-session-info-di-utc0.md` | [dim-search-session-info-di-utc0.md](</wiki/search/tables/dim-search-session-info-di-utc0.md>) | 新建 session 维表页面，明确 published schema 有 local-service intent，但没有 bool ecom intent。 |
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 新建 consumer table 页面，明确 published schema 与 current draft SQL 的断点，以及 `pv_min_gap` 仍未验证。 |
| `ttsa-adgap-start-position-1292403.md` | [ttsa-adgap-start-position-1292403.md](</wiki/search/datasets/ttsa-adgap-start-position-1292403.md>) | 新建 Aeolus dataset 页面，记录当前已暴露字段、required row filter 和仍缺失的需求字段。 |
| `pv-mingap-distribution.md` | [pv-mingap-distribution.md](</wiki/search/metrics/pv-mingap-distribution.md>) | 新建指标页，把 `PV MinGap Distribution` 明确标成 PRD-only / 未验证 SQL 落地。 |
| `search-adgap-intent-lineage.md` | [search-adgap-intent-lineage.md](</wiki/search/pipelines/search-adgap-intent-lineage.md>) | 新建主干链路线页，说明 source intent -> dim -> dwa -> dataset 的实现现状与缺口。 |

### 本次修改的原因

`这次需求跨越 source intent、session dim、adgap aggregate 和 Aeolus dataset 四层。平台证据显示 published schema、draft SQL、PRD 之间不一致，如果不先把差异显式沉淀进 wiki，开发时最容易直接在错误层补字段，或者把 PRD 误当成现网事实。`

### 本次修改的冲突点和解决方式

`主要冲突点是“当前 Oceanus draft 已经出现两个 bool intent 字段，但 published DDL 和 Aeolus dataset 仍未同步”，以及“PRD 要求 pv min-gap，但平台侧没找到对应 field / token”。解决方式是：table / dataset / metric 页面统一降级表述，分别标明 published、draft、PRD-only 三种状态，不把任何未发布字段包装成 canonical 已上线结论。`

## 2026-07-15

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-ads-traffic-metrics-platform-check-2026-07-15.md` | [search-ads-traffic-metrics-platform-check-2026-07-15.md](</raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md>) |
| `search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql` | [search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql](</raw/code/search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql>) |
| `pseudo-soft-overlap-check-2026-07-15.sql` | [pseudo-soft-overlap-check-2026-07-15.sql](</raw/code/pseudo-soft-overlap-check-2026-07-15.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `search-ads-traffic-metrics-1276137.md` | [search-ads-traffic-metrics-1276137.md](</wiki/search/datasets/search-ads-traffic-metrics-1276137.md>) | 新建 Aeolus dataset 页面，记录 hybrid backing nodes、join keys、required row filter，以及 `Inner Top4 Adload(User side)` 的归属。 |
| `dwa-search-traffic-metrics-di-utc0.md` | [dwa-search-traffic-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md>) | 新建主 traffic aggregate table 页面，明确 user-side Top4/4+ 字段、pseudo / soft / roi2 聚合字段，以及直接上游 detail table。 |
| `dwd-search-traffic-user-metrics-detail-di-utc0.md` | [dwd-search-traffic-user-metrics-detail-di-utc0.md](</wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md>) | 新建可访问上游 detail / intermediate table 页面，沉淀 pseudo-only / soft-only overlap 证据和下游去向。 |
| `dwd-overseas-search-stats-hourly.md` | [dwd-overseas-search-stats-hourly.md](</wiki/search/tables/dwd-overseas-search-stats-hourly.md>) | 新建 raw field definition table 页面，固定 `roi2_ad_type` 与 `is_soft_ad` 的 source table、枚举和口径差异。 |
| `inner-top4-adload-user-side.md` | [inner-top4-adload-user-side.md](</wiki/search/metrics/inner-top4-adload-user-side.md>) | 新建指标页，明确公式、source table，以及为什么它不能直接拿来对比 overall inner adload。 |

### 本次修改的原因

`这次问题不是单纯查一个 dataset 名字，而是要同时回答 consumer dataset、主 backing table、上游 detail table、raw field definition 以及“pseudo ads 和 soft ads 是否同义”五个层级的问题。如果只写 dataset 页，会把字段口径问题继续留在口头判断里；必须把 source table 和 overlap 证据一起沉淀下来。`

### 本次修改的冲突点和解决方式

`主要冲突点是：consumer dataset 在 sg，但本次 sg Hive catalog 对部分 backing table 返回 404，而 raw hourly table 的 QE 又有列权限限制。解决方式是：dataset 元数据和 producer SQL继续用 sg，table schema / DDL 证据改用可访问的 va catalog mirror，numeric overlap proof 下沉到可访问的 dwd_search_traffic_user_metrics_detail_di_utc0 分区查询，不把权限缺口包装成“表不存在”或“字段无证据”。`

## 2026-07-15

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-ads-traffic-metrics-platform-check-2026-07-15.md` | [search-ads-traffic-metrics-platform-check-2026-07-15.md](</raw/references/search-ads-traffic-metrics-platform-check-2026-07-15.md>) |
| `search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql` | [search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql](</raw/code/search-ads-traffic-metrics-producer-304620016-excerpt-2026-07-15.sql>) |
| `pseudo-soft-overlap-check-2026-07-15.sql` | [pseudo-soft-overlap-check-2026-07-15.sql](</raw/code/pseudo-soft-overlap-check-2026-07-15.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-metrics-di-utc0.md` | [dwa-search-traffic-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md>) | 按 `table-template.md` 补齐 frontmatter 的 `dorado_task_id / dorado_project_id / dorado_task_url`，并把开发入口从 SG local task 改成 Oceanus Global node `ch9djKZ1`。 |
| `dwd-search-traffic-user-metrics-detail-di-utc0.md` | [dwd-search-traffic-user-metrics-detail-di-utc0.md](</wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md>) | 补齐 Oceanus Global 开发任务信息、regional local task ids，以及模板要求的“开发任务定位规则 / 开发入口”结构。 |
| `dwd-overseas-search-stats-hourly.md` | [dwd-overseas-search-stats-hourly.md](</wiki/search/tables/dwd-overseas-search-stats-hourly.md>) | 补齐 raw source table 的 Oceanus Global node `fFzxGbNJ`，并显式澄清它与 `_view` 节点 `isT6SECz` 的区别，避免把错误开发入口写成 canonical。 |

### 本次修改的原因

`上一轮新建 table 页时，语义和 lineage 已经补上了，但 frontmatter 和正文里的开发入口仍然停留在 local task / catalog 视角，没有按 table 模板把 Oceanus Global node、project id、regional local task ids 和定位规则一起写全。这样会让后续排查的人看得到口径，却找不到正确的开发任务入口。`

### 本次修改的冲突点和解决方式

`主要冲突点有两个：第一，Oceanus Global node uid 和 regional local task id 容易被混写，导致 frontmatter 的 dorado_task_id 失真；第二，dwd_overseas_search_stats_hourly 同时搜到了 base table 和 _view 两个节点。解决方式是：统一把 frontmatter 的 dorado_task_id 改成 global node uid，把 regional local task ids 下沉到正文的“开发入口”里；同时用 node get 结果确认 fFzxGbNJ 才是 exact-name 命中的 raw table 本体，isT6SECz 只作为排除信息写进证据说明。`

## 2026-07-15

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql` | [dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql](</raw/code/dwa-search-traffic-adgap-di-utc0-oceanus-upstream-excerpt-zkWTwT3r-sg-2026-07-15.sql>) |
| `dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md` | [dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md](</raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 刷新这张 DWA 表的开发入口、SQL direct-read upstream、SG local online upstream、direct downstream 和关键 caveats，并纠正旧版把 `dwm_log_cons_query_intents_di` 写成 current direct SQL read 的过实表述。 |
| `search-adgap-intent-lineage.md` | [search-adgap-intent-lineage.md](</wiki/search/pipelines/search-adgap-intent-lineage.md>) | 重写主干血缘页，把当前链路拆成 SQL 直读层、调度依赖层和 downstream 消费 / 副本同步层，避免把 draft-unified dependency 写成 SG online fact。 |

### 本次修改的原因

用户这次要看的不是 PRD 口径，而是 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 这张表当前真实的上游表、调度依赖和下游去向。旧版 wiki 更偏需求差异说明，对“current SQL 直接读哪些表”和“current SG online 直接依赖哪些任务”区分不够，容易在开发和排查时把不同层级的血缘混成一层。

### 本次修改的冲突点和解决方式

主要冲突点有两个：第一，Oceanus unified payload 里的 SG-shaped config 带了 `dwm_log_cons_query_intents_di`，但当前 `dorado task get 304619927 -r sg` 的在线 direct dependency 只有两个 upstream；第二，SG Hive catalog 对目标表直查返回 `34013`。解决方式是：把 lineage 明确拆成 SQL 直读层、SG local online 调度层和 draft-unified signal 三层；同时放弃把 SG Hive catalog 当主证据，改用 Oceanus node code、Dorado task get、Dorado downstream graph 和 task outputs 作为本次 ingest 的一手锚点。

## 2026-07-21

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md` | [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](</raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md>) |
| `dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md` | [dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md](</raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md>) |
| `adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md` | [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](</raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md>) |
| `adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md` | [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](</raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dim-search-session-info-di-utc0.md` | [dim-search-session-info-di-utc0.md](</wiki/search/tables/dim-search-session-info-di-utc0.md>) | 按新版 `table-template.md` 重写 session DIM 表页，补齐编译前检查、沉淀内容、工具命令、CLI 坑位、开发入口、字段发布状态、lineage 分层、SQL 验证骨架和证据缺口；保留旧页中的 owner、Oceanus node、regional local task ids、intent 字段 caveat 和下游 adgap 关系。 |

### 本次修改的原因

用户明确要求对 `dim-search-session-info-di-utc0` 使用新的表模板进行 ingest；旧页虽然已有关键结论，但结构仍停留在旧模板，缺少可复用的取证命令、开发任务定位规则、分区 / join / lineage 层级说明和待验证清单。该表属于 search 业务的物理 DIM 表，且当前问题围绕表 schema、字段发布状态和上下游链路，因此只更新 `wiki/search/tables/` 下这一张表页。

### 本次修改的冲突点和解决方式

主要冲突点是 PRD / tech design 把 `is_ecom_intent` 写成要从 `ad_dim.dim_search_session_info_di_utc0` 消费的目标维度，但平台检查显示本表 published schema 没有 `is_ecom_intent`，当前 Oceanus draft SQL 也没有把它 materialize 到本表；同时旧页引用过的 `raw/code/dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql` 当前工作区未找到。解决方式是：把 `is_ecom_intent` 明确降级为 PRD / 设计意图而非本表已发布事实，保留 `ecom_intent_cate` 和 local-service intent 字段的已发布结论，并在 Evidence / 证据缺口中标出缺失 SQL excerpt 需要补回。

## 2026-07-21

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-adgap-di-utc0-sync-platform-check-2026-07-21.md` | [dwa-search-traffic-adgap-di-utc0-sync-platform-check-2026-07-21.md](</raw/references/dwa-search-traffic-adgap-di-utc0-sync-platform-check-2026-07-21.md>) |
| `dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md` | [dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md](</raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md>) |
| `adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md` | [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](</raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md>) |
| `adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md` | [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](</raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md>) |
| `adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md` | [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](</raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 按新版 `table-template.md` 重写 search adgap DWA 表页，保留旧页的 adgap / start_position 粒度、Global node、regional local task ids、SQL direct-read / scheduler upstream 分层和 published-vs-draft caveat，并补齐 SG / VA / US-TTP / EU-TTP2 机房信息、SG -> VA replica sync、US/EU DES-HDFS outbound、DECC Link / Transfer Job ID / Channel ID、Dorado Transfer Task Link。 |

### 本次修改的原因

用户明确要求按新的 table template 重新 ingest `ad_dwa.dwa_search_traffic_adgap_di_utc0`。这张表是 search 业务下 adgap / start_position 看板的 DWA consumer base table，属于物理 Hive 表，所以落在 `wiki/search/tables/`；旧页已有血缘和字段 caveat，但缺少新版模板要求的表机房信息、同步表 / 传输任务链接、DECC 工单与链接，容易在跨机房排查或改 DES 传输表时缺入口。

### 本次修改的冲突点和解决方式

主要冲突点有三类：第一，旧 `2026-07-15` downstream graph 曾直接返回 `305122983` replica sync，但本次 `downstream` 命令只返回 consumer task `304950615`；解决方式是改用 VA producer metadata、`305122983 task get` 和 replica code 共同确认 SG -> VA 同步，并把最新 `data-outputs` 为空写成 caveat。第二，`des_hdfs_*` task 的 `sourceRegionInfos.deccTransferJobId` 为空，但 task code 注释包含 DECC Transfer Job ID；解决方式是把 Job ID 标明为来自 task code 注释。第三，PRD / tech design 期望新增 intent 维度和 PV MinGap Distribution，但旧平台检查显示 published schema / dataset 暴露仍滞后；解决方式是继续把相关内容写作 partial / design 证据，不包装成已上线事实。
