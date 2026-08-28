# Change Log

## 2026-08-28-143335-search-topic-index

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-topic-table-classification-rules-2026-08-28.md` | [search-topic-table-classification-rules-2026-08-28.md](</raw/references/search-topic-table-classification-rules-2026-08-28.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `index.md` | [index.md](</wiki/search/topics/index.md>) | `新增 Search topic 分类规则索引页，集中维护投中、画像表、直投、Query、流量、投放、目标、Shop / 商品（闭环）的判定规则、主标签冲突处理、表资产打标和数据集打标方式。` |

### 本次修改的原因

用户明确要求只在当前 `wiki/search/topics/` 下写一个 `index.md`，由该文件包含全部 topic 分类规则，并让 table template 与 dataset template 在分类时读取这个 index。本次唯一业务方向为 `search`，因为用户提供的标签枚举和冲突处理规则均是 Search 业务资产分类规则；本次 wiki 触达面只保留 `wiki/search/topics/index.md` 和 `WIKI-LOG.md`。

### 本次修改的冲突点和解决方式

本次主要冲突是前一版曾把 Search topic 枚举拆成 8 个单 topic 页，但用户进一步明确希望规则集中维护在 `topics/index.md`。解决方式是删除拆页草稿，把所有标签判定、辅助标签 / 排除规则、主标签优先级、表资产打标和数据集打标统一合并到 `index.md`；通用模板只读取业务自己的 topic index，不再硬编码 Search 专属方向。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/topics/index.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260828-143335-search wiki/search/topics/index.md WIKI-LOG.md
```

## 2026-08-27-162245-pv-detail-sync-decc

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwd-overseas-search-pv-detail-sync-decc-ingest-2026-08-27.md` | [dwd-overseas-search-pv-detail-sync-decc-ingest-2026-08-27.md](</raw/references/dwd-overseas-search-pv-detail-sync-decc-ingest-2026-08-27.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwd-overseas-search-pv-detail-daily-utc0.md` | [dwd-overseas-search-pv-detail-daily-utc0.md](</wiki/search/tables/dwd-overseas-search-pv-detail-daily-utc0.md>) | `新增 ad_dwd.dwd_overseas_search_pv_detail_daily_utc0 table 页，沉淀 Global / 三地域 metadata、主 producer、distcp / replica_sync 候选、DECC endpoint 查询和未核到该表 DECC dataId 的 caveat。` |

### 本次修改的原因

`用户明确要求把 dwd_overseas_search_pv_detail_daily_utc0 的 DECC 同步任务相关内容 ingest 到 wiki。该表属于 search 业务 PV / query traffic 链路，当前本地仅在 pipeline / 需求文档中被引用，没有独立 table 页承载表级同步和 DECC 结论；因此本次只新增 wiki/search/tables 下的表页，并用 Coral / Hive、Dorado、DECC endpoint / datas 查询结果作为 raw 证据。`

### 本次修改的冲突点和解决方式

`冲突点：Coral / Hive metadata 显示该表是 Global / 三地域表，且 Dorado 能搜到 distcp / replica_sync 候选；但主 producer 和同步候选均未返回 sourceRegionInfos，DECC endpoint 下也未匹配到该表 dataId。处理方式：表页写明 Global table / replica / distcp / replica_sync 已核，但不构造 DECC data 链接；字段新增是否需要 schema / replica / DECC DataVersion 更新保留为 owner / 平台待确认。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/tables/dwd-overseas-search-pv-detail-daily-utc0.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260827-162245-search wiki/search/tables/dwd-overseas-search-pv-detail-daily-utc0.md WIKI-LOG.md
```

