# Dataset Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/datasets/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 dataset wiki page 的结构。最终页面只保留数据集信息、产出时效性、核心粒度、模型关系、底表以及相关依赖项、业务场景以及举例、白皮书、相关看板链接、相关页面、证据，不写取证命令、编译前检查、Query Editor 坑位或过程说明。

## 页面成品边界

最终 dataset page 只保留这些正文栏目：

1. `数据集信息`
2. `Topic 分类`
3. `产出时效性`
4. `核心粒度`
5. `模型关系`
6. `底表以及相关依赖项`
7. `业务场景以及举例`
8. `白皮书`
9. `相关看板链接`
10. `相关页面`
11. `证据`

Dataset page 沉淀 Aeolus / DataHub / report / dashboard 消费层知识，不替代表、指标、维度或链路的 canonical 结论。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/datasets/...` 一致。
- `type` 固定为 `dataset`。
- `description` 用中文一句话说明 dataset 的消费目标、模型来源、默认过滤和使用边界。
- Frontmatter 是页面抬头信息，所有模板中列出的抬头字段都必须保留；没有获取到时直接写 `未获取到`，不要删除字段、留空或只在正文解释。只有确认该字段对当前资产不适用时，才写 `不适用`。
- `aeolus_dataset_id`、`aeolus_app_id`、`aeolus_region` 已核到就写；未核到时写 `未获取到`。
- `aeolus_dataset_url` 必须是风神 / Aeolus 数据集自身链接，不能写 DataHub portal、dashboard、report、dataQuery 或看板链接；未核到数据集链接时写 `未获取到`，并在正文证据说明未核到。
- `time_grain` 写 dataset 的实际时间粒度，例如 `daily / hourly / realtime / snapshot`。未核到时写 `未获取到`，不要猜。
- `sla` 表示 dataset 对使用方稳定可用的产出时效。优先按最近 `7` 个正常业务日期的首个成功同步实例计算，写成 `T+N HH:MM`、`T+0 hourly`、`realtime`、`未获取到` 等消费方可理解的结论。查不到成功实例、权限不足或接口不支持时写 `未获取到`，并在正文 `产出时效性` 写清原因。
- `topic` 必须从当前业务的 `wiki/<business>/topics/index.md` 中选择；只允许写 index 中定义的 topic 分类，并按 index 中维护的业务规则打标。该文件不存在时，停止当前 ingest 并要求用户先补充该业务方向的 topic 分类方式；没有匹配 topic 或证据不足时写 `未获取到`，不要在模板或页面中临时发明 topic。
- `tags` 保留少量稳定短词，不写字段全集、任务 id、日期或一次性需求名。

## Topic 分类规则

Dataset 的 topic 分类方式参考 table 资产：topic 分类是业务知识，不写死在 dataset 通用模板里。每个业务方向独立在 `wiki/<business>/topics/index.md` 下维护 topic 分类方式和打标规则。

- 写 dataset 页前必须先读取 `wiki/<business>/topics/index.md`；该文件不存在时，停止当前 ingest 并要求用户先补充该业务方向的 topic 分类方式。
- 如果 `topics/index.md` 内有“打标规则”“Dataset 打标规则”“数据集打标规则”“资产分类规则”“Topic 分类规则”等章节，必须优先按这些规则给当前 dataset 打标。
- 如果 `topics/index.md` 只写了表打标规则，也可以参考其业务对象和边界给 dataset 打标，但必须结合 dataset model、source nodes、backing tables、字段语义、required filters、白皮书或典型看板使用方式判断，不能只照搬 backing table 的 topic。
- 每个 dataset 最多写 1 个主 topic；需要表达次级场景时，把已命中的辅助 topic 或稳定召回词写入 `tags`，不要把业务枚举硬编码进模板。
- 如果多个 topic 同时命中，按 `topics/index.md` 里声明的优先级、冲突处理或适用范围决定主 topic；index 没有声明时，选择最能解释当前 dataset 核心消费目标、模型输出对象和主要观察粒度的一个作为主 topic。
- 如果 `topics/index.md` 没有可匹配 topic、缺少可执行打标规则，或证据不足以判断，frontmatter `topic` 写 `未获取到`，正文写明需要先补该业务 topic 规则，不要临时发明分类。
- 跨业务迁移本模板时，只需要新增 / ingest 对应业务的 `topics/index.md`；不要修改本模板来加入某个业务专属枚举。

## 产出时效性判断规则

Dataset page 的 `sla` 和正文 `产出时效性` 描述数据集对消费方稳定可用的时间，不等同于同步配置时间、单次同步完成时间、底表产出时间或人工回填完成时间。

1. 以 dataset 的业务日期 `T` 为基准。对每个业务日期，取该业务日期对应的**第一个成功同步实例**的完成时间；失败重试后的首次成功可计入，但手动回填、补数、重跑和异常修复实例不计入常规时效样本。
2. 在最近 `7` 个正常业务日期（不足时取已核到的正常样本）上计算上述完成时间的平均值，并换算为相对业务日期的 `T+N HH:MM`。例如业务日期 `T` 的首个成功同步实例平均在次日 `12:00` 完成，写为 `T+1 12:00`。
3. 同步实例的业务日期、完成时间和时区必须使用 Aeolus / DataHub 实际同步口径；不要把底表分区、底表调度时间或 dataset schedule 配置直接当成消费侧可用时间。
4. 对 hourly / realtime dataset，仍以业务日期或小时内首个满足该 dataset 完整性定义的成功同步实例判断；如果没有稳定的按日 / 按小时可用时间，写 `realtime` 或 `未获取到`，并说明原因。
5. 如果 dataset 依赖 Shuttle、跨机房合规取数、多源模型或下游缓存刷新，产出时效性必须同时说明 dataset sync、Shuttle / 跨机房同步和关键 backing table 中会影响消费可用性的最长延迟。
6. 页面只写结论、样本范围和必要 caveat；实例明细、排除的异常日期及计算过程保留在 `raw/` 证据中。无同步实例证据时写 `未获取到`，不得根据 schedule、表名后缀或底表 SLA 推测。

## 核心粒度规则

- `核心粒度` 只输出一个合法 JSON 代码块，不写 bullet、表格或额外解释。
- JSON 顶层固定为对象，且只包含 `core_grains` 一个字段；`core_grains` 是数组。
- 如果数据集只有一种主要观察粒度，`core_grains` 只写一个对象；如果同一个数据集明显有多种核心观察方式，例如同时支持渠道、品类或区域等多种业务观察组合，按业务观察组合写多个对象。
- 每个对象必须包含：`name`、`grain_keys`、`primary_observation_axis`、`observed_metrics`、`reason`、`caveat`。
- `grain_keys` 只列决定该观察组合统计边界的字段，不机械罗列全部可筛选字段；筛选 / 下钻字段只有会改变聚合边界时才放入。
- `primary_observation_axis` 回答“主要 by 什么粒度观察”，例如 `country + category`、`channel + product_type`。
- `observed_metrics` 只列该粒度下主要观察的指标，不写字段全集。
- `reason` 用一句中文说明为什么这是核心粒度；`caveat` 写粒度风险、去重风险、join 放大风险或“不适合回答什么”，无明显风险写 `无`。
- JSON 必须可被解析；字符串使用双引号，不写注释，不写尾逗号。

## 页面命名规则

- 文件名优先使用 dataset 原始展示名的 kebab-case，例如 `User Profile Daily` -> `user-profile-daily.md`。
- 不要篡改、缩写、扩写或新增 dataset 名称中没有的内容；不要追加 dataset id、app id、日期、业务词或一次性需求名。
- 只有同业务下存在同名 dataset 冲突时，才允许追加最小冲突消解信息，例如 dataset id。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/datasets/`，确认是否已有同 dataset 页。
3. 用 Aeolus `list-authorized --type data_set` 定位 dataset，并记录 dataset name、dataset id、app id、owner、region 和风神数据集链接；不要把 DataHub portal / dashboard / dataQuery 链接当成 dataset URL。
4. 用 Aeolus `dataset-fields` / `dataset-model-info` 核字段、模型关系、required filters、source nodes、backing table、同步配置和 owner。
5. 相关看板链接不做主动兜底发现；只有 PRD、文档、raw 证据或用户输入明确给出 dashboard / report / dataQuery / DataHub portal 链接，并且能对应到当前 dataset 时，才写入正文 `相关看板链接`；没有明确来源时该部分留空。
6. 白皮书优先从风神 / Aeolus 数据集平台信息、DataHub 平台信息或飞书数据集白皮书中查找；如果平台侧暴露白皮书、说明文档、资产说明或飞书链接，写入正文 `白皮书`，不要放 frontmatter。
7. 如果 PRD、开发文档或平台链接出现 Shuttle / shuttle template / shuttle task / TTP 合规取数 / 跨机房合规取数 / `userAggregatedData`，必须先查 `wiki/<business>/playbooks/*shuttle*.md`；需要核 Shuttle template、task、DECC schema、region infos、输出 schema 和目标 dataset 字段是否一致，不能只按普通 Aeolus dataset 字段开发处理。
8. 需要核 backing table schema、producer SQL、lineage 或同步任务时，再用 Coral / Hive / Dorado。
9. `核心粒度` 必须从 dataset model、字段角色、required filters、source SQL / backing table group by 和典型看板使用方式综合判断；重点回答“用户主要 by 什么粒度观察哪些指标”，不要把所有维度字段机械堆成核心粒度。
10. `Topic 分类` 必须按 `wiki/<business>/topics/index.md` 中已有规则判断；没有该 index 文件时先停下来问用户补充，不要临时发明分类。
11. `模型关系` 必须优先用 Mermaid 图表达 source nodes / backing tables / dataset model 的关系；图中边的 label 简写关联方式，详细 join type、join keys、过滤条件和主从关系写在图后的文字或表格里。
12. 更新产出时效性 / SLA 时，优先用 `bytedcli --json aeolus dataset-sync status -r {{aeolus_region}} --app-id {{aeolus_app_id}} --dataset-id {{aeolus_dataset_id}} --start-date "{{最近可覆盖范围}}" --end-date "{{当前小时或日期}}"` 读取同步实例；按最近 `7` 个正常业务日期的首个成功同步实例计算，不用 schedule 配置、表名后缀或底表 SLA 单独推断 dataset SLA。
13. 写 table / metric / dimension / pipeline 链接前先扫描 `wiki/<business>/...`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- Aeolus：dataset / query / viz-query 的主工具；风神数据集链接、字段、模型都优先从这里补证据。
- Aeolus Shuttle：当数据集需求涉及跨机房合规取数、Shuttle to dataset 或 Shuttle template/task 时，核 project、template、task、queue、DECC schema 和 region 结果。
- DataHub / 飞书数据集白皮书：业务场景、模型解释、资产白皮书补充证据；白皮书也可能直接出现在风神 / Aeolus 数据集平台信息里，需要优先检查；DataHub portal 链接不能冒充风神 dataset URL。
- Coral / Hive / Dorado：backing table、producer SQL、lineage、同步任务。

