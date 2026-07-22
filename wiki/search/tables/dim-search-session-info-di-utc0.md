---
business: search
type: table
title: "ad_dim.dim_search_session_info_di_utc0"
created: "2026-07-14"
updated: "2026-07-21"
description: "Search session-level DIM convenience table; one row is expected per search_id within p_date + zone, and the published schema has local-service intent fields but not bool ecom intent."
owner: "liuhaotian.leeyx"
region: "sg"
data_layer: "DIM"
dorado_task_id: "xe0CbL2C"
dorado_project_id: "1156"
dorado_task_url: "https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156"
status: "partial"
tags:
  - table
  - dimension
  - session
  - intent
---

# Table: `ad_dim.dim_search_session_info_di_utc0`

## 编译前检查

- 本页目标路径：`wiki/search/tables/dim-search-session-info-di-utc0.md`
- 当前业务方向：`search`
- 当前分类：`tables/`
- 为什么写这页：旧版页面只记录了 intent 字段断点和开发入口，没有按新 `table-template.md` 固定表粒度、任务定位、lineage 层级、CLI 取证方式和证据缺口；这次更新是为了让后续排查 `dim_search_session_info_di_utc0` 时能直接判断哪些字段已发布、哪些只是 PRD / draft 意图。
- 为什么落在这个业务和分类：`ad_dim.dim_search_session_info_di_utc0` 是 search session 画像维表，服务 search adgap / intent 链路；它是物理 Hive 表，所以落在 `wiki/search/tables/`。
- 最小必要 raw 证据集：`raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md`、`raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md`、`raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md`、`raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md`
- 本次 ingest 是否只触达一个业务：`yes`

## 沉淀内容

- 表描述：`ad_dim.dim_search_session_info_di_utc0` 是 search session 画像维表 / convenience dimension，用于向下游补充 session 粒度画像、ecom category 和部分 intent 字段；它不是 bool ecom intent 的 source of truth。
- 表粒度：预期是一行一个 `search_id` 在一个 `p_date + zone` 分区下的 session 画像；这是基于旧页沉淀和当前下游 join 用法的结论，仍需用生产 SQL / 分区唯一性查询补强。
- 主键 / 去重键：核心 join key 是 `search_id`；唯一性判断应至少放在 `p_date + zone + search_id` 口径下。
- 分区：`p_date`, `zone`；`2026-07-15` lineage 检查核到 SG local task 输出分区为 `p_date=${date}`, `zone=row`。
- 开发任务链接：Oceanus Global node `xe0CbL2C`，project `global_1156` / `1156`。
- 表机房信息：当前页面以 SG local task `304571239` 为可核锚点；同一个 Global node 还映射到 `US-TTP=102418830`、`EU-TTP2=100003842`。
- 上下游一级：旧页和平台检查沉淀的 SQL direct-read / draft join 上游包括 `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`、`dw_ies_search.dim_mt_tiktok_search_session_info_di`、`ecom.dwm_flw_search_query_category_info_di`、`dw_ies_search.dwm_log_cons_query_intents_di`；下游已核到 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的 SG local online scheduler 直接依赖 task `304571239`。
- 相近表差异：相比 `dw_ies_search.dwm_log_cons_query_intents_di`，本表是下游维表，不是 bool intent 源头；相比 `ad_dwa.dwa_search_traffic_adgap_di_utc0`，本表保留 session 粒度，不是 adgap bucket 聚合消费层。
- 同步任务 / 传输表：本次未核到本表自身的跨区 replica / DECC 同步任务；只核到它作为 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的 SG local direct scheduler upstream。

## 编译知识补充工具

优先按问题路由，不要混用工具结论。平台工具只用于补证据；拿到关键结果后先落入 `raw/references/` 或 `raw/code/`，再更新本页。

- 表 schema / DDL / 分区：优先用 `bytedance-hive` 或 `bytedance-coral` 查 `ad_dim.dim_search_session_info_di_utc0`，确认 published schema 是否仍然缺少 `is_ecom_intent`。

