# Change Log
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
| `search-adgap-intent-demo-lineage.md` | [search-adgap-intent-demo-lineage.md](</wiki/search/pipelines/search-adgap-intent-demo-lineage.md>) | 将血缘图改为自上而下的资产图，只保留表和 Aeolus dataset 节点；删除 CTE、聚合步骤和 DataHub portal 节点，把 join / aggregation / partition write 逻辑写入目标表框内。 |

### 本次修改的原因

用户要求血缘图必须自上而下，并且只放表 / 数据集这类资产；聚合或透传逻辑应直接写在表的框里。因此本次修正当前 pipeline 页的血缘图语义，并同步更新 pipeline 模板规则。

### 本次修改的冲突点和解决方式

本次没有新增平台证据冲突；`main CTE`、`adgap aggregation` 和 `start position aggregation` 是 SQL 逻辑而不是资产，所以从图中移除。DataHub portal 是消费页面而不是 dataset 资产，也从图中移除；Aeolus dataset `1292403` 作为消费层资产保留。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/pipelines/search-adgap-intent-demo-lineage.md WIKI-LOG.md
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
| `search-adgap-intent-demo-lineage.md` | [search-adgap-intent-demo-lineage.md](</wiki/search/pipelines/search-adgap-intent-demo-lineage.md>) | 修复 Mermaid 血缘图渲染错误，去掉边标签里的 SQL 表达式、括号和加号，把图改成只展示主链路节点与方向。 |

### 本次修改的原因

用户反馈当前血缘图在渲染器中报 `Error parsing Mermaid diagram`，错误点来自边标签里的 `lag(g_pos) + adgap aggregation`。因此本次将图改成更稳定的 Mermaid 写法：节点 ID 和边关系保持简单，复杂 SQL 转换继续放在 `SQL 血缘` 文字说明里。

### 本次修改的冲突点和解决方式

本次没有新增平台证据冲突；只是修复图形表达和模板规则。模板同步收紧为默认不写边标签，必须写时也不能把 SQL 表达式、括号、加号、斜杠、`&` 或中文标点放入边标签，避免后续页面重复出现 Mermaid 解析失败。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/pipelines/search-adgap-intent-demo-lineage.md WIKI-LOG.md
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
| `search-adgap-intent-demo-lineage.md` | [search-adgap-intent-demo-lineage.md](</wiki/search/pipelines/search-adgap-intent-demo-lineage.md>) | 更新指向 dataset 页的新路径。 |
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 更新指向 dataset 页的新路径。 |

### 本次修改的原因

用户要求规定页面命名：表、数据集、指标和维度尽量按照对象原始名称命名，不篡改、不新增内容，除非存在命名冲突。因此本次补充四类模板的页面命名规则，并把现有 dataset 展示页去掉不必要的 dataset id 后缀。

### 本次修改的冲突点和解决方式

当前同业务下没有同名 `TTSA Adgap&Start Position` dataset 页面，因此不需要保留 `1292403` 作为文件名消歧信息；dataset id 仍保留在页面 frontmatter 和正文 `数据集 ID` 栏目中。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/datasets/ttsa-adgap-start-position.md wiki/search/dimensions/core/is-ecom-intent.md wiki/search/pipelines/search-adgap-intent-demo-lineage.md wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md WIKI-LOG.md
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
| `search-adgap-intent-demo-lineage.md` | [search-adgap-intent-demo-lineage.md](</wiki/search/pipelines/search-adgap-intent-demo-lineage.md>) | 补充 pipeline 血缘图，用 Mermaid 展示 DWD 明细、session intent 维表、ad 维表、producer CTE、DWA 目标表、US/EU outbound 分区和 Aeolus dataset / DataHub 消费层之间的主链路。 |

### 本次修改的原因

pipeline 页面只写文字血缘不够直观，用户明确指出血缘需要画成血缘图。因此本次把血缘图补进当前展示页，并同步把 `template/pipeline-template.md` 的 PAGE TEMPLATE 调整为包含 `血缘图` 栏目，后续 pipeline ingest 默认必须画 Mermaid 主链路图。

### 本次修改的冲突点和解决方式

本次没有新增平台取证冲突；图中只画已在 producer SQL、raw 证据和 dataset model 中核到的主链路。Coral transitive lineage 和未核到的 scheduler direct upstream 仍保留在文字 caveat 中，不画成实线主链路，避免把未核实关系视觉化为 canonical 事实。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/pipelines/search-adgap-intent-demo-lineage.md WIKI-LOG.md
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
| `search-adgap-intent-demo-lineage.md` | [search-adgap-intent-demo-lineage.md](</wiki/search/pipelines/search-adgap-intent-demo-lineage.md>) | 新建 pipeline 展示页，沉淀 DWD 明细与 session intent 维表到 DWA adgap 表，再到 Aeolus dataset 的 SQL 血缘、调度、同步、刷新和回填边界。 |

### 本次修改的原因

用户要求基于最新模板做一次真实 ingest 展示，除 `topics` 和 `playbooks` 外，每个类别都产出一页，并允许在过程中只补充模板规则、不改页面模板。选择 `search` 作为唯一业务方向，是因为当前 raw 中已有 adgap PRD 和 search gap SQL，平台只读证据也能核到 `ad_dwa.dwa_search_traffic_adgap_di_utc0`、Aeolus dataset `1292403` 和 producer task SQL；这能同时支撑 table / metric / dimension / dataset / pipeline 五类页面，且不需要跨业务。

本次使用的平台工具包括 Coral / Hive / Dorado / Oceanus / Aeolus：Coral 补表 metadata 和字段；Dorado task 证据补 producer SQL、US/EU DES-HDFS outbound 和 DECC 注释；Aeolus 补 dataset fields、model info、required filter 和 sync 配置；Oceanus search 未核到可用 Global node，因此 table 页保留 local task caveat，不写未验证 Global URL。另根据实际踩坑补充了非 table 模板的 AGENT-ONLY 规则，例如 DataHub portal URL 不能直接 `resolve-report` 时的 dataset 定位规则、消费层 metric/dimension 与生产 SQL 口径分离、以及 Coral lineage 输出过大时的摘要沉淀规则。

### 本次修改的冲突点和解决方式

冲突点一是 PRD 提到的是 DataHub portal URL，而 `aeolus resolve-report --url` 对 `ttads-datahub-lark.tiktok-row.net` 返回 unsupported host；解决方式是记录失败命令，再用 `aeolus list-authorized --keyword gap` 找到 dataset `1292403`，并用 fields / model-info 核 backing table。冲突点二是 `adgap` 在生产表字段里表示相邻广告位置间隔，而 dataset 里暴露表达式为 `coalesce(adgap-1, -2)`；解决方式是 dataset 页保留消费层表达式，table / pipeline 页保留生产表字段和 SQL 计算逻辑。冲突点三是 producer task 可读但 Oceanus Global node 未核到；解决方式是 table 页只写 local task id 和 caveat，不构造未验证 Global URL。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py raw/references/search-adgap-template-demo-platform-check-2026-07-22.md wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md wiki/search/metrics/core/search-pv.md wiki/search/dimensions/core/is-ecom-intent.md wiki/search/datasets/ttsa-adgap-start-position.md wiki/search/pipelines/search-adgap-intent-demo-lineage.md WIKI-LOG.md
```