```bash
# 定位 dataset；region 必填，keyword 尽量用 dataset 原始名或核心业务词
bytedcli --json aeolus list-authorized -r {{aeolus_region}} --type data_set --keyword "{{dataset_keyword}}" --limit 20

# 核 dataset 字段和模型
bytedcli --json aeolus dataset-fields -r {{aeolus_region}} {{aeolus_dataset_id}}
bytedcli --json aeolus dataset-model-info -r {{aeolus_region}} --app-id {{aeolus_app_id}} --dataset-id {{aeolus_dataset_id}}

# 核产出时效性 / SLA：按最近正常业务日期的首个成功同步实例计算，不用 schedule 或表名后缀猜测
bytedcli --json aeolus dataset-sync status -r {{aeolus_region}} --app-id {{aeolus_app_id}} --dataset-id {{aeolus_dataset_id}} --start-date "{{YYYY-MM-DD HH}}" --end-date "{{YYYY-MM-DD HH}}"

# 如果是 Shuttle to dataset / 跨机房合规取数，先核 Shuttle 模板和任务状态
bytedcli --json aeolus shuttle template get --template-id {{shuttle_template_id}}
bytedcli --json aeolus shuttle task get --task-id {{shuttle_task_id}}
```

## CLI 调用规则

- 结构化输出写 `bytedcli --json <domain> ...`；不确定参数时先看 `--help`，不要猜命令。
- Dataset 主链接必须是风神 / Aeolus dataset 链接；DataHub portal、dashboard、report、dataQuery、Query Editor 链接只能放正文 `相关看板链接` 或 `白皮书`。
- 已知 dataset id 时，只需用 `aeolus dataset-fields` 和 `aeolus dataset-model-info` 核字段、模型、底表、required filters、同步频率和 owner；字段暴露和底表映射不一致时分别记录。
- 不为了补 `相关看板链接` 主动扫看板或解析 DataHub portal；相关看板链接只来自 PRD、文档、raw 证据或用户输入明确给出的 URL，没有明确来源时该部分留空。
- 白皮书优先看风神 / Aeolus dataset 平台信息和 DataHub 平台信息；没有平台链接时再用 raw 材料或人工给出的飞书链接。
- DataHub 没有独立顶层 `bytedcli datahub` 命令时，不要发明命令，也不要把 DataHub portal URL 当成 dataset 信息兜底解析。
- Shuttle 不是 Dorado 生产任务；Shuttle template/task 出现时，单独记录模板、任务、DECC schema、region 状态和输出 schema，再回到 Aeolus dataset 验证字段暴露。

# PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: dataset
title: "{{dataset_title}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
description: "{{中文一句话说明这个 dataset 的消费目标、模型来源、默认过滤和使用边界}}"
owner: "{{owner_or_未获取到}}"
aeolus_region: "{{aeolus_region_or_未获取到}}"
aeolus_app_id: "{{aeolus_app_id_or_未获取到}}"
aeolus_dataset_id: "{{aeolus_dataset_id_or_未获取到}}"
aeolus_dataset_url: "{{aeolus_dataset_url_or_未获取到}}"
time_grain: "{{daily / hourly / realtime / snapshot / 未获取到}}"
sla: "{{例如 T+1 12:00 / T+0 hourly / realtime / 未获取到}}"
topic: "{{topic_slug_from_wiki_business_topics_or_未获取到}}"
status: "{{verified / partial / draft / deprecated}}"
tags:
  - dataset
---

# Dataset: `{{dataset_title}}`

## 数据集信息

- Dataset ID：`{{aeolus_dataset_id_or_未获取到}}`
- App ID：`{{aeolus_app_id_or_未获取到}}`
- Region：`{{aeolus_region_or_未获取到}}`
- Owner：{{owner_or_team}}
- 风神数据集链接：{{用 Markdown 链接格式写，例如 [{{dataset_title}}]({{aeolus_dataset_url}})；未获取到写 未获取到}}
- 数据集状态 / 权限：{{authorized / need access / 未获取到；如需权限写清申请入口}}
- 时间粒度：{{daily / hourly / realtime / snapshot / 未获取到}}
- 产出时效：{{例如 T+1 12:00 / T+0 hourly / realtime / 未获取到}}

