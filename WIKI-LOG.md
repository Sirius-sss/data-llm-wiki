# Change Log
## 2026-07-28-字段日志热度-ingest

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `aeolus-field-usage-log-2026-07-26.csv` | [aeolus-field-usage-log-2026-07-26.csv](/raw/references/aeolus-field-usage-log-2026-07-26.csv) |
| `aeolus-field-usage-log-2026-07-26.md` | [aeolus-field-usage-log-2026-07-26.md](/raw/references/aeolus-field-usage-log-2026-07-26.md) |
| `aeolus-field-usage-log-diff-2026-07-26.md` | [aeolus-field-usage-log-diff-2026-07-26.md](/raw/references/aeolus-field-usage-log-diff-2026-07-26.md) |
| `Lark sheet` | [https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951](https://bytedance.sg.larkoffice.com/sheets/JFGNs72HJhISUbtPcfzlejHhgDf?sheet=7e3951) |

### 本次修改 / 新增的 wiki 文件

| 范围 | 数量 | 具体修改内容 |
|---|---:|---|
| `wiki/search/dimensions/core/` | 78 | 按 Aeolus query log 180 天字段 PV/UV 更新 4 个 Search 流量 dataset 的核心维度页，并写入 `public_large / shared_core / local` 维护类型。 |
| `wiki/search/dimensions/other/` | 7 | 按日志热度和维度规则更新局部 / 技术 / 低频维度页；如分类变化则移动到对应目录。 |
| `wiki/search/metrics/core/` | 556 | 按日志热度和基础指标规则更新核心指标页，并写入 `foundation / local` 维护类型。 |
| `wiki/search/metrics/other/` | 1041 | 按日志热度更新局部低频、模型中间和长尾指标页；如分类变化则移动到对应目录。 |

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
