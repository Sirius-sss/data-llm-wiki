# Change Log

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
| `is-ecom-intent.md` | [is-ecom-intent.md](</wiki/search/dimensions/is-ecom-intent.md>) | 更新指向 dataset 页的新路径。 |
| `search-adgap-intent-demo-lineage.md` | [search-adgap-intent-demo-lineage.md](</wiki/search/pipelines/search-adgap-intent-demo-lineage.md>) | 更新指向 dataset 页的新路径。 |
| `dwa-search-traffic-adgap-di-utc0.md` | [dwa-search-traffic-adgap-di-utc0.md](</wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md>) | 更新指向 dataset 页的新路径。 |

### 本次修改的原因

用户要求规定页面命名：表、数据集、指标和维度尽量按照对象原始名称命名，不篡改、不新增内容，除非存在命名冲突。因此本次补充四类模板的页面命名规则，并把现有 dataset 展示页去掉不必要的 dataset id 后缀。

### 本次修改的冲突点和解决方式

当前同业务下没有同名 `TTSA Adgap&Start Position` dataset 页面，因此不需要保留 `1292403` 作为文件名消歧信息；dataset id 仍保留在页面 frontmatter 和正文 `数据集 ID` 栏目中。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py wiki/search/datasets/ttsa-adgap-start-position.md wiki/search/dimensions/is-ecom-intent.md wiki/search/pipelines/search-adgap-intent-demo-lineage.md wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md WIKI-LOG.md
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
| `search-pv.md` | [search-pv.md](</wiki/search/metrics/search-pv.md>) | 新建 metric 展示页，固定 `search_pv` 在生产 SQL 中的 `count(DISTINCT search_id)` 口径，以及 Aeolus dataset 中读取预聚合字段的消费层口径。 |
| `is-ecom-intent.md` | [is-ecom-intent.md](</wiki/search/dimensions/is-ecom-intent.md>) | 新建 dimension 展示页，说明 `is_ecom_intent` 由 `ecom_intent_cate IS NOT NULL` 派生，并保留源枚举字段和布尔字段的边界。 |
| `ttsa-adgap-start-position.md` | [ttsa-adgap-start-position.md](</wiki/search/datasets/ttsa-adgap-start-position.md>) | 新建 dataset 展示页，记录 Aeolus dataset `1292403` 的 app、region、backing table、required row filter、暴露字段和 DataHub URL 解析 caveat。 |
| `search-adgap-intent-demo-lineage.md` | [search-adgap-intent-demo-lineage.md](</wiki/search/pipelines/search-adgap-intent-demo-lineage.md>) | 新建 pipeline 展示页，沉淀 DWD 明细与 session intent 维表到 DWA adgap 表，再到 Aeolus dataset 的 SQL 血缘、调度、同步、刷新和回填边界。 |

### 本次修改的原因

用户要求基于最新模板做一次真实 ingest 展示，除 `topics` 和 `playbooks` 外，每个类别都产出一页，并允许在过程中只补充模板规则、不改页面模板。选择 `search` 作为唯一业务方向，是因为当前 raw 中已有 adgap PRD 和 search gap SQL，平台只读证据也能核到 `ad_dwa.dwa_search_traffic_adgap_di_utc0`、Aeolus dataset `1292403` 和 producer task SQL；这能同时支撑 table / metric / dimension / dataset / pipeline 五类页面，且不需要跨业务。

本次使用的平台工具包括 Coral / Hive / Dorado / Oceanus / Aeolus：Coral 补表 metadata 和字段；Dorado task 证据补 producer SQL、US/EU DES-HDFS outbound 和 DECC 注释；Aeolus 补 dataset fields、model info、required filter 和 sync 配置；Oceanus search 未核到可用 Global node，因此 table 页保留 local task caveat，不写未验证 Global URL。另根据实际踩坑补充了非 table 模板的 AGENT-ONLY 规则，例如 DataHub portal URL 不能直接 `resolve-report` 时的 dataset 定位规则、消费层 metric/dimension 与生产 SQL 口径分离、以及 Coral lineage 输出过大时的摘要沉淀规则。

### 本次修改的冲突点和解决方式

冲突点一是 PRD 提到的是 DataHub portal URL，而 `aeolus resolve-report --url` 对 `ttads-datahub-lark.tiktok-row.net` 返回 unsupported host；解决方式是记录失败命令，再用 `aeolus list-authorized --keyword gap` 找到 dataset `1292403`，并用 fields / model-info 核 backing table。冲突点二是 `adgap` 在生产表字段里表示相邻广告位置间隔，而 dataset 里暴露表达式为 `coalesce(adgap-1, -2)`；解决方式是 dataset 页保留消费层表达式，table / pipeline 页保留生产表字段和 SQL 计算逻辑。冲突点三是 producer task 可读但 Oceanus Global node 未核到；解决方式是 table 页只写 local task id 和 caveat，不构造未验证 Global URL。

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py raw/references/search-adgap-template-demo-platform-check-2026-07-22.md wiki/search/tables/dwa-search-traffic-adgap-di-utc0.md wiki/search/metrics/search-pv.md wiki/search/dimensions/is-ecom-intent.md wiki/search/datasets/ttsa-adgap-start-position.md wiki/search/pipelines/search-adgap-intent-demo-lineage.md WIKI-LOG.md
```