```bash
BYTEDCLI_NETWORK_PROFILE=prod bytedcli --json hive ddl ad_dim dim_search_session_info_di_utc0 --region va
BYTEDCLI_NETWORK_PROFILE=prod bytedcli --json hive search --query 'dim_search_session_info_di_utc0' --type HiveTable --region va
bytedcli --json coral hive table get --region sg --db-name ad_dim --table-name dim_search_session_info_di_utc0
bytedcli --json coral hive table partitions --region sg --db-name ad_dim --table-name dim_search_session_info_di_utc0 --limit 20
```

- 开发任务 / draft SQL / local task mapping：优先用 `bytedance-dorado` / `bytedcli` Oceanus 命令；`xe0CbL2C` 是 Global node uid，不是 SG local task id。

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id xe0CbL2C
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid xe0CbL2C
bytedcli --json dorado task get 304571239 --region sg
bytedcli --json dorado task code --task-id 304571239 --region sg
bytedcli --json dorado task data-outputs --task-id 304571239 --region sg
```

- 下游链路：从 consumer 表 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的 task graph 反向确认本表是否仍是 SG local online direct scheduler upstream。

```bash
bytedcli --json dorado task get 304619927 --region sg
bytedcli --json dorado task dependencies --task-id 304619927 --region sg
bytedcli --json dorado task downstream --task-id 304571239 --region sg
```

## CLI 连接坑位

- 默认使用全局 `bytedcli`；日常模板不要写 `npx -y @bytedance-dev/bytedcli@latest`。
- 结构化输出写 `bytedcli --json <domain> ...`；历史证据里出现过 `-j`，后续新取证建议统一改成 `--json`。
- Oceanus Global 链接要带 `BYTEDCLI_CLOUD_SITE=i18n-tt`；否则容易查到错误站点或 401 / 403。
- `xe0CbL2C` 是 Global node uid；`304571239` 才是 SG local Dorado task id。不要把这两个 id 混写到同一个字段里。
- 生产网 Hive / Coral 查询先带 `BYTEDCLI_NETWORK_PROFILE=prod`；如果 SG catalog 返回不存在，不要立刻下“表不存在”结论，可以补查 VA mirror 或 Oceanus / Dorado task output。
- Dorado 权限失败不要用 Hive 权限兜底；如果实例日志里是 `NoPrivilegeException`，后续走 Coral 权限申请流程。

## 这张表回答什么问题

当你要确认“search session 画像维表里目前到底有什么 intent 字段，能不能直接拿来给 adgap 需求做筛选，或者 `is_ecom_intent` 应该从哪里取”时，先看这页。

## 当前结论快照

- 结论状态：`partial`
- 当前最安全的用法：把本表当作 session 粒度画像 / convenience dimension，通过 `search_id` 给下游补 `ecom_intent_cate`、`is_local_service_intent`、`is_local_service_poi_strong_intent` 等已发布字段。
- 当前不能假定：不能假定本表已发布 bool `is_ecom_intent`；也不能假定它是 `is_ecom_intent` 的 source of truth。
- 最容易 silent wrong 的地方：把 `ecom_intent_cate` 当成 bool `is_ecom_intent`，或把 PRD 里计划新增的字段当成已上线字段。

## 表定位 / 元数据

- 表全名：`ad_dim.dim_search_session_info_di_utc0`
- 业务别名：`dim_search_session_info_di_utc0`, search session info DIM
- Owner / 团队：`liuhaotian.leeyx`
- Region / DC / Zone：当前可核锚点为 `sg`；SG local task 输出 `zone=row`；Global node 还映射到 US-TTP / EU-TTP2 local tasks。
- Data Layer：`DIM`
- 生命周期 / TTL：本次未核到。
- 刷新频率：`daily`，来自 SG local task `304571239`。
- 物理同步 / replica：本次未核到本表自身 replica；不要沿用 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的 replica_sync 结论到本表。

## 开发入口

- 优先入口：`Oceanus Global`
- 生产任务 / 开发任务：`dim_search_session_info_di_utc0`
- Global node uid / Dorado task id：`xe0CbL2C`
- Project id：`1156` (`global_1156`)
- Regional local task ids：`Singapore=304571239`, `US-TTP=102418830`, `EU-TTP2=100003842`
- 链接：`https://dataleap-oceanus.tiktok-row.net/dorado/development/node/xe0CbL2C?project=global_1156`
- 是否已核到上线版本：`no`，本页仅核到 SG local online task 元信息和输出分区；未保存当前 online code 全量版本。
- 是否已核到草稿 SQL：`partial`，`2026-07-14` 平台检查保存了 draft 结论：当前 Oceanus draft SQL join `dwm_log_cons_query_intents_di`，但只 materialize local-service intent 字段，没有 materialize `is_ecom_intent`。