## Topic 分类

- 主 topic：{{从 wiki/<business>/topics/index.md 中读取并命中的 topic；没有规则或证据不足写 未获取到}}
- 辅助标签：{{命中的辅助 topic 或稳定召回词；最多 2 个；同步写入 frontmatter 的 tags；无则写无}}
- 分类依据：{{基于 topics/index.md 规则、dataset model、source nodes、backing tables、字段语义、required filters、白皮书或典型看板使用方式；简述 1-2 句}}

## 产出时效性

- 产出时效：{{例如 T+1 12:00 / T+0 hourly / realtime / 未获取到}}
- 判定口径：{{最近 7 个正常业务日期中，每个业务日期第一个成功同步实例的平均完成时间；说明业务时区 / 同步口径}}
- 样本范围：{{例如 2026-08-20 至 2026-08-27；无实例证据写未核到}}
- 时效性 caveat：{{同步延迟、Shuttle / 跨机房延迟、多源模型、缓存刷新或样本不足；无则写无}}

## 核心粒度

```json
{
  "core_grains": [
    {
      "name": "{{核心观察粒度名称，例如 国家品类日粒度}}",
      "grain_keys": [
        "{{决定统计边界的字段 1，例如 date}}",
        "{{决定统计边界的字段 2，例如 country_code}}",
        "{{决定统计边界的字段 3，例如 category}}"
      ],
      "primary_observation_axis": "{{主要 by 什么粒度观察，例如按国家和品类观察业务表现}}",
      "observed_metrics": [
        "{{该粒度下主要观察的指标 1，例如 pv}}",
        "{{该粒度下主要观察的指标 2，例如 revenue}}"
      ],
      "reason": "{{为什么这是核心粒度：结合 dataset 定位、required filters、model/source SQL group by 或典型看板使用方式说明}}",
      "caveat": "{{粒度风险、去重风险、join 放大风险或不适合回答的问题；无明显风险写 无}}"
    }
  ]
}
```