## 2026-08-26-172847-dwi-query-stats

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md` | [dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md](</raw/references/dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md>) |
| `retention-180-dwi-doc-table-requirement-2026-07-27.md` | [retention-180-dwi-doc-table-requirement-2026-07-27.md](</raw/prds/retention-180-dwi-doc-table-requirement-2026-07-27.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwi-search-traffic-query-stats-di-utc0.md` | [dwi-search-traffic-query-stats-di-utc0.md](</wiki/search/tables/dwi-search-traffic-query-stats-di-utc0.md>) | `新增 ad_dwi.dwi_search_traffic_query_stats_di_utc0 partial 表页，记录用户确认存在、历史 180 留存需求引用、平台 metadata 待补证和 query 链路定位。` |
| `pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | [pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md>) | `在 TTSA Daily Query 生产血缘中补充 DWI query stats 承接层节点，并把 pipeline 状态从 verified 调整为 partial，以反映该节点平台链接和 producer SQL 待补。` |

### 本次修改的原因

`用户在 EUI Search 与 Daily Keyword Search 需求讨论中确认 ad_dwi.dwi_search_traffic_query_stats_di_utc0 存在，并要求在本地 wiki 中 ingest。该表属于 search 业务 query 链路，且与已有 TTSA Daily Query Dataset(Global,UTC0)、ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0、dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d 讨论链路相关，因此本次只落在 wiki/search/tables 和既有 query daily pipeline 页面。`

### 本次修改的冲突点和解决方式

`冲突点：SG Coral / Hive 精确检索未命中 ad_dwi.dwi_search_traffic_query_stats_di_utc0，但用户确认该表存在，且历史 180 留存 DWI doc 表需求原文已列出该表。处理方式：不把该表写成 metadata verified 资产，而是新增 partial 表页；pipeline 中只标注为 owner-confirmed / metadata TBD 的 DWI query 承接层，同时保留 ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 当前 producer SQL 未直接读取该表的 caveat。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md wiki/search/tables/dwi-search-traffic-query-stats-di-utc0.md wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260826-172847-search raw/references/dwi-search-traffic-query-stats-di-utc0-ingest-2026-08-26.md wiki/search/tables/dwi-search-traffic-query-stats-di-utc0.md wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md WIKI-LOG.md
```

## 2026-08-26-172821-search-playbook-index

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `wiki/search/playbooks/*.md` | [wiki/search/playbooks](</wiki/search/playbooks>) |
| `playbook-template.md` | [playbook-template.md](</template/playbook-template.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `index.md` | [index.md](</wiki/search/playbooks/index.md>) | `新增 Search playbook 索引与注册页，按注册名、触发 / 适用场景、文件链接和描述汇总 datapi、decc、etl、fabric、sensor、shuttle、terminal、traffic-dataset-fabric-model、traffic-transfer-truncation。` |

### 本次修改的原因

`用户明确要求新 ingest 一个 index.md 到 playbook 中，并像 skill 一样对所有 playbook 进行索引和注册。本次唯一业务方向为 search，页面分类为 playbooks；索引内容来自现有 wiki/search/playbooks 下已沉淀的 playbook frontmatter 与正文适用场景，同时更新 template/playbook-template.md，要求后续新增、重命名、废弃或改变核心适用场景的 playbook 必须同步更新同目录 index.md。`

### 本次修改的冲突点和解决方式

`本次没有引入新的线上业务事实，只把既有 playbook 页面整理成注册索引，因此没有 raw 与生产事实冲突。处理方式是只使用现有 playbook 的 title、description、tags、owner/status 和正文触发场景做汇总，不改动各 playbook 原文结论；模板规则只新增 index 维护要求，避免后续新增 playbook 时遗漏注册。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks/index.md template/playbook-template.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260826-172821-search wiki/search/playbooks/index.md template/playbook-template.md WIKI-LOG.md
```

## 2026-08-25-144158-eui-search-query-upstream-tables

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `eui-search-query-upstream-tables-ingest-2026-08-25.md` | [eui-search-query-upstream-tables-ingest-2026-08-25.md](</raw/references/eui-search-query-upstream-tables-ingest-2026-08-25.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwm-impr-mt-search-session-1d.md` | [dwm-impr-mt-search-session-1d.md](</wiki/search/tables/dwm-impr-mt-search-session-1d.md>) | `新增 TikTok Search session 粒度 DWM 表页，沉淀 search_id 粒度、date 分区、核心字段、producer SQL 摘要和本需求跨机房使用 caveat。` |
| `dwd-search-query-brand-di.md` | [dwd-search-query-brand-di.md](</wiki/search/tables/dwd-search-query-brand-di.md>) | `新增 Search Ads 查询词品牌识别 DWD 表页，沉淀 date/query/country 预期粒度、品牌字段、sensor 边界、低 PV query 左关联语义和无 zone 分区 caveat。` |

### 本次修改的原因

`用户明确要求 ingest EUI Search 与 Daily Keyword Search 合并重建需求涉及的 4 个上游表，并说明已有的不用 ingest。本次唯一业务方向为 search；其中 ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0 与 dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d 已有表页，因此只新增缺失的 dw_ies_search.dwm_impr_mt_search_session_1d 与 ad_search.dwd_search_query_brand_di 两张 table 页面。`

### 本次修改的冲突点和解决方式

`冲突点一：query daily 表是 p_date + zone 的 SG Global 聚合形态，但 session / brand 表当前取证形态均没有 zone 分区。解决方式是在新增表页中明确不能默认直接把 SG global query daily join 到 ROW-only 或无 zone 的上游表，生产方案需要区域本地聚合后再汇入 SG。冲突点二：brand 表未核到主 producer，仅返回 HPSensor，且业务反馈没有 pv<100 的 query。解决方式是将 brand 写为维度补充边界表，并明确 LEFT JOIN 不丢主表 query、INNER JOIN 或 WHERE 过滤品牌字段才会丢低覆盖 query。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/eui-search-query-upstream-tables-ingest-2026-08-25.md wiki/search/tables/dwm-impr-mt-search-session-1d.md wiki/search/tables/dwd-search-query-brand-di.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260825-144145-search raw/references/eui-search-query-upstream-tables-ingest-2026-08-25.md wiki/search/tables/dwm-impr-mt-search-session-1d.md wiki/search/tables/dwd-search-query-brand-di.md WIKI-LOG.md
```

## 2026-08-21-174137-search-dataset-sla-refresh

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dataset-template.md` | [dataset-template.md](</template/dataset-template.md>) |
| `search-dataset-sla-aeolus-sync-status-2026-08-21.md` | [search-dataset-sla-aeolus-sync-status-2026-08-21.md](</raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `ads-one-dataset-prev-pso-dataset-pro.md` | [ads-one-dataset-prev-pso-dataset-pro.md](</wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 01:51），并在证据区补充本次 SLA 取证文件。` |
| `ground-control-revenue-dataset-1.md` | [ground-control-revenue-dataset-1.md](</wiki/search/datasets/ground-control-revenue-dataset-1.md>) | `按 Aeolus dataset-sync status 实测结果保留 SLA 未获取到，并补充原因：用户无权限。` |
| `realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md` | [realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md](</wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md>) | `按 Aeolus dataset-sync status 实测结果保留 SLA 未获取到，并补充原因：用户无权限。` |
| `search-adengine-stats-sg.md` | [search-adengine-stats-sg.md](</wiki/search/datasets/search-adengine-stats-sg.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-21 01:08），并在证据区补充本次 SLA 取证文件。` |
| `search-ads-traffic-metrics.md` | [search-ads-traffic-metrics.md](</wiki/search/datasets/search-ads-traffic-metrics.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 21:58），并在证据区补充本次 SLA 取证文件。` |
| `search-campaign-ad-stats-ot3-advertiser-timezone.md` | [search-campaign-ad-stats-ot3-advertiser-timezone.md](</wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 07:55），并在证据区补充本次 SLA 取证文件。` |
| `search-core-metrics-by-country.md` | [search-core-metrics-by-country.md](</wiki/search/datasets/search-core-metrics-by-country.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 10:46），并在证据区补充本次 SLA 取证文件。` |
| `search-ecom-intent-traffic-dataset-global-utc0.md` | [search-ecom-intent-traffic-dataset-global-utc0.md](</wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 23:13），并在证据区补充本次 SLA 取证文件。` |
| `search-intent-dataset-new-sg.md` | [search-intent-dataset-new-sg.md](</wiki/search/datasets/search-intent-dataset-new-sg.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 22:01），并在证据区补充本次 SLA 取证文件。` |
| `search-overture-stats-sg.md` | [search-overture-stats-sg.md](</wiki/search/datasets/search-overture-stats-sg.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 09:08），并在证据区补充本次 SLA 取证文件。` |
| `search-shop-ads-placement-perspective-dataset.md` | [search-shop-ads-placement-perspective-dataset.md](</wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 22:01），并在证据区补充本次 SLA 取证文件。` |
| `search-shop-ads-shop-x-placement-global-utc0-sg.md` | [search-shop-ads-shop-x-placement-global-utc0-sg.md](</wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 04:26），并在证据区补充本次 SLA 取证文件。` |
| `shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md` | [shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md](</wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md>) | `按 Aeolus dataset-sync status 实测结果保留 SLA 未获取到，并补充原因：用户无权限。` |
| `shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md` | [shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md](</wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md>) | `按 Aeolus dataset-sync status 实测结果保留 SLA 未获取到，并补充原因：用户无权限。` |
| `ttsa-adgap-start-position.md` | [ttsa-adgap-start-position.md](</wiki/search/datasets/ttsa-adgap-start-position.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 08:50），并在证据区补充本次 SLA 取证文件。` |
| `ttsa-ads-query-analysis-dataset-global-utc0.md` | [ttsa-ads-query-analysis-dataset-global-utc0.md](</wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 03:09），并在证据区补充本次 SLA 取证文件。` |
| `ttsa-daily-query-dataset-global-utc0.md` | [ttsa-daily-query-dataset-global-utc0.md](</wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-21 06:28），并在证据区补充本次 SLA 取证文件。` |
| `ttsa-delivery-debug-by-ad-group.md` | [ttsa-delivery-debug-by-ad-group.md](</wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 07:40），并在证据区补充本次 SLA 取证文件。` |
| `ttsa-delivery-realtime-dataset-new.md` | [ttsa-delivery-realtime-dataset-new.md](</wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md>) | `按 Aeolus dataset-sync status 实测结果保留 SLA 未获取到，并补充原因：接口返回空同步实例结果。` |
| `ttsa-intent-ad-stats-only-search-sg.md` | [ttsa-intent-ad-stats-only-search-sg.md](</wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 13:20），并在证据区补充本次 SLA 取证文件。` |
| `ttsa-model-diff-v3-sg.md` | [ttsa-model-diff-v3-sg.md](</wiki/search/datasets/ttsa-model-diff-v3-sg.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-1（最新成功业务时间 2026-08-20 00:00，完成于 2026-08-21 08:19），并在证据区补充本次 SLA 取证文件。` |
| `ttsa-shop-spu-metrics-global-utc0.md` | [ttsa-shop-spu-metrics-global-utc0.md](</wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-3（最新成功业务时间 2026-08-18 00:00，完成于 2026-08-19 20:49），并在证据区补充本次 SLA 取证文件。` |
| `ttsa-vertical-traffic-dataset-global-utc0.md` | [ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md>) | `按 Aeolus dataset-sync status 最新成功实例更新 SLA 为 T-2（最新成功业务时间 2026-08-19 00:00，完成于 2026-08-20 13:18），并在证据区补充本次 SLA 取证文件。` |

### 本次修改的原因

`用户明确要求把 SLA 计算规则改为查看最新成功实例并与当前时间对比，同时更新 ingest 后所有 search 数据集页面的 SLA 信息。本次唯一业务方向为 search，页面分类为 datasets。`

### 本次修改的冲突点和解决方式

`18 个 dataset 通过 Aeolus dataset-sync status 获取到最新成功实例并写入 T-N；5 个 dataset 因权限不足或接口返回空同步实例结果无法计算，本次不猜测 SLA，只在页面与 raw 证据中记录失败原因。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md template/dataset-template.md $(find wiki/search/datasets -maxdepth 1 -type f -name '*.md' | sort) WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260821-174137-search raw/references/search-dataset-sla-aeolus-sync-status-2026-08-21.md template/dataset-template.md $(find wiki/search/datasets -maxdepth 1 -type f -name '*.md' | sort) WIKI-LOG.md
```

## 2026-08-21-170918-search-dataset-template-refresh

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dataset-template.md` | [dataset-template.md](</template/dataset-template.md>) |
| `wiki/search/datasets/*.md` | [wiki/search/datasets](</wiki/search/datasets>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `ads-one-dataset-prev-pso-dataset-pro.md` | [ads-one-dataset-prev-pso-dataset-pro.md](</wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ground-control-revenue-dataset-1.md` | [ground-control-revenue-dataset-1.md](</wiki/search/datasets/ground-control-revenue-dataset-1.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md` | [realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md](</wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-adengine-stats-sg.md` | [search-adengine-stats-sg.md](</wiki/search/datasets/search-adengine-stats-sg.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-ads-traffic-metrics.md` | [search-ads-traffic-metrics.md](</wiki/search/datasets/search-ads-traffic-metrics.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-campaign-ad-stats-ot3-advertiser-timezone.md` | [search-campaign-ad-stats-ot3-advertiser-timezone.md](</wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-core-metrics-by-country.md` | [search-core-metrics-by-country.md](</wiki/search/datasets/search-core-metrics-by-country.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-ecom-intent-traffic-dataset-global-utc0.md` | [search-ecom-intent-traffic-dataset-global-utc0.md](</wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-intent-dataset-new-sg.md` | [search-intent-dataset-new-sg.md](</wiki/search/datasets/search-intent-dataset-new-sg.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-overture-stats-sg.md` | [search-overture-stats-sg.md](</wiki/search/datasets/search-overture-stats-sg.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-shop-ads-placement-perspective-dataset.md` | [search-shop-ads-placement-perspective-dataset.md](</wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `search-shop-ads-shop-x-placement-global-utc0-sg.md` | [search-shop-ads-shop-x-placement-global-utc0-sg.md](</wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md` | [shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md](</wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md` | [shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md](</wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-adgap-start-position.md` | [ttsa-adgap-start-position.md](</wiki/search/datasets/ttsa-adgap-start-position.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-ads-query-analysis-dataset-global-utc0.md` | [ttsa-ads-query-analysis-dataset-global-utc0.md](</wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-daily-query-dataset-global-utc0.md` | [ttsa-daily-query-dataset-global-utc0.md](</wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-delivery-debug-by-ad-group.md` | [ttsa-delivery-debug-by-ad-group.md](</wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-delivery-realtime-dataset-new.md` | [ttsa-delivery-realtime-dataset-new.md](</wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-intent-ad-stats-only-search-sg.md` | [ttsa-intent-ad-stats-only-search-sg.md](</wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-model-diff-v3-sg.md` | [ttsa-model-diff-v3-sg.md](</wiki/search/datasets/ttsa-model-diff-v3-sg.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-shop-spu-metrics-global-utc0.md` | [ttsa-shop-spu-metrics-global-utc0.md](</wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |
| `ttsa-vertical-traffic-dataset-global-utc0.md` | [ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md>) | `按最新 dataset 模板增量补齐 time_grain / sla、核心粒度、模型关系 Mermaid 图，并将 Join keys 调整为关联方式与关联键说明；未重新查证据，缺失信息保留未获取到。` |

### 本次修改的原因

`用户明确要求基于最新 dataset 模板 ingest 更新所有 wiki 中的数据集页面，且已有信息不用重新查询，因此本次唯一业务方向为 search，页面分类为 datasets；本次只使用现有 wiki 页面内容和最新 template/dataset-template.md 做结构增量更新，没有调用 Aeolus / DataHub / Coral / Dorado 等平台重新取证。`

### 本次修改的冲突点和解决方式

`本次主要冲突是模板新增的 time_grain、sla、核心粒度和模型图字段，并非所有既有 dataset 页面都有完整证据。解决方式：能从标题、tag、描述、Required row filters、已有 Join keys / 关联方式推断的，只写已有证据能支撑的 daily / hourly / realtime 和核心关联键；SLA 以及权限不足、未展开模型、未核到 join key 的页面统一保留 未获取到 / 未核到，不补猜测。模型图只使用既有 Source nodes、Backing tables 或 Backing datasets，不重新发现新资产。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin $(find wiki/search/datasets -maxdepth 1 -type f -name '*.md' | sort) WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260821-170918-search $(find wiki/search/datasets -maxdepth 1 -type f -name '*.md' | sort) WIKI-LOG.md
```

## 2026-08-21-151226-search-traffic-dataset-fabric-model

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `traffic-dataset-fabric-model-tech-design-2026-08-21.md` | [traffic-dataset-fabric-model-tech-design-2026-08-21.md](</raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md>) |
| `traffic-dataset-fabric-ad-metric-guide-2026-08-21.md` | [traffic-dataset-fabric-ad-metric-guide-2026-08-21.md](</raw/references/traffic-dataset-fabric-ad-metric-guide-2026-08-21.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `traffic-dataset-fabric-model.md` | [traffic-dataset-fabric-model.md](</wiki/search/playbooks/traffic-dataset-fabric-model.md>) | `新增四个 Search 流量数据集的 Fabric 广告节点建模 playbook，重点沉淀纯广告指标、流量指标、混合派生指标的分类规则，四个 dataset 与 ad-side view 映射、开发步骤、验数 diff 和 Vertical Intent 字段 / cross-region caveat。` |
| `search-ads-traffic-metrics.md` | [search-ads-traffic-metrics.md](</wiki/search/datasets/search-ads-traffic-metrics.md>) | `补充 traffic-dataset-fabric-model playbook 关联和两份 raw 证据，说明该 dataset 的广告 view、纯广告指标新增和 0.04% diff caveat。` |
| `search-intent-dataset-new-sg.md` | [search-intent-dataset-new-sg.md](</wiki/search/datasets/search-intent-dataset-new-sg.md>) | `补充 traffic-dataset-fabric-model playbook 关联和两份 raw 证据，说明 Intent ad-side view、纯广告指标新增和 search_tab / is_active 加工差异。` |
| `search-ecom-intent-traffic-dataset-global-utc0.md` | [search-ecom-intent-traffic-dataset-global-utc0.md](</wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md>) | `补充 traffic-dataset-fabric-model playbook 关联和两份 raw 证据，说明 Ecom Intent ad-side view、纯广告指标新增流程和 First Position VSA Click 示例。` |
| `ttsa-vertical-traffic-dataset-global-utc0.md` | [ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md>) | `补充 traffic-dataset-fabric-model playbook 关联和两份 raw 证据，说明 Vertical Intent 广告节点、vertical intent/tag 字段补齐和 cross-region caveat。` |
| `dm-search-delivery-ads-metrics-utc0-di-view.md` | [dm-search-delivery-ads-metrics-utc0-di-view.md](</wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md>) | `补充 traffic-dataset-fabric-model playbook 关联和 Tech Design raw 证据，说明本 view 是 Search Ads Traffic Metrics 的 Fabric 广告节点。` |
| `dwa-search-traffic-ad-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-intent-stats-di-utc0-view.md](</wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md>) | `补充 traffic-dataset-fabric-model playbook 关联和 Tech Design raw 证据，说明本 view 是 Search Intent Analysis 的 Fabric 广告节点。` |
| `dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md](</wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md>) | `补充 traffic-dataset-fabric-model playbook 关联和 Tech Design raw 证据，说明本 view 是 Search Ecom Intent Analysis 的 Fabric 广告节点。` |
| `dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md](</wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md>) | `补充 traffic-dataset-fabric-model playbook 关联和 Tech Design raw 证据，说明本 view 是 TTSA Vertical Traffic Analysis 的 Fabric 广告节点，并保留 vertical intent/tag 与 cross-region caveat。` |

### 本次修改的原因

`用户要求直接 ingest 四个流量数据集的 Fabric 建模信息到 playbook，并特别要求把纯广告和流量的分类说清楚，同时确认四个数据集的 view 是否已有表页、记录当前视图和模型并关联必要 wiki 页面。唯一业务方向为 search，页面分类为 playbooks / datasets / tables；本次从两份 Lark wiki 文档 import raw 后，新增专项 playbook，并给四个既有 dataset 页和四个既有 view 表页补关联。`

### 本次修改的冲突点和解决方式

`冲突点一：四个目标资产叫“流量数据集”，但其中已通过 Fabric 接入纯广告 ad-side view，不能按数据集名称把所有指标都归为流量链路。解决方式是在 playbook 中按事实来源拆成纯广告指标、流量指标和混合派生指标：show / cost / click 等纯广告指标从广告 view 出，Search PV / 内外流 PV 仍走原流量链路，PVR / 覆盖率等先拆分子分母再按 dataset join 粒度验数。冲突点二：广告侧独有维度能支持广告指标打平，但不能直接作为全局维度切流量 PV；解决方式是写清只看广告指标时按现有命名风格打平，若要切流量指标必须先补流量侧同口径维度或确认关联链路。冲突点三：四个 view 表页已经存在，因此本次不新建表页，只补 playbook 和 raw 证据回链。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md raw/references/traffic-dataset-fabric-ad-metric-guide-2026-08-21.md wiki/search/playbooks/traffic-dataset-fabric-model.md wiki/search/datasets/search-ads-traffic-metrics.md wiki/search/datasets/search-intent-dataset-new-sg.md wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260821-151002-search raw/references/traffic-dataset-fabric-model-tech-design-2026-08-21.md raw/references/traffic-dataset-fabric-ad-metric-guide-2026-08-21.md wiki/search/playbooks/traffic-dataset-fabric-model.md wiki/search/datasets/search-ads-traffic-metrics.md wiki/search/datasets/search-intent-dataset-new-sg.md wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md WIKI-LOG.md
```

## 2026-08-18-135344-search-datahub-ecom-all-pipelines

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md` | [datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md](</raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md>) |
| `datahub-ecom-datasets-pipeline-readiness-2026-08-18.md` | [datahub-ecom-datasets-pipeline-readiness-2026-08-18.md](</raw/references/datahub-ecom-datasets-pipeline-readiness-2026-08-18.md>) |
| `datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md` | [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](</raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-ad-core-etl-to-ads-one-dataset-prev-pso-dataset-pro.md` | [pipeline-ad-core-etl-to-ads-one-dataset-prev-pso-dataset-pro.md](</wiki/search/pipelines/pipeline-ad-core-etl-to-ads-one-dataset-prev-pso-dataset-pro.md>) | `新增 Ads One Dataset / PSO Dataset Pro 的上游 pipeline overview，从 ad core ETL、overture creative stats、measurement、exchange rate、CRM 维表和 shop M10n delivery side inputs 追到 consumer dataset。` |
| `pipeline-ad-core-etl-to-search-campaign-ad-stats-ot3-advertiser-timezone.md` | [pipeline-ad-core-etl-to-search-campaign-ad-stats-ot3-advertiser-timezone.md](</wiki/search/pipelines/pipeline-ad-core-etl-to-search-campaign-ad-stats-ot3-advertiser-timezone.md>) | `新增 Search Campaign Ad Stats OT3 advertiser timezone pipeline overview，沉淀 campaign / advertiser / adengine / overture delivery / cumulative metrics / billing ratio 多个 producer output 到 dataset 的链路。` |
| `pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md` | [pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md](</wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md>) | `新增 shop ads delivery / order ETL 到 Search Shop Placement 相关数据集的 pipeline overview，覆盖 Shop X Placement、Placement Perspective、Shop M10n Shop Placement mirror 和 Shop M10n Overture mirror。` |
| `pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md` | [pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md](</wiki/search/pipelines/pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md>) | `新增 ClickHouse realtime serving 到 TTSA Delivery Realtime 与 Shop M10n TR/ROI2 mirror 的 pipeline overview，记录 realtime source table 与 source dataset 权限 caveat。` |
| `pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md` | [pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md](</wiki/search/pipelines/pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md>) | `新增 Aeolus source dataset mirror 边界 pipeline，覆盖 Ground Control、Shop M10n Shop Placement、Shop M10n Overture 和 Realtime Shop TR 四个 mirror 数据集。` |
| `ads-one-dataset-prev-pso-dataset-pro.md` | [ads-one-dataset-prev-pso-dataset-pro.md](</wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md>) | `补充 Sync / refresh dependency、Pipelines 和本轮 pipeline overview raw 证据。` |
| `search-campaign-ad-stats-ot3-advertiser-timezone.md` | [search-campaign-ad-stats-ot3-advertiser-timezone.md](</wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md>) | `补充 Sync / refresh dependency、Pipelines 和本轮 pipeline overview raw 证据。` |
| `ground-control-revenue-dataset-1.md` | [ground-control-revenue-dataset-1.md](</wiki/search/datasets/ground-control-revenue-dataset-1.md>) | `补充 mirror source dependency、Pipelines 和本轮 pipeline overview raw 证据。` |
| `search-shop-ads-shop-x-placement-global-utc0-sg.md` | [search-shop-ads-shop-x-placement-global-utc0-sg.md](</wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md>) | `补充 Sync / refresh dependency、Pipelines 和本轮 pipeline overview raw 证据。` |
| `search-shop-ads-placement-perspective-dataset.md` | [search-shop-ads-placement-perspective-dataset.md](</wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md>) | `补充 Sync / refresh dependency、Pipelines 和本轮 pipeline overview raw 证据。` |
| `ttsa-shop-spu-metrics-global-utc0.md` | [ttsa-shop-spu-metrics-global-utc0.md](</wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md>) | `保留既有 TTSA Shop Spu Metrics pipeline 关联，并补充本轮全量 DataHub ecom dataset pipeline overview 证据。` |
| `shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md` | [shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md](</wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md>) | `补充 mirror source dependency、同域 production overview、Pipelines 和本轮 pipeline overview raw 证据。` |
| `shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md` | [shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md](</wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md>) | `补充 mirror source dependency、同域 production overview、Pipelines 和本轮 pipeline overview raw 证据。` |
| `ttsa-delivery-realtime-dataset-new.md` | [ttsa-delivery-realtime-dataset-new.md](</wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md>) | `补充 realtime serving dependency、Pipelines 和本轮 pipeline overview raw 证据。` |
| `realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md` | [realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md](</wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md>) | `补充 mirror source dependency、realtime serving overview、Pipelines 和本轮 pipeline overview raw 证据。` |

### 本次修改的原因

`用户澄清并非只需要 TTSA Shop Spu Metrics 单个 pipeline，而是需要新 ingest 的所有 DataHub 电商侧数据集都完成 pipeline ingest、更新 pipeline 页并和数据集页面关联。唯一业务方向为 search，页面分类为 pipelines / datasets；本次按数据集的生产形态分成 Ads One、Campaign、Shop Placement、Realtime、Mirror boundary 五组新增 pipeline overview，并保留既有 TTSA Shop Spu Metrics pipeline，使 10 个新 dataset 页面全部有 pipeline 关联。`

### 本次修改的冲突点和解决方式

`冲突点一：pipeline template 默认要求 verified pipeline 必须继续追到可核实日志表 / ETL 链路，但本轮存在 source dataset、producer SQL、ttmp_ecom 视图和 realtime producer 的 read_role / 平台权限缺口；用户明确要求权限不足时先把完整 overview pipeline 落下。因此新增 pipeline 页状态统一写为 partial，只画已核实真实资产和平台可见边，未核到的 SQL / source model / producer detail 写入 SQL caveat，不伪造 hidden SQL。冲突点二：10 个 dataset 不是 10 条完全独立链路，部分 mirror dataset 共享 source dataset mirror 边界或同域 production overview；解决方式是复用 5 条 pipeline overview 关联多个 dataset，并在 dataset 页同时写 mirror boundary 与生产 overview 的关系。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md wiki/search/pipelines/pipeline-ad-core-etl-to-ads-one-dataset-prev-pso-dataset-pro.md wiki/search/pipelines/pipeline-ad-core-etl-to-search-campaign-ad-stats-ot3-advertiser-timezone.md wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md wiki/search/pipelines/pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md wiki/search/pipelines/pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md wiki/search/datasets/ground-control-revenue-dataset-1.md wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260818-135344-search raw/references/datahub-ecom-all-datasets-pipeline-overview-2026-08-18.md wiki/search/pipelines/pipeline-ad-core-etl-to-ads-one-dataset-prev-pso-dataset-pro.md wiki/search/pipelines/pipeline-ad-core-etl-to-search-campaign-ad-stats-ot3-advertiser-timezone.md wiki/search/pipelines/pipeline-shop-ads-delivery-and-order-etl-to-search-shop-placement-datasets.md wiki/search/pipelines/pipeline-clickhouse-realtime-serving-to-ttsa-delivery-and-shop-tr-datasets.md wiki/search/pipelines/pipeline-aeolus-source-dataset-mirrors-to-datahub-ecom-mirror-datasets.md wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md wiki/search/datasets/ground-control-revenue-dataset-1.md wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md WIKI-LOG.md
```

## 2026-08-18-134816-search-tr-shop-ads-diff

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `aeolus-field-usage-log-2026-07-26.md` | [aeolus-field-usage-log-2026-07-26.md](</raw/references/aeolus-field-usage-log-2026-07-26.md>) |
| `aeolus-field-usage-log-diff-2026-07-26.md` | [aeolus-field-usage-log-diff-2026-07-26.md](</raw/references/aeolus-field-usage-log-diff-2026-07-26.md>) |
| `aeolus-dataset-1284482-field-check-2026-07-27.md` | [aeolus-dataset-1284482-field-check-2026-07-27.md](</raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md>) |
| `aeolus-dataset-1292417-field-check-2026-07-27.md` | [aeolus-dataset-1292417-field-check-2026-07-27.md](</raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md>) |
| `aeolus-dataset-1291871-field-check-2026-07-27.md` | [aeolus-dataset-1291871-field-check-2026-07-27.md](</raw/references/aeolus-dataset-1291871-field-check-2026-07-27.md>) |
| `aeolus-dataset-1276137-field-check-2026-07-27.md` | [aeolus-dataset-1276137-field-check-2026-07-27.md](</raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md>) |
| `datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md` | [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](</raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `tr.md` | [tr.md](</wiki/search/metrics/core/tr.md>) | `补充 Search shop ads TR 的差异口径：明确当前 canonical TR 是 Shop Ads Dollar Revenue / normal_loose_gmv 的 revenue-based 消费层指标；Shop Card TR 是近似展示名；Search Core Metrics / Search Ads Traffic Metrics 的 revenue / cost 选择不能自动外推为 TR 的两套口径；Real time Shop TR mirror 因缺 read_role 不可用于判断字段口径。` |

### 本次修改的原因

`用户询问 shop_ads 是否同时支持核心和投放两边链路，并以 TR 为例确认是否有 revenue / cost 两种不同指标数据集；随后明确要求将该字段的差异口径 ingest 到对应指标页面。本次唯一业务方向为 search，字段已有指标页 wiki/search/metrics/core/tr.md，因此只更新既有指标页，不新增页面。`

### 本次修改的冲突点和解决方式

`冲突点一：Core Metrics 与 Traffic Metrics 在大盘指标上确实存在 revenue / cost 选择关系，但当前 TR 证据只落在 Search Intent / Search Ecom Intent，不能推导出 cost 版 TR。解决方式是在 TR 页中把 Core / Traffic 写为不适用差异项，而不是新建 cost TR。冲突点二：字段预览中出现 Shop Card TR，而日志和 canonical 指标页记录为 TR；解决方式是将 Shop Card TR 写作近似展示名，暂不拆新指标页。冲突点三：Real time Shop TR / ROI2 mirror 只有入口和 read_role caveat，没有字段表达式；解决方式是写入不可用于口径判断的限制。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/metrics/core/tr.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260818-134759-search wiki/search/metrics/core/tr.md WIKI-LOG.md
```

## 2026-08-18-134614-search-ttsa-shop-spu-pipeline

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-ecom-datasets-pipeline-readiness-2026-08-18.md` | [datahub-ecom-datasets-pipeline-readiness-2026-08-18.md](</raw/references/datahub-ecom-datasets-pipeline-readiness-2026-08-18.md>) |
| `datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md` | [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](</raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-shop-spu-metrics-global-utc0.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-shop-spu-metrics-global-utc0.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-shop-spu-metrics-global-utc0.md>) | `新增 TTSA Shop Spu Metrics 上游 pipeline overview，从 ad core ETL、ad_stats_etl、closed-loop Kafka dump、order_event ODS、Toko MySQL ODS 和 LarkSheet 边界追到 target DM 与 Aeolus dataset，并标注 ttmp_ecom / 实时数仓 producer SQL 权限 caveat。` |
| `ttsa-shop-spu-metrics-global-utc0.md` | [ttsa-shop-spu-metrics-global-utc0.md](</wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md>) | `补充 Pipelines 关联和 pipeline readiness raw 证据链接，将 dataset 页与新增上游血缘页打通。` |

### 本次修改的原因

`用户要求在无部分项目权限的情况下先把 pipeline 落到 wiki，并要求完整上游追溯到 ETL。唯一业务方向为 search，页面分类为 pipelines / datasets；本次使用 Hive / Dorado / Aeolus 只读证据，将 TTSA Shop Spu Metrics 的 target DM、product scenarios、product profile、shop perspective、shop delivery、ROI2、Toko order、closed-loop SPU、shop tag 等主事实支线编译为 overview pipeline，并把已核到的 ETL / ODS / Kafka / MySQL / LarkSheet 边界画入血缘图。`

### 本次修改的冲突点和解决方式

`冲突点一：pipeline template 默认要求 verified pipeline 不应存在未核 producer SQL，但用户本次明确要求权限不足时先落完整链路。因此页面状态写为 partial，血缘图追到 ETL / ODS 边界，同时把 ttmp_ecom view、ad_stats_etl dump producer SQL、shop tag 大支线等剩余权限 / 复杂度问题写入 SQL caveat。冲突点二：该 dataset 上游分支超过单图细粒度承载能力；解决方式是画 overview 级真实资产链路，不把所有维表和 CTE 展开，具体表页和细支线后续再补。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/datahub-ecom-datasets-pipeline-readiness-2026-08-18.md wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-shop-spu-metrics-global-utc0.md wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260818-134614-search raw/references/datahub-ecom-datasets-pipeline-readiness-2026-08-18.md wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-shop-spu-metrics-global-utc0.md wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md WIKI-LOG.md
```

## 2026-08-18-110048-search-ecom-datahub-datasets

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md` | [datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md](</raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `ads-one-dataset-prev-pso-dataset-pro.md` | [ads-one-dataset-prev-pso-dataset-pro.md](</wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md>) | `新增 DataHub Open Loop / PSO Dataset Pro 对应的 Aeolus dataset 页面，沉淀 dataset id、字段统计、source nodes、sync mode 和白皮书。` |
| `search-campaign-ad-stats-ot3-advertiser-timezone.md` | [search-campaign-ad-stats-ot3-advertiser-timezone.md](</wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md>) | `新增 DataHub Open Loop / Search Campaign Ad Stats 对应的 advertiser timezone dataset 页面，沉淀字段统计、SQL/table source set 和白皮书。` |
| `ground-control-revenue-dataset-1.md` | [ground-control-revenue-dataset-1.md](</wiki/search/datasets/ground-control-revenue-dataset-1.md>) | `新增 Ground Control Revenue mirror dataset 的 partial 页面，记录 Search Ads mirror id、source dataset id 和 read_role 权限 caveat。` |
| `search-shop-ads-shop-x-placement-global-utc0-sg.md` | [search-shop-ads-shop-x-placement-global-utc0-sg.md](</wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md>) | `新增 Closed Loop / Search Shop Ads Shop X Placement dataset 页面，沉淀字段统计、shop placement / shop tag / Toko / M10n source nodes 和白皮书。` |
| `search-shop-ads-placement-perspective-dataset.md` | [search-shop-ads-placement-perspective-dataset.md](</wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md>) | `新增 Closed Loop / Search Shop Ads Placement Perspective dataset 页面，沉淀字段统计和 SQL lineage source table set。` |
| `ttsa-shop-spu-metrics-global-utc0.md` | [ttsa-shop-spu-metrics-global-utc0.md](</wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md>) | `新增 Closed Loop / Search SPU Metrics 对应的 TTSA Shop Spu Metrics dataset 页面，沉淀字段统计和 SPU source table set。` |
| `shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md` | [shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md](</wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md>) | `新增 Shop M10n Shop Placement mirror dataset 的 partial 页面，记录 mirror / source dataset 和 read_role 权限 caveat。` |
| `shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md` | [shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md](</wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md>) | `新增 Shop M10n Overture mirror dataset 的 partial 页面，记录 mirror / source dataset 和 read_role 权限 caveat。` |
| `ttsa-delivery-realtime-dataset-new.md` | [ttsa-delivery-realtime-dataset-new.md](</wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md>) | `新增 Real time / Search Ads Delivery Realtime 对应的 TTSA Delivery Realtime dataset 页面，沉淀字段统计、ClickHouse source table 和小时级分区。` |
| `realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md` | [realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md](</wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md>) | `新增 Real time / Shop TR mirror dataset 的 partial 页面，记录 mirror / source dataset 和 read_role 权限 caveat。` |

### 本次修改的原因

`用户指出 DataHub Search Ads 左侧 Open Loop / Closed Loop / Real time 中电商侧 dataset 没有 wiki dataset 页面，而此前 WIKI-LOG 显示历史 ingest 只覆盖 Search Ads / Common dataset 及其模型底表。因此本次唯一业务方向仍为 search，分类为 datasets；使用 Aeolus resource search、dataset-model-info、dataset-fields 只读补证，将可唯一映射到 TTMP Search Ads (801258) 的缺失 DataHub dataset 入口沉淀到 wiki/search/datasets。`

### 本次修改的冲突点和解决方式

`冲突点一：截图 DataHub 展示名与 Aeolus canonical dataset name 不完全一致，例如 PSO Dataset Pro 对应 Ads One Dataset (prev PSO Dataset Pro)，Search SPU Metrics 对应 TTSA Shop Spu Metrics (Global,UTC0)。解决方式是 page title 使用 Aeolus canonical name，DataHub 分组和截图展示名写入 Caveat / 相关看板链接。冲突点二：多个 dataset 同名或近似名分布在 TTMP Search Ads、TTMP_Data、Non-China Monetization Data、SOMP 3M，本次按现有 search wiki 规则优先选择 TTMP Search Ads (801258) 下的 canonical / mirror dataset；mirror 源数据集无权限时页面标 partial / need access，不伪造模型和字段。冲突点三：Search Ads Model DIff(Hour,Gl...) 未通过 Aeolus search 唯一定位，本次只在 raw missing_evidence 记录，不新增页面；已有 Search Overture Stats 和 TTSA Model Diff V3_SG 不重复建页。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md wiki/search/datasets/ground-control-revenue-dataset-1.md wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260818-110048-search raw/references/datahub-ecom-open-closed-realtime-datasets-platform-check-2026-08-18.md wiki/search/datasets/ads-one-dataset-prev-pso-dataset-pro.md wiki/search/datasets/search-campaign-ad-stats-ot3-advertiser-timezone.md wiki/search/datasets/ground-control-revenue-dataset-1.md wiki/search/datasets/search-shop-ads-shop-x-placement-global-utc0-sg.md wiki/search/datasets/search-shop-ads-placement-perspective-dataset.md wiki/search/datasets/ttsa-shop-spu-metrics-global-utc0.md wiki/search/datasets/shop-m10n-shop-placement-perspective-utc0-global-tt-pangle-toko-1.md wiki/search/datasets/shop-m10n-overture-utc0-global-tiktok-pangle-toko-1.md wiki/search/datasets/ttsa-delivery-realtime-dataset-new.md wiki/search/datasets/realtime-shop-m10n-tr-roi2-data-utc0-global-tiktok-toko.md WIKI-LOG.md
```

## 2026-08-14-141246-search-dim-session-global-us-ttp

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dim-search-session-info-global-us-ttp-ingest-2026-08-14.md` | [dim-search-session-info-global-us-ttp-ingest-2026-08-14.md](</raw/references/dim-search-session-info-global-us-ttp-ingest-2026-08-14.md>) |
| `search-local-service-requirement-table-lineage-reingest-2026-07-29.md` | [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](</raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md>) |
| `search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md` | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](</raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `wiki/search/tables/dim-search-session-info-di-utc0.md` | [dim-search-session-info-di-utc0.md](</wiki/search/tables/dim-search-session-info-di-utc0.md>) | `按照 table template 重新 ingest ad_dim.dim_search_session_info_di_utc0：补准 Oceanus Global node xe0CbL2C、三机房 local task mapping（SG 304571239 / US-TTP 102418830 / EU-TTP2 100003842）、US-TTP zone=us 运维入口、SG->VA replica_sync caveat、SQL 直接上游、调度上游和 Search traffic 代表性下游。` |

### 本次修改的原因

`用户指出该表存在 Global 任务和 US-TTP 运维入口，上一版 wiki 只写 SG producer 与 US 待确认不完整。本次唯一业务方向为 search，页面分类为 tables；使用 Oceanus Global、Hive metadata、Dorado SG task/downstream 等平台只读证据重新编译表页，按 table-template 的 Global first 规则写主开发入口，并将 local task / 运维入口作为 caveat 和 raw 证据沉淀。`

### 本次修改的冲突点和解决方式

`冲突点是旧表页写“未核到 US-TTP local task”，但 Oceanus Global node xe0CbL2C 实际返回 US-TTP local task 102418830，且参数 zone=us。解决方式是以 Oceanus Global mapping 作为 canonical 开发 / local mapping 证据，更新表页三机房信息；同时保留 caveat：本次 direct US-TTP Dorado task get / data-outputs 因站点认证返回 AUTH_REQUIRED，因此 US-TTP 任务详情来自 Oceanus Global node，而不是 direct Dorado API。另一个冲突点是 US Hive metadata 的 producerDoradoTasks 混有下游消费任务与 DR 任务，本页明确不把它们当作 canonical producer。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/tables/dim-search-session-info-di-utc0.md WIKI-LOG.md
rg -n '102418830|xe0CbL2C|US-TTP|zone=us|AUTH_REQUIRED|304916917' wiki/search/tables/dim-search-session-info-di-utc0.md WIKI-LOG.md raw/references/dim-search-session-info-global-us-ttp-ingest-2026-08-14.md
git diff --check -- wiki/search/tables/dim-search-session-info-di-utc0.md WIKI-LOG.md raw/references/dim-search-session-info-global-us-ttp-ingest-2026-08-14.md
python3 scripts/ingest_check.py --finish-version 20260814-141246-search wiki/search/tables/dim-search-session-info-di-utc0.md WIKI-LOG.md
```

## 2026-08-13-111850-search-traffic-transfer-truncation-playbook

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-traffic-transfer-truncation-2026-08-13.md` | [playbook-traffic-transfer-truncation-2026-08-13.md](</raw/references/playbook-traffic-transfer-truncation-2026-08-13.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `wiki/search/playbooks/traffic-transfer-truncation.md` | [traffic-transfer-truncation.md](</wiki/search/playbooks/traffic-transfer-truncation.md>) | `新增 Search 流量数据传输截断 playbook，沉淀传输 / 同步型截断、数据集生产型截断、4 大流量数据集截断信息、US 机房 Search PV 截断对比、排障路径、开发套路、审查清单和历史复盘。` |

### 本次修改的原因

`用户明确要求将 raw 中沉淀的流量数据截断 playbook ingest 到 wiki。该知识只落在 search 业务 playbooks 分类：主题是 Search 流量侧因机房同步、跨机房 Join、DTS / Abase 传输和数据集生产阈值导致的截断排障、开发和审查规则，不涉及新增 table / dataset / pipeline 页面。来源证据来自已 import 到 raw/references 的 10 个 Lark Wiki 读取结果。`

### 本次修改的冲突点和解决方式

`冲突点是“截断”在材料中同时指传输 / 同步型截断和数据集生产型 UV / PV 截断。解决方式是新增“核心概念”先区分两类截断：传输型问题看 Adlog / Abase / DTS / RMQ / Joiner / ingestion_dc；生产型问题看数据集说明、Ground Truth 对比、UV 阈值和维度叉乘范围。另一个冲突点是容灾 / 多活讨论页只读取到大纲，keyword 导出失败，因此仅放入相关证据并标注未纳入正文结论。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks/traffic-transfer-truncation.md WIKI-LOG.md
rg -n '传输 / 同步型截断|4 大流量数据集|US 机房 Search PV|Global Join|TTP1 -> TTP2' wiki/search/playbooks/traffic-transfer-truncation.md WIKI-LOG.md
git diff --check -- wiki/search/playbooks/traffic-transfer-truncation.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260813-111850-search wiki/search/playbooks/traffic-transfer-truncation.md WIKI-LOG.md
```

## 2026-08-12-193858-search-fabric-playbook-tutorial-reshape

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `fabric-data-fabric-traffic-remodel-import-2026-08-12.md` | [fabric-data-fabric-traffic-remodel-import-2026-08-12.md](</raw/references/fabric-data-fabric-traffic-remodel-import-2026-08-12.md>) |
| `search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md` | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](</raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `wiki/search/playbooks/fabric.md` | [fabric.md](</wiki/search/playbooks/fabric.md>) | `将 Fabric playbook 从“Search 流量改造主流程”调整为教程型知识沉淀：正文主干保留 Data Fabric 产品边界、建模方法、分析主题 / 指标 / 性能优化、字段指标新增和通用审查；Search 流量数据集改造收敛到历史复盘案例。` |

### 本次修改的原因

`用户指出上一版 Fabric playbook 写得更像某个数据集改造需求，而期望是 playbook 知识沉淀教程；Search 流量数据集改造应作为一个真实需求案例放在历史复盘中。因此本次只重塑 wiki/search/playbooks/fabric.md 的内容层级，不新增 dataset/table/pipeline 页面。`

### 本次修改的冲突点和解决方式

`冲突点是 Fabric 是通用 Aeolus / Data Fabric 知识，但当前证据中最完整的落地案例是 Search 流量数据集改造。解决方式是：顶部核心教程只保留 Data Fabric 总览和可执行指标新增指南；Tech Design 继续作为证据，但其 Traffic / Intent / Ecom / Vertical 细节只放入历史复盘案例，不再作为开发套路主干。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks/fabric.md WIKI-LOG.md
rg -n 'Search 流量数据集改造|历史复盘|Data Fabric|分析主题|聚合物化|Tech Design' wiki/search/playbooks/fabric.md WIKI-LOG.md
git diff --check -- wiki/search/playbooks/fabric.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260812-193858-search wiki/search/playbooks/fabric.md WIKI-LOG.md
```

## 2026-08-12-193432-search-fabric-playbook

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `fabric-data-fabric-traffic-remodel-import-2026-08-12.md` | [fabric-data-fabric-traffic-remodel-import-2026-08-12.md](</raw/references/fabric-data-fabric-traffic-remodel-import-2026-08-12.md>) |
| `search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md` | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](</raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `wiki/search/playbooks/fabric.md` | [fabric.md](</wiki/search/playbooks/fabric.md>) | `新增 Fabric playbook，沉淀 Aeolus Data Fabric 产品边界、Search 流量数据集 Fabric 改造、纯广告指标新增流程、多事实表 / 主键 / 视图节点 / 验数 diff / DECC 和 cross-region caveat。` |

### 本次修改的原因

`用户明确要求根据 ingest 规则沉淀一个 Fabric playbook。当前证据来自已 import 的 Fabric 总览、Search 流量数据改造 Tech Design、纯广告指标添加指南，以及已有 Search Ads Traffic Metrics Fabric view 表页 / pipeline 证据；唯一业务方向为 search，页面分类为 playbooks。`

### 本次修改的冲突点和解决方式

`Fabric 是通用 Aeolus 能力，但本次可落地证据和真实改造需求都属于 Search 流量数据集，因此页面落在 wiki/search/playbooks/fabric.md，而不是新建跨业务 common playbook。Data Fabric 总览中的 Fabric 模型配置、分析主题、指标、聚合物化、冷热查询部分有若干二级教程链接未逐篇读取，本次只把已读取总览和 Search 改造文档写成 canonical 结论，未读二级链接不放到顶部核心教程。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks/fabric.md WIKI-LOG.md
rg -n 'Fabric|Data Fabric|纯广告指标|cross-region|sourceRegionInfos' wiki/search/playbooks/fabric.md raw/references/fabric-data-fabric-traffic-remodel-import-2026-08-12.md
git diff --check -- wiki/search/playbooks/fabric.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260812-193432-search wiki/search/playbooks/fabric.md WIKI-LOG.md
```

## 2026-08-12-191040-search-shuttle-mingap-dataset-retro

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `开发文档-adgap-pv-mingap-intent-filters-codex.md` | [开发文档-adgap-pv-mingap-intent-filters-codex.md](</raw/references/开发文档-adgap-pv-mingap-intent-filters-codex.md>) |
| `adgap-pv-mingap-intent-filters-NUq4dwf23otcT6x06qMlFeBkgeU.md` | [adgap-pv-mingap-intent-filters-NUq4dwf23otcT6x06qMlFeBkgeU.md](</raw/prds/adgap-pv-mingap-intent-filters-NUq4dwf23otcT6x06qMlFeBkgeU.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |
| `playbook-shuttle-latest-tutorials-2026-08-07.md` | [playbook-shuttle-latest-tutorials-2026-08-07.md](</raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `wiki/search/playbooks/shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `只在历史复盘中补充 adgap PV mingap 真实 Shuttle to dataset 踩坑：DECC 申请不能用 HDFS 工单替代，必须走 Shuttle template 的工单 / schema；routine dataset 依赖绑定报错或无数据时要核 sync status、dependency config 和上游 task ready。` |

### 本次修改的原因

`用户要求检查本地是否已有 mingap 开发文档，并把本次真实 Shuttle to 数据集需求中值得沉淀的增量内容 ingest 到 Shuttle playbook；用户明确要求新增内容只放在历史复盘部分。唯一业务方向为 search，最小触达页面为 wiki/search/playbooks/shuttle.md 和 WIKI-LOG.md。`

### 本次修改的冲突点和解决方式

`本地开发文档存在，但没有显式 Tech Design 线上链接；页面只列出 PRD、本地对话材料和 Dorado 节点只读链接。因此本次不伪造 Tech Design 来源，只把已核到的 mingap/Shuttle 案例证据和用户补充的真实踩坑写入历史复盘。Shuttle 主开发套路已包含 routine dataset 检查，本次不重复扩写主流程，避免页面变重。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks/shuttle.md WIKI-LOG.md
rg -n 'Tech Design|tech design|技术设计|设计文档|Design Doc|mingap|pv_min_gap|adgap' raw/references/开发文档-adgap-pv-mingap-intent-filters-codex.md raw/prds/adgap-pv-mingap-intent-filters-NUq4dwf23otcT6x06qMlFeBkgeU.md
rg -n 'DECC 工单不能走 HDFS|routine dataset 依赖绑定|updated: "2026-08-12"' wiki/search/playbooks/shuttle.md
python3 scripts/ingest_check.py --finish-version 20260812-191040-search wiki/search/playbooks/shuttle.md WIKI-LOG.md
```

## 2026-08-11-220026-search-playbook-docs-evidence-split

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-decc-source-integration-2026-08-11.md` | [playbook-decc-source-integration-2026-08-11.md](</raw/references/playbook-decc-source-integration-2026-08-11.md>) |
| `playbook-search-table-decc-sync-source-setting-2026-07-27.md` | [playbook-search-table-decc-sync-source-setting-2026-07-27.md](</raw/references/playbook-search-table-decc-sync-source-setting-2026-07-27.md>) |
| `playbook-datapi-2026-08-07.md` | [playbook-datapi-2026-08-07.md](</raw/references/playbook-datapi-2026-08-07.md>) |
| `playbook-etl.md` | [playbook-etl.md](</raw/references/playbook-etl.md>) |
| `playbook-dorado-hive-partition-sensor-2026-07-31.md` | [playbook-dorado-hive-partition-sensor-2026-07-31.md](</raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md>) |
| `playbook-shuttle-latest-tutorials-2026-08-07.md` | [playbook-shuttle-latest-tutorials-2026-08-07.md](</raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |
| `playbook-terminal-latest-tutorials-2026-08-07.md` | [playbook-terminal-latest-tutorials-2026-08-07.md](</raw/references/playbook-terminal-latest-tutorials-2026-08-07.md>) |
| `playbook-terminal-tables-by-bp-2026-08-07.md` | [playbook-terminal-tables-by-bp-2026-08-07.md](</raw/references/playbook-terminal-tables-by-bp-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `template/playbook-template.md` | [template/playbook-template.md](</template/playbook-template.md>) | `将页面顶部栏目从“相关文档链接（证据）”改为“信息/教程文档”，只放最核心的教程 / 手册 / 开发入口；在页面末尾新增“相关证据”栏目，集中放 raw、平台只读证据、案例复盘和二级补证。` |
| `wiki/search/playbooks/datapi.md` | [datapi.md](</wiki/search/playbooks/datapi.md>) | `顶部只保留 Data Service、DataPi 需求管理、Ticket Center 三个核心教程；raw 整合、DataPi 平台入口和 SOP 权限缺口移到页末相关证据。` |
| `wiki/search/playbooks/etl.md` | [etl.md](</wiki/search/playbooks/etl.md>) | `顶部只保留 Data Service 和 DataPi 需求管理两个核心教程；ETL 字段注册样例和 DataPi 上游补证 raw 移到页末相关证据。` |
| `wiki/search/playbooks/sensor.md` | [sensor.md](</wiki/search/playbooks/sensor.md>) | `顶部明确暂无已核到核心教程文档；Dorado task detail / sensor config 平台只读证据移到页末相关证据。` |
| `wiki/search/playbooks/shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `顶部只保留 Shuttle User Guide、产品使用说明、合规培训、Oncall Help 等核心教程；平台开发取证和例行数据集补证收至页末相关证据。` |
| `wiki/search/playbooks/terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `顶部只保留 DataTerminal New Update、One-Page 平台说明和 AIME 字段新增入口；Terminal 表清单、Search case 和 DECC raw 移到页末相关证据。` |
| `wiki/search/playbooks/decc.md` | [decc.md](</wiki/search/playbooks/decc.md>) | `顶部只保留 DECC 是什么、Quick Start、DES-HDFS 手册三个核心教程；自动检测、TTP <> NonTT、Search 表同步链路和 Terminal/AIME 关联收至页末相关证据。` |

### 本次修改的原因

`用户纠正：页面顶部不应该把所有证据都列表格链接，只应该连接最相关的核心信息 / 教程文档；其他材料应放到模板新增的页末相关证据部分。本次按该结构重新整理 search 业务下所有 playbook。`

### 本次修改的冲突点和解决方式

`冲突点是上一版“相关文档链接（证据）”把教程、raw、平台只读证据、案例复盘混在页面开头，虽然完整但过重。解决方式是拆成两层：顶部“信息/教程文档”服务快速执行，只保留 P0/P1 文档或入口；页末“相关证据”保留完整取证链路和二级补证，不丢信息。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin template/playbook-template.md wiki/search/playbooks/datapi.md wiki/search/playbooks/etl.md wiki/search/playbooks/sensor.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md wiki/search/playbooks/decc.md WIKI-LOG.md
rg -n '^## (相关文档链接（证据）|信息/教程文档|相关证据)' wiki/search/playbooks template/playbook-template.md
rg -n '^\| 文档 / 入口 \| 链接 \| 适用场景 \| 状态 / 备注 \|' wiki/search/playbooks template/playbook-template.md
rg -n '^\| 来源 \| raw 证据 \| 一级线上链接 \| 支撑内容 \| 状态 / 备注 \|' wiki/search/playbooks template/playbook-template.md
git diff --check -- template/playbook-template.md wiki/search/playbooks WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260811-220026-search template/playbook-template.md wiki/search/playbooks/datapi.md wiki/search/playbooks/etl.md wiki/search/playbooks/sensor.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md wiki/search/playbooks/decc.md WIKI-LOG.md
```

## 2026-08-11-214929-search-playbook-evidence-table

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-decc-source-integration-2026-08-11.md` | [playbook-decc-source-integration-2026-08-11.md](</raw/references/playbook-decc-source-integration-2026-08-11.md>) |
| `playbook-search-table-decc-sync-source-setting-2026-07-27.md` | [playbook-search-table-decc-sync-source-setting-2026-07-27.md](</raw/references/playbook-search-table-decc-sync-source-setting-2026-07-27.md>) |
| `playbook-datapi-2026-08-07.md` | [playbook-datapi-2026-08-07.md](</raw/references/playbook-datapi-2026-08-07.md>) |
| `playbook-etl.md` | [playbook-etl.md](</raw/references/playbook-etl.md>) |
| `playbook-dorado-hive-partition-sensor-2026-07-31.md` | [playbook-dorado-hive-partition-sensor-2026-07-31.md](</raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md>) |
| `playbook-shuttle-latest-tutorials-2026-08-07.md` | [playbook-shuttle-latest-tutorials-2026-08-07.md](</raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |
| `playbook-terminal-latest-tutorials-2026-08-07.md` | [playbook-terminal-latest-tutorials-2026-08-07.md](</raw/references/playbook-terminal-latest-tutorials-2026-08-07.md>) |
| `playbook-terminal-tables-by-bp-2026-08-07.md` | [playbook-terminal-tables-by-bp-2026-08-07.md](</raw/references/playbook-terminal-tables-by-bp-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `template/playbook-template.md` | [template/playbook-template.md](</template/playbook-template.md>) | `将 playbook 模板开头的“相关文档链接（证据）”从列表要求改为固定表格要求，列为：来源、raw 证据、一级线上链接、支撑内容、状态 / 备注。` |
| `wiki/search/playbooks/datapi.md` | [datapi.md](</wiki/search/playbooks/datapi.md>) | `将相关文档链接（证据）改成表格，并保留 DataPi / DataService 教程的 raw 证据、一级线上链接、支撑内容和读取状态。` |
| `wiki/search/playbooks/etl.md` | [etl.md](</wiki/search/playbooks/etl.md>) | `将相关文档链接（证据）改成表格，并拆出 ETL 字段注册样例与 DataPi 上游补证路径两类来源。` |
| `wiki/search/playbooks/sensor.md` | [sensor.md](</wiki/search/playbooks/sensor.md>) | `将相关文档链接（证据）改成表格，说明 Dorado Hive Partition Sensor 为平台只读证据且无单一 Lark 教程链接。` |
| `wiki/search/playbooks/shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `将相关文档链接（证据）改成表格，拆分 Shuttle 最新教程整合与平台开发取证两类来源。` |
| `wiki/search/playbooks/terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `将相关文档链接（证据）改成表格，拆分 Terminal 最新教程、Terminal 表清单和 DECC 教程整合三类来源。` |
| `wiki/search/playbooks/decc.md` | [decc.md](</wiki/search/playbooks/decc.md>) | `将相关文档链接（证据）改成表格，拆分 DECC 教程整合、Search 表 DECC 同步链路取证和 Terminal / AIME DECC 关联三类来源。` |

### 本次修改的原因

`用户明确指出 playbook 开头的“相关文档链接（证据）”不应是 bullet list，而应像 raw/references/playbook-decc-source-integration-2026-08-11.md 的“参考来源与读取状态”一样用表格列出链接。本次业务方向为 search，修改范围为 playbook 模板和 wiki/search/playbooks 下全部 playbook。`

### 本次修改的冲突点和解决方式

`冲突点是上一轮模板要求“列表给出所有参考链接”，导致所有 playbook 的证据区虽然信息完整但可读性不符合用户期望。解决方式是把模板改为固定五列表格，并将 datapi / etl / sensor / shuttle / terminal / decc 六个 playbook 的证据区统一转换为表格；不改动各 playbook 的业务结论、开发流程和审查清单。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin template/playbook-template.md wiki/search/playbooks/datapi.md wiki/search/playbooks/etl.md wiki/search/playbooks/sensor.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md wiki/search/playbooks/decc.md WIKI-LOG.md
rg -n '^## 相关文档链接（证据）' wiki/search/playbooks
rg -n '^\| 来源 \| raw 证据 \| 一级线上链接 \| 支撑内容 \| 状态 / 备注 \|' wiki/search/playbooks template/playbook-template.md
git diff --check -- template/playbook-template.md wiki/search/playbooks WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260811-214929-search template/playbook-template.md wiki/search/playbooks/datapi.md wiki/search/playbooks/etl.md wiki/search/playbooks/sensor.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md wiki/search/playbooks/decc.md WIKI-LOG.md
```

## 2026-08-11-214758-search-pipeline-click-relative-path

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-pipeline-full-lineage-log-etl-completion-2026-08-10.md` | [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](</raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md>) |
| `skills/atomic/pipeline-painting/SKILL.md` | [skills/atomic/pipeline-painting/SKILL.md](</skills/atomic/pipeline-painting/SKILL.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md` | [pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md](</wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md>) | `将血缘图 Mermaid click 目标从 /wiki/search/... 站点根路径改为相对当前 pipeline 页的 ../tables/... 和 ../datasets/...，并将 updated 日期改为 2026-08-11；未改变任何血缘节点、边或业务结论。` |

### 本次修改的原因

`用户反馈 wiki pipeline 页面血缘图中的内部链接点不开。本次选择 search_adengine_stats_sg 对应的一个 pipeline 页面做最小试改：业务方向为 search，分类为 pipelines；依据 pipeline-painting 的 Mermaid click 链接规则保留节点 click，但将路径改成更适合本地 Markdown / Obsidian wiki 渲染的相对路径。`

### 本次修改的冲突点和解决方式

`冲突点是现有模板示例和历史页面使用 /wiki/search/... 绝对根路径，满足“写了 click”的结构要求，但在部分本地 wiki 渲染环境中不能跳转。解决方式是本次只修正一个页面的 Mermaid click 目标为相对路径，作为可点击性试点；血缘取证、节点、边和证据链接均不变。若验证可用，再按同一规则批量修正其他 pipeline 页面和模板 / skill 生成规则。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md WIKI-LOG.md
rg -n 'click .*"/(wiki|raw)' wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md
rg -n 'click .*"\.\./(tables|datasets)' wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md
git diff --check -- wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260811-214749-search wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md WIKI-LOG.md
```

## 2026-08-11-214202-search-playbook-template-decc-final

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-decc-source-integration-2026-08-11.md` | [playbook-decc-source-integration-2026-08-11.md](</raw/references/playbook-decc-source-integration-2026-08-11.md>) |
| `playbook-search-table-decc-sync-source-setting-2026-07-27.md` | [playbook-search-table-decc-sync-source-setting-2026-07-27.md](</raw/references/playbook-search-table-decc-sync-source-setting-2026-07-27.md>) |
| `playbook-datapi-2026-08-07.md` | [playbook-datapi-2026-08-07.md](</raw/references/playbook-datapi-2026-08-07.md>) |
| `playbook-etl.md` | [playbook-etl.md](</raw/references/playbook-etl.md>) |
| `playbook-dorado-hive-partition-sensor-2026-07-31.md` | [playbook-dorado-hive-partition-sensor-2026-07-31.md](</raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md>) |
| `playbook-shuttle-latest-tutorials-2026-08-07.md` | [playbook-shuttle-latest-tutorials-2026-08-07.md](</raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |
| `playbook-terminal-latest-tutorials-2026-08-07.md` | [playbook-terminal-latest-tutorials-2026-08-07.md](</raw/references/playbook-terminal-latest-tutorials-2026-08-07.md>) |
| `playbook-terminal-tables-by-bp-2026-08-07.md` | [playbook-terminal-tables-by-bp-2026-08-07.md](</raw/references/playbook-terminal-tables-by-bp-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `wiki/search/playbooks/*.md` | [wiki/search/playbooks](</wiki/search/playbooks>) | `最终 checkpoint：DECC playbook 已新增，datapi / etl / sensor / shuttle / terminal / decc 六个 playbook 均已按新 playbook-template 在正文最前补齐“相关文档链接（证据）”，并复核核心栏目完整。` |

### 本次修改的原因

`保存包含新增 decc.md 的最终 ingest 版本。前一版 begin 时 decc.md 尚未存在，finish 路径集合不一致；本 checkpoint 使用最终路径集合重新 begin 并保存，确保本次“新增 DECC playbook + 更新所有 search playbook 模板结构”的结果可 rollback。`

### 本次修改的冲突点和解决方式

`无新的业务结论冲突。本块只作为最终 guard checkpoint，不改变下一条详细日志中的逐页说明。路径冲突的解决方式是重新以六个 playbook 页面和 WIKI-LOG.md 作为同一批路径 begin / finish。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks/datapi.md wiki/search/playbooks/etl.md wiki/search/playbooks/sensor.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md wiki/search/playbooks/decc.md WIKI-LOG.md
rg -n '^## 相关文档链接（证据）' wiki/search/playbooks
rg -n '^updated: "2026-08-11"' wiki/search/playbooks
git diff --check -- wiki/search/playbooks WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260811-214202-search wiki/search/playbooks/datapi.md wiki/search/playbooks/etl.md wiki/search/playbooks/sensor.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md wiki/search/playbooks/decc.md WIKI-LOG.md
```

## 2026-08-11-213956-search-playbook-template-decc

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-decc-source-integration-2026-08-11.md` | [playbook-decc-source-integration-2026-08-11.md](</raw/references/playbook-decc-source-integration-2026-08-11.md>) |
| `playbook-search-table-decc-sync-source-setting-2026-07-27.md` | [playbook-search-table-decc-sync-source-setting-2026-07-27.md](</raw/references/playbook-search-table-decc-sync-source-setting-2026-07-27.md>) |
| `playbook-datapi-2026-08-07.md` | [playbook-datapi-2026-08-07.md](</raw/references/playbook-datapi-2026-08-07.md>) |
| `playbook-etl.md` | [playbook-etl.md](</raw/references/playbook-etl.md>) |
| `playbook-dorado-hive-partition-sensor-2026-07-31.md` | [playbook-dorado-hive-partition-sensor-2026-07-31.md](</raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md>) |
| `playbook-shuttle-latest-tutorials-2026-08-07.md` | [playbook-shuttle-latest-tutorials-2026-08-07.md](</raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |
| `playbook-terminal-latest-tutorials-2026-08-07.md` | [playbook-terminal-latest-tutorials-2026-08-07.md](</raw/references/playbook-terminal-latest-tutorials-2026-08-07.md>) |
| `playbook-terminal-tables-by-bp-2026-08-07.md` | [playbook-terminal-tables-by-bp-2026-08-07.md](</raw/references/playbook-terminal-tables-by-bp-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `decc.md` | [decc.md](</wiki/search/playbooks/decc.md>) | `新增 DECC / DES-HDFS 表同步与合规工单 playbook，沉淀 DECC 平台概念、DES-HDFS 标准接入流程、表页取证流程、DECC data 名称不一致时的 Global catalog/edit 表结构链接规则、Terminal / AIME 边界、命令入口、审查清单和常见问题。` |
| `datapi.md` | [datapi.md](</wiki/search/playbooks/datapi.md>) | `按新 playbook-template 在正文最前新增“相关文档链接（证据）”，列出 DataPi raw 和最重要线上教程；更新时间改为 2026-08-11。` |
| `etl.md` | [etl.md](</wiki/search/playbooks/etl.md>) | `按新 playbook-template 在正文最前新增“相关文档链接（证据）”，列出 ETL / DataPi raw 和线上教程；更新时间改为 2026-08-11。` |
| `sensor.md` | [sensor.md](</wiki/search/playbooks/sensor.md>) | `按新 playbook-template 在正文最前新增“相关文档链接（证据）”，列出 Hive Partition Sensor raw 和平台证据来源；更新时间改为 2026-08-11。` |
| `shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `按新 playbook-template 在正文最前新增“相关文档链接（证据）”，列出 Shuttle 教程 raw、平台开发 raw 和一级线上来源；更新时间改为 2026-08-11。` |
| `terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `复核已符合新 playbook-template 的“相关文档链接（证据）”结构，本次随全量 playbook 模板对齐纳入检查范围。` |

### 本次修改的原因

`用户要求将 DECC playbook ingest 到 wiki，并根据新的 playbook-template 更新所有 wiki 中的 playbook。当前 wiki 只有 search 一个业务方向，触达范围为 wiki/search/playbooks 下 6 个 playbook 页面。本次从已落 raw 证据编译 DECC playbook，并为既有 datapi / etl / sensor / shuttle / terminal playbook 统一补齐或复核“相关文档链接（证据）”首段，保证每个 playbook 的 raw 证据和一级线上来源在页面开头可见。`

### 本次修改的冲突点和解决方式

`冲突点是不同 playbook 的来源格式不一致：有些来自 Lark 教程，有些来自平台只读排查，有些来自本地案例 raw。解决方式按新的 playbook-template 执行：每页首段优先列本地 raw 证据，再列最重要的一级线上链接；没有单一 Lark 文档的 sensor / 平台证据类页面，明确写为 Dorado / 平台只读证据来源，不伪造线上文档链接。DECC playbook 中不把 DES-RPC / DES-MQ / DES-TOS 细节混入 Hive 表同步主流程，只保留网关选择边界。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks WIKI-LOG.md
rg -n '^## 相关文档链接（证据）' wiki/search/playbooks
rg -n '^updated: "2026-08-11"' wiki/search/playbooks
git diff --check -- wiki/search/playbooks WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260811-213956-search wiki/search/playbooks WIKI-LOG.md
```

## 2026-08-11-213534-search-terminal-decc-aime

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-terminal-latest-tutorials-2026-08-07.md` | [playbook-terminal-latest-tutorials-2026-08-07.md](</raw/references/playbook-terminal-latest-tutorials-2026-08-07.md>) |
| `playbook-terminal-tables-by-bp-2026-08-07.md` | [playbook-terminal-tables-by-bp-2026-08-07.md](</raw/references/playbook-terminal-tables-by-bp-2026-08-07.md>) |
| `playbook-decc-source-integration-2026-08-11.md` | [playbook-decc-source-integration-2026-08-11.md](</raw/references/playbook-decc-source-integration-2026-08-11.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `新增“相关文档链接（证据）”章节，列出 Terminal / AIME / DECC 相关 raw 证据和一级线上来源；更新 DECC / AutoDeploy 小节，明确 Terminal 表开发必须通过 AIME 注册或更新 DECC 工单，避免绕过 Terminal 导致合规信息不同步；同步更新审查清单。` |

### 本次修改的原因

`用户明确要求使用 ingest 修改 wiki/search/playbooks/terminal.md，并补充 Terminal / AIME 已具备 DECC 工单申请注册功能。唯一业务方向为 search，页面分类为 playbooks。本次从已落 raw 的 Terminal 最新教程、Terminal 表清单和 DECC 教程整合材料编译到 Terminal playbook，强调 Terminal 平台必须和线上开发平台同步，涉及 DECC channel / AutoDeploy 的 Terminal 表开发不能绕过 AIME。`

### 本次修改的冲突点和解决方式

`旧页只写“Terminal 导入 DECC channel 需要 AutoDeploy”，容易被理解为 DECC 仍可绕过 Terminal 单独处理；用户补充的最新口径要求通过 AIME 注册 DECC 工单。解决方式是在不改变 Terminal 表命中规则、AIME 字段新增规则和 union all 复盘结论的前提下，收紧 DECC / AutoDeploy 小节和审查清单，明确 Dorado / Oceanus 仅用于只读核 producer、同步、lineage，不作为 Terminal 表的 DECC 注册入口。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin template/table-template.md template/playbook-template.md wiki/search/playbooks/terminal.md WIKI-LOG.md
rg -n '相关文档链接（证据）|AIME 注册|DECC 工单|catalog/edit|sourceRegionInfos' template/table-template.md template/playbook-template.md wiki/search/playbooks/terminal.md WIKI-LOG.md
git diff --check -- template/table-template.md template/playbook-template.md wiki/search/playbooks/terminal.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260811-213534-search template/table-template.md template/playbook-template.md wiki/search/playbooks/terminal.md WIKI-LOG.md
```

## 2026-08-10-160325-search-pipeline-layout-guard-pass

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-pipeline-full-lineage-log-etl-completion-2026-08-10.md` | [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](</raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `wiki/search/pipelines/*.md` | [wiki/search/pipelines](</wiki/search/pipelines>) | `最终 guard pass 记录：13 个 pipeline 血缘图已按减少箭头交叉原则完成 Mermaid 布局重排，详细逐页说明见下方 layout-readability 日志块。` |

### 本次修改的原因

`保存包含 WIKI-LOG.md 的最终 ingest 版本，确保本次 pipeline 血缘图布局调整通过项目 guard。`

### 本次修改的冲突点和解决方式

`无新的血缘事实冲突；本块只作为最终 guard pass 记录，不改变 pipeline 页的 SQL 血缘结论。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin template/pipeline-template.md wiki/search/pipelines WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260810-160325-search template/pipeline-template.md wiki/search/pipelines WIKI-LOG.md
```

## 2026-08-10-160227-search-pipeline-layout-final-checkpoint

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-pipeline-full-lineage-log-etl-completion-2026-08-10.md` | [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](</raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md>) |
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](</raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `wiki/search/pipelines/*.md` | [wiki/search/pipelines](</wiki/search/pipelines>) | `最终 checkpoint：13 个 search pipeline 页的 Mermaid 血缘图已按“主链路居中、旁路就近汇入、箭头尽量不交叉”原则重排；详细逐页修改见下一条 2026-08-10-155954 日志块。` |

### 本次修改的原因

`补齐 ingest guard 所需的最新 prepend 日志块，记录 pipeline 血缘图布局可读性调整已经进入最终检查状态。`

### 本次修改的冲突点和解决方式

`无新的血缘事实冲突；本 checkpoint 不改变下一条详细日志中的逐页说明，只用于保存最终 guard 版本。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin template/pipeline-template.md wiki/search/pipelines WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260810-160108-search template/pipeline-template.md wiki/search/pipelines WIKI-LOG.md
```

## 2026-08-10-155954-search-pipeline-layout-readability

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-pipeline-full-lineage-log-etl-completion-2026-08-10.md` | [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](</raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md>) |
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](</raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md` | [pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md](</wiki/search/pipelines/pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md>) | `重排 Mermaid 节点和边顺序，将国家维表旁路、search impression 分支和 PV 主链路按汇入点就近排列，减少到 dataset 的交叉箭头。` |
| `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md` | [pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md](</wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md>) | `将 Amazon ODS、creative info 和 vertical behavior 分支放到对应汇入层附近，降低横向穿插。` |
| `pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md` | [pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md](</wiki/search/pipelines/pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md>) | `把 ROI2 / shop roots 支线贴近 ROI2 汇入点，主 delivery model diff 链路保持居中下行。` |
| `pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md` | [pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md](</wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md>) | `按 billing、ad stats、Amazon、brand、affiliate 分支分层重排，减少多分支汇入 split 前的交叉。` |
| `pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md>) | `将 query BMQ 贴近 ad metric 汇入点，search impression / ecom 支线贴近 user metric，view 分支贴近 dataset。` |
| `pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md` | [pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md](</wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md>) | `按 ad metric、user metric 和 dataset view 三层重排支线，减少长斜线跨越主链路。` |
| `pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md>) | `保留 direct / transitive 血缘结论，仅重排 query、ad logs、search ODS 和 view 分支，使直接上游关系更贴近对应节点。` |
| `pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md` | [pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md>) | `将 CRM 与 query accumulate 支线放在 dataset 汇入层附近，主 delivery query 链路保持直下。` |
| `pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md` | [pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md>) | `将 query_info 支线贴近 main 汇入点，DIM 支线贴近 dataset 汇入点。` |
| `pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md` | [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md>) | `按 traffic、delivery、ecom 三个 dataset 输入分支重排，减少从上游直连 dataset 的交叉。` |
| `pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | [pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md>) | `将 query_info / doc / PV / L200D 放在 main 汇入层，将 category 和 brand mapping 放在 dataset 汇入层。` |
| `pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md` | [pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md](</wiki/search/pipelines/pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md>) | `将 HDFS campaign、mapping、global minute 支线按 minute 汇入点重排，主 HDFS stats -> hourly 链路保持直下。` |
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | `将 ad DIM、session/query intent、category 和 US/EU 同步支线按 adgap 汇入点附近重排，减少同步组周围交叉。` |

### 本次修改的原因

`用户要求血缘图的箭头尽量不要交叉，否则影响审阅可读性。本次唯一业务方向为 search，未新增平台事实取证，基于已 ingest 的 raw evidence 和既有 13 个 verified pipeline 页面，只调整 Mermaid 图的节点声明顺序与边声明顺序；同时更新 template/pipeline-template.md，将“主事实链路居中、旁路就近汇入、dataset 最后一层、箭头尽量不交叉”写入硬规则。`

### 本次修改的冲突点和解决方式

`本次不改变 SQL 血缘事实、不改 producer / direct upstream / transitive upstream 结论；冲突点是旧图按取证顺序堆叠节点，复杂支线容易远距离斜插主链路。解决方式是在不新增虚假节点、不删除真实资产、不改变边含义的前提下，按汇入层重排 Mermaid 节点和边。若 Mermaid 自动布局仍无法完全消除少量交叉，以主链路清晰和旁路就近为优先。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin template/pipeline-template.md wiki/search/pipelines WIKI-LOG.md
rg -n '^flowchart ' wiki/search/pipelines template/pipeline-template.md
git diff --check -- template/pipeline-template.md wiki/search/pipelines
python3 scripts/ingest_check.py --finish-version 20260810-160108-search template/pipeline-template.md wiki/search/pipelines WIKI-LOG.md
```

## 2026-08-10-154245-search-vertical-lineage-direct-upstream-fix

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-pipeline-full-lineage-log-etl-completion-2026-08-10.md` | [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](</raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md>) | `按 304618273 / 304569580 producer SQL 复核右侧血缘，将 dwd_overseas_search_overture_detail_daily_utc0 与 dwi_overseas_search_adengine_request_log_hourly 改为经 dwd_search_traffic_ad_stats_di_utc0 到 vertical ad metrics 的传递上游，而不是 304618273 的直接上游。` |

### 本次修改的原因

`用户指出 vertical pipeline 右侧血缘需要验证 dwd_overseas_search_overture_detail_daily_utc0 和 dwi_overseas_search_adengine_request_log_hourly 是否为 dwa_search_traffic_intent_vertical_ad_metrics_di_utc0 上游。本次用 Dorado task code 只读复核 304618273 和 304569580，确认两张表是 ad_dwd.dwd_search_traffic_ad_stats_di_utc0 的直接输入，因此是 vertical ad metrics 的传递上游，不是 304618273 的 SQL 直接读表。`

### 本次修改的冲突点和解决方式

`旧图使用泛化 ad logs -> dwd_search_traffic_ad_stats -> vertical ad metrics 表达，容易让读者误以为 overture detail 和 request log 直接连到 vertical ad metrics。本次在血缘图中显式新增 overture detail / request log 节点，边只连到 dwd_search_traffic_ad_stats_di_utc0；SQL 血缘中明确写出 direct upstream 与 transitive upstream 的区别。`

### 本次检查记录（可选）

```bash
bytedcli --json dorado task code --task-id 304618273 --region sg
bytedcli --json dorado task code --task-id 304569580 --region sg
python3 scripts/ingest_check.py --finish-version 20260810-154245-search wiki/search/pipelines WIKI-LOG.md
```

## 2026-08-10-152900-search-pipeline-full-lineage-log-etl

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-pipeline-full-lineage-log-etl-completion-2026-08-10.md` | [search-pipeline-full-lineage-log-etl-completion-2026-08-10.md](</raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md>) |
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](</raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md` | [pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md](</wiki/search/pipelines/pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md>) | `将 PV 分支上推到 ad core ETL / search impression ODS、PV detail、PV daily 与 LarkSheet country 同步根，并升级为 verified。` |
| `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md` | [pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md](</wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md>) | `补齐 ad core ETL ODS -> adlog view -> vertical behavior -> overture adengine stats -> Search Adengine DM / dataset 链路。` |
| `pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md` | [pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md](</wiki/search/pipelines/pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md>) | `补齐 delivery model diff 和 ROI2 health 两条分支的 ad logs / Overture / shop M10N / billing ETL 上游。` |
| `pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md` | [pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md](</wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md>) | `补齐 Overture bid、brand 和 affiliate commission 分支，上推到 ad stats ETL、billing Kafka / DB ODS、CPS charge / organic event logs。` |
| `pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md>) | `补齐 ecom intent ad/user metrics 的 ad logs、query BMQ、search impression ODS 和 ecom ETL 上游。` |
| `pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md` | [pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md](</wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md>) | `补齐 intent ad/user metrics 的 ad logs、query BMQ、search impression ODS 和 ecom ETL 上游。` |
| `pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md>) | `补齐 vertical ad/user metrics 与 vertical DM producer 链路，上推到 ad logs、query BMQ 和 search impression ODS。` |
| `pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md` | [pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md>) | `补齐 delivery query ad stats、query accumulate 和 CRM DIM 到 ad stats ETL / CRM ODS / query daily 根的链路。` |
| `pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md` | [pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md>) | `补齐 search traffic ad stats 到 ad logs、query BMQ 和 DIM ODS roots 的完整链路。` |
| `pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md` | [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md>) | `补齐 traffic metrics、ecom metrics 和 delivery view 三个 source node 的上游日志 / ETL 根。` |
| `pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | [pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md>) | `补齐 query daily、brand mapping 和 category result 支线；category result 标明为外部结果表 + HPSensor 分区边界。` |
| `pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md` | [pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md](</wiki/search/pipelines/pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md>) | `补齐 addebug HDFS / shell add-partition detail -> minute -> hourly -> dataset 的 ETL 链路。` |
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | `补齐 adgap / start position 的 ad core ETL、session intent、query category、US/EU 同步和 dataset 消费链路。` |

### 本次修改的原因

`用户要求 search pipeline ingest 的血缘必须完整上推到日志表或 ETL 链路，不能保持 partial，也不能停在 DWD / DIM / ODS / dataset backing table。本次唯一业务方向为 search，触达范围为 wiki/search/pipelines 下 13 个 pipeline 页面，并新增 raw/references/search-pipeline-full-lineage-log-etl-completion-2026-08-10.md 作为平台取证摘要。取证使用 Coral hive table dorado-tasks / lineage、Dorado task code、Coral search 和 table metadata，只做只读查询，没有执行线上写操作、回填、重跑、上线或审批。template/pipeline-template.md 同步收紧 HPSensor 规则：HPSensor 不能单独当 producer，必须同时核到外部落地来源类型才可作为 ETL 边界。`

### 本次修改的冲突点和解决方式

`旧 pipeline 页面把 DWD / DIM / direct input 或 HPSensor 当成可交付边界，并保留 partial caveat。新规则下这些都不能作为完成态，因此本轮重新从 pipeline 种子表批量追 producer SQL、lineage IN 和 Dorado task code，将主事实链路补到 ad core ETL ODS、ad stats ETL/BMQ、billing Kafka/DB ODS、search impression ODS/BMQ、LarkSheet 同步、HDFS shell add-partition 或外部结果表边界。brand_ads.ttsa_query_category_industry_cls_result 在 Coral lineage、dorado-tasks、Coral search 和 table metadata 中均无内部 SQL producer；本次不伪造成 SQL 链路，只在 TTSA Daily Query pipeline 中标明为外部结果表 + HPSensor 分区边界，并在 raw 中记录需 owner / 项目权限进一步确认内部算法来源。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/pipelines WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260810-144921-search wiki/search/pipelines WIKI-LOG.md
rg -n 'status: "partial"|partial|未追|缺口|TBD|TODO' wiki/search/pipelines
```

## 2026-08-10-144254-search-pipeline-final-checkpoint

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](</raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `WIKI-LOG.md` | [WIKI-LOG.md](</WIKI-LOG.md>) | `追加最终 checkpoint，记录 pipeline 血缘标准化与 evidence link cleanup 的最终检查版本。` |

### 本次修改的原因

`前一轮 link cleanup 修正了 pipeline 页面中的失效 evidence 链接，但 ingest guard 要求每次 finish 对 WIKI-LOG 只能 prepend 新块，不能混改已有日志块。本次只追加最终 checkpoint，确保最新保存版本对应一个通过 guard 的最终状态。`

### 本次修改的冲突点和解决方式

`无新的血缘结论变更；最终 pipeline 页面已无非真实 gap 节点，触达 pipeline 页面及本次新增日志块的本地链接审计为 0 个缺失。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/pipelines WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260810-144254-search wiki/search/pipelines WIKI-LOG.md
```

## 2026-08-10-144011-search-pipeline-evidence-link-cleanup

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `开发文档-search-adlog-fields-codex.md` | [开发文档-search-adlog-fields-codex.md](</raw/references/开发文档-search-adlog-fields-codex.md>) |
| `开发文档-adgap-pv-mingap-intent-filters-codex.md` | [开发文档-adgap-pv-mingap-intent-filters-codex.md](</raw/references/开发文档-adgap-pv-mingap-intent-filters-codex.md>) |
| `dwa-search-traffic-metrics-di-utc0-producer-304620016-sg-2026-07-30-latest.sql` | [dwa-search-traffic-metrics-di-utc0-producer-304620016-sg-2026-07-30-latest.sql](</raw/code/dwa-search-traffic-metrics-di-utc0-producer-304620016-sg-2026-07-30-latest.sql>) |
| `dwa-search-traffic-ecom-metrics-di-utc0-producer-304585842-sg-2026-07-29-latest.sql` | [dwa-search-traffic-ecom-metrics-di-utc0-producer-304585842-sg-2026-07-29-latest.sql](</raw/code/dwa-search-traffic-ecom-metrics-di-utc0-producer-304585842-sg-2026-07-29-latest.sql>) |
| `dm-search-delivery-ads-metrics-utc0-di-view-producer-307052044-sg-2026-07-29-latest.sql` | [dm-search-delivery-ads-metrics-utc0-di-view-producer-307052044-sg-2026-07-29-latest.sql](</raw/code/dm-search-delivery-ads-metrics-utc0-di-view-producer-307052044-sg-2026-07-29-latest.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md` | [pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md](</wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md>) | `将不存在的 adengine lineage raw 链接替换为当前仓库存在的 Search Adlog 开发文档证据。` |
| `pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md` | [pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md](</wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md>) | `删除当前仓库不存在的 Overture 历史 raw 证据链接，保留页面 partial caveat 和业务 PRD 来源。` |
| `pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md>) | `删除当前仓库不存在的 search-four traffic lineage raw 链接。` |
| `pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md` | [pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md](</wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md>) | `删除当前仓库不存在的 search-four traffic lineage raw 链接。` |
| `pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md>) | `删除当前仓库不存在的 search-four traffic lineage raw 链接。` |
| `pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md` | [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md>) | `将不存在的 upstream-lineage raw 链接替换为三个实际存在的 producer SQL 文件。` |
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | `将不存在的 adgap platform-check / PRD / pasted SQL 链接替换为当前存在的开发文档、PRD 和 SQL 文件。` |

### 本次修改的原因

`在完成 pipeline 血缘标准化后，finish 前本地链接审计发现本批 pipeline 页面存在若干历史 raw 证据链接已经不在当前仓库。为避免本次 ingest 产出继续保留失效证据链接，单独追加本次补正。唯一业务方向仍为 search，触达范围仍限定为 wiki/search/pipelines 与 WIKI-LOG.md。`

### 本次修改的冲突点和解决方式

`部分历史 lineage raw 文件当前仓库已不存在，无法在本轮直接恢复原证据文件。能找到替代证据的页面改链到实际存在的开发文档或 producer SQL；找不到替代证据的 Overture 历史 raw 链接删除，仅保留页面中的 partial caveat，不把缺失证据包装成已核事实。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/pipelines WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260810-144011-search wiki/search/pipelines WIKI-LOG.md
```

## 2026-08-10-143603-search-pipeline-log-etl-standard

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](</raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md>) |
| `datahub-common-datasets-table-platform-check-2026-07-26.md` | [datahub-common-datasets-table-platform-check-2026-07-26.md](</raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md>) |
| `datahub-common-datasets-platform-check-2026-07-26.md` | [datahub-common-datasets-platform-check-2026-07-26.md](</raw/references/datahub-common-datasets-platform-check-2026-07-26.md>) |
| `开发文档-search-adlog-fields-codex.md` | [开发文档-search-adlog-fields-codex.md](</raw/references/开发文档-search-adlog-fields-codex.md>) |
| `开发文档-adgap-pv-mingap-intent-filters-codex.md` | [开发文档-adgap-pv-mingap-intent-filters-codex.md](</raw/references/开发文档-adgap-pv-mingap-intent-filters-codex.md>) |
| `dwa-search-traffic-metrics-di-utc0-producer-304620016-sg-2026-07-30-latest.sql` | [dwa-search-traffic-metrics-di-utc0-producer-304620016-sg-2026-07-30-latest.sql](</raw/code/dwa-search-traffic-metrics-di-utc0-producer-304620016-sg-2026-07-30-latest.sql>) |
| `dwa-search-traffic-ecom-metrics-di-utc0-producer-304585842-sg-2026-07-29-latest.sql` | [dwa-search-traffic-ecom-metrics-di-utc0-producer-304585842-sg-2026-07-29-latest.sql](</raw/code/dwa-search-traffic-ecom-metrics-di-utc0-producer-304585842-sg-2026-07-29-latest.sql>) |
| `dm-search-delivery-ads-metrics-utc0-di-view-producer-307052044-sg-2026-07-29-latest.sql` | [dm-search-delivery-ads-metrics-utc0-di-view-producer-307052044-sg-2026-07-29-latest.sql](</raw/code/dm-search-delivery-ads-metrics-utc0-di-view-producer-307052044-sg-2026-07-29-latest.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md` | [pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md](</wiki/search/pipelines/pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md>) | `移除非真实 pv_gap 节点；将 PV 分支和 country larksheet ODS 明确为未追到日志表 / ETL 链路，保持 partial。` |
| `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md` | [pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md](</wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md>) | `保留主事实链路到 core ETL ODS / sensor 边界的结论；补充维表与 creative_info 分支未追到日志表 / ETL 链路的 partial 边界。` |
| `pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md` | [pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md](</wiki/search/pipelines/pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md>) | `移除非真实 health_gap 节点；将 model diff / ROI2 / 维表分支统一标记为未追到日志表 / ETL 链路。` |
| `pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md` | [pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md](</wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md>) | `保留主 bid / brand 链路已到 ODS ad_stats_etl / billing 等日志或 ETL 输入的结论；补充 affiliate commission 分支未展开，因此仍 partial。` |
| `pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md>) | `将 DWD / DIM / doc summary / view 直接输入改写为未逐支线追到日志表 / ETL 链路的 partial 边界。` |
| `pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md` | [pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md](</wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md>) | `将 DWD / DIM / doc summary / view 直接输入改写为未逐支线追到日志表 / ETL 链路的 partial 边界。` |
| `pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md>) | `移除非真实 dm_gap 节点；明确 DM producer SQL 未核到，view 分支也未追到日志表 / ETL 链路。` |
| `pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md` | [pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md>) | `删除空置 gap 样式；将 CRM DIM、query daily、delivery query ad stats 更上游标记为未追到日志表 / ETL 链路。` |
| `pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md` | [pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md>) | `删除空置 gap 样式；将 search ad stats、query info 和广告维表分支标记为未逐支线追到日志表 / ETL 链路。` |
| `pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md` | [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md>) | `将三条 source producer 直接读表分支改写为更上游日志表 / ETL / ODS / DR / ByteLake 未递归展开的 partial 边界。` |
| `pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | [pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md>) | `移除非真实 l200d_gap / category_gap 节点；明确 L200D、brand_ads 分类和其他直接输入未追到日志表 / ETL 链路。` |
| `pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md` | [pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md](</wiki/search/pipelines/pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md>) | `删除空置 gap 样式；将 minute source 和 DIM 输入改写为未追到日志表 / ETL 链路的 partial 边界。` |
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | `保留 ad log 主事实链路到 core ETL ODS / DWD 的结论；补充 session intent、query category 和 ad 维表分支未全量追到日志表 / ETL 链路，因此仍 partial。` |

### 本次修改的原因

`用户明确要求 ingest 修改 search 下所有 pipeline 血缘，使 pipeline 完成标准满足“必须追溯到日志表 / ETL 链路；其他情况均不行”。本次唯一业务方向为 search，触达范围限定为 wiki/search/pipelines 下 13 个 pipeline 页面，不扩散修改 table / dataset 页面。取证基于已有 raw lineage / producer SQL / Dorado / Aeolus / DataHub 摘要；本次没有执行线上写操作、回填、重跑、上线或审批。`

### 本次修改的冲突点和解决方式

`旧 pipeline 页面普遍把 DWD / ODS / DIM 或 dataset backing table 当作可接受上游深度，且部分图把“not yet traced”缺口画成了 Mermaid 实线节点。新模板要求只有追到日志表 / ETL 链路才算完整，因此本次删除非真实 gap 节点，把未核到关系全部移到 SQL caveat，并统一保持 partial。Overture 主 bid / brand 链路相对完整，保留其到 ODS ad_stats_etl / billing 等日志或 ETL 输入的结论，但 affiliate commission 分支未展开，仍不升级为 verified。审计中发现若干历史 raw 证据链接当前仓库已不存在；本次对触达 pipeline 页面改为链接实际存在的开发文档 / producer SQL / DataHub raw，无法定位替代文件的历史 Overture raw 仅保留页面既有 partial caveat，不新造证据。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/pipelines WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260810-143603-search wiki/search/pipelines WIKI-LOG.md
python3 scripts/ingest_check.py --begin wiki/search/pipelines WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260810-144011-search wiki/search/pipelines WIKI-LOG.md
```

## 2026-08-07-174747-search-datapi-terminal-shuttle-playbooks

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-datapi-2026-08-07.md` | [playbook-datapi-2026-08-07.md](</raw/references/playbook-datapi-2026-08-07.md>) |
| `playbook-terminal-tables-by-bp-2026-08-07.md` | [playbook-terminal-tables-by-bp-2026-08-07.md](</raw/references/playbook-terminal-tables-by-bp-2026-08-07.md>) |
| `playbook-terminal-latest-tutorials-2026-08-07.md` | [playbook-terminal-latest-tutorials-2026-08-07.md](</raw/references/playbook-terminal-latest-tutorials-2026-08-07.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |
| `playbook-shuttle-latest-tutorials-2026-08-07.md` | [playbook-shuttle-latest-tutorials-2026-08-07.md](</raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `datapi.md` | [datapi.md](</wiki/search/playbooks/datapi.md>) | `新增 DataPi / DataService 字段开发 playbook，把 P0 教程放在最前，沉淀 ad_log -> ETL -> Core Data -> DataService -> Crux 链路、四段分流依赖、工单 / DECC caveat、dimension_data / dimension_data_string / metrics_sata FAQ。` |
| `terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `在原 Terminal 表清单基础上补入最新 DataTerminal / AIME 教程，新增 AIME 字段透传、表达式字段、View / Column / Template、Pipeline / Base / Extend、DECC AutoDeploy、Search union all 列顺序复盘和审查清单。` |
| `shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `用最新 Shuttle 官方教程更新页面，删除“官方教程未授权读取”的旧 caveat，新增模板创建、即时查询、DECC / detection_uv 合规、Local / Global Table Query、routine dataset、Oncall debug 和常见问题。` |

### 本次修改的原因

`用户明确要求把 DataPi playbook ingest 到 wiki/playbooks 并命名为 datapi，同时要求对已有 terminal 和 shuttle 两个 playbook 上飞书搜索最新教程后 ingest 更新。当前相关页面都在 wiki/search/playbooks 下，因此本次唯一业务方向判定为 search。取证使用 bytedcli lark docs search / fetch、DataPi 平台教程、Terminal 官方教程、Shuttle 官方教程和本地 DataPi metadata query skill 说明；本次只读取证，没有执行线上写操作、审批、发布、重跑或回填。`

### 本次修改的冲突点和解决方式

`DataPi 资料中存在历史规则冲突：老 DataPi Metrics 手册说维度默认进入 dimension_data，新 DataService 全流程和维度指标变更 SOP 又提示维度不能加入 dimension_data。本次解决方式是把 dimension_data 结论降级为字段级核验问题，要求回到具体字段的 DataPi adlog、依赖检测、schema / octopus 工单、ETL 任务和下游 DataService / Crux 核验。DataPi SOP token FblOdkaUTo5GMIx1xWVlSz5Cgbb 当前无权限，已保留 caveat。Terminal 搜索中 case 文档仅作为二级证据，官方规则以 DataTerminal New Update 和 One-Page 为准。Shuttle 旧页面写官方教程正文未授权，本次已读取最新 User Guide、产品说明、合规培训、Oncall Help 和例行数据集教程，因此改为已读取教程。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/playbook-datapi-2026-08-07.md raw/references/playbook-terminal-tables-by-bp-2026-08-07.md raw/references/playbook-terminal-latest-tutorials-2026-08-07.md raw/references/playbook-shuttle-platform-development-2026-08-07.md raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md wiki/search/playbooks/datapi.md wiki/search/playbooks/terminal.md wiki/search/playbooks/shuttle.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260807-174747-search raw/references/playbook-datapi-2026-08-07.md raw/references/playbook-terminal-tables-by-bp-2026-08-07.md raw/references/playbook-terminal-latest-tutorials-2026-08-07.md raw/references/playbook-shuttle-platform-development-2026-08-07.md raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md wiki/search/playbooks/datapi.md wiki/search/playbooks/terminal.md wiki/search/playbooks/shuttle.md WIKI-LOG.md
```

## 2026-08-07-165624-search-playbook-final-version

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-dorado-hive-partition-sensor-2026-07-31.md` | [playbook-dorado-hive-partition-sensor-2026-07-31.md](</raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md>) |
| `playbook-etl.md` | [playbook-etl.md](</raw/references/playbook-etl.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `sensor.md` | [sensor.md](</wiki/search/playbooks/sensor.md>) | `新增 Dorado Hive Partition Sensor playbook。` |
| `etl.md` | [etl.md](</wiki/search/playbooks/etl.md>) | `新增 ETL 字段注册与取数 playbook。` |
| `shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `重构 Shuttle 平台 playbook，清空 FAQ 并写入 adgap Shuttle to 数据集复盘。` |
| `terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `作为 Terminal 平台功能沉淀页的最终文件名。` |

### 本次修改的原因

`用户要求 ingest sensor、etl，并将 Shuttle / Terminal 平台 playbook 收敛为短文件名。详细变更说明见下方同日 playbook ingest 记录。`

### 本次修改的冲突点和解决方式

`最终保存版本使用实际存在的 playbook 页面路径；rename 前路径不再作为 finish 路径。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md raw/references/playbook-etl.md raw/references/playbook-shuttle-platform-development-2026-08-07.md wiki/search/playbooks/sensor.md wiki/search/playbooks/etl.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260807-165624-search raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md raw/references/playbook-etl.md raw/references/playbook-shuttle-platform-development-2026-08-07.md wiki/search/playbooks/sensor.md wiki/search/playbooks/etl.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md WIKI-LOG.md
```

## 2026-08-07-165502-search-playbook-ingest-final-check

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-dorado-hive-partition-sensor-2026-07-31.md` | [playbook-dorado-hive-partition-sensor-2026-07-31.md](</raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md>) |
| `playbook-etl.md` | [playbook-etl.md](</raw/references/playbook-etl.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `sensor.md` | [sensor.md](</wiki/search/playbooks/sensor.md>) | `新增 Sensor playbook。` |
| `etl.md` | [etl.md](</wiki/search/playbooks/etl.md>) | `新增 ETL playbook。` |
| `shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `重构 Shuttle 平台 playbook，并清空 FAQ、改写历史复盘。` |
| `terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `作为 Terminal 平台 playbook 最终文件名。` |

### 本次修改的原因

`本条是最终 ingest checkpoint 记录；详细变更说明见下一条 2026-08-07-165502-search-playbook-ingest-sensor-etl-shuttle-terminal。`

### 本次修改的冲突点和解决方式

`rename 前文件未纳入 git-visible change，最终检查只使用实际存在的最终页面路径。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md raw/references/playbook-etl.md raw/references/playbook-shuttle-platform-development-2026-08-07.md wiki/search/playbooks/sensor.md wiki/search/playbooks/etl.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260807-165502-search raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md raw/references/playbook-etl.md raw/references/playbook-shuttle-platform-development-2026-08-07.md wiki/search/playbooks/sensor.md wiki/search/playbooks/etl.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md WIKI-LOG.md
```

## 2026-08-07-165502-search-playbook-ingest-sensor-etl-shuttle-terminal

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-dorado-hive-partition-sensor-2026-07-31.md` | [playbook-dorado-hive-partition-sensor-2026-07-31.md](</raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md>) |
| `playbook-etl.md` | [playbook-etl.md](</raw/references/playbook-etl.md>) |
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `sensor.md` | [sensor.md](</wiki/search/playbooks/sensor.md>) | `新增 Dorado Hive Partition Sensor playbook，沉淀 sensor 等待任务识别、等待表 / 分区 / storageRegion 判断、调度地区与业务地区区分、失败或超时排查路径，并写入 task 307451139 案例。` |
| `etl.md` | [etl.md](</wiki/search/playbooks/etl.md>) | `新增 ETL 字段注册与取数 playbook，沉淀 xxx_etl 上游字段开发时的 DataPi adlog / dimension / metric / expression / lineage 核验流程，并写入 is_local_intent 样例边界。` |
| `shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `由原 Shuttle 平台页重命名为 shuttle.md；清空常见问题内容；将开发套路拆成 Shuttle 产品使用、TTP 合规取数、Shuttle 中间表 / 输出到数据集、任务结果排查、多 Region 对账、查询库表权限 / 队列资源检查等方法；历史复盘改为本次 adgap Shuttle to 数据集案例流程和教程链接。` |
| `terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `由原 Terminal 平台页重命名为 terminal.md；内容保持为 Terminal 字段开发入口，后续 Terminal 平台功能相关沉淀统一写入该页。` |

### 本次修改的原因

`用户明确要求 ingest 几个 playbook 页面，并要求 wiki/playbooks 下 Shuttle 和 Terminal 平台功能页使用短文件名 shuttle / terminal。当前仓库唯一相关业务目录为 wiki/search，因此本次唯一业务方向判定为 search。sensor 和 etl 均已有 raw reference，可直接编译为 search playbook；Shuttle 已有页面但需要按本次需求重构开发方法、清空 FAQ，并把 adgap Shuttle to 数据集案例写入历史复盘。`

### 本次修改的冲突点和解决方式

`此前 Shuttle / Terminal 的 wiki 文件名偏需求或字段开发场景，不适合作为长期平台功能入口。本次将文件名收敛为 shuttle.md 和 terminal.md，并同步替换 WIKI-LOG 中旧路径，避免后续检索分叉。Shuttle 官方教程链接当前账号未授权读取正文，本次不编造教程内容，只沉淀已核到的平台入口、截图目录、bytedcli Shuttle 能力和 adgap 案例证据，并在页面中保留教程链接作为人工补证入口。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md raw/references/playbook-etl.md raw/references/playbook-shuttle-platform-development-2026-08-07.md wiki/search/playbooks/sensor.md wiki/search/playbooks/etl.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260807-165502-search raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md raw/references/playbook-etl.md raw/references/playbook-shuttle-platform-development-2026-08-07.md wiki/search/playbooks/sensor.md wiki/search/playbooks/etl.md wiki/search/playbooks/shuttle.md wiki/search/playbooks/terminal.md WIKI-LOG.md
```

## 2026-08-07-145359-terminal-scope-cleanup

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-terminal-tables-by-bp-2026-08-07.md` | [playbook-terminal-tables-by-bp-2026-08-07.md](</raw/references/playbook-terminal-tables-by-bp-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `删除“当前 search wiki 已有并已纳入 Terminal 判断的表页”列表、常见问题和历史复盘；保留全量 Terminal 表清单，并把 Terminal / AIME 入口表述调整为开发信息和流程约束，明确 agent 默认不主动打开平台、不提交字段变更、不执行线上写操作。` |

### 本次修改的原因

`用户要求收窄 Terminal playbook：既然全量 Terminal 表清单已经在 playbook 中保留，就不再单独维护当前 search wiki 命中表页列表；常见问题和历史复盘等到真实开发遇到案例后再增量 ingest。Terminal / AIME 是字段开发必须参考的入口信息和流程约束，不应写成 agent 自己主动打开平台或执行线上操作。`

### 本次修改的冲突点和解决方式

`上一版 playbook 同时包含全量清单和当前 search wiki 已命中表页列表，信息重复且容易造成后续维护分叉；本次删除局部命中列表，只保留全量清单和 tag 判断规则。上一版 FAQ / 复盘属于预置经验，本次按用户要求删除，待后续真实开发案例再补。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks/terminal.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260807-145359-search wiki/search/playbooks/terminal.md WIKI-LOG.md
```

## 2026-08-07-145046-shuttle

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-shuttle-platform-development-2026-08-07.md` | [playbook-shuttle-platform-development-2026-08-07.md](</raw/references/playbook-shuttle-platform-development-2026-08-07.md>) |
| `开发文档-adgap-pv-mingap-intent-filters-codex.md` | [开发文档-adgap-pv-mingap-intent-filters-codex.md](</raw/references/开发文档-adgap-pv-mingap-intent-filters-codex.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `shuttle.md` | [shuttle.md](</wiki/search/playbooks/shuttle.md>) | `新增 Shuttle to Dataset 开发 playbook，沉淀 Shuttle 官网 / 教程入口、project/template/task/queue 判断路径、跨机房合规取数审查清单、FAQ 和 adgap PV mingap 案例。` |

### 本次修改的原因

`用户要求沉淀 Shuttle 相关平台知识，并明确当前 adgap PV mingap 与意图筛选需求实际涉及 Shuttle to dataset。当前仓库只有 wiki/search 业务目录，且案例、数据集和开发文档均属于 search，因此本次唯一业务方向判定为 search。取证中用 bytedcli aeolus shuttle 读取了 Shuttle project/template/task/queue 能力和模板 996571 / task 3769065 的状态，确认该需求除了普通 Aeolus dataset / 看板开发外，还涉及 Shuttle 模板、DECC schema、多 region 执行和合规审核。`

### 本次修改的冲突点和解决方式

`用户提供的 Arcosite 教程链接当前通过命令行和 arcosite kb API 只能拿到 SSO / unauthorized，不能直接读取正文；本次不编造教程内容，只记录教程线上链接和未授权 caveat。官网链接直接 GET 只能拿到 Aeolus 前端壳，但结合用户截图可确认 Shuttle 教程目录存在。本次可验证的核心结论来自 bytedcli shuttle help、project list、queue get、template get、task get 和 task result；SG 失败原因仅写成排查线索，不把 SG deccSchemaId 为空单独定为根因。dataset-template 仅增加 Shuttle 检查点，不改变既有 dataset 页面成品结构。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/playbook-shuttle-platform-development-2026-08-07.md wiki/search/playbooks/shuttle.md WIKI-LOG.md template/dataset-template.md
python3 scripts/ingest_check.py --finish-version 20260807-145046-search raw/references/playbook-shuttle-platform-development-2026-08-07.md wiki/search/playbooks/shuttle.md WIKI-LOG.md template/dataset-template.md
```

## 2026-08-07-144314-terminal

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-terminal-tables-by-bp-2026-08-07.md` | [playbook-terminal-tables-by-bp-2026-08-07.md](</raw/references/playbook-terminal-tables-by-bp-2026-08-07.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `terminal.md` | [terminal.md](</wiki/search/playbooks/terminal.md>) | `新增 Terminal 字段开发 playbook，沉淀老入口、AIME 入口、开发套路、审查清单、FAQ 和 98 张 Terminal 用户面向表清单。` |
| `dim-adengine-creative-analytics-df-utc0.md` | [dim-adengine-creative-analytics-df-utc0.md](</wiki/search/tables/dim-adengine-creative-analytics-df-utc0.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-crm-cdl-advertiser-df-utc0.md` | [dim-crm-cdl-advertiser-df-utc0.md](</wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-overseas-ad.md` | [dim-overseas-ad.md](</wiki/search/tables/dim-overseas-ad.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-overseas-advertiser.md` | [dim-overseas-advertiser.md](</wiki/search/tables/dim-overseas-advertiser.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-overseas-creative-product-relation-utc0.md` | [dim-overseas-creative-product-relation-utc0.md](</wiki/search/tables/dim-overseas-creative-product-relation-utc0.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-overseas-creative.md` | [dim-overseas-creative.md](</wiki/search/tables/dim-overseas-creative.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-overseas-inventory-type.md` | [dim-overseas-inventory-type.md](</wiki/search/tables/dim-overseas-inventory-type.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-overseas-pub-app.md` | [dim-overseas-pub-app.md](</wiki/search/tables/dim-overseas-pub-app.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-overseas-pub-country-code-relation-utc0.md` | [dim-overseas-pub-country-code-relation-utc0.md](</wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dim-overseas-pub-exchange-rate.md` | [dim-overseas-pub-exchange-rate.md](</wiki/search/tables/dim-overseas-pub-exchange-rate.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md` | [dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md](</wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dwa-overseas-overture-stats-creative-daily-split.md` | [dwa-overseas-overture-stats-creative-daily-split.md](</wiki/search/tables/dwa-overseas-overture-stats-creative-daily-split.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dwa-search-delivery-adengine-stats-di-utc0.md` | [dwa-search-delivery-adengine-stats-di-utc0.md](</wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dwd-adengine-ad-log-hi-utc0-view.md` | [dwd-adengine-ad-log-hi-utc0-view.md](</wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dwd-overseas-log-ad-core-etl-pb-hourly.md` | [dwd-overseas-log-ad-core-etl-pb-hourly.md](</wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dwd-overseas-search-stats-hourly.md` | [dwd-overseas-search-stats-hourly.md](</wiki/search/tables/dwd-overseas-search-stats-hourly.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md` | [dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md](</wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |
| `ods-overseas-log-ad-core-etl-pb-amazon-hourly.md` | [ods-overseas-log-ad-core-etl-pb-amazon-hourly.md](</wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md>) | `命中 Terminal 清单，补 terminal tag、updated 日期和 raw 证据链接。` |

### 本次修改的原因

`用户要求将 Terminal 平台老入口、AIME 字段新增入口和 terminal_tables_by_bp.md 的 98 张用户面向表沉淀为后续字段 / 维度 / 指标开发 playbook，并要求当前 wiki 中已存在且命中 Terminal 清单的表页打上 terminal tag。当前仓库只有 wiki/search 一个业务方向，因此本次 ingest 唯一业务方向判定为 search；playbook 落在 wiki/search/playbooks，表页只更新 wiki/search/tables 中与 raw 清单完整 db.table 精确匹配的 18 张。template/table-template.md 也同步增加 Terminal tag 判定和 Terminal / AIME 优先开发入口规则。`

### 本次修改的冲突点和解决方式

`用户消息中 tag 写法出现拼写误写，本次按平台名称统一规范为 terminal，避免后续 tag 分裂。Terminal 清单覆盖多个 BP，但 AGENTS 要求一次 ingest 只修改一个业务方向；当前 wiki 仅有 search 业务目录，因此本次只更新 search wiki，其他未存在表页不创建 stub，只在 playbook 全量清单中保留。Dorado / Oceanus 仍可用于只读核 producer、同步和 lineage，但 Terminal 命中表的字段开发入口以 Terminal / AIME 为准。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/playbooks/terminal.md wiki/search/tables/dim-adengine-creative-analytics-df-utc0.md wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md wiki/search/tables/dim-overseas-ad.md wiki/search/tables/dim-overseas-advertiser.md wiki/search/tables/dim-overseas-creative-product-relation-utc0.md wiki/search/tables/dim-overseas-creative.md wiki/search/tables/dim-overseas-inventory-type.md wiki/search/tables/dim-overseas-pub-app.md wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md wiki/search/tables/dim-overseas-pub-exchange-rate.md wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md wiki/search/tables/dwa-overseas-overture-stats-creative-daily-split.md wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md wiki/search/tables/dwd-overseas-search-stats-hourly.md wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md WIKI-LOG.md template/table-template.md raw/references/terminal-tables-by-bp-2026-08-07.md
python3 scripts/ingest_check.py --finish-version 20260807-144045-search wiki/search/playbooks/terminal.md wiki/search/tables/dim-adengine-creative-analytics-df-utc0.md wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md wiki/search/tables/dim-overseas-ad.md wiki/search/tables/dim-overseas-advertiser.md wiki/search/tables/dim-overseas-creative-product-relation-utc0.md wiki/search/tables/dim-overseas-creative.md wiki/search/tables/dim-overseas-inventory-type.md wiki/search/tables/dim-overseas-pub-app.md wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md wiki/search/tables/dim-overseas-pub-exchange-rate.md wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md wiki/search/tables/dwa-overseas-overture-stats-creative-daily-split.md wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md wiki/search/tables/dwd-overseas-search-stats-hourly.md wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md WIKI-LOG.md template/table-template.md raw/references/terminal-tables-by-bp-2026-08-07.md
python3 - <<'PY'
# coverage audit: Terminal raw exact-title matches in wiki/search/tables must have terminal tag and evidence link
PY
```

## 2026-08-07-104708-is-local-intent-datapi-dimension

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `playbook-etl.md` | [playbook-etl.md](</raw/references/playbook-etl.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `is-local-intent.md` | [is-local-intent.md](</wiki/search/dimensions/core/is-local-intent.md>) | `新增 is_local_intent 核心维度页，仅沉淀当前已核实的 DataPi adlog 字段、投后广告数据维度、ad_core_etl 绑定、ByteIO 分流和工单信息；不预写未来下游表或数据集。` |

### 本次修改的原因

`用户要求先 ingest is_local_intent 字段的当前真实信息，并明确后续下游表 / 数据集会随需求开发再补。本次业务方向唯一判定为 search；维度落在 dimensions/core，因为 is_local_intent 是 intent 类主要业务下钻维度，维护类型判定为 shared_core。本次从 raw/references/playbook-etl.md 编译 DataPi 查询结果到 wiki，只记录 DataPi 已登记 / 已上线 / 已绑定信息。`

### 本次修改的冲突点和解决方式

`此前开发文档和 dataset / pipeline 页面中曾把 is_local_intent 作为未来需求字段或待确认 source node 描述；本次不修改这些开发页面，也不把未来 Search Overture / Search Adengine 等消费资产写成已上线事实。字段页明确写成当前只核到 DataPi adlog、DataPi 维度、ad_core_etl 数据源绑定和分流 lineage；具体下游 Hive 表、Aeolus dataset、DataHub 看板待真实开发接入后再补。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/dimensions/core/is-local-intent.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260807-104820-search wiki/search/dimensions/core/is-local-intent.md WIKI-LOG.md
```

## 2026-08-06-211041-search-adengine-lineage-deepening

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-adengine-stats-lineage-deepening-2026-08-06.md` | [search-adengine-stats-lineage-deepening-2026-08-06.md](</raw/references/search-adengine-stats-lineage-deepening-2026-08-06.md>) |
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](</raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md` | [pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md](</wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md>) | `重写 Search Adengine Stats 主链路血缘，把 vertical_behavior 上游补到 dwd_adengine_ad_log_hi_utc0_view、core ETL pb DWD/DWI/ODS 和 sensor / 权限边界，并给新增表页加 Mermaid click 关联。` |
| `dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md` | [dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md](</wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md>) | `新增 DWA vertical behavior 表页，记录 Global HSQL producer、GLOBAL DWI 上游、同步任务摘要和 DECC sourceRegionInfos caveat。` |
| `dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md` | [dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md](</wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md>) | `新增 DWI vertical behavior 表页，记录直接读取 adengine ad log view 的 producer SQL 关系。` |
| `dwd-adengine-ad-log-hi-utc0-view.md` | [dwd-adengine-ad-log-hi-utc0-view.md](</wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md>) | `新增 adengine ad log view 表页，记录 raw ad event 字段层、DWD core branch 与 Amazon branch。` |
| `dwd-overseas-log-ad-core-etl-pb-hourly.md` | [dwd-overseas-log-ad-core-etl-pb-hourly.md](</wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md>) | `新增 DWD core ETL pb hourly 表页，记录 0-4 split upstream 和 ad log view downstream。` |
| `dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md` | [dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md](</wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md>) | `新增 core ETL pb split 表页，记录 src split、dedup split、inventory/app 维表输入。` |
| `dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md` | [dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md](</wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md>) | `新增 src split 表页，记录直接读取 SG BTS ODS 和 sensor / 权限边界。` |
| `dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md` | [dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md](</wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md>) | `新增 dedup unique id split 表页，记录直接读取 SG BTS ODS 和进入 core split 的关系。` |
| `ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md` | [ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md](</wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md>) | `新增 SG BTS ODS 边界表页，记录 HPSensor / FSSensor 和 304643184 权限边界。` |
| `ods-overseas-log-ad-core-etl-pb-amazon-hourly.md` | [ods-overseas-log-ad-core-etl-pb-amazon-hourly.md](</wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md>) | `新增 Amazon ODS branch 表页，记录其作为 adengine ad log view UNION ALL 来源之一。` |

### 本次修改的原因

`用户要求把上一轮探查到的 Search Adengine Stats 深层血缘正式 ingest 到对应 pipeline wiki，并新增 / 关联链路上的表 wiki。业务方向唯一判定为 search；本次使用 Dorado task list/get/upstream 和 producer SQL 重新取证，确认主链路可从 ad_dwa.dwa_adengine_vertical_behavior_multi_dimension_1h_hi_utc0 上推到 ad_dwd.dwd_adengine_ad_log_hi_utc0_view，再到 ad_dwd/dwi/ad_ods core ETL pb 表和 sensor / 权限边界。`

### 本次修改的冲突点和解决方式

`旧 pipeline 只停在 vertical_behavior 层，导致 Search Adengine Stats 主链路和已存在的 adgap ad log ODS/DWD 链路割裂。本次不复用 adgap pipeline 页面承载 Search Adengine 结论，而是在 Search Adengine 自己的 pipeline 中补齐主事实上游，并为新增节点创建 table 页面。304643184 在 upstream 中可见但当前账号无项目权限，页面明确写成权限边界和下一步人工方向；泛广告维表与 creative_info 分支未继续上推，因此 pipeline 状态保持 partial。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260806-211041-search wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md wiki/search/tables/dwa-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md wiki/search/tables/dwi-adengine-vertical-behavior-multi-dimension-1h-hi-utc0.md wiki/search/tables/dwd-adengine-ad-log-hi-utc0-view.md wiki/search/tables/dwd-overseas-log-ad-core-etl-pb-hourly.md wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-split-hi-utc0.md wiki/search/tables/dwi-overseas-log-ad-core-etl-pb-src-split-hi-utc0.md wiki/search/tables/dwi-overseas-ad-core-etl-dup-unique-id-split-hi-utc0.md wiki/search/tables/ods-overseas-log-ad-core-etl-pb-sg-bts-hi-utc0.md wiki/search/tables/ods-overseas-log-ad-core-etl-pb-amazon-hourly.md WIKI-LOG.md
```

## 2026-08-06-204831-search-overture-creative-hour-lineage-correction

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-overture-creative-hour-lineage-correction-2026-08-06.md` | [search-overture-creative-hour-lineage-correction-2026-08-06.md](</raw/references/search-overture-creative-hour-lineage-correction-2026-08-06.md>) |
| `search-overture-stats-lineage-ingest-2026-08-05.md` | [search-overture-stats-lineage-ingest-2026-08-05.md](</raw/references/search-overture-stats-lineage-ingest-2026-08-05.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md` | [pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md](</wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md>) | `重画 / 改写 Overture bid 分支局部血缘，明确 ad_dwd.dwd_overseas_overture_adjusted_bid_event_cost_utc0 与 ad_dwa.dwa_overseas_overture_creative_hour_stats_hourly 是进入 bid daily 的并行 sibling 输入，不是上下游关系。` |
| `dwa-overseas-overture-creative-hour-stats-hourly.md` | [dwa-overseas-overture-creative-hour-stats-hourly.md](</wiki/search/tables/dwa-overseas-overture-creative-hour-stats-hourly.md>) | `补充 producer SQL / Dorado upstream 纠错 caveat：本表直接上游只有 event full views + dim_overseas_ad_hourly，不读取 adjusted bid cost。` |
| `dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md` | [dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md](</wiki/search/tables/dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md>) | `补充本表同时读取 adjusted bid cost 与 creative hour stats 两个 sibling 分支的说明，避免误画成 adjusted bid cost -> creative hour stats。` |

### 本次修改的原因

`用户指出 wiki 中将 dwa_overseas_overture_creative_hour_stats_hourly 的上游理解为 dwd_overseas_overture_adjusted_bid_event_cost_utc0 是错误血缘，要求重新 ingest 修改。业务方向唯一判定为 search；本次用 Dorado task code 和 task upstream 复核 250018719 / 250023936，确认 creative hour stats 直接上游是 dwd_overseas_overture_event_log_hourly_full_view、dwd_overseas_overture_event_log_amazon_hourly_full_view、dim_overseas_ad_hourly，而 adjusted bid cost 与 creative hour stats 都是一跳进入 bid daily 的 sibling 输入。`

### 本次修改的冲突点和解决方式

`旧 pipeline 图没有显式画出 adjusted bid cost -> creative hour stats 的边，但节点位置和 SQL 文字容易让两条分支被读成上下游。本次不扩大重写整条 Search Overture 链路，只在 pipeline 图节点文案、SQL 血缘和两张直接相关表页中补充 negative evidence 和 sibling 关系说明；保留其他 DES-HDFS / Amazon caveat。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md wiki/search/tables/dwa-overseas-overture-creative-hour-stats-hourly.md wiki/search/tables/dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260806-204831-search wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md wiki/search/tables/dwa-overseas-overture-creative-hour-stats-hourly.md wiki/search/tables/dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md WIKI-LOG.md
```

## 2026-08-06-104727-search-overture-sync-decc-followup

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-overture-stats-lineage-ingest-2026-08-05.md` | [search-overture-stats-lineage-ingest-2026-08-05.md](</raw/references/search-overture-stats-lineage-ingest-2026-08-05.md>) |
| `search-overture-stats-sync-decc-followup-2026-08-06.md` | [search-overture-stats-sync-decc-followup-2026-08-06.md](</raw/references/search-overture-stats-sync-decc-followup-2026-08-06.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `search-overture-stats-sg.md` | [search-overture-stats-sg.md](</wiki/search/datasets/search-overture-stats-sg.md>) | `补充主事实表 Oceanus Global node、distcp 304295327 检查结果和 DECC 不适用结论。` |
| `pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md` | [pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md](</wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md>) | `补充四个 DES-HDFS sourceRegionInfos / DECC data link 结论，并删除 DECC 笼统待补证描述。` |
| `wiki/search/tables/*.md` | [tables](</wiki/search/tables>) | `批量清理上次 Overture ingest 表页中的 DECC 模板化 caveat：DES-HDFS 表写入 sourceRegionInfos 和 DECC link；distcp 表写 DECC 不适用；普通 Global producer 表写已读 metadata 无 sourceRegionInfos；无 producer 页写明已尝试入口和下一步人工方向。` |

### 本次修改的原因

`用户指出上次 Search Overture Stats ingest 仍出现 DECC / sourceRegionInfos 模板化待补证表述，要求检查上一次 ingest 的所有页面并补全。业务方向仍为 search；本次使用 Oceanus Global、Dorado task、DECC datas 对上次版本路径集合做同步/DECC follow-up。`

### 本次修改的冲突点和解决方式

`两个 Amazon DES-HDFS Global node 的 sourceRegionInfos 返回非 amazon 表名/data id，而 node code、SQL FROM 和 dorado decc datas exact lookup 同时命中 amazon 表名/data id。按 table-template 规则，最终 DECC 口径必须以 sourceRegionInfos 为准；页面保留 sourceRegionInfos 结论，同时把 code/exact lookup 冲突写入 caveat，并保持 partial 状态，要求字段上线前人工打开 UI 源机房设置确认。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin $(cat /tmp/overture_decc_followup_paths.txt)
python3 scripts/ingest_check.py --finish-version 20260806-104727-search $(cat /tmp/overture_decc_followup_paths.txt)
```

## 2026-08-05-142757

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `local-intent-relevance-budget-industry-M90XwNp6gi5nW5kR9oecFoh5nMg.md` | [local-intent-relevance-budget-industry-M90XwNp6gi5nW5kR9oecFoh5nMg.md](</raw/prds/local-intent-relevance-budget-industry-M90XwNp6gi5nW5kR9oecFoh5nMg.md>) |
| `search-overture-stats-lineage-ingest-2026-08-05.md` | [search-overture-stats-lineage-ingest-2026-08-05.md](</raw/references/search-overture-stats-lineage-ingest-2026-08-05.md>) |
| `开发文档-local-intent-relevance-budget-industry-codex.md` | [开发文档-local-intent-relevance-budget-industry-codex.md](</raw/references/开发文档-local-intent-relevance-budget-industry-codex.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `search-overture-stats-sg.md` | [search-overture-stats-sg.md](</wiki/search/datasets/search-overture-stats-sg.md>) | `新增 Search Overture / TTSA Overture dataset 页面，记录 Aeolus 1244805、source nodes、join keys、看板入口和 caveat。` |
| `pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md` | [pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md](</wiki/search/pipelines/pipeline-dm-search-overture-ads-stats-di-utc0-to-search-overture-stats-sg.md>) | `新增从 ODS/DWD/DWI/DWA/DM 到 Aeolus dataset 的 Overture 主血缘 pipeline，状态 partial 并注明 DECC/sourceRegionInfos 缺口。` |
| `dim-creative-aigc-creative-df-utc0.md` | [dim-creative-aigc-creative-df-utc0.md](</wiki/search/tables/dim-creative-aigc-creative-df-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-crm-advertiser-extend-utc0.md` | [dim-crm-advertiser-extend-utc0.md](</wiki/search/tables/dim-crm-advertiser-extend-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-measurement-app-utc0.md` | [dim-measurement-app-utc0.md](</wiki/search/tables/dim-measurement-app-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-ad-hourly.md` | [dim-overseas-ad-hourly.md](</wiki/search/tables/dim-overseas-ad-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-advertiser-agent-relation-utc0.md` | [dim-overseas-advertiser-agent-relation-utc0.md](</wiki/search/tables/dim-overseas-advertiser-agent-relation-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-advertiser-hourly.md` | [dim-overseas-advertiser-hourly.md](</wiki/search/tables/dim-overseas-advertiser-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-advertiser.md` | [dim-overseas-advertiser.md](</wiki/search/tables/dim-overseas-advertiser.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-campaign-hourly.md` | [dim-overseas-campaign-hourly.md](</wiki/search/tables/dim-overseas-campaign-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-creative-hourly.md` | [dim-overseas-creative-hourly.md](</wiki/search/tables/dim-overseas-creative-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-crm-resource-plan-utc0.md` | [dim-overseas-crm-resource-plan-utc0.md](</wiki/search/tables/dim-overseas-crm-resource-plan-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-inventory-type-placement-relation-utc0.md` | [dim-overseas-inventory-type-placement-relation-utc0.md](</wiki/search/tables/dim-overseas-inventory-type-placement-relation-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-pub-exchange-rate.md` | [dim-overseas-pub-exchange-rate.md](</wiki/search/tables/dim-overseas-pub-exchange-rate.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-search-placement-rit-df-utc0.md` | [dim-overseas-search-placement-rit-df-utc0.md](</wiki/search/tables/dim-overseas-search-placement-rit-df-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-overseas-smb-label-advertiser-utc0.md` | [dim-overseas-smb-label-advertiser-utc0.md](</wiki/search/tables/dim-overseas-smb-label-advertiser-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-search-advertiser-profile-di-utc0.md` | [dim-search-advertiser-profile-di-utc0.md](</wiki/search/tables/dim-search-advertiser-profile-di-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dim-search-fa-account-di-utc0.md` | [dim-search-fa-account-di-utc0.md](</wiki/search/tables/dim-search-fa-account-di-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dm-creative-aigc-adlevel-delivery-stats-di-utc0.md` | [dm-creative-aigc-adlevel-delivery-stats-di-utc0.md](</wiki/search/tables/dm-creative-aigc-adlevel-delivery-stats-di-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md` | [dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md](</wiki/search/tables/dm-overseas-account-dim-table-for-aeolus-non-partition-df-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dm-search-overture-ads-stats-di-utc0.md` | [dm-search-overture-ads-stats-di-utc0.md](</wiki/search/tables/dm-search-overture-ads-stats-di-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwa-overseas-bill-charge-detail-hourly.md` | [dwa-overseas-bill-charge-detail-hourly.md](</wiki/search/tables/dwa-overseas-bill-charge-detail-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md` | [dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md](</wiki/search/tables/dwa-overseas-overture-bid-creative-hour-stats-daily-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwa-overseas-overture-brand-creative-stats-daily-utc0.md` | [dwa-overseas-overture-brand-creative-stats-daily-utc0.md](</wiki/search/tables/dwa-overseas-overture-brand-creative-stats-daily-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwa-overseas-overture-creative-hour-stats-hourly.md` | [dwa-overseas-overture-creative-hour-stats-hourly.md](</wiki/search/tables/dwa-overseas-overture-creative-hour-stats-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwa-overseas-overture-stats-creative-daily-split.md` | [dwa-overseas-overture-stats-creative-daily-split.md](</wiki/search/tables/dwa-overseas-overture-stats-creative-daily-split.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwd-overseas-adbilling-overture-brand-cost-adjust-record-hourly.md` | [dwd-overseas-adbilling-overture-brand-cost-adjust-record-hourly.md](</wiki/search/tables/dwd-overseas-adbilling-overture-brand-cost-adjust-record-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwd-overseas-creative-cost-adjust-record-hourly.md` | [dwd-overseas-creative-cost-adjust-record-hourly.md](</wiki/search/tables/dwd-overseas-creative-cost-adjust-record-hourly.md>) | `新增 Overture 链路表页，记录 billing charge detail view、producer task 303838437、上游 billing 表、下游 bid event cost / TTP cost 表和同步/DECC caveat。` |
| `dwd-overseas-bill-charge-detail-hourly.md` | [dwd-overseas-bill-charge-detail-hourly.md](</wiki/search/tables/dwd-overseas-bill-charge-detail-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwd-overseas-overture-adjusted-bid-event-cost-utc0.md` | [dwd-overseas-overture-adjusted-bid-event-cost-utc0.md](</wiki/search/tables/dwd-overseas-overture-adjusted-bid-event-cost-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwd-overseas-overture-bid-event-cost-hourly.md` | [dwd-overseas-overture-bid-event-cost-hourly.md](</wiki/search/tables/dwd-overseas-overture-bid-event-cost-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwd-overseas-overture-event-log-amazon-hourly-full-view.md` | [dwd-overseas-overture-event-log-amazon-hourly-full-view.md](</wiki/search/tables/dwd-overseas-overture-event-log-amazon-hourly-full-view.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwd-overseas-overture-event-log-amazon-hourly.md` | [dwd-overseas-overture-event-log-amazon-hourly.md](</wiki/search/tables/dwd-overseas-overture-event-log-amazon-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwd-overseas-overture-event-log-hourly-full-view.md` | [dwd-overseas-overture-event-log-hourly-full-view.md](</wiki/search/tables/dwd-overseas-overture-event-log-hourly-full-view.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwd-overseas-overture-event-log-hourly.md` | [dwd-overseas-overture-event-log-hourly.md](</wiki/search/tables/dwd-overseas-overture-event-log-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-ad-product-position-mapping-utc0.md` | [dwi-overseas-ad-product-position-mapping-utc0.md](</wiki/search/tables/dwi-overseas-ad-product-position-mapping-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-brand-split.md` | [dwi-overseas-brand-split.md](</wiki/search/tables/dwi-overseas-brand-split.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-event-log-dup-unique-id-hi-utc0.md` | [dwi-overseas-event-log-dup-unique-id-hi-utc0.md](</wiki/search/tables/dwi-overseas-event-log-dup-unique-id-hi-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-inventory-type-ad-product-position-mapping-utc0.md` | [dwi-overseas-inventory-type-ad-product-position-mapping-utc0.md](</wiki/search/tables/dwi-overseas-inventory-type-ad-product-position-mapping-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-overture-bid-event-cost-hourly-ttp-eu.md` | [dwi-overseas-overture-bid-event-cost-hourly-ttp-eu.md](</wiki/search/tables/dwi-overseas-overture-bid-event-cost-hourly-ttp-eu.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-overture-bid-event-cost-hourly-ttp.md` | [dwi-overseas-overture-bid-event-cost-hourly-ttp.md](</wiki/search/tables/dwi-overseas-overture-bid-event-cost-hourly-ttp.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-overture-event-log-agg-hourly-ttp-eu.md` | [dwi-overseas-overture-event-log-agg-hourly-ttp-eu.md](</wiki/search/tables/dwi-overseas-overture-event-log-agg-hourly-ttp-eu.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-overture-event-log-agg-hourly-ttp.md` | [dwi-overseas-overture-event-log-agg-hourly-ttp.md](</wiki/search/tables/dwi-overseas-overture-event-log-agg-hourly-ttp.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-overture-event-log-amazon-agg-hourly-ttp-eu.md` | [dwi-overseas-overture-event-log-amazon-agg-hourly-ttp-eu.md](</wiki/search/tables/dwi-overseas-overture-event-log-amazon-agg-hourly-ttp-eu.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-overture-event-log-amazon-agg-hourly-ttp.md` | [dwi-overseas-overture-event-log-amazon-agg-hourly-ttp.md](</wiki/search/tables/dwi-overseas-overture-event-log-amazon-agg-hourly-ttp.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `dwi-overseas-smb-new-agency-population-v2-df-utc0.md` | [dwi-overseas-smb-new-agency-population-v2-df-utc0.md](</wiki/search/tables/dwi-overseas-smb-new-agency-population-v2-df-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `material-ref-dict-hourly.md` | [material-ref-dict-hourly.md](</wiki/search/tables/material-ref-dict-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `ods-bmq-overseas-log-ad-stats-etl-amazon-paimon-hi-utc0.md` | [ods-bmq-overseas-log-ad-stats-etl-amazon-paimon-hi-utc0.md](</wiki/search/tables/ods-bmq-overseas-log-ad-stats-etl-amazon-paimon-hi-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `ods-bmq-overseas-log-ad-stats-etl-paimon-hi-utc0.md` | [ods-bmq-overseas-log-ad-stats-etl-paimon-hi-utc0.md](</wiki/search/tables/ods-bmq-overseas-log-ad-stats-etl-paimon-hi-utc0.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `ods-overseas-db-ad-data-advertiser-hourly.md` | [ods-overseas-db-ad-data-advertiser-hourly.md](</wiki/search/tables/ods-overseas-db-ad-data-advertiser-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `ods-overseas-db-ad-galaxy-ad-material-hourly.md` | [ods-overseas-db-ad-galaxy-ad-material-hourly.md](</wiki/search/tables/ods-overseas-db-ad-galaxy-ad-material-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `ods-overseas-db-ad-galaxy-campaign-hourly.md` | [ods-overseas-db-ad-galaxy-campaign-hourly.md](</wiki/search/tables/ods-overseas-db-ad-galaxy-campaign-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |
| `ods-overseas-db-ad-galaxy-creative-hourly.md` | [ods-overseas-db-ad-galaxy-creative-hourly.md](</wiki/search/tables/ods-overseas-db-ad-galaxy-creative-hourly.md>) | `新增 Overture 链路表页，记录表描述、粒度、分区、producer task、一级上下游、同步/DECC caveat 和证据。` |

### 本次修改的原因

`用户明确要求 ingest Search Overture Stats 数据集相关信息，包括底表 table 页面、上游整个链路 pipeline，并一直上推到 DWD/ODS 层，同时把链路上的表页面都落入 wiki/search。业务方向唯一判定为 search；本次从 raw PRD、Aeolus dataset 1244805、Hive detail、Dorado task get / data-outputs / producer SQL 粗解析编译到 dataset、pipeline 和 table 页面。`

### 本次修改的冲突点和解决方式

`冲突点：用户称 Search Overture Stats，但 Aeolus canonical name 为 TTSA Overture ads stats (Including Feeds)；页面 title 同时保留用户名和平台名，文件名沿用用户此前点名的 search-overture-stats-sg.md。另一个冲突点是 PRD 的 ad_dm.ad_stats_hourly.is_local_intent 不在本次核到的 Overture dataset 血缘中，因此 dataset/table/pipeline 页面只沉淀生产链路，不把 ad_stats_hourly 写成上游事实。部分 Hive lineage lookup 超时、同步 sourceRegionInfos / DECC dataId 未核到，因此 pipeline 和新增表页均标 partial，并在同步 caveat 写明下一步人工核验方向。`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --finish-version 20260805-142757-search <本次 dataset/pipeline/table paths...> WIKI-LOG.md
```

## 2026-08-04-1636-search-ads-adhoc-query-table-ingest

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwd-overseas-search-ads-stats-adhoc-query-hi-utc0-ingest-2026-08-04.md` | [dwd-overseas-search-ads-stats-adhoc-query-hi-utc0-ingest-2026-08-04.md](</raw/references/dwd-overseas-search-ads-stats-adhoc-query-hi-utc0-ingest-2026-08-04.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwd-overseas-search-ads-stats-adhoc-query-hi-utc0.md` | [dwd-overseas-search-ads-stats-adhoc-query-hi-utc0.md](</wiki/search/tables/dwd-overseas-search-ads-stats-adhoc-query-hi-utc0.md>) | 新增 `ad_dwd.dwd_overseas_search_ads_stats_adhoc_query_hi_utc0` 表页，补 DWD adhoc 宽表定位、DataPi 字段重合解释、producer SQL、Global / local task mapping、分区、查询 caveat、一跳上下游和 replica_sync 同步信息。 |

### 本次修改的原因

用户询问 `dwd_overseas_search_ads_stats_adhoc_query_hi_utc0` 是什么表、为什么 DataPi 上字段在该表中也存在、是否可以通过它查数，并明确要求 ingest 该数据表信息到 wiki。本次落在 `search` 业务的 `tables` 分类，因为该资产是 Search Ads 投放 DWD 小时表；当前证据显示它是 adhoc/debug 宽表而不是新的核心 pipeline，因此只新增 table 页面，不新增 pipeline 页面。取证使用 Coral / Hive / Dorado / Oceanus Global 只读命令，覆盖 metadata、DDL、producer SQL、一跳上下游、Global node 和 replica_sync。

### 本次修改的冲突点和解决方式

DataPi 字段与本表字段重合容易被误解为“DataPi 直接等于这张表”。本次根据 producer SQL 解释为：本表从通用 adengine stats 小时视图读取字段，并展开 `external_json` 中的 Search keys；DataPi / dataset 字段通常来自同一底层 schema 或这些已展开字段，但最终语义口径仍应优先参考 DataPi/Aeolus dataset 或 Search DM/DWA canonical 表。同步方面核到 `replica_sync` Global node `NjL0vv514`，未发现 DES-HDFS sourceRegionInfos，因此 DECC 工单按不适用处理。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/dwd-overseas-search-ads-stats-adhoc-query-hi-utc0-ingest-2026-08-04.md wiki/search/tables/dwd-overseas-search-ads-stats-adhoc-query-hi-utc0.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260804-163447-search raw/references/dwd-overseas-search-ads-stats-adhoc-query-hi-utc0-ingest-2026-08-04.md wiki/search/tables/dwd-overseas-search-ads-stats-adhoc-query-hi-utc0.md WIKI-LOG.md
```

## 2026-07-29-1711-four-traffic-datasets-upstream-tables-ingest

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md` | [search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md](</raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md>) |
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](</raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md>) |
| `search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md` | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](</raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwd-search-traffic-ad-stats-di-utc0.md` | [dwd-search-traffic-ad-stats-di-utc0.md](</wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md>) | 新增 `ad_dwd.dwd_search_traffic_ad_stats_di_utc0` 表页，补 SG / US / EU Global region mapping、producer SQL 直接读表和 intent / ecom intent 下游。 |
| `dwa-search-traffic-ad-metrics-di-utc0.md` | [dwa-search-traffic-ad-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ad-metrics-di-utc0.md>) | 新增 Search Intent 广告侧 metrics 表页，补主 producer、DES-HDFS outbound、DECC sourceRegionInfos 和 DM 下游。 |
| `dwa-search-traffic-intent-user-metrics-di-utc0.md` | [dwa-search-traffic-intent-user-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-intent-user-metrics-di-utc0.md>) | 新增 Search Intent 用户侧 metrics 表页，补 session / doc summary / ecom metrics 上游、DES-HDFS outbound 和 DM 下游。 |
| `dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md` | [dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md>) | 新增 Search Ecom Intent 广告侧 metrics 表页，补主 producer、cross-region node、sourceRegionInfos 和 DM 下游。 |
| `dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md` | [dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md>) | 新增 Search Ecom Intent 用户侧 metrics 表页，补 session / doc summary / ecom metrics 上游、cross-region node 和 DM 下游。 |
| `dwm-flow-mt-merge-search-core-doc-sum-1d.md` | [dwm-flow-mt-merge-search-core-doc-sum-1d.md](</wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md>) | 新增 TT Search doc summary DWM 表页，补 Global node、regional local tasks、doc 粒度和 user metrics 下游。 |
| `dm-search-traffic-intent-metrics-di-utc0.md` | [dm-search-traffic-intent-metrics-di-utc0.md](</wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md>) | 更新 SQL 直接读表为可点击上游 DWA 表链接，并补本次 raw 证据。 |
| `dm-search-traffic-ecom-intent-metrics-di-utc0.md` | [dm-search-traffic-ecom-intent-metrics-di-utc0.md](</wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md>) | 更新 SQL 直接读表为可点击 ecom intent 上游 DWA 表链接，并补本次 raw 证据。 |
| `pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md` | [pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md](</wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md>) | 补齐 mermaid click 和 SQL 血缘中的上游表页链接。 |
| `pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md>) | 补齐 mermaid click 和 SQL 血缘中的上游表页链接。 |
| `pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md>) | 补齐 vertical view 上游表页链接和本次 raw 证据。 |

### 本次修改的原因

用户要求把四个流量相关 dataset 的上游血缘设计表 ingest 到 wiki。此前 pipeline 图已经出现部分上游节点，但缺少对应 table wiki 页面，导致查询 / 答疑时只能看到链路名，不能跳转到表粒度、任务链接、同步 caveat 和上下游说明。本次补齐缺失表页，并让 pipeline / DM 表页反链到这些表。

### 本次修改的冲突点和解决方式

本次没有无限递归展开所有上游 ODS / DWD / Search BP 依赖，只处理四个 dataset 现有 pipeline 已涉及的上游表；因此部分页面保持 `partial`。多个 DES-HDFS / cross-region node 的 `sourceRegionInfos` 返回的 DECC data id 指向 `dwa_search_traffic_overall_metrics_di_utc0`，而 endpoint 下也存在目标表同名 data id；最终页面按 sourceRegionInfos 作为唯一 DECC 源机房设置口径，并把同名目标表 data id 仅作为 caveat，避免用表名反查替代源设置。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/search-four-traffic-datasets-upstream-lineage-tables-ingest-2026-07-29.md wiki/search/tables/dwd-search-traffic-ad-stats-di-utc0.md wiki/search/tables/dwa-search-traffic-ad-metrics-di-utc0.md wiki/search/tables/dwa-search-traffic-intent-user-metrics-di-utc0.md wiki/search/tables/dwa-search-traffic-ecom-intent-ad-metrics-di-utc0.md wiki/search/tables/dwa-search-traffic-ecom-intent-user-metrics-di-utc0.md wiki/search/tables/dwm-flow-mt-merge-search-core-doc-sum-1d.md wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260729-171147-search <same paths>
```

## 2026-07-29-1646-dwa-search-traffic-ecom-metrics-decc-link-cleanup

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md` | [dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md](</raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-ecom-metrics-di-utc0.md` | [dwa-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md>) | 在 `DECC 工单与链接` 中补入 US / EU 可点击 DECC data 链接，并删除目标表名反查命中的冗余说明；正文只保留源机房设置选中的 DES-HDFS 同步表和必要 caveat。 |

### 本次修改的原因

上一版只写了 DECC data id，没有把 DECC data link 落到 wiki 表页，用户在页面里无法直接跳转核验。本次按源机房设置口径补充链接：US `https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569191967385534732`，EU `https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=7569204888463245580`。

### 本次修改的冲突点和解决方式

为避免页面过重，删除“目标表名也能在 endpoint 下查到”的长说明；该信息不作为 DECC 同步表结论。最终页只写 `Naeu8LtLo` 源机房设置选中的 `dwa_search_traffic_overall_metrics_di_utc0` 和对应 DECC data link。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md WIKI-LOG.md raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md
python3 scripts/ingest_check.py --finish-version 20260729-164612-search wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md WIKI-LOG.md raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md
```

## 2026-07-29-1634-dwa-search-traffic-ecom-metrics-source-setting-reingest

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md` | [dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md](</raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-ecom-metrics-di-utc0.md` | [dwa-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md>) | 重新补充当前平台返回的 Oceanus / Dorado 信息：主 Global node `Nfni1jGPf`、cross-region Global node `Naeu8LtLo`、local task mapping、SG/VA outputs、一跳上下游，并把 DECC 结论明确改为只来自 `Naeu8LtLo` 的「源机房设置」/ `sourceRegionInfos`。 |

### 本次修改的原因

用户要求重新补充 `dwa_search_traffic_ecom_metrics_di_utc0` 表信息，并明确 DECC 工单获取方式只能通过同步任务「源机房设置」。本次按新的 hard rule 重新核验 `Naeu8LtLo`：Oceanus `node get` 已返回 `sourceRegionInfos`，其中 US-TTP / EU-TTP2 源机房设置均选中 `dwa_search_traffic_overall_metrics_di_utc0`，因此 wiki 页面以该设置为唯一 DECC 依据。

### 本次修改的冲突点和解决方式

`dorado decc datas` 在 US / EU endpoint 下也能查到目标表名 `dwa_search_traffic_ecom_metrics_di_utc0`，但这只能说明 endpoint 下存在同名 data，不能作为 DECC 同步表名。最终页面只写源机房设置里的 DES-HDFS Hive Table：US data id `7569191967385534732`，EU data id `7569204888463245580`；目标表名命中的 ecom data id 只作为 caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md WIKI-LOG.md raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md template/table-template.md
python3 scripts/ingest_check.py --finish-version 20260729-163251-search wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md WIKI-LOG.md raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md template/table-template.md
```

## 2026-07-29-1629-dwa-search-traffic-ecom-metrics-decc-source-room-fix

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md` | [dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md](</raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-ecom-metrics-di-utc0.md` | [dwa-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md>) | 修正 cross-region `Naeu8LtLo` 的 DECC / DES-HDFS 取证口径：以「源机房设置」中的 DES-HDFS Database / Hive Table 为准，补入 US-TTP、EU-TTP2 endpoint 和 data id，不再把 code / outputs 未出现 DECC 关键字写成 DECC 未核到。 |
| `table-template.md` | [table-template.md](</template/table-template.md>) | 补强 DECC 规则：`*_cross_region` / `global_hsql` 同样必须读取「源机房设置」，`dorado decc datas` 只能验证源机房设置中的 endpoint/table，禁止先按目标表名搜索反推 DECC 结论。 |

### 本次修改的原因

用户指出 Oceanus Global node `Naeu8LtLo` 的「源机房设置」里明确存在 US-TTP / EU-TTP2 的 DES-HDFS Database 与 Hive Table；上一版 ingest 只读 task code / outputs 并做关键字搜索，误写成 DECC 未核到。该方式不适用于含源机房设置的 cross-region / global_hsql 任务。

### 本次修改的冲突点和解决方式

`dorado decc datas` 在 US / EU endpoint 下都能查到目标表名 `dwa_search_traffic_ecom_metrics_di_utc0`，但这不能作为 DECC 同步表名结论。最终页面以 `Naeu8LtLo` 源机房设置选中的 `dwa_search_traffic_overall_metrics_di_utc0` 为准：US data id `7569191967385534732`，EU data id `7569204888463245580`；目标表名命中的 ecom data id 只作为 caveat 写入 raw / 表页。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md WIKI-LOG.md raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md template/table-template.md
python3 scripts/ingest_check.py --finish-version 20260729-162754-search wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md WIKI-LOG.md raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md template/table-template.md
```

## 2026-07-29-1617-dwa-search-traffic-ecom-metrics-reingest

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md` | [dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md](</raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md>) |
| `search-local-service-requirement-table-lineage-reingest-2026-07-29.md` | [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](</raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md>) |
| `search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md` | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](</raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-ecom-metrics-di-utc0.md` | [dwa-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md>) | 重新补齐 Hive metadata、Oceanus Global / regional local mapping、SG main producer、cross-region loader、VA replica_sync、SQL 直接上游、Dorado 一跳上下游和 DECC 未核到 caveat。 |

### 本次修改的原因

用户要求重新 ingest `dwa_search_traffic_ecom_metrics_di_utc0` 表信息。上一版页面已有基础内容，但对 Global 主节点当前状态、US/EU/SG local mapping、VA replica_sync output、Dorado 一跳下游和 `is_local_service_poi_strong_intent_ecom_content_show_pv` 生产口径表达不够完整。本次按 table template 重新只读补证并重编表页。

### 本次修改的冲突点和解决方式

本次只处理 `search` 业务下单张表页，不改 dataset / pipeline 页面；已有 pipeline 已包含本表所在 ecom 分支。同步信息区分三类任务：主 SG producer 写 `zone=row`，cross-region Global task 从 EU / US 区域表写 SG 动态 `zone` 分区，replica_sync local task 复制 primary 分区到 VA。已读取三类任务的 code / outputs，未发现 DECC / DES-HDFS 信息，因此页面写为“未核到”而不是留空。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md WIKI-LOG.md raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md
python3 scripts/ingest_check.py --finish-version 20260729-161745-search wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md WIKI-LOG.md raw/references/dwa-search-traffic-ecom-metrics-di-utc0-reingest-2026-07-29.md
```

## 2026-07-29-1551-search-local-service-table-reingest

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-local-service-requirement-table-lineage-reingest-2026-07-29.md` | [search-local-service-requirement-table-lineage-reingest-2026-07-29.md](</raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md>) |
| `search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md` | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](</raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名                                                  | 链接                                                                                                                             | 具体修改内容                                                                                                             |
| ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------ |
| `dwa-search-traffic-metrics-di-utc0.md`              | [dwa-search-traffic-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md>)                           | 复核 latest metadata、producer / DES-HDFS outbound / replica_sync 任务，并补充本次 raw 证据。                                    |
| `dwa-search-traffic-ecom-metrics-di-utc0.md`         | [dwa-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md>)                 | 补充 cross-region / replica_sync outputs/code 复核和 DECC 未发现结论。                                                        |
| `dm-search-delivery-ads-metrics-utc0-di-view.md`     | [dm-search-delivery-ads-metrics-utc0-di-view.md](</wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md>)         | 补齐 Fabric view producer outputs/code 已读、未发现同步 / DECC 候选的结论。                                                        |
| `dim-search-session-info-di-utc0.md`                 | [dim-search-session-info-di-utc0.md](</wiki/search/tables/dim-search-session-info-di-utc0.md>)                                 | 补齐 Global producer `xe0CbL2C`、replica_sync local task，以及 producer SQL 中 `is_local_service_poi_strong_intent` 字段证据。 |
| `dwa-search-session-ad-profile-di-utc0.md`           | [dwa-search-session-ad-profile-di-utc0.md](</wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md>)                     | 补充 producer outputs/code 已读、未发现同步 / DECC 候选的结论。                                                                    |
| `dwd-search-traffic-user-metrics-detail-di-utc0.md`  | [dwd-search-traffic-user-metrics-detail-di-utc0.md](</wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md>)   | 补充 replica_sync local task、outputs/code 和 DECC 未发现结论。                                                              |
| `dwi-overseas-search-adengine-request-log-hourly.md` | [dwi-overseas-search-adengine-request-log-hourly.md](</wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md>) | 补充 rtsync Global node、同步形态和 DECC 不适用结论。                                                                            |
| `dim-overseas-ad.md`                                 | [dim-overseas-ad.md](</wiki/search/tables/dim-overseas-ad.md>)                                                                 | 补充 replica_sg_to_va local task、outputs/code 和 DECC 未发现结论。                                                          |
| `dwd-overseas-search-stats-hourly.md`                | [dwd-overseas-search-stats-hourly.md](</wiki/search/tables/dwd-overseas-search-stats-hourly.md>)                               | 补充 rtsync Global node、outputs/code 和 DECC 不适用结论。                                                                   |
| `dwd-search-traffic-ecom-metrics-di-utc0.md`         | [dwd-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md>)                 | 补充 producer outputs/code、replica_sync local task 和 DECC 未发现结论。                                                     |
| `dwa-search-delivery-adengine-stats-di-utc0.md`      | [dwa-search-delivery-adengine-stats-di-utc0.md](</wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md>)           | 补齐 US/EU DES-HDFS outbound Global node、DECC data exact lookup 和 replica_sync caveat。                               |
| `dim-search-ad-info-df-utc0.md`                      | [dim-search-ad-info-df-utc0.md](</wiki/search/tables/dim-search-ad-info-df-utc0.md>)                                           | 补充 sg_to_va replica_sync Global node，并保留既有 cross-region / DECC caveat。                                             |
| `traffic-arbitrage-adv-daily-raw.md`                 | [traffic-arbitrage-adv-daily-raw.md](</wiki/search/tables/traffic-arbitrage-adv-daily-raw.md>)                                 | 补齐 SG Hive exact metadata、owner、date 分区和 producer 未核到的穷尽说明。                                                        |
| `dim-overseas-inventory-type.md`                     | [dim-overseas-inventory-type.md](</wiki/search/tables/dim-overseas-inventory-type.md>)                                         | 补充 main / VA Global node、outputs 和 DECC 不适用结论。                                                                     |
| `dim-overseas-pub-app.md`                            | [dim-overseas-pub-app.md](</wiki/search/tables/dim-overseas-pub-app.md>)                                                       | 补充 main / latest producer outputs/code 已读和 DECC 未发现结论。                                                             |
| `dim-adengine-creative-analytics-df-utc0.md`         | [dim-adengine-creative-analytics-df-utc0.md](</wiki/search/tables/dim-adengine-creative-analytics-df-utc0.md>)                 | 补齐 SG Hive exact metadata、Global producer `Nv3iykt7y`、outputs/code 和 DECC 未发现结论。                                   |
| `dm-search-delivery-adengine-stats-di-utc0.md`       | [dm-search-delivery-adengine-stats-di-utc0.md](</wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md>)             | 补充 producer outputs/code、replica_sync local task 和 DECC 未发现结论。                                                     |

### 本次修改的原因

用户要求重新用 ingest 命令编译本需求链路上的所有 table 信息。上一版 table 页虽然有基本结构，但部分页面仍停留在 `未深挖`，尤其是 Dorado/Oceanus、同步 / replica、DECC 相关字段。本次按当前需求链路重新取证：Search Ads Traffic Metrics 三个 dataset source node、source producer SQL 的直接读表，以及 Fabric / delivery ads 分支的一层输入表。

### 本次修改的冲突点和解决方式

本次不递归扩展 ODS / 公司全域血缘，只处理当前需求链路的一层表；能通过 Hive / Dorado / Oceanus / DECC 核到的链接和任务全部补入页面，不能核到的必须写明已尝试的入口和失败原因。DES-HDFS outbound 保持 Global first 链接；`dwa_search_traffic_metrics_di_utc0` 仍以既有 source-setting playbook 的 DES-HDFS Hive Table 结论为准，不被 task code 注释覆盖。`dwa_search_delivery_adengine_stats_di_utc0` 本次只核到 code 注释 + `dorado decc datas` exact lookup，页面保留“未单独读取源机房设置”的 caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/search-local-service-requirement-table-lineage-reingest-2026-07-29.md wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md wiki/search/tables/dim-search-session-info-di-utc0.md wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md wiki/search/tables/dim-overseas-ad.md wiki/search/tables/dwd-overseas-search-stats-hourly.md wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md wiki/search/tables/dim-search-ad-info-df-utc0.md wiki/search/tables/traffic-arbitrage-adv-daily-raw.md wiki/search/tables/dim-overseas-inventory-type.md wiki/search/tables/dim-overseas-pub-app.md wiki/search/tables/dim-adengine-creative-analytics-df-utc0.md wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260729-155106-search <same paths>
```
## 2026-07-29-1526

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md` | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](</raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-session-ad-profile-di-utc0.md` | [dwa-search-session-ad-profile-di-utc0.md](</wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md>) | 补充 Oceanus Global 开发链接，修正 frontmatter task id / project id。 |
| `dwd-search-traffic-user-metrics-detail-di-utc0.md` | [dwd-search-traffic-user-metrics-detail-di-utc0.md](</wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md>) | 补充 Oceanus Global 开发链接，修正 producer task 选择。 |
| `dwi-overseas-search-adengine-request-log-hourly.md` | [dwi-overseas-search-adengine-request-log-hourly.md](</wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md>) | 补充 Oceanus Global 开发链接，修正 producer task 选择。 |
| `dwd-search-traffic-ecom-metrics-di-utc0.md` | [dwd-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md>) | 补充 Oceanus Global 开发链接，修正 producer task 选择。 |
| `dm-search-delivery-adengine-stats-di-utc0.md` | [dm-search-delivery-adengine-stats-di-utc0.md](</wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md>) | 补充 Oceanus Global 开发链接，修正 producer task 选择。 |
| `dm-search-delivery-ads-metrics-utc0-di-view.md` | [dm-search-delivery-ads-metrics-utc0-di-view.md](</wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md>) | 补充 Oceanus Global 开发链接和 local task id。 |
| `dwd-overseas-search-stats-hourly.md` | [dwd-overseas-search-stats-hourly.md](</wiki/search/tables/dwd-overseas-search-stats-hourly.md>) | 补充 Oceanus Global 开发链接，修正 producer task 选择。 |
| `dwa-search-delivery-adengine-stats-di-utc0.md` | [dwa-search-delivery-adengine-stats-di-utc0.md](</wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md>) | 补充 Oceanus Global 开发链接。 |

### 本次修改的原因

上一轮 upstream lineage ingest 只写了 Catalog producer task id，没有继续执行 table template 要求的 Global first 链路解析；同时部分页面误用了 DR / ByteLake 转储任务作为主 producer。此次按 local task id 反查 Oceanus Global node，并把任务名与表名精确一致的 producer task 作为优先入口。

### 本次修改的冲突点和解决方式

local Dorado projectId 为 `150000021`，Oceanus Global URL 使用 project `global_1156`；两者不能混用。页面 frontmatter 的 `dorado_project_id` 跟随 Global URL 写 `1156`，local projectId 放入 task caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --finish-version 20260729-152614-search raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md wiki/search/tables/dwd-overseas-search-stats-hourly.md wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md WIKI-LOG.md
```
## 2026-07-29-1503

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md` | [search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md](</raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md>) |
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](</raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md>) |
| `datahub-common-datasets-platform-check-2026-07-26.md` | [datahub-common-datasets-platform-check-2026-07-26.md](</raw/references/datahub-common-datasets-platform-check-2026-07-26.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `search-ads-traffic-metrics.md` | [search-ads-traffic-metrics.md](</wiki/search/datasets/search-ads-traffic-metrics.md>) | 补充当前 dataset 第三个 source node `ad_dm.dm_search_delivery_ads_metrics_utc0_di_view`，并更新 backing table / required filter / 相关页面。 |
| `pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md` | [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md](</wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md>) | 血缘图补齐 traffic、ecom、delivery ads / Fabric 三条 source 分支及其上游表。 |
| `dim-search-session-info-di-utc0.md` | [dim-search-session-info-di-utc0.md](</wiki/search/tables/dim-search-session-info-di-utc0.md>) | 新建 Search session 画像维表页面。 |
| `dwa-search-session-ad-profile-di-utc0.md` | [dwa-search-session-ad-profile-di-utc0.md](</wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md>) | 新建 Search session 广告画像中间表页面。 |
| `dwd-search-traffic-user-metrics-detail-di-utc0.md` | [dwd-search-traffic-user-metrics-detail-di-utc0.md](</wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md>) | 新建搜索广告用户侧明细表页面。 |
| `dwi-overseas-search-adengine-request-log-hourly.md` | [dwi-overseas-search-adengine-request-log-hourly.md](</wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md>) | 新建海外搜索广告请求日志小时表页面。 |
| `dwd-search-traffic-ecom-metrics-di-utc0.md` | [dwd-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md>) | 新建搜索流量电商指标明细表页面。 |
| `dm-search-delivery-adengine-stats-di-utc0.md` | [dm-search-delivery-adengine-stats-di-utc0.md](</wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md>) | 新建搜索投放数据聚合表页面。 |
| `dm-search-delivery-ads-metrics-utc0-di-view.md` | [dm-search-delivery-ads-metrics-utc0-di-view.md](</wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md>) | 新建 delivery ads / Fabric 聚合 view 页面。 |
| `dwd-overseas-search-stats-hourly.md` | [dwd-overseas-search-stats-hourly.md](</wiki/search/tables/dwd-overseas-search-stats-hourly.md>) | 新建海外搜索广告 stats 小时明细表页面。 |
| `dwa-search-delivery-adengine-stats-di-utc0.md` | [dwa-search-delivery-adengine-stats-di-utc0.md](</wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md>) | 新建 DWA 搜索广告投放统计表页面。 |
| `traffic-arbitrage-adv-daily-raw.md` | [traffic-arbitrage-adv-daily-raw.md](</wiki/search/tables/traffic-arbitrage-adv-daily-raw.md>) | 新建 producer SQL 引用的 audit raw 表 partial 页面。 |
| `dim-adengine-creative-analytics-df-utc0.md` | [dim-adengine-creative-analytics-df-utc0.md](</wiki/search/tables/dim-adengine-creative-analytics-df-utc0.md>) | 新建 producer SQL 引用的 creative analytics 维表 partial 页面。 |
| `dwa-search-traffic-metrics-di-utc0.md` | [dwa-search-traffic-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md>) | 将 SQL 直接上游表名链接到新建 / 已有 table 页面。 |
| `dwa-search-traffic-ecom-metrics-di-utc0.md` | [dwa-search-traffic-ecom-metrics-di-utc0.md](</wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md>) | 将 SQL 直接上游表名链接到新建 table 页面。 |

### 本次修改的原因

用户要求把当前 traffic metrics 数据集的上游血缘全部表 ingest 到 wiki。本次以 `Search Ads Traffic Metrics` dataset `1276137` 为唯一业务对象，按当前 Aeolus model info 的 3 个 source node 展开，并把 source producer SQL 的直接读表补成 table 页面和 pipeline 血缘图。

### 本次修改的冲突点和解决方式

本次血缘边界限定为 dataset source nodes + source producer SQL direct-read tables；不继续递归展开 ODS / DR / ByteLake 转储链路，避免把本次 ingest 扩散成全域 lineage crawl。`ad_audit_data.traffic_arbitrage_adv_daily_raw` 和 `ad_dim.dim_adengine_creative_analytics_df_utc0` 在 SG Catalog exact search 未命中，只写 producer SQL 引用关系和 partial caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --finish-version 20260729-150344-search raw/references/search-ads-traffic-metrics-upstream-lineage-ingest-2026-07-29.md wiki/search/datasets/search-ads-traffic-metrics.md wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md wiki/search/tables/dim-search-session-info-di-utc0.md wiki/search/tables/dwa-search-session-ad-profile-di-utc0.md wiki/search/tables/dwd-search-traffic-user-metrics-detail-di-utc0.md wiki/search/tables/dwi-overseas-search-adengine-request-log-hourly.md wiki/search/tables/dwd-search-traffic-ecom-metrics-di-utc0.md wiki/search/tables/dm-search-delivery-adengine-stats-di-utc0.md wiki/search/tables/dm-search-delivery-ads-metrics-utc0-di-view.md wiki/search/tables/dwd-overseas-search-stats-hourly.md wiki/search/tables/dwa-search-delivery-adengine-stats-di-utc0.md wiki/search/tables/traffic-arbitrage-adv-daily-raw.md wiki/search/tables/dim-adengine-creative-analytics-df-utc0.md WIKI-LOG.md
```
## 2026-07-28-字段日志热度-ingest

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `aeolus-field-usage-log-2026-07-26.csv` | [aeolus-field-usage-log-2026-07-26.csv](/raw/references/aeolus-field-usage-log-2026-07-26.csv) |
| `aeolus-field-usage-log-2026-07-26.md` | [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md) |
| `aeolus-field-usage-log-diff-2026-07-26.md` | [aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md) |
| `Lark sheet` | [https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951) |

### 本次修改 / 新增的 wiki 文件

| 范围                              |   数量 | 具体修改内容                                                                                                          |
| ------------------------------- | ---: | --------------------------------------------------------------------------------------------------------------- |
| `wiki/search/dimensions/core/`  |   78 | 按 Aeolus query log 180 天字段 PV/UV 更新 4 个 Search 流量 dataset 的核心维度页，并写入 `public_large / shared_core / local` 维护类型。 |
| `wiki/search/dimensions/other/` |    7 | 按日志热度和维度规则更新局部 / 技术 / 低频维度页；如分类变化则移动到对应目录。                                                                      |
| `wiki/search/metrics/core/`     |  556 | 按日志热度和基础指标规则更新核心指标页，并写入 `foundation / local` 维护类型。                                                              |
| `wiki/search/metrics/other/`    | 1041 | 按日志热度更新局部低频、模型中间和长尾指标页；如分类变化则移动到对应目录。                                                                           |

### 本次修改的原因

用户要求使用 `workflow-dataset-to-fields-from-log`，以 Lark sheet 中的 Aeolus 字段查询日志 PV/UV 为准，把 4 个已 ingested Search 流量数据集的每一个字段全部 ingest 到 wiki；已有字段页需要更新，core / other 分类不一致的需要移动。本次唯一业务方向为 `search`。

### 本次修改的冲突点和解决方式

本次热度来源从旧的 dataset field preview heat 切换为 Aeolus query log：`dataset_field_uv` 表示 180 天窗口内使用字段的 Aeolus 查询用户数，`dataset_field_pv` 表示字段查询 / 使用次数，不代表业务流量 PV/UV。分类时先按 dataset + role 内部的日志 UV/PV Top 20% 判定，再结合基础公共指标、主业务下钻维度、join/filter/group key、分区 / 技术字段等规则；带垂类、位置、format、pseudo/promote 等强限定的长尾组合指标，未进入有效 Top 20% 时按 `local/other` 维护。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin $(cat /tmp/field-usage-log-ingest-paths.txt)
python3 scripts/ingest_check.py --finish-version <version> $(cat /tmp/field-usage-log-ingest-paths.txt)
```
## 2026-07-27-2055

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-table-decc-source-setting-evidence-2026-07-27.md` | [search-table-decc-source-setting-evidence-2026-07-27.md](/raw/references/search-table-decc-source-setting-evidence-2026-07-27.md) |

### 本次修改 / 新增的 wiki 文件

| 范围 | 数量 | 具体修改内容 |
|---|---:|---|
| `wiki/search/tables/` | 33 | 统一将章节标题 `表机房信息` 改为 `表机房同步信息`。 |
| `wiki/search/tables/` | 6 | 按新规则复核已核到同步节点的表：`dwa_search_traffic_metrics_di_utc0` 改为以源机房设置里的 DES-HDFS Hive Table `dwa_search_traffic_overall_metrics_di_utc0` 为准；`dwa_search_traffic_adgap_di_utc0` 补充源机房设置中的 DES-HDFS Database / Hive Table；cross-region / replica 类表保留非 DES-HDFS caveat，不构造 DES-HDFS 工单。 |

### 本次修改的原因

用户指出 DES-HDFS outbound 的真正 DECC 同步表名必须从同步任务「源机房设置」里的 `DES-HDFS Database` / `DES-HDFS Hive Table` 获取，而不是从 task code 注释里的 `HIVE Table Name` 获取。本次修正 table 页和模板规则，避免后续 ingest 把 code 注释中的目标表名误写为 DECC 同步表名。

### 本次修改的冲突点和解决方式

`dwa_search_traffic_metrics_di_utc0` 的 task code 注释中 `HIVE Table Name=dwa_search_traffic_metrics_di_utc0`，但源机房设置和 `dorado decc datas` 核到的 DES-HDFS Hive Table 是 `dwa_search_traffic_overall_metrics_di_utc0`，US data id `7569191967385534732`、EU data id `7569204888463245580`。解决方式是：最终表页和 tech design 使用源机房设置的 DES-HDFS Hive Table / data id，task code 注释中的旧 data id 只作为补充证据。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin $(cat /tmp/search-table-decc-source-setting-paths.txt)
```
## 2026-07-27-2031

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-table-decc-sync-evidence-2026-07-27.md` | [search-table-decc-sync-evidence-2026-07-27.md](/raw/references/search-table-decc-sync-evidence-2026-07-27.md) |

### 本次修改 / 新增的 wiki 文件

| 范围 | 数量 | 具体修改内容 |
|---|---:|---|
| `wiki/search/tables/` | 6 | 补齐已核到同步 / 传输 Global node 的表页 DECC 信息：`dwa_search_traffic_metrics_di_utc0`、`dwa_search_traffic_adgap_di_utc0` 写入 DES-HDFS outbound DECC Link / Transfer Job ID / Channel 信息；`dwa_search_traffic_ad_stats_di_utc0`、`dwa_search_traffic_ecom_metrics_di_utc0`、`dwa_search_traffic_query_info_di_utc0` 写明已读取 code / outputs 但未发现 DECC；`dim_search_ad_info_df_utc0` 写入 Oceanus metadata 中核到的 DECC Endpoint / Data ID 与 regional code 权限 caveat。 |

### 本次修改的原因

用户指出表页一开始 ingest 时没有把 DECC 工单放进去，要求把当前 wiki 中已有表如果有 DECC 工单 / 链接就补上，并把 table template 中的规则固化。本次唯一业务方向为 `search`，只触达已经核到同步 / 传输 Global node 或 replica local task 的表页；其余表页仅核到主生产入口或已搜索但未命中同步节点，不强行构造 DECC 结论。

### 本次修改的冲突点和解决方式

此前部分表页把“已核到同步节点但未读 task code / outputs / DECC detail”的状态写成了“DECC 工单与链接：未核到”，语义不准确。修正方式是先把补核过程沉淀到 raw 证据，再按证据区分：DES-HDFS outbound 有 DECC Link 的写入具体链接和 ID；cross-region / replica 已读 code 但没有 DECC 注释的写“已读取但未发现”；regional task code 因 `AUTH_REQUIRED` 读不到的保留权限 caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/search-table-decc-sync-evidence-2026-07-27.md wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md wiki/search/tables/dim-search-ad-info-df-utc0.md WIKI-LOG.md
```
## 2026-07-27-1243

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-common-datasets-platform-check-2026-07-26.md` | [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md) |
| `datahub-common-datasets-table-platform-check-2026-07-26.md` | [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md) |
| `datahub-common-datasets-table-global-links-2026-07-26.md` | [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md) |
| `datahub-common-pipeline-lineage-expansion-2026-07-27.md` | [datahub-common-pipeline-lineage-expansion-2026-07-27.md](/raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md) |

### 本次修改 / 新增的 wiki 文件

| 范围 | 数量 | 具体修改内容 |
|---|---:|---|
| `wiki/search/pipelines/` | 11 | 重写此前 Common datasets pipeline 页的血缘图和 SQL 血缘，把链路从 dataset model backing tables 继续上推到已核到的 DWD / ODS / DIM / DWI 层；每页补充可点击表 / dataset 节点、简版调度与基线、相关页面和新 raw 证据。 |

### 本次修改的原因

用户要求根据最新 pipeline 模板，补齐此前 ingest 时没有完整链路的 pipeline。最新模板要求 pipeline 不能只停在 Aeolus dataset backing table，必须尽量向上推到 DWD / ODS / DIM 层；因此本次唯一业务方向仍为 `search`，只触达 Common datasets 对应的 11 个 pipeline 页面、补充一份 raw 摘要和本日志。

### 本次修改的冲突点和解决方式

部分链路可以继续核到 DWD / ODS / DIM，例如 Search Intent / Ecom Intent 的 ad metrics 和 user metrics 分支、Delivery Debug 的 minute funnel 分支、Model Diff 的 delivery / ROI2 分支；这些已写入图和 SQL 血缘。仍未核到的分支不伪装为完整链路：`ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0`、`brand_ads.ttsa_query_category_industry_cls_result`、`ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0` 等在对应页面保留 `partial` 和明确 caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/datahub-common-pipeline-lineage-expansion-2026-07-27.md wiki/search/pipelines/pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md wiki/search/pipelines/pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md wiki/search/pipelines/pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md wiki/search/pipelines/pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md wiki/search/pipelines/pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md WIKI-LOG.md
```
## 2026-07-27-1205

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `aeolus-dataset-1281437-field-check-2026-07-27.md` | [aeolus-dataset-1281437-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1281437-field-check-2026-07-27.md) |
| `aeolus-dataset-1276137-field-check-2026-07-27.md` | [aeolus-dataset-1276137-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1276137-field-check-2026-07-27.md) |
| `aeolus-dataset-1291871-field-check-2026-07-27.md` | [aeolus-dataset-1291871-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1291871-field-check-2026-07-27.md) |
| `aeolus-dataset-1292417-field-check-2026-07-27.md` | [aeolus-dataset-1292417-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292417-field-check-2026-07-27.md) |
| `aeolus-dataset-1284482-field-check-2026-07-27.md` | [aeolus-dataset-1284482-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1284482-field-check-2026-07-27.md) |
| `aeolus-dataset-1292403-field-check-2026-07-27.md` | [aeolus-dataset-1292403-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1292403-field-check-2026-07-27.md) |
| `aeolus-dataset-1227772-field-check-2026-07-27.md` | [aeolus-dataset-1227772-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1227772-field-check-2026-07-27.md) |
| `aeolus-dataset-1252739-field-check-2026-07-27.md` | [aeolus-dataset-1252739-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1252739-field-check-2026-07-27.md) |
| `aeolus-dataset-1283761-field-check-2026-07-27.md` | [aeolus-dataset-1283761-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1283761-field-check-2026-07-27.md) |
| `aeolus-dataset-1275749-field-check-2026-07-27.md` | [aeolus-dataset-1275749-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1275749-field-check-2026-07-27.md) |
| `aeolus-dataset-1280608-field-check-2026-07-27.md` | [aeolus-dataset-1280608-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1280608-field-check-2026-07-27.md) |
| `aeolus-dataset-1274164-field-check-2026-07-27.md` | [aeolus-dataset-1274164-field-check-2026-07-27.md](/raw/references/aeolus-dataset-1274164-field-check-2026-07-27.md) |
| `UU57weEVLiuBQpksLmocoUspnJc` | [https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc](https://bytedance.larkoffice.com/wiki/UU57weEVLiuBQpksLmocoUspnJc) |

### 本次修改 / 新增的 wiki 文件

| 范围 | 数量 | 具体修改内容 |
|---|---:|---|
| `wiki/search/dimensions/core/` | 167 | 按已导入字段表生成 Search 维度 core 页面，并在 tags 中写入 `public_large / shared_core / local` 维护类型。 |
| `wiki/search/dimensions/other/` | 471 | 按已导入字段表生成 Search 维度 other 页面，分区 / 技术 / 局部低频字段优先落在此处。 |
| `wiki/search/metrics/core/` | 625 | 按已导入字段表生成 Search 指标 core 页面，并在 tags 中写入 `foundation / local` 维护类型。 |
| `wiki/search/metrics/other/` | 1487 | 按已导入字段表生成 Search 指标 other 页面，局部低频、模型中间和低热字段优先落在此处。 |

### 本次修改的原因

用户确认可以 ingest 后，要求把字段检查表中已导入 wiki 的所有 dataset 字段分别落到 metric / dimension 对应目录，并按 core / other 与维护类型进行分类。本次唯一业务方向为 `search`，字段页只使用已 import 的字段表和 raw 字段检查说明，不直接调用 Aeolus 接口重新取字段。

### 本次修改的冲突点和解决方式

字段热度按同名字段合并后的页面粒度计算：维度页 Top 20% 阈值为 `36`，指标页 Top 20% 阈值为 `7`。分区 / 时间 / 技术字段即使热度较高，也按规则优先作为 `public_large` 维护类型并落入 other；基础 PV、展现、点击、转化、成本、收入和比率类指标按 `foundation` 维护，模型 diff / predict / rank / bid 等字段按局部口径处理。dataset 字段表达式不替代生产 SQL，因此所有字段页状态均为 `partial`，后续如需提升为 verified 需要补 DataPi / Coral / Dorado / SQL 证据。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin $(cat /tmp/data-llm-wiki-field-ingest-paths.txt)
python3 scripts/ingest_check.py --finish-version 20260727-120522-search $(cat /tmp/data-llm-wiki-field-ingest-paths.txt)
```
## 2026-07-27-1155

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-common-datasets-platform-check-2026-07-26.md` | [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md) |
| `datahub-common-datasets-table-platform-check-2026-07-26.md` | [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md) |
| `datahub-common-datasets-table-global-links-2026-07-26.md` | [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md` | [pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md](/wiki/search/pipelines/pipeline-dm-metric-overseas-search-pv-daily-utc0-to-search-core-metrics-by-country.md) | 新建 `Search Core Metrics(by country)` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md` | [pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md](/wiki/search/pipelines/pipeline-dm-overseas-search-adengine-stats-utc0-daily-to-search-adengine-stats-sg.md) | 新建 `search_adengine_stats_sg` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md` | [pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md](/wiki/search/pipelines/pipeline-dm-search-traffic-intent-metrics-di-utc0-to-search-intent-dataset-new-sg.md) | 新建 `Search Intent Dataset New SG` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md](/wiki/search/pipelines/pipeline-dm-search-traffic-ecom-intent-metrics-di-utc0-to-search-ecom-intent-traffic-dataset-global-utc0.md) | 新建 `Search Ecom Intent Traffic Dataset(Global,UTC0)` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md` | [pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md](/wiki/search/pipelines/pipeline-dwa-search-traffic-metrics-di-utc0-to-search-ads-traffic-metrics.md) | 新建 `Search Ads Traffic Metrics` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md` | [pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md](/wiki/search/pipelines/pipeline-dwa-search-traffic-ad-stats-di-utc0-to-ttsa-intent-ad-stats-only-search-sg.md) | 新建 `TTSA Intent Ad Stats (Only Search)_SG` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md` | [pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md](/wiki/search/pipelines/pipeline-dm-search-delivery-model-diff-dataset-di-utc0-to-ttsa-model-diff-v3-sg.md) | 新建 `TTSA Model Diff V3_SG` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md` | [pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md](/wiki/search/pipelines/pipeline-dwa-search-traffic-query-daily-stats-global-di-utc0-to-ttsa-daily-query-dataset-global-utc0.md) | 新建 `TTSA Daily Query Dataset(Global,UTC0)` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md` | [pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md](/wiki/search/pipelines/pipeline-dws-search-addebug-id-funnel-stats-hourly-to-ttsa-delivery-debug-by-ad-group.md) | 新建 `TTSA Delivery Debug by Ad Group` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md` | [pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md](/wiki/search/pipelines/pipeline-dwa-search-delivery-query-ad-stats-di-utc0-to-ttsa-ads-query-analysis-dataset-global-utc0.md) | 新建 `TTSA Ads Query Analysis Dataset(Global ,UTC0)` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| `pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md` | [pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md](/wiki/search/pipelines/pipeline-dm-search-traffic-vertical-intent-metrics-di-utc0-to-ttsa-vertical-traffic-dataset-global-utc0.md) | 新建 `TTSA Vertical Traffic Dataset( Global ,UTC0)` 的 dataset model pipeline，沉淀模型底表 -> Aeolus dataset 的 Mermaid 血缘图、模型 SQL 血缘、主事实任务调度 / baseline 摘要、相关页面和证据。 |
| 11 个 Common dataset 页面 | [datasets](/wiki/search/datasets) | 将 `Pipelines：本次未创建 pipeline 页面` 替换为对应 pipeline 链接；已有 `TTSA Adgap&Start Position` pipeline 链接保持不变。 |

### 本次修改的原因

用户要求把当前已有的 12 个数据集都 ingest pipeline。当前 12 个 dataset 中，`TTSA Adgap&Start Position` 已有完整 adgap pipeline；其余 11 个 Common Search Ads dataset 只有 dataset / table 页面，没有 pipeline 页面，因此本次补齐 11 个缺失 pipeline，并让 12 个 dataset 均能通过相关页面进入 pipeline。

### 本次修改的冲突点和解决方式

Common dataset 的 source model 多数只核到 Aeolus model 底表和 Coral producer task 摘要，未逐表深挖完整 ODS / DWD 上游和长期实例均值。解决方式是 pipeline 页状态标记为 `partial`，血缘图只画真实表和 Aeolus dataset 资产；SQL 血缘写 dataset model 读取关系；`调度与基线` 只写主事实任务的只读 `task get / task alarms` 摘要，baseline 为空则明确写“未获取到”。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin <11 pipeline paths> <11 dataset paths> raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260727-115329-search <同一批路径>
```
## 2026-07-27-1145

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md) | 将 `调度与基线` 改为 baseline 优先、无 baseline 时简版基线表；按 ODS / DWD / DWM / DIM / DWA / dataset 层级列出调度定时、简版理想产出时间、观察耗时和 caveat。 |
| `pipeline-template.md` | [pipeline-template.md](/template/pipeline-template.md) | 补充 pipeline 模板规则：先取真实 baseline relate 链接；拿不到时用 task / relation / instance 证据写简版基线，且单日实例不能写成长期平均。 |

### 本次修改的原因

用户要求 `调度与基线` 如果能拿到基线相关链接就返回 / 写入；拿不到时，需要自己写一个简版基线，按上游到下游层级展示理想产出时间和平均调度时间，并重新 ingest 当前 adgap pipeline 供审查。

### 本次修改的冲突点和解决方式

本次只读查询显示 main task `304619927` 的 `task alarms` 返回 `baseline=null`、`baselines=[]`；`baseline get/list/instances` 走 sg `baseline_global` + `region_value=107` 均返回 404，因此没有可写入的真实 baseline relate 页面链接。平台实例也没有返回 `avgConsumeTime`，所以页面不写长期平均，改写为 `2026-07-25` 成功实例观察耗时，并显式说明 `2026-07-26` 业务分区查询时仍有任务 pending。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin template/pipeline-template.md raw/references/search-adgap-template-demo-platform-check-2026-07-22.md wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260727-114326-search template/pipeline-template.md raw/references/search-adgap-template-demo-platform-check-2026-07-22.md wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md WIKI-LOG.md
```
## 2026-07-27-1128

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md) | 将原 `dwa-search-traffic-adgap-to-ttsa-adgap-start-position.md` 按新命名规则改名；血缘图向上补到 ODS / DWD / DIM / DWM 层，机房同步表放在同一个绿色框内并加 wiki 链接；删除独立同步链路和刷新回填区块；SQL 血缘改为从上到下逐节点说明关键转换。 |
| `dwa-search-traffic-adgap-di-utc0.md` 等引用页面 | [dwa-search-traffic-adgap-di-utc0.md](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md) | 将相关 pipeline 链接更新为新命名页面。 |

### 本次修改的原因

用户指出 pipeline 页面不应重复 table 页面里的同步链路，应该提供从最上游到最下游的完整生产血缘；机房同步表需要在图中同框表达并上色，SQL 血缘需要按节点从上到下说明关键转换，页面命名改为 `pipeline-血缘最上游-to-血缘最下游`。

### 本次修改的冲突点和解决方式

本链路存在多条上游支线。文件名选择主事实链路的最上游 `ods_overseas_log_ad_core_etl_pb` 到最下游 `TTSA Adgap&Start Position`；session / query category / query intent 支线在血缘图和 SQL 血缘中展开。Dorado 当前未返回 task `304619927` 的 baseline 绑定，`baseline get` 对 sg 不支持或返回 404，因此没有写 baseline 页面链接，只记录监控规则和未获取到 baseline relate 页的 caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin template/pipeline-template.md raw/references/search-adgap-template-demo-platform-check-2026-07-22.md wiki/search/pipelines/dwa-search-traffic-adgap-to-ttsa-adgap-start-position.md wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md <引用旧 pipeline 的 wiki 页面> WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260727-112807-search <同一批路径>
```
## 2026-07-27-1037

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](/raw/references/search-adgap-template-demo-platform-check-2026-07-22.md) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](/wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md) | 将原 `search-adgap-intent-demo-lineage.md` 按链路改名；按新 pipeline 模板补可点击 Mermaid DAG、Oceanus Global 主开发任务、US/EU 同步任务、Dorado 监控 / 基线查询结果、相关页面和证据。 |
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](/wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md) | 更新相关 pipeline 链接说明，指向正式链路页。 |
| `ttsa-adgap-start-position.md` 等引用页面 | [ttsa-adgap-start-position.md](/wiki/search/datasets/ttsa-adgap-start-position.md) | 将旧 pipeline 链接统一替换为 `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md`。 |

### 本次修改的原因

用户要求 pipeline ingest 先探索已有页面，能完善就不要新落页；同时要求 DAG 节点可点击跳转、去掉 pipeline owner、补回已核到的开发任务，并新增相关页面和证据区块。本次选择完善已有 adgap pipeline，是因为它已经覆盖 DWA 表到 TTSA Adgap&Start Position dataset 的主链路，不需要新建重复页面。

### 本次修改的冲突点和解决方式

`dorado task alarms` 已核到 main producer 的 3 条 alarm rule，但返回 `baseline=null`、`baselines=[]`；`dorado baseline get --region sg` 当前返回 `DORADO_BASELINE_REGION_UNSUPPORTED`。因此页面只写“未获取到可用 baseline 链接”，不推断平台一定没有基线。上游 `dwd_overseas_search_stats_hourly` 与 `dim_search_session_info_di_utc0` 暂无本地 wiki page，DAG 中只给已有 wiki page 的节点添加 `click` 链接，不假造页面链接。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --begin raw/references/search-adgap-template-demo-platform-check-2026-07-22.md wiki/search/pipelines/search-adgap-intent-demo-lineage.md wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md <引用旧 pipeline 的 wiki 页面> WIKI-LOG.md
python3 scripts/ingest_check.py --finish-version 20260727-103715-search <同一批路径>
```
## 2026-07-26-2330

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-common-datasets-table-global-links-2026-07-26.md` | [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md) |
| `datahub-common-datasets-table-global-links-2026-07-26.json` | [datahub-common-datasets-table-global-links-2026-07-26.json](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.json) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dws-search-addebug-id-funnel-stats-hourly.md` | [dws-search-addebug-id-funnel-stats-hourly.md](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dws_search_addebug_id_funnel_stats_hourly`。 |
| `dim-crm-cdl-advertiser-df-utc0.md` | [dim-crm-cdl-advertiser-df-utc0.md](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dim_crm_cdl_advertiser_df_utc0`。 |
| `dim-overseas-ad.md` | [dim-overseas-ad.md](/wiki/search/tables/dim-overseas-ad.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dim_overseas_ad`。 |
| `dim-overseas-campaign.md` | [dim-overseas-campaign.md](/wiki/search/tables/dim-overseas-campaign.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dim_overseas_campaign`。 |
| `dim-overseas-creative.md` | [dim-overseas-creative.md](/wiki/search/tables/dim-overseas-creative.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `[1_VA]dim_overseas_creative`。 |
| `dim-overseas-creative-product-relation-utc0.md` | [dim-overseas-creative-product-relation-utc0.md](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dim_overseas_creative_product_relation_utc0`。 |
| `dim-overseas-inventory-type.md` | [dim-overseas-inventory-type.md](/wiki/search/tables/dim-overseas-inventory-type.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dim_overseas_inventory_type`。 |
| `dim-overseas-pub-app.md` | [dim-overseas-pub-app.md](/wiki/search/tables/dim-overseas-pub-app.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dim_overseas_pub_app`。 |
| `dim-overseas-pub-country-code-relation-utc0.md` | [dim-overseas-pub-country-code-relation-utc0.md](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dim_overseas_pub_country_code_relation_utc0`。 |
| `dm-overseas-advertiser-department-salesman-utc0.md` | [dm-overseas-advertiser-department-salesman-utc0.md](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md) | 根据 local task id + `--region Singapore` 反查补充 Oceanus Global 开发入口 `dm_overseas_advertiser_department_salesman_utc0`。 |
| `ttsa-query-category-industry-cls-result.md` | [ttsa-query-category-industry-cls-result.md](/wiki/search/tables/ttsa-query-category-industry-cls-result.md) | 仍未获取到主生产 Global 开发入口，按新模板要求在抬头写 `dorado_task_url: "未获取到"`。 |

### 本次修改的原因

用户提供 `dm_overseas_advertiser_department_salesman_utc0` 的 Global 链接后，倒推出上一轮未命中的主要原因是 Oceanus `global-node-uid get` 的 `--region` 参数不能直接用短 region key `sg`，需要用平台展示值 `Singapore`。本次用该规则补齐 10 张原先未命中表的 Global 开发链接，并保留唯一未命中表的抬头缺失标记。

### 本次修改的冲突点和解决方式

`brand_ads.ttsa_query_category_industry_cls_result` 当前只核到 sensor local task，没有核到主生产任务；为避免把 sensor 写成开发入口，本次只在 frontmatter 显式标记 `dorado_task_url: "未获取到"`，等待后续补充主任务名或 Global 链接。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --finish-version 20260726-232257-search <本次 raw/wiki/template 精确路径列表> WIKI-LOG.md
```
## 2026-07-26-2320

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-common-datasets-table-global-links-2026-07-26.md` | [datahub-common-datasets-table-global-links-2026-07-26.md](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.md) |
| `datahub-common-datasets-table-global-links-2026-07-26.json` | [datahub-common-datasets-table-global-links-2026-07-26.json](/raw/references/datahub-common-datasets-table-global-links-2026-07-26.json) |
| `datahub-common-datasets-table-platform-check-2026-07-26.json` | [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dws-search-addebug-id-funnel-stats-hourly.md` | [dws-search-addebug-id-funnel-stats-hourly.md](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-brand-bsh-query-brand-mapping-df-utc0.md` | [dim-brand-bsh-query-brand-mapping-df-utc0.md](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md) | 补充 Oceanus Global 主开发入口 `dim_brand_bsh_query_brand_mapping_df_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-crm-cdl-advertiser-df-utc0.md` | [dim-crm-cdl-advertiser-df-utc0.md](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-ad.md` | [dim-overseas-ad.md](/wiki/search/tables/dim-overseas-ad.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-campaign.md` | [dim-overseas-campaign.md](/wiki/search/tables/dim-overseas-campaign.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-creative.md` | [dim-overseas-creative.md](/wiki/search/tables/dim-overseas-creative.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-creative-product-relation-utc0.md` | [dim-overseas-creative-product-relation-utc0.md](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-ecom-dpa-product-catalog-utc0.md` | [dim-overseas-ecom-dpa-product-catalog-utc0.md](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md) | 补充 Oceanus Global 主开发入口 `dim_overseas_ecom_dpa_product_catalog_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-inventory-type.md` | [dim-overseas-inventory-type.md](/wiki/search/tables/dim-overseas-inventory-type.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-pub-app.md` | [dim-overseas-pub-app.md](/wiki/search/tables/dim-overseas-pub-app.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-pub-country-code-relation-utc0.md` | [dim-overseas-pub-country-code-relation-utc0.md](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-overseas-vertical-advertiser-utc0.md` | [dim-overseas-vertical-advertiser-utc0.md](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md) | 补充 Oceanus Global 主开发入口 `dim_overseas_vertical_advertiser_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dim-search-ad-info-df-utc0.md` | [dim-search-ad-info-df-utc0.md](/wiki/search/tables/dim-search-ad-info-df-utc0.md) | 补充 Oceanus Global 主开发入口 `dim_search_ad_info_df_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接（1 个）。 |
| `dm-metric-overseas-search-pv-daily-utc0.md` | [dm-metric-overseas-search-pv-daily-utc0.md](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md) | 补充 Oceanus Global 主开发入口 `dm_metric_overseas_search_pv_daily_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dm-overseas-advertiser-department-salesman-utc0.md` | [dm-overseas-advertiser-department-salesman-utc0.md](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dm-overseas-search-adengine-stats-utc0-daily.md` | [dm-overseas-search-adengine-stats-utc0-daily.md](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md) | 补充 Oceanus Global 主开发入口 `dm_overseas_search_adengine_stats_utc0_daily`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dm-search-delivery-model-diff-dataset-di-utc0.md` | [dm-search-delivery-model-diff-dataset-di-utc0.md](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dm_search_delivery_model_diff_dataset_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dm-search-traffic-ecom-intent-metrics-di-utc0.md` | [dm-search-traffic-ecom-intent-metrics-di-utc0.md](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dm_search_traffic_ecom_intent_metrics_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dm-search-traffic-intent-metrics-di-utc0.md` | [dm-search-traffic-intent-metrics-di-utc0.md](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dm_search_traffic_intent_metrics_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dm-search-traffic-vertical-intent-metrics-di-utc0.md` | [dm-search-traffic-vertical-intent-metrics-di-utc0.md](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dm_search_traffic_vertical_intent_metrics_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dwa-search-delivery-query-ad-stats-di-utc0.md` | [dwa-search-delivery-query-ad-stats-di-utc0.md](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dwa_search_delivery_query_ad_stats_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dwa-search-shop-ads-roi2-health-tag-di-utc0.md` | [dwa-search-shop-ads-roi2-health-tag-di-utc0.md](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dwa_search_shop_ads_roi2_health_tag_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md) | 补充 Oceanus Global 主开发入口 `dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dwa-search-traffic-ad-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-intent-stats-di-utc0-view.md](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md) | 补充 Oceanus Global 主开发入口 `dwa_search_traffic_ad_intent_stats_di_utc0_view`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dwa-search-traffic-ad-stats-di-utc0.md` | [dwa-search-traffic-ad-stats-di-utc0.md](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dwa_search_traffic_ad_stats_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接（2 个）。 |
| `dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md) | 补充 Oceanus Global 主开发入口 `dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dwa-search-traffic-ecom-metrics-di-utc0.md` | [dwa-search-traffic-ecom-metrics-di-utc0.md](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dwa_search_traffic_ecom_metrics_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接（1 个）。 |
| `dwa-search-traffic-metrics-di-utc0.md` | [dwa-search-traffic-metrics-di-utc0.md](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dwa_search_traffic_metrics_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接（2 个）。 |
| `dwa-search-traffic-query-accumulate-df-utc0.md` | [dwa-search-traffic-query-accumulate-df-utc0.md](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md) | 补充 Oceanus Global 主开发入口 `dwa_search_traffic_query_accumulate_df_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `dwa-search-traffic-query-daily-stats-global-di-utc0.md` | [dwa-search-traffic-query-daily-stats-global-di-utc0.md](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md) | 补充 Oceanus Global 主开发入口 `dwa_search_traffic_query_daily_stats_global_di_utc0`，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |
| `ttsa-query-category-industry-cls-result.md` | [ttsa-query-category-industry-cls-result.md](/wiki/search/tables/ttsa-query-category-industry-cls-result.md) | 补充 Oceanus Global 主开发入口未命中说明，并在开发任务链接 / 表机房信息中补充同步 / 传输 Global 链接未命中说明。 |

### 本次修改的原因

用户指出上一轮 ingest 的 table 页面缺少抬头 Global 开发链接，且相关机房同步 / 传输表的链接没有放入开发链接部分。本次选择 `search` 作为唯一业务方向，是因为这些表都来自 DataHub Common Search Ads dataset model；选择 `tables` 分类，是因为补充对象是模型底表页面的开发入口和同步 / 传输入口。

### 本次修改的冲突点和解决方式

上一轮缺失的原因是只使用 Coral table metadata 与 local Dorado task 摘要，没有继续用表名 / 任务名搜索 Oceanus Global node；直接 local task id 反查 Global UID 对代表表返回空数组，导致生成器保守写了“未反查 Oceanus Global node”。本次改为先沉淀 Oceanus 搜索证据，再只把精确命中的 Global node 写入页面；仅包含词命中的其他表或测试表不写成主开发链接。DECC、task outputs 和完整同步方向没有深挖的地方仍保留 caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --finish-version 20260726-231357-search <本次 raw/wiki 精确路径列表> WIKI-LOG.md
```
## 2026-07-26-2315

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-common-datasets-table-platform-check-2026-07-26.md` | [datahub-common-datasets-table-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.md) |
| `datahub-common-datasets-table-platform-check-2026-07-26.json` | [datahub-common-datasets-table-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-table-platform-check-2026-07-26.json) |
| `datahub-common-datasets-platform-check-2026-07-26.json` | [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dws-search-addebug-id-funnel-stats-hourly.md` | [dws-search-addebug-id-funnel-stats-hourly.md](/wiki/search/tables/dws-search-addebug-id-funnel-stats-hourly.md) | 新建 table 页面，沉淀 `ad_aio.dws_search_addebug_id_funnel_stats_hourly` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-brand-bsh-query-brand-mapping-df-utc0.md` | [dim-brand-bsh-query-brand-mapping-df-utc0.md](/wiki/search/tables/dim-brand-bsh-query-brand-mapping-df-utc0.md) | 新建 table 页面，沉淀 `ad_dim.dim_brand_bsh_query_brand_mapping_df_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-crm-cdl-advertiser-df-utc0.md` | [dim-crm-cdl-advertiser-df-utc0.md](/wiki/search/tables/dim-crm-cdl-advertiser-df-utc0.md) | 新建 table 页面，沉淀 `ad_dim.dim_crm_cdl_advertiser_df_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-ad.md` | [dim-overseas-ad.md](/wiki/search/tables/dim-overseas-ad.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_ad` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-campaign.md` | [dim-overseas-campaign.md](/wiki/search/tables/dim-overseas-campaign.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_campaign` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-creative.md` | [dim-overseas-creative.md](/wiki/search/tables/dim-overseas-creative.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_creative` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-creative-product-relation-utc0.md` | [dim-overseas-creative-product-relation-utc0.md](/wiki/search/tables/dim-overseas-creative-product-relation-utc0.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_creative_product_relation_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-ecom-dpa-product-catalog-utc0.md` | [dim-overseas-ecom-dpa-product-catalog-utc0.md](/wiki/search/tables/dim-overseas-ecom-dpa-product-catalog-utc0.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_ecom_dpa_product_catalog_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-inventory-type.md` | [dim-overseas-inventory-type.md](/wiki/search/tables/dim-overseas-inventory-type.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_inventory_type` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-pub-app.md` | [dim-overseas-pub-app.md](/wiki/search/tables/dim-overseas-pub-app.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_pub_app` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-pub-country-code-relation-utc0.md` | [dim-overseas-pub-country-code-relation-utc0.md](/wiki/search/tables/dim-overseas-pub-country-code-relation-utc0.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_pub_country_code_relation_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-overseas-vertical-advertiser-utc0.md` | [dim-overseas-vertical-advertiser-utc0.md](/wiki/search/tables/dim-overseas-vertical-advertiser-utc0.md) | 新建 table 页面，沉淀 `ad_dim.dim_overseas_vertical_advertiser_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dim-search-ad-info-df-utc0.md` | [dim-search-ad-info-df-utc0.md](/wiki/search/tables/dim-search-ad-info-df-utc0.md) | 新建 table 页面，沉淀 `ad_dim.dim_search_ad_info_df_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dm-metric-overseas-search-pv-daily-utc0.md` | [dm-metric-overseas-search-pv-daily-utc0.md](/wiki/search/tables/dm-metric-overseas-search-pv-daily-utc0.md) | 新建 table 页面，沉淀 `ad_dm.dm_metric_overseas_search_pv_daily_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dm-overseas-advertiser-department-salesman-utc0.md` | [dm-overseas-advertiser-department-salesman-utc0.md](/wiki/search/tables/dm-overseas-advertiser-department-salesman-utc0.md) | 新建 table 页面，沉淀 `ad_dm.dm_overseas_advertiser_department_salesman_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dm-overseas-search-adengine-stats-utc0-daily.md` | [dm-overseas-search-adengine-stats-utc0-daily.md](/wiki/search/tables/dm-overseas-search-adengine-stats-utc0-daily.md) | 新建 table 页面，沉淀 `ad_dm.dm_overseas_search_adengine_stats_utc0_daily` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dm-search-delivery-model-diff-dataset-di-utc0.md` | [dm-search-delivery-model-diff-dataset-di-utc0.md](/wiki/search/tables/dm-search-delivery-model-diff-dataset-di-utc0.md) | 新建 table 页面，沉淀 `ad_dm.dm_search_delivery_model_diff_dataset_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dm-search-traffic-ecom-intent-metrics-di-utc0.md` | [dm-search-traffic-ecom-intent-metrics-di-utc0.md](/wiki/search/tables/dm-search-traffic-ecom-intent-metrics-di-utc0.md) | 新建 table 页面，沉淀 `ad_dm.dm_search_traffic_ecom_intent_metrics_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dm-search-traffic-intent-metrics-di-utc0.md` | [dm-search-traffic-intent-metrics-di-utc0.md](/wiki/search/tables/dm-search-traffic-intent-metrics-di-utc0.md) | 新建 table 页面，沉淀 `ad_dm.dm_search_traffic_intent_metrics_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dm-search-traffic-vertical-intent-metrics-di-utc0.md` | [dm-search-traffic-vertical-intent-metrics-di-utc0.md](/wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md) | 补充 Common dataset model 反向关系和本次表清单证据。 |
| `dwa-search-delivery-query-ad-stats-di-utc0.md` | [dwa-search-delivery-query-ad-stats-di-utc0.md](/wiki/search/tables/dwa-search-delivery-query-ad-stats-di-utc0.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_delivery_query_ad_stats_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dwa-search-shop-ads-roi2-health-tag-di-utc0.md` | [dwa-search-shop-ads-roi2-health-tag-di-utc0.md](/wiki/search/tables/dwa-search-shop-ads-roi2-health-tag-di-utc0.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_shop_ads_roi2_health_tag_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md](/wiki/search/tables/dwa-search-traffic-ad-ecom-intent-stats-di-utc0-view.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_traffic_ad_ecom_intent_stats_di_utc0_view` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dwa-search-traffic-ad-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-intent-stats-di-utc0-view.md](/wiki/search/tables/dwa-search-traffic-ad-intent-stats-di-utc0-view.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_traffic_ad_intent_stats_di_utc0_view` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dwa-search-traffic-ad-stats-di-utc0.md` | [dwa-search-traffic-ad-stats-di-utc0.md](/wiki/search/tables/dwa-search-traffic-ad-stats-di-utc0.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_traffic_ad_stats_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md](/wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md) | 补充 Common dataset model 反向关系和本次表清单证据。 |
| `dwa-search-traffic-ecom-metrics-di-utc0.md` | [dwa-search-traffic-ecom-metrics-di-utc0.md](/wiki/search/tables/dwa-search-traffic-ecom-metrics-di-utc0.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_traffic_ecom_metrics_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dwa-search-traffic-metrics-di-utc0.md` | [dwa-search-traffic-metrics-di-utc0.md](/wiki/search/tables/dwa-search-traffic-metrics-di-utc0.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_traffic_metrics_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dwa-search-traffic-query-accumulate-df-utc0.md` | [dwa-search-traffic-query-accumulate-df-utc0.md](/wiki/search/tables/dwa-search-traffic-query-accumulate-df-utc0.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_traffic_query_accumulate_df_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `dwa-search-traffic-query-daily-stats-global-di-utc0.md` | [dwa-search-traffic-query-daily-stats-global-di-utc0.md](/wiki/search/tables/dwa-search-traffic-query-daily-stats-global-di-utc0.md) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_traffic_query_daily_stats_global_di_utc0` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `ttsa-query-category-industry-cls-result.md` | [ttsa-query-category-industry-cls-result.md](/wiki/search/tables/ttsa-query-category-industry-cls-result.md) | 新建 table 页面，沉淀 `brand_ads.ttsa_query_category_industry_cls_result` 的 Coral metadata、分区、producer task 摘要、Common dataset 下游和同模型关联表。 |
| `search-core-metrics-by-country.md` | [search-core-metrics-by-country.md](/wiki/search/datasets/search-core-metrics-by-country.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `search-adengine-stats-sg.md` | [search-adengine-stats-sg.md](/wiki/search/datasets/search-adengine-stats-sg.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `search-intent-dataset-new-sg.md` | [search-intent-dataset-new-sg.md](/wiki/search/datasets/search-intent-dataset-new-sg.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `search-ecom-intent-traffic-dataset-global-utc0.md` | [search-ecom-intent-traffic-dataset-global-utc0.md](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `search-ads-traffic-metrics.md` | [search-ads-traffic-metrics.md](/wiki/search/datasets/search-ads-traffic-metrics.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `ttsa-intent-ad-stats-only-search-sg.md` | [ttsa-intent-ad-stats-only-search-sg.md](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `ttsa-model-diff-v3-sg.md` | [ttsa-model-diff-v3-sg.md](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `ttsa-daily-query-dataset-global-utc0.md` | [ttsa-daily-query-dataset-global-utc0.md](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `ttsa-delivery-debug-by-ad-group.md` | [ttsa-delivery-debug-by-ad-group.md](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `ttsa-ads-query-analysis-dataset-global-utc0.md` | [ttsa-ads-query-analysis-dataset-global-utc0.md](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |
| `ttsa-vertical-traffic-dataset-global-utc0.md` | [ttsa-vertical-traffic-dataset-global-utc0.md](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | 更新 Backing tables / Tables 链接，指向本次补齐的模型底表页面。 |

### 本次修改的原因

用户要求继续 ingest DataHub Common 这些数据集的所有模型底表，并且包括维表，同时让 dataset 页面与 table 页面之间互相链接和说明。本次选择 `search` 作为唯一业务方向，是因为底表全部来自 Search Ads / Common 的 11 个 Aeolus dataset model；选择 `tables` 分类，是因为本次沉淀对象是模型来源表、维表和视图。

### 本次修改的冲突点和解决方式

31 张模型表中只有 `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` 和 `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view` 已有深度页面；为避免覆盖已有人工/历史沉淀，本次只为这两页追加 Common dataset 反向关系和新证据。其余表按 table template 新建页面。Dorado / Oceanus Global 链路本次未逐表深挖，因此页面中的开发任务链接只写 Coral 返回的 local Dorado task 摘要，并明确 Global node 待补核。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --finish-version 20260726-225418-search <本次 raw/wiki 精确路径列表> WIKI-LOG.md
```
## 2026-07-26-2235

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `datahub-common-datasets-platform-check-2026-07-26.md` | [datahub-common-datasets-platform-check-2026-07-26.md](/raw/references/datahub-common-datasets-platform-check-2026-07-26.md) |
| `datahub-common-datasets-platform-check-2026-07-26.json` | [datahub-common-datasets-platform-check-2026-07-26.json](/raw/references/datahub-common-datasets-platform-check-2026-07-26.json) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `search-core-metrics-by-country.md` | [search-core-metrics-by-country.md](/wiki/search/datasets/search-core-metrics-by-country.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Core Metrics(by country)` 对应的 Aeolus dataset `Search Core Metrics(by country)`、字段统计、模型关系、底表和白皮书入口。 |
| `search-adengine-stats-sg.md` | [search-adengine-stats-sg.md](/wiki/search/datasets/search-adengine-stats-sg.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Adengine Stats` 对应的 Aeolus dataset `search_adengine_stats_sg`、字段统计、模型关系、底表和白皮书入口。 |
| `search-intent-dataset-new-sg.md` | [search-intent-dataset-new-sg.md](/wiki/search/datasets/search-intent-dataset-new-sg.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Intent Analysis` 对应的 Aeolus dataset `Search Intent Dataset New SG`、字段统计、模型关系、底表和白皮书入口。 |
| `search-ecom-intent-traffic-dataset-global-utc0.md` | [search-ecom-intent-traffic-dataset-global-utc0.md](/wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Ecom Intent Analysis` 对应的 Aeolus dataset `Search Ecom Intent Traffic Dataset(Global,UTC0)`、字段统计、模型关系、底表和白皮书入口。 |
| `search-ads-traffic-metrics.md` | [search-ads-traffic-metrics.md](/wiki/search/datasets/search-ads-traffic-metrics.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Traffic Metrics(Inner &Out Flow)` 对应的 Aeolus dataset `Search Ads Traffic Metrics`、字段统计、模型关系、底表和白皮书入口。 |
| `ttsa-intent-ad-stats-only-search-sg.md` | [ttsa-intent-ad-stats-only-search-sg.md](/wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Intent  Ads Analysis` 对应的 Aeolus dataset `TTSA Intent Ad Stats (Only Search)_SG`、字段统计、模型关系、底表和白皮书入口。 |
| `ttsa-model-diff-v3-sg.md` | [ttsa-model-diff-v3-sg.md](/wiki/search/datasets/ttsa-model-diff-v3-sg.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Model DIff` 对应的 Aeolus dataset `TTSA Model Diff V3_SG`、字段统计、模型关系、底表和白皮书入口。 |
| `ttsa-daily-query-dataset-global-utc0.md` | [ttsa-daily-query-dataset-global-utc0.md](/wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Ads&Organic Query` 对应的 Aeolus dataset `TTSA Daily Query Dataset(Global,UTC0)`、字段统计、模型关系、底表和白皮书入口。 |
| `ttsa-delivery-debug-by-ad-group.md` | [ttsa-delivery-debug-by-ad-group.md](/wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `Search Delivery Funnel` 对应的 Aeolus dataset `TTSA Delivery Debug by Ad Group`、字段统计、模型关系、底表和白皮书入口。 |
| `ttsa-ads-query-analysis-dataset-global-utc0.md` | [ttsa-ads-query-analysis-dataset-global-utc0.md](/wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md) | 新建 dataset 页面，沉淀 DataHub Common 节点 `TTSA Ads Query  Analysis` 对应的 Aeolus dataset `TTSA Ads Query Analysis Dataset(Global ,UTC0)`、字段统计、模型关系、底表和白皮书入口。 |
| `ttsa-vertical-traffic-dataset-global-utc0.md` | [ttsa-vertical-traffic-dataset-global-utc0.md](/wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md) | 补充 DataHub Common 节点链接和本次 Common 清单证据。 |

### 本次修改的原因

用户要求将 DataHub portal `Search Ads / Common` 下所有数据集信息 ingest 到当前项目。选择 `search` 作为唯一业务方向，是因为页面 pillar 为 Search Ads，11 个 Common 节点全部映射到 Aeolus SG app `TTMP Search Ads (801258)` 的数据集；选择 `datasets` 分类，是因为本次沉淀对象是 DataHub / Aeolus 消费层 dataset，而不是底表、字段或生产链路。

### 本次修改的冲突点和解决方式

DataHub 节点展示名不总是 Aeolus dataset 原名，例如 `Search Ads&Organic Query` 实际映射到 `TTSA Daily Query Dataset(Global,UTC0)`。解决方式是页面 title、文件名和风神链接使用 Aeolus dataset 原名，DataHub 展示名只写入相关看板链接和 Caveat。另有大量底表和字段尚无 canonical wiki 页；本次只沉淀 dataset 页面和 raw 平台摘要，不批量生成 table stub 或字段页，避免扩大变更范围。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py --finish-version 20260726-222925-search raw/references/datahub-common-datasets-platform-check-2026-07-26.md raw/references/datahub-common-datasets-platform-check-2026-07-26.json wiki/search/datasets/search-core-metrics-by-country.md wiki/search/datasets/search-adengine-stats-sg.md wiki/search/datasets/search-intent-dataset-new-sg.md wiki/search/datasets/search-ecom-intent-traffic-dataset-global-utc0.md wiki/search/datasets/search-ads-traffic-metrics.md wiki/search/datasets/ttsa-intent-ad-stats-only-search-sg.md wiki/search/datasets/ttsa-model-diff-v3-sg.md wiki/search/datasets/ttsa-daily-query-dataset-global-utc0.md wiki/search/datasets/ttsa-delivery-debug-by-ad-group.md wiki/search/datasets/ttsa-ads-query-analysis-dataset-global-utc0.md wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md WIKI-LOG.md
```
## 2026-07-24-1600

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `aeolus-dataset-1274164-field-check-2026-07-24.md` | [aeolus-dataset-1274164-field-check-2026-07-24.md](</raw/references/aeolus-dataset-1274164-field-check-2026-07-24.md>) |
| `aeolus-dataset-1274164-field-heat-2026-07-24.csv` | [aeolus-dataset-1274164-field-heat-2026-07-24.csv](</raw/references/aeolus-dataset-1274164-field-heat-2026-07-24.csv>) |
| `ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md` | [ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md](</raw/references/ttsa-vertical-traffic-dataset-platform-check-2026-07-24.md>) |
| `ttsa-vertical-traffic-dataset-sql-node-2026-07-24.sql` | [ttsa-vertical-traffic-dataset-sql-node-2026-07-24.sql](</raw/code/ttsa-vertical-traffic-dataset-sql-node-2026-07-24.sql>) |
| `dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view-producer-307052059-sg-2026-07-24.sql` | [dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view-producer-307052059-sg-2026-07-24.sql](</raw/code/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view-producer-307052059-sg-2026-07-24.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `ttsa-vertical-traffic-dataset-global-utc0.md` | [ttsa-vertical-traffic-dataset-global-utc0.md](</wiki/search/datasets/ttsa-vertical-traffic-dataset-global-utc0.md>) | 新建 dataset 页面，沉淀 Aeolus dataset 1274164 的 owner、model、required filter、sync、底表和字段分类摘要。 |
| `dm-search-traffic-vertical-intent-metrics-di-utc0.md` | [dm-search-traffic-vertical-intent-metrics-di-utc0.md](</wiki/search/tables/dm-search-traffic-vertical-intent-metrics-di-utc0.md>) | 新建物理底表页，沉淀 `ad_dm.dm_search_traffic_vertical_intent_metrics_di_utc0` 的描述、分区、primary key、sensor 和 dataset SQL node 关系。 |
| `dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md` | [dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md](</wiki/search/tables/dwa-search-traffic-ad-vertical-intent-stats-di-utc0-view.md>) | 新建 view 底表页，沉淀 `ad_dwa.dwa_search_traffic_ad_vertical_intent_stats_di_utc0_view` 的 view SQL、上游表、分组粒度和 dataset join 关系。 |
| `metrics/core/*.md` | [metrics/core](</wiki/search/metrics/core/>) | 按 `role=metric` 且 `heat>0` 维护热门指标字段，共 90 页；已有同名页只补充本 dataset 差异行。 |
| `metrics/other/*.md` | [metrics/other](</wiki/search/metrics/other/>) | 按 `role=metric` 且 `heat=0` 维护非热门指标字段，共 272 页。 |
| `dimensions/core/*.md` | [dimensions/core](</wiki/search/dimensions/core/>) | 按 `role=dimension` 且 `heat>0` 维护热门维度字段，共 38 页；已有同名页只补充本 dataset 差异行。 |
| `dimensions/other/*.md` | [dimensions/other](</wiki/search/dimensions/other/>) | 按 `role=dimension` 且 `heat=0` 维护非热门维度字段，共 50 页。 |

### 本次修改的原因

用户要求将 `TTSA Vertical Traffic Dataset( Global ,UTC0)` 的相关信息、底表和字段信息 ingest 到 wiki，并沿用热度分类。选择 `search` 作为唯一业务方向，是因为 dataset group 为 `Search Ads DE`，底表和字段均围绕 TTSA Search Ads vertical traffic / intent 分析；dataset 写入 `wiki/search/datasets`，底表写入 `wiki/search/tables`，字段按 Aeolus `role` 拆为 metrics / dimensions，并按 `heat > 0` 进入 core、`heat = 0` 进入 other。

### 本次修改的冲突点和解决方式

本次字段规模为 450 个，直接把全量字段表塞进 dataset 正文会降低可读性；解决方式是将全量字段保存在 raw CSV，并为每个字段生成 canonical metric / dimension 页面，dataset 页只列出 Top 示例和统计摘要。另有 `country_code` / `Country Code`、`dollar_cost` / `Dollar Cost` 等规范化文件名冲突；解决方式是 exact 同名字段并入已有页，不同消费层表达式用最小后缀消歧，避免把底层字段和展示口径合并错。已有 `TTSA Adgap&Start Position` 同名字段页保留原内容，只追加本 dataset 的差异行、相关 dataset/table 和 raw 证据。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py <本次 raw/wiki 精确路径列表> WIKI-LOG.md
```
## 2026-07-24-0000

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `aeolus-dataset-1292403-field-check-2026-07-24.md` | [aeolus-dataset-1292403-field-check-2026-07-24.md](</raw/references/aeolus-dataset-1292403-field-check-2026-07-24.md>) |
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](</raw/references/search-adgap-template-demo-platform-check-2026-07-22.md>) |
| `adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md` | [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](</raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md>) |
| `pasted_file1_search_gap.sql` | [pasted_file1_search_gap.sql](</raw/code/pasted_file1_search_gap.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `p-date.md` | [p-date.md](</wiki/search/dimensions/core/p-date.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `search-tab-display.md` | [search-tab-display.md](</wiki/search/dimensions/core/search-tab-display.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `g-pos.md` | [g-pos.md](</wiki/search/dimensions/core/g-pos.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `adgap.md` | [adgap.md](</wiki/search/dimensions/core/adgap.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `search-pv.md` | [search-pv.md](</wiki/search/metrics/core/search-pv.md>) | 更新字段页；按 Aeolus role=`metric` 与 heat > 0 落 core 维护。 |
| `is-contain-pseudo.md` | [is-contain-pseudo.md](</wiki/search/dimensions/core/is-contain-pseudo.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `start-position.md` | [start-position.md](</wiki/search/dimensions/core/start-position.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `country-code.md` | [country-code.md](</wiki/search/dimensions/core/country-code.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `tag.md` | [tag.md](</wiki/search/dimensions/core/tag.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `show-count.md` | [show-count.md](</wiki/search/metrics/core/show-count.md>) | 新建字段页；按 Aeolus role=`metric` 与 heat > 0 落 core 维护。 |
| `is-local-service-poi-strong-intent.md` | [is-local-service-poi-strong-intent.md](</wiki/search/dimensions/core/is-local-service-poi-strong-intent.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `rit.md` | [rit.md](</wiki/search/dimensions/core/rit.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `search-tab.md` | [search-tab.md](</wiki/search/dimensions/core/search-tab.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `zone.md` | [zone.md](</wiki/search/dimensions/core/zone.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `search-new-source.md` | [search-new-source.md](</wiki/search/dimensions/core/search-new-source.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `ecom-intent-cate.md` | [ecom-intent-cate.md](</wiki/search/dimensions/core/ecom-intent-cate.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `adgap-or-start-position.md` | [adgap-or-start-position.md](</wiki/search/dimensions/core/adgap-or-start-position.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `region.md` | [region.md](</wiki/search/dimensions/core/region.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `is-ecom-intent.md` | [is-ecom-intent.md](</wiki/search/dimensions/core/is-ecom-intent.md>) | 更新字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `dollar-cost.md` | [dollar-cost.md](</wiki/search/metrics/core/dollar-cost.md>) | 新建字段页；按 Aeolus role=`metric` 与 heat > 0 落 core 维护。 |
| `if-monetize.md` | [if-monetize.md](</wiki/search/dimensions/core/if-monetize.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat > 0 落 core 维护。 |
| `product-card-start-position.md` | [product-card-start-position.md](</wiki/search/dimensions/other/product-card-start-position.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat = 0 落 other 维护。 |
| `live-start-position.md` | [live-start-position.md](</wiki/search/dimensions/other/live-start-position.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat = 0 落 other 维护。 |
| `video-start-position.md` | [video-start-position.md](</wiki/search/dimensions/other/video-start-position.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat = 0 落 other 维护。 |
| `shop-card-start-position.md` | [shop-card-start-position.md](</wiki/search/dimensions/other/shop-card-start-position.md>) | 新建字段页；按 Aeolus role=`dimension` 与 heat = 0 落 other 维护。 |
| `detection-uv.md` | [detection-uv.md](</wiki/search/metrics/other/detection-uv.md>) | 新建字段页；按 Aeolus role=`metric` 与 heat = 0 落 other 维护。 |
| `avgstartpos.md` | [avgstartpos.md](</wiki/search/metrics/other/avgstartpos.md>) | 新建字段页；按 Aeolus role=`metric` 与 heat = 0 落 other 维护。 |
| `ttsa-adgap-start-position.md` | [ttsa-adgap-start-position.md](</wiki/search/datasets/ttsa-adgap-start-position.md>) | 补全相关 metrics / dimensions 链接，指向本次 ingest 的全量字段页。 |

### 本次修改的原因

用户要求把 `TTSA Adgap&Start Position` 中所有热门字段 ingest 到 wiki；选择 `search` 作为唯一业务方向，是因为现有 dataset、底表、pipeline、PRD 和 SQL 证据均属于 search adgap / start position 场景。字段页按 Aeolus 返回的角色拆到 `metrics` 与 `dimensions`，并按字段热度维护到 core / other：`heat > 0` 视为热门字段，落入 `core`；`heat = 0` 视为不热门字段，落入 `other`。

### 本次修改的冲突点和解决方式

现有 raw 字段检查摘要只列出 Top 20，但 dataset 字段总数为 27；解决方式是在本次 ingest 前用只读 `export_aeolus_field_heat.mjs` 复核完整字段清单，并把全量字段表补入 raw 证据。另有两个同名近似展示字段 `Search Tab` 与 `search_tab`，以及带必选标记的 `tag(必选)` / `Adgap Or Start Position(必选)`；解决方式是保留原始 title，文件名只在必要时消歧，正文中明确展示字段与底层表达式差异。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py raw/references/aeolus-dataset-1292403-field-check-2026-07-24.md wiki/search/datasets/ttsa-adgap-start-position.md wiki/search/metrics/core wiki/search/metrics/other wiki/search/dimensions/core wiki/search/dimensions/other WIKI-LOG.md
```
## 2026-07-23-1758

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-query-info-di-utc0-platform-check-2026-07-23.md` | [dwa-search-traffic-query-info-di-utc0-platform-check-2026-07-23.md](</raw/references/dwa-search-traffic-query-info-di-utc0-platform-check-2026-07-23.md>) |
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](</raw/references/search-adgap-template-demo-platform-check-2026-07-22.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-query-info-di-utc0.md` | [dwa-search-traffic-query-info-di-utc0.md](</wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md>) | 补充主 producer Oceanus Global 链接 `NHRvziBjd`、cross-region Global 链接 `N34noa7fQ`，并更新 local task mapping。 |
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 补充主 producer Oceanus Global 链接 `zkWTwT3r`，以及 US / EU outbound Global 链接 `N4Bv1f9mj`、`Nx4LmB2aP` 和 local task mapping。 |

### 本次修改的原因

用户指出既然能通过 Dorado / Oceanus 拿到生产 SQL，就应该在 table 页补开发 Global 链接。本次继续用 Oceanus `tree-node search` 与 `node local-task-id get` 补核 Global node 和 regional local task mapping，只修正 search 业务下两张已有 table 页的开发入口，不扩展到其他业务或其他类别。

### 本次修改的冲突点和解决方式

上一轮 query_info 页面和更早的 adgap 页面都把 Global node 写成“未核到”，但后续 Oceanus 查询能核到主 producer 与部分同步 / 汇聚任务的 Global node。解决方式是保留旧 raw 平台证据的 SQL 结论，同时追加 Oceanus Global node 证据，并把 wiki frontmatter `dorado_task_url` 与正文链接改为 Global first。历史日志不回写改动，只用本次日志记录修正原因。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md WIKI-LOG.md
```
## 2026-07-23-1744

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dwa-search-traffic-query-info-di-utc0-platform-check-2026-07-23.md` | [dwa-search-traffic-query-info-di-utc0-platform-check-2026-07-23.md](</raw/references/dwa-search-traffic-query-info-di-utc0-platform-check-2026-07-23.md>) |
| `dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-07-23.sql` | [dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-07-23.sql](</raw/code/dwa-search-traffic-query-info-di-utc0-producer-304609852-sg-2026-07-23.sql>) |
| `dwa-search-traffic-query-info-di-utc0-cross-region-304610044-sg-2026-07-23.sql` | [dwa-search-traffic-query-info-di-utc0-cross-region-304610044-sg-2026-07-23.sql](</raw/code/dwa-search-traffic-query-info-di-utc0-cross-region-304610044-sg-2026-07-23.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-query-info-di-utc0.md` | [dwa-search-traffic-query-info-di-utc0.md](</wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md>) | 新建 table 页面，沉淀 `ad_dwa.dwa_search_traffic_query_info_di_utc0` 的 query 粒度、分区、SG detailed producer、cross-region 汇聚、VA replica sync、上下游和 `Gaming / Ent version=0` 过滤影响。 |

### 本次修改的原因

用户要求获取 `ad_dwa.dwa_search_traffic_query_info_di_utc0` 的内容并 ingest 到 wiki，同时基于完整 SQL 判断 `Gaming / Ent` 是否可以先过滤 `version=0`。本次选择 `search` 作为唯一业务方向，因为目标表、上游 session 表和 query intent/tag 来源都服务搜索 query 流量标签画像；选择 `tables` 分类，因为本次沉淀对象是 Hive 物理表的生产链路、粒度、分区和上下游。平台补证据使用 Hive metadata 与 Dorado task/code 只读查询，关键证据已先落到 `raw/references` 与 `raw/code`。

### 本次修改的冲突点和解决方式

需求侧关注过滤旧模型中文 tag 后是否会导致搜索流量主表变少；SG detailed producer SQL 显示主驱动表是 `session_tb`，`Gaming` 和 `Ent` 标签均通过 `left join query_cate` 拼接，因此在当前生产 SQL 内过滤 `Gaming / Ent version=0` 不会直接减少目标表 query 行，只会让仅有旧标签的 query 对应标签字段变为 `NULL`。如果下游消费使用 inner join 或过滤 `gaming_tag/ent_tag is not null`，下游行数仍可能减少。US / EU local detailed producer code 本次因鉴权未读到，保留为上线前待补核 caveat。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/tables/dwa-search-traffic-query-info-di-utc0.md WIKI-LOG.md
```
## 2026-07-23-1445

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dataset-template.md` | [dataset-template.md](</template/dataset-template.md>) |
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](</raw/references/search-adgap-template-demo-platform-check-2026-07-22.md>) |
| `adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md` | [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](</raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md>) |
| `pasted_file1_search_gap.sql` | [pasted_file1_search_gap.sql](</raw/code/pasted_file1_search_gap.sql>) |
| `pasted_file2_search_gap.sql` | [pasted_file2_search_gap.sql](</raw/code/pasted_file2_search_gap.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `ttsa-adgap-start-position.md` | [ttsa-adgap-start-position.md](</wiki/search/datasets/ttsa-adgap-start-position.md>) | 按最新 dataset 模板重写页面结构，改为数据集信息、模型关系、底表以及相关依赖项、业务场景以及举例、白皮书、相关看板链接、相关页面、证据；将主链接改为风神 dataset dataManage 链接，DataHub portal 只保留在相关看板链接中。 |

### 本次修改的原因

用户要求按新的 dataset template 重新 ingest `TTSA Adgap&Start Position` 页面，并指出看板不应做主动兜底维护。因此本次只重编译 search 业务下的这一页 dataset canonical 页面，同时收敛 dataset 模板中的 CLI 调用规则，避免后续 ingest 为看板链接主动扫 dashboard / report。

### 本次修改的冲突点和解决方式

PRD 明确给出的是 DataHub portal 看板链接，不是风神 dataset 链接；解决方式是把 DataHub URL 放在正文 `相关看板链接`，frontmatter 和 `数据集信息` 中使用 Aeolus SG dataManage dataset 链接。白皮书入口来自 Aeolus model info 的 `baseConf.demoUrl`，写入正文 `白皮书`；字段和底表关系继续以 `dataset-fields` / `dataset-model-info` 与已有 raw 平台证据为准。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py template/dataset-template.md wiki/search/datasets/ttsa-adgap-start-position.md WIKI-LOG.md
```
## 2026-07-22-1705

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `pipeline-template.md` | [pipeline-template.md](</template/pipeline-template.md>) |
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](</raw/references/search-adgap-template-demo-platform-check-2026-07-22.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | 将血缘图改为自上而下的资产图，只保留表和 Aeolus dataset 节点；删除 CTE、聚合步骤和 DataHub portal 节点，把 join / aggregation / partition write 逻辑写入目标表框内。 |

### 本次修改的原因

用户要求血缘图必须自上而下，并且只放表 / 数据集这类资产；聚合或透传逻辑应直接写在表的框里。因此本次修正当前 pipeline 页的血缘图语义，并同步更新 pipeline 模板规则。

### 本次修改的冲突点和解决方式

本次没有新增平台证据冲突；`main CTE`、`adgap aggregation` 和 `start position aggregation` 是 SQL 逻辑而不是资产，所以从图中移除。DataHub portal 是消费页面而不是 dataset 资产，也从图中移除；Aeolus dataset `1292403` 作为消费层资产保留。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md WIKI-LOG.md
```
## 2026-07-22-1703

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `pipeline-template.md` | [pipeline-template.md](</template/pipeline-template.md>) |
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](</raw/references/search-adgap-template-demo-platform-check-2026-07-22.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | 修复 Mermaid 血缘图渲染错误，去掉边标签里的 SQL 表达式、括号和加号，把图改成只展示主链路节点与方向。 |

### 本次修改的原因

用户反馈当前血缘图在渲染器中报 `Error parsing Mermaid diagram`，错误点来自边标签里的 `lag(g_pos) + adgap aggregation`。因此本次将图改成更稳定的 Mermaid 写法：节点 ID 和边关系保持简单，复杂 SQL 转换继续放在 `SQL 血缘` 文字说明里。

### 本次修改的冲突点和解决方式

本次没有新增平台证据冲突；只是修复图形表达和模板规则。模板同步收紧为默认不写边标签，必须写时也不能把 SQL 表达式、括号、加号、斜杠、`&` 或中文标点放入边标签，避免后续页面重复出现 Mermaid 解析失败。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md WIKI-LOG.md
```
## 2026-07-22-1700

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `dataset-template.md` | [dataset-template.md](</template/dataset-template.md>) |
| `metric-template.md` | [metric-template.md](</template/metric-template.md>) |
| `dimension-template.md` | [dimension-template.md](</template/dimension-template.md>) |
| `table-template.md` | [table-template.md](</template/table-template.md>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `ttsa-adgap-start-position.md` | [ttsa-adgap-start-position.md](</wiki/search/datasets/ttsa-adgap-start-position.md>) | 将 dataset 页面文件名从带 id 后缀的 `ttsa-adgap-start-position-1292403.md` 调整为按 dataset 原始展示名命名的 `ttsa-adgap-start-position.md`。 |
| `is-ecom-intent.md` | [is-ecom-intent.md](</wiki/search/dimensions/core/is-ecom-intent.md>) | 更新指向 dataset 页的新路径。 |
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | 更新指向 dataset 页的新路径。 |
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 更新指向 dataset 页的新路径。 |

### 本次修改的原因

用户要求规定页面命名：表、数据集、指标和维度尽量按照对象原始名称命名，不篡改、不新增内容，除非存在命名冲突。因此本次补充四类模板的页面命名规则，并把现有 dataset 展示页去掉不必要的 dataset id 后缀。

### 本次修改的冲突点和解决方式

当前同业务下没有同名 `TTSA Adgap&Start Position` dataset 页面，因此不需要保留 `1292403` 作为文件名消歧信息；dataset id 仍保留在页面 frontmatter 和正文 `数据集 ID` 栏目中。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/datasets/ttsa-adgap-start-position.md wiki/search/dimensions/core/is-ecom-intent.md wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md WIKI-LOG.md
```
## 2026-07-22-1656

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](</raw/references/search-adgap-template-demo-platform-check-2026-07-22.md>) |
| `pasted_file1_search_gap.sql` | [pasted_file1_search_gap.sql](</raw/code/pasted_file1_search_gap.sql>) |
| `pasted_file2_search_gap.sql` | [pasted_file2_search_gap.sql](</raw/code/pasted_file2_search_gap.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | 补充 pipeline 血缘图，用 Mermaid 展示 DWD 明细、session intent 维表、ad 维表、producer CTE、DWA 目标表、US/EU outbound 分区和 Aeolus dataset / DataHub 消费层之间的主链路。 |

### 本次修改的原因

pipeline 页面只写文字血缘不够直观，用户明确指出血缘需要画成血缘图。因此本次把血缘图补进当前展示页，并同步把 `template/pipeline-template.md` 的 PAGE TEMPLATE 调整为包含 `血缘图` 栏目，后续 pipeline ingest 默认必须画 Mermaid 主链路图。

### 本次修改的冲突点和解决方式

本次没有新增平台取证冲突；图中只画已在 producer SQL、raw 证据和 dataset model 中核到的主链路。Coral transitive lineage 和未核到的 scheduler direct upstream 仍保留在文字 caveat 中，不画成实线主链路，避免把未核实关系视觉化为 canonical 事实。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md WIKI-LOG.md
```
## 2026-07-22-1645

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `search-adgap-template-demo-platform-check-2026-07-22.md` | [search-adgap-template-demo-platform-check-2026-07-22.md](</raw/references/search-adgap-template-demo-platform-check-2026-07-22.md>) |
| `adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md` | [adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md](</raw/prds/adgap-pv-mingap-intent-filters-prd-NUq4dwf23otcT6x06qMlFeBkgeU.md>) |
| `pasted_file1_search_gap.sql` | [pasted_file1_search_gap.sql](</raw/code/pasted_file1_search_gap.sql>) |
| `pasted_file2_search_gap.sql` | [pasted_file2_search_gap.sql](</raw/code/pasted_file2_search_gap.sql>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 新建 table 展示页，按 table 模板沉淀 `ad_dwa.dwa_search_traffic_adgap_di_utc0` 的粒度、主键、分区、producer task、US/EU outbound 传输任务、上下游和证据。 |
| `search-pv.md` | [search-pv.md](</wiki/search/metrics/core/search-pv.md>) | 新建 metric 展示页，固定 `search_pv` 在生产 SQL 中的 `count(DISTINCT search_id)` 口径，以及 Aeolus dataset 中读取预聚合字段的消费层口径。 |
| `is-ecom-intent.md` | [is-ecom-intent.md](</wiki/search/dimensions/core/is-ecom-intent.md>) | 新建 dimension 展示页，说明 `is_ecom_intent` 由 `ecom_intent_cate IS NOT NULL` 派生，并保留源枚举字段和布尔字段的边界。 |
| `ttsa-adgap-start-position.md` | [ttsa-adgap-start-position.md](</wiki/search/datasets/ttsa-adgap-start-position.md>) | 新建 dataset 展示页，记录 Aeolus dataset `1292403` 的 app、region、backing table、required row filter、暴露字段和 DataHub URL 解析 caveat。 |
| `pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md` | [pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md](</wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md>) | 新建 pipeline 展示页，沉淀 DWD 明细与 session intent 维表到 DWA adgap 表，再到 Aeolus dataset 的 SQL 血缘、调度、同步、刷新和回填边界。 |

### 本次修改的原因

用户要求基于最新模板做一次真实 ingest 展示，除 `topics` 和 `playbooks` 外，每个类别都产出一页，并允许在过程中只补充模板规则、不改页面模板。选择 `search` 作为唯一业务方向，是因为当前 raw 中已有 adgap PRD 和 search gap SQL，平台只读证据也能核到 `ad_dwa.dwa_search_traffic_adgap_di_utc0`、Aeolus dataset `1292403` 和 producer task SQL；这能同时支撑 table / metric / dimension / dataset / pipeline 五类页面，且不需要跨业务。

本次使用的平台工具包括 Coral / Hive / Dorado / Oceanus / Aeolus：Coral 补表 metadata 和字段；Dorado task 证据补 producer SQL、US/EU DES-HDFS outbound 和 DECC 注释；Aeolus 补 dataset fields、model info、required filter 和 sync 配置；Oceanus search 未核到可用 Global node，因此 table 页保留 local task caveat，不写未验证 Global URL。另根据实际踩坑补充了非 table 模板的 AGENT-ONLY 规则，例如 DataHub portal URL 不能直接 `resolve-report` 时的 dataset 定位规则、消费层 metric/dimension 与生产 SQL 口径分离、以及 Coral lineage 输出过大时的摘要沉淀规则。

### 本次修改的冲突点和解决方式

冲突点一是 PRD 提到的是 DataHub portal URL，而 `aeolus resolve-report --url` 对 `ttads-datahub-lark.tiktok-row.net` 返回 unsupported host；解决方式是记录失败命令，再用 `aeolus list-authorized --keyword gap` 找到 dataset `1292403`，并用 fields / model-info 核 backing table。冲突点二是 `adgap` 在生产表字段里表示相邻广告位置间隔，而 dataset 里暴露表达式为 `coalesce(adgap-1, -2)`；解决方式是 dataset 页保留消费层表达式，table / pipeline 页保留生产表字段和 SQL 计算逻辑。冲突点三是 producer task 可读但 Oceanus Global node 未核到；解决方式是 table 页只写 local task id 和 caveat，不构造未验证 Global URL。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py raw/references/search-adgap-template-demo-platform-check-2026-07-22.md wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md wiki/search/metrics/core/search-pv.md wiki/search/dimensions/core/is-ecom-intent.md wiki/search/datasets/ttsa-adgap-start-position.md wiki/search/pipelines/pipeline-ods-overseas-log-ad-core-etl-pb-to-ttsa-adgap-start-position.md WIKI-LOG.md
```