## 开发任务定位规则

固定顺序：先从表 metadata / Coral producer task 定位，再查 Oceanus Global node 和 local task；不要先猜 local task id。

```bash
# 1. 表元数据 / producer task 入口
bytedcli --json coral hive table get --region sg --db-name ad_dim --table-name dim_search_session_info_di_utc0
bytedcli --json coral hive table dorado-tasks --region sg --db-name ad_dim --table-name dim_search_session_info_di_utc0

# 2. Oceanus Global node 入口
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id 1156 --keyword "dim_search_session_info_di_utc0"
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id xe0CbL2C
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid xe0CbL2C

# 3. SG local task 入口
bytedcli --json dorado task get 304571239 --region sg
bytedcli --json dorado task code --task-id 304571239 --region sg
bytedcli --json dorado task data-outputs --task-id 304571239 --region sg
```

## 行粒度

- 粒度：预期是一行一个 `search_id` 在一个 `p_date + zone` 分区下的 session 画像。
- 时间粒度：`daily`
- 去重口径：使用前按 `p_date + zone + search_id` 做唯一性检查；当前页面没有保存可运行的唯一性证明结果。
- 粒度证据：旧页沉淀 + 下游 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 以 `search_id` join 本表的用法；仍需补一份生产分区唯一性查询作为强证据。
- 为什么这件事重要：如果把它当成 bucket 聚合表，会把 session 画像字段错误解释成指标聚合口径；如果同一分区同一 `search_id` 多行，下游 join 会放大 `search_pv` / adgap bucket。

## 主键 / 分区 / Join Keys

- 分区：`p_date`, `zone`
- 主键族：`search_id`，需要带上 `p_date + zone` 理解唯一性。
- 常用 join keys：`search_id`
- 常用过滤字段：`p_date`, `zone`
- 高风险字段：`ecom_intent_cate`, `is_local_service_intent`, `is_local_service_poi_strong_intent`, PRD 里提到但本表未发布的 `is_ecom_intent`

## Entry Condition

- 至少带：`p_date = '${date}'` 与 `zone`；SG local task 输出证据里 `zone=row`。
- 不要忽略：`zone` 口径直接影响是否命中正确分区和下游消费链路。
- 使用前先确认：你要的是 category 字段 `ecom_intent_cate`，还是 bool intent 字段 `is_ecom_intent`；后者当前不能从本表 published schema 直接取。
- 不适合直接用于：adgap bucket 聚合解释、PV min-gap 指标计算、bool ecom intent source-of-truth 判断。

## 已验证字段 / 发布状态

- 已发布 schema 明确存在：`ecom_intent_cate`, `is_local_service_intent`, `is_local_service_poi_strong_intent`
- 已发布 schema 未核到 / 不存在：`is_ecom_intent`
- 当前 draft SQL 明确存在：join `dw_ies_search.dwm_log_cons_query_intents_di`，并 materialize local-service intent fields。
- 当前 draft SQL 未核到：没有把 `is_ecom_intent` materialize 进本表 published dimension shape 的证据。
- PRD / tech design caveat：PRD 把 `is_ecom_intent` 和 `is_local_service_poi_strong_intent` 写成目标新增维度，tech design 也把本表描述成适合统一取数的收口层；但平台检查证明 published schema 与 draft materialization 对 `is_ecom_intent` 仍有缺口。

## 上下游 Lineage