## 模型关系

- 模型类型：{{single table / SQL node / hybrid model / joined sources / 未获取到}}
- 模型图：

```mermaid
flowchart LR
    main_fact["Hive | FACT\n{{primary_fact_table}}"] -- "{{join_type_or_relation}} on {{join_keys}}" --> dim_table["Hive | DIM\n{{dimension_table}}"]
    main_fact -. "{{optional_relation}} on {{join_keys_or_filters}}" .-> aux_fact["Hive | FACT\n{{auxiliary_fact_or_view}}"]
    main_fact --> dataset["Dataset\n{{dataset_title}}"]
    dim_table --> dataset
    aux_fact -.-> dataset
```

- Source nodes：{{source nodes / model nodes}}
- 关联方式与关联键：{{用文字写清每条边的 join type、join keys、过滤条件、主从关系；未核到写未核到}}
- Computed fields：{{关键派生字段；未核到写未核到}}

## 底表以及相关依赖项

- Backing tables：{{table links}}
- Backing datasets：{{dataset links}}
- Physical table fallback：{{如有，写物理表；无则写未使用}}
- Required row filters：{{dataset model 中的 required filters}}
- 分区 / region / zone：{{p_date / date / region / zone}}
- Sync / refresh dependency：{{dataset sync、上游刷新、依赖任务；未核到写未核到}}
- Caveat：{{model info、fields、report query 是否存在不一致}}

## 业务场景以及举例

- 适合回答：{{什么消费问题}}
- 不适合回答：{{什么精细重算或底层口径问题}}
- 典型用户：{{PM / DS / DE / dashboard consumer}}
- 查询 / 看板举例：{{举 1-3 个典型问题或 dashboard 使用方式}}

## 白皮书

- 白皮书 / 飞书文档：{{用 Markdown 链接格式写 Lark / Feishu / DataHub 白皮书链接；未核到写未核到}}
- 白皮书说明：{{白皮书能支撑的业务定义、字段解释或使用边界}}

## 相关看板链接

- [{{dashboard_or_report_name}}]({{dashboard_or_report_url}})：{{PRD / 文档 / raw 证据明确给出的 dashboard / report / dataQuery / DataHub portal URL；没有明确来源时留空}}
- 看板过滤 / 默认口径：{{原始证据明确给出的 report filters / dashboard filters；没有明确来源时留空}}

## 相关页面

- Tables：{{table wiki links}}
- Metrics：{{metric wiki links}}
- Dimensions：{{dimension wiki links}}
- Pipelines：{{pipeline wiki links}}

## 证据

- {{raw evidence link}}：{{支撑 dataset id / model / backing table / dashboard / whitepaper 的结论}}