要区分 **SQL 直接读表**、**scheduler direct upstream task**、**transitive source**、**downstream consumer**、**sync / transfer**，不要混写成一层“直接上游”。

- SQL 直接读表：旧页和 `2026-07-14` 平台检查沉淀为 `dw_ies_search.dwm_flow_mt_merge_search_core_session_sum_1d`, `dw_ies_search.dim_mt_tiktok_search_session_info_di`, `ecom.dwm_flw_search_query_category_info_di`, `dw_ies_search.dwm_log_cons_query_intents_di`。
- 调度直接上游：本次未保存本表自身 SG local task `304571239` 的 direct upstream dependency 列表；需补 `dorado task dependencies --task-id 304571239 --region sg`。
- transitive / draft signal：`dw_ies_search.dwm_log_cons_query_intents_di` 是 bool intent 源头表，并被本表 draft SQL join；但本表只发布了 local-service intent 相关字段和 `ecom_intent_cate`，没有发布 `is_ecom_intent`。
- 直接下游：`ad_dwa.dwa_search_traffic_adgap_di_utc0`；`2026-07-15` SG local online 检查核到 consumer task `304619927` 直接依赖 `304571239 -> ad_dim.dim_search_session_info_di_utc0`。
- 同步 / 传输链路：本表自身同步链路未核到。
- 当前角色：在 search adgap / intent 链路中作为 session 画像维表，为下游 DWA 表提供 session 维度和部分 intent 字段。

## 和相近表的区别

- 相比 [dw_ies_search.dwm_log_cons_query_intents_di](/wiki/search/tables/dwm-log-cons-query-intents-di.md)：这张表是下游 convenience dimension，不是 bool ecom intent 的 source of truth；如果要 `is_ecom_intent`，优先回到源头 intent 表核口径。
- 相比 [ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)：这张表是一行一个 session 的画像维表，后者是 adgap / start_position bucket 聚合消费层。
- 不要混用成：不要把本表当成最终看板消费层，也不要把 `ecom_intent_cate` 直接转换成 `is_ecom_intent` 的 canonical 口径。

## 可运行 SQL / 验证骨架

下面是验证骨架，不是现网生产 SQL。跑之前先确认 region / engine 权限和 `zone` 取值。

```sql
-- 检查 session key 粒度是否符合一分区一 search_id 一行的预期
SELECT
    COUNT(*) AS row_cnt,
    COUNT(DISTINCT search_id) AS search_id_cnt,
    COUNT(*) - COUNT(DISTINCT search_id) AS duplicate_row_cnt
FROM ad_dim.dim_search_session_info_di_utc0
WHERE p_date = '${date}'
  AND zone = 'row';
```

```sql
-- 检查已发布 intent 字段覆盖情况；本表当前不要查询 is_ecom_intent
SELECT
    COUNT(*) AS row_cnt,
    COUNT(ecom_intent_cate) AS ecom_intent_cate_non_null_cnt,
    SUM(CASE WHEN is_local_service_intent = 1 THEN 1 ELSE 0 END) AS local_service_cnt,
    SUM(CASE WHEN is_local_service_poi_strong_intent = 1 THEN 1 ELSE 0 END) AS local_service_poi_strong_cnt
FROM ad_dim.dim_search_session_info_di_utc0
WHERE p_date = '${date}'
  AND zone = 'row';
```

```sql
-- 检查下游 join 是否可能放大行数；需要和 DWA 生产 SQL 的 join 条件保持一致
SELECT
    COUNT(*) AS joined_row_cnt,
    COUNT(DISTINCT d.search_id) AS joined_search_id_cnt
FROM ad_dwd.dwd_overseas_search_stats_hourly d
LEFT JOIN ad_dim.dim_search_session_info_di_utc0 s
  ON d.search_id = s.search_id
 AND s.p_date = '${date}'
 AND s.zone = 'row'
WHERE d.p_date = '${date}'
  AND d.zone = 'row';
```

## 最容易 silent wrong 的地方

- 把 `ecom_intent_cate` 当成 bool `is_ecom_intent`。
- 把 PRD / tech design 计划字段写成 published schema 已上线事实。
- 把本表的 convenience dimension 角色误写成 bool intent source of truth。
- 漏掉 `zone`，导致分区口径和下游 SG local task 输出口径不一致。
- 把 `is_local_service_poi_strong_intent` 和更宽的 `is_local_service_intent` 混成同一个维度。

## 相关页面

- [adgap pv mingap intent filters](/wiki/search/topics/adgap-pv-mingap-intent-filters.md)：本表所在需求主题入口。
- [dw_ies_search.dwm_log_cons_query_intents_di](/wiki/search/tables/dwm-log-cons-query-intents-di.md)：bool intent 源头表。
- [ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md)：直接下游 consumer DWA 表。
- [TTSA Adgap&Start Position](/wiki/search/datasets/ttsa-adgap-start-position-1292403.md)：下游 Aeolus dataset。
- [PV MinGap Distribution](/wiki/search/metrics/pv-mingap-distribution.md)：PRD 目标新增指标。
- [Search Adgap Intent Lineage](/wiki/search/pipelines/search-adgap-intent-lineage.md)：source intent -> session DIM -> DWA -> dataset 的链路页。

## Evidence

证据强度优先级默认是：`raw/code` > 可核对的平台元数据或调查证据 > `raw/prds` > `raw/onepagers`。本页当前最强证据是已落入 `raw/references/` 的平台调查记录；旧页曾引用的 `raw/code/dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql` 当前工作区未找到，所以不把它作为本次可用证据锚点。

- [adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md](/raw/references/adgap-pv-mingap-intent-filters-platform-check-2026-07-14.md)：支撑 Oceanus node mapping、local task ids、published schema 有 / 无字段、draft SQL 未 materialize `is_ecom_intent`。
- [dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md](/raw/references/dwa-search-traffic-adgap-di-utc0-lineage-platform-check-2026-07-15.md)：支撑本表 SG local task `304571239` 的 owner / frequency / output partition，以及它是 DWA consumer task `304619927` 的 current SG local online direct scheduler upstream。
- [adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md](/raw/references/adgap-pv-mingap-intent-filters-tech-design-draft-SV8Hd8hPWokjwlxgKUrld1dOgeE.md)：支撑“本表被设计为下游统一取数收口层”的设计意图，但其 `is_ecom_intent` 相关内容只能写作 draft / design 计划。
- [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](/raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md)：支撑 PRD 目标维度 `is_ecom_intent` 和 `is_local_service_poi_strong_intent`；不能单独支撑已上线结论。

## 取证命令记录

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid xe0CbL2C
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id xe0CbL2C
BYTEDCLI_NETWORK_PROFILE=prod bytedcli --json hive ddl ad_dim dim_search_session_info_di_utc0 --region va
BYTEDCLI_NETWORK_PROFILE=prod bytedcli --json hive search --query 'dim_search_session_info_di_utc0' --type HiveTable --region va
bytedcli --json dorado task get 304571239 --region sg
bytedcli --json dorado task data-outputs --task-id 304571239 --region sg
```

## 证据缺口 / 待验证

- 补回或重新导出当前 Oceanus `xe0CbL2C` SQL excerpt；旧页曾引用 `raw/code/dim-search-session-info-di-utc0-intent-join-xe0CbL2C.sql`，但当前工作区未找到该文件。
- 补查本表自身 SG local task `304571239` 的 current direct scheduler upstreams，不要继续只靠旧页的 SQL direct-read 列表。
- 用生产分区跑 `p_date + zone + search_id` 唯一性查询，把“预期一行一个 session”升级为已验证结论。
- 复核 SG / VA / US-TTP / EU-TTP2 published schema 是否一致，特别是 `is_ecom_intent` 是否仍未发布。
- 如后续 `is_ecom_intent` 真的 materialize 到本表，需要同步更新 [dw_ies_search.dwm_log_cons_query_intents_di](/wiki/search/tables/dwm-log-cons-query-intents-di.md)、[ad_dwa.dwa_search_traffic_adgap_di_utc0](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md) 和 [Search Adgap Intent Lineage](/wiki/search/pipelines/search-adgap-intent-lineage.md)。
