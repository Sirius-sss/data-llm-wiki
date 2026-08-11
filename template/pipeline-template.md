# Pipeline Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/pipelines/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 pipeline wiki page 的结构。最终页面只保留链路结论、相关页面和证据，不写取证命令、编译前检查或过程说明。

## 硬规则

1. Pipeline ingest 的成品必须沉淀从最下游 dataset / table 向上追到可核实日志表或 ETL 链路的完整生产链路；追到 DWD / ODS / DIM 层只能算中间状态，不能视为完整血缘。
2. 不能只停在 Aeolus dataset model 的 backing tables、SQL node、view node、消费层 Join 关系、DWD / ODS / DIM 表，或“明确可解释但未核到日志 / ETL 的源头表”。这些情况不允许作为 pipeline ingest 成品写入，只能继续补证或暂缓该 pipeline ingest。
3. 每个进入血缘图的事实表 / 维表 / view 节点，都必须继续追 producer task、SQL 直接读表、调度上游、日志表或 ETL 链路；只要某条关键支线未追到日志表 / ETL 链路，本次 pipeline ingest 不得 finish，必须继续补证据或向用户明确说明阻塞原因。
4. `verified` pipeline 不允许存在“底表生产上游以 table 页为准”“未逐表深挖上游”“仅沉淀 dataset model 层血缘”“仅追到 ODS / DWD / DIM，未追到日志表 / ETL 链路”等 caveat；历史 `partial` 页只能作为待补证草稿，不能作为完成状态交付。
5. 文件名中的 `<血缘最上游>` 必须取已经核实到的日志表或 ETL 链路主链路上游，不得用 dataset backing table、DWD / ODS / DIM 表名冒充完整 pipeline 上游。
6. HPSensor 只能证明分区到达，不能单独证明生产血缘；只有同时核到外部落地来源类型（如 BMQ/Kafka topic、HDFS shell add-partition、LarkSheet 同步、ODS DB/file/log source、跨区 DES-HDFS/replica 同步）时，才允许把该节点作为外部 ETL 边界写入。若只核到 HPSensor 且无法证明来源类型，必须在 ingest 前继续补证或明确向用户说明阻塞。
7. 生成 `## 血缘图` 时必须引用 `skills/atomic/pipeline-painting/SKILL.md`；血缘图的取证、布局、Mermaid 格式、wiki click 链接、同步组表达和 QA 以该 skill 为准。
8. 血缘图只允许表达真实资产之间已核实的 lineage；未确认关系不要画边，写入 SQL caveat 或正文说明。

## 落页判断

Pipeline page 只沉淀可复用的跨资产生产链路，不为每张表或每个数据集自动生成。写入前先探索 `wiki/<business>/pipelines/`：如果已有相关链路，优先完善原页面，补齐相关表 / 数据集、wiki 链接和新的 raw 证据；不要重复新建近似 pipeline。

需要 ingest 或完善 pipeline 的场景：

1. 数据集 ingest 时，从数据集向上追模型底表、producer task、上游来源和刷新 / 同步链路；如果链路复杂、复用高或涉及核心数据集，则写入 pipeline。
2. 核心表 ingest 时，从表向下追消费数据集、核心指标 / 维度和同步下游；如果表支撑多个重要消费资产或存在跨机房同步 / 回填风险，则写入 pipeline。
3. 需求相关信息 ingest 时，如果需求解释依赖来源表 -> 目标表 -> 数据集 / 看板的生产路径，必须写入 pipeline，不能只散落在 table / dataset / metric 页面里。

## 页面成品边界

最终 pipeline page 只保留这些正文栏目：

1. `血缘图`
2. `SQL 血缘`
3. `调度与基线`
4. `相关页面`
5. `证据`

Pipeline page 沉淀从最上游日志表 / ETL 链路到最下游 dataset 的生产血缘和调度 / 基线，不重复 table 页面里已经有的同步任务明细、刷新入口或回填入口。血缘图必须自上而下，并强制上推到可核实的日志表 / ETL 链路；只放表、dataset、ETL 任务等真实资产，不把非持久化 CTE、聚合步骤、透传步骤、report portal、dashboard 页面画成独立节点。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/pipelines/...` 一致。
- `type` 固定为 `pipeline`。
- `description` 用中文一句话说明链路覆盖的完整 SQL 血缘、调度 / 基线和关键 caveat。
- 文件名按 `pipeline-<血缘最上游>-to-<血缘最下游>.md`，多条上游时选主事实链路已经核实到的日志表 / ETL 链路上游，其他上游在图和 SQL 血缘里展开。
- pipeline 没有 `owner` 字段；具体表 / dataset / task owner 写在对应资产页或正文链接说明里。
- `tags` 保留少量稳定短词，例如 `lineage/sync/backfill`。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/pipelines/` 和相关 table / dataset / metric 页。
3. 用 Coral / Hive 查表级 lineage、DDL、分区、producer task。
4. 用 Dorado / Oceanus 查 task/node、草稿 SQL、上线版本、依赖、监控 / 基线和实例关系；不要默认执行刷新、回填或重跑。
5. 机房同步只在血缘图中以同一个框 / subgraph 表达，并给框内真实表节点加链接；同步任务明细留在 table 页面，不在 pipeline 页单列 `同步链路`。具体画法按 `skills/atomic/pipeline-painting/SKILL.md`。
6. 写 table 链接前先扫描 `wiki/<business>/tables/`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。
7. 画血缘图时先调用 `pipeline-painting`：从最下游 dataset / table 逐层向上追，必须推到可核实的日志表 / ETL 链路；直接 SQL 读表、目标表、机房同步表、dataset、ETL 任务要分层表达。
8. 聚合、透传、join、filter、分区写入等逻辑不要单独画节点；直接写进承载该逻辑的表或 dataset 节点文本，并在 `SQL 血缘` 中展开说明。
9. 血缘图节点如果已有 wiki page，必须用 Mermaid `click <node_id> "<wiki path>" "打开页面"` 链接到对应页面；无页面时不要假造链接。
10. 有机房同步的一组表使用 Mermaid `subgraph` 放在同一个框内，并用 `classDef` / `class` 改变框内节点颜色；图下或 SQL 血缘里说明同步任务明细见 table 页面。
11. `调度与基线` 先尝试获取真实 baseline / relate 页面链接；拿不到时必须写简版基线表，按上游到下游层级列出任务 / 资产、频率、调度定时时间、理想产出时间、观察耗时和状态 caveat。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- Coral / Hive：表级 lineage、DDL、分区、producer task。
- Dorado / Oceanus：task/node、代码、依赖、实例关系。
- Dorado baseline / alarms：任务监控、基线绑定、SLA。

```bash
# 任务监控 / baseline 绑定
bytedcli --json dorado task alarms --task-id {{task_id}} --project-id {{project_id}} --region {{region}}
bytedcli --json dorado baseline get --task-id {{task_id}} --region {{region}} --region-value {{region_value}}

# 依赖与实例耗时；仅只读查询，不触发重跑 / 回填
bytedcli --json dorado task relation-nodes --project-id {{project_id}} --task-id {{task_id}} --task-time '{{yyyy-mm-dd 00:00:00}}' --region {{region}} --relation parent --depth {{depth}} --task-type {{task_type}}
bytedcli --json dorado instance record {{task_id}} --project-id {{project_id}} --region {{region}} --schedule {{yyyy-mm-dd+HH:mm:00}}
```

## CLI 调用规则

- 默认使用全局 `bytedcli`；不要把 `npx -y @bytedance-dev/bytedcli@latest` 写进日常模板，除非环境完全无法全局安装。
- 结构化输出写 `bytedcli --json <domain> ...`，不要写成 `<domain> ... --json`。
- 不确定命令或参数时先跑 `bytedcli <domain> --help` / `bytedcli <domain> <subdomain> --help`，不要猜。
- `bytedcli --site` 不是表机房 `region`；跨站点时先确认 `--site` / `BYTEDCLI_CLOUD_SITE`，再传 domain 自己的 `--region`。
- 平台工具只用于补证据；不得把未核实的平台结果直接包装成 wiki 中已有的 canonical 结论。
- 默认只读线上信息；没有用户在当前消息里的明确授权，不执行测试运行、回填、重跑、上线、提交审批、发布或修改草稿等写操作。
- SQL 直接读表、scheduler direct upstream、direct downstream 和 transitive lineage 必须分开取证和表达。
- 同步 / 传输任务明细遵循 `table-template.md`，放在 table 页面；pipeline 页只在血缘图中表达同步表资产关系。
- `调度与基线` 如能获取 baseline relate 页面，直接写链接；如 baseline 为空、CLI 不支持或接口 404，写“未获取到”，并用 `task get / relation-nodes / instance record` 证据生成简版基线。
- 简版基线的“平均调度时间”只有在平台返回 `avgConsumeTime` 或同口径多日样本时才能写“平均”；否则写“观察耗时”，并标明样本日期和不代表长期均值。
- Coral lineage 输出很大或包含大量无关 downstream 时，不要把完整 JSON 复制进 raw；先提取 input/output count、直接相关表、producer task 和关键 caveat，完整命令只作为可复跑记录。
- 对于能拿到 Dorado producer SQL 的链路，优先从 SQL 的 `FROM/JOIN/INSERT` 和 CTE 关系沉淀 SQL 直接血缘，再用 Coral lineage / Aeolus model 补充消费层或平台层关系。
- 血缘图必须按 `skills/atomic/pipeline-painting/SKILL.md` 生成：固定 Mermaid `flowchart TD`、真实资产节点、实线 `-->`、已有 wiki page 节点追加 `click`、外部平台链接放正文、同步组使用 `subgraph`。
- 如果存在聚合、透传、join、filter、分区写入等逻辑，写在对应表 / dataset 节点的框内，或写到 `SQL 血缘` 的文字说明里。
- `PAGE TEMPLATE` 中的 Mermaid 是合法示例图；创建真实页面时必须把示例节点、边和 click path 替换为真实资产和真实 wiki 链接，不能把 `source_table` / `target_table` / `downstream_dataset` 原样留在最终页。
- 为保证 Obsidian / Mermaid 渲染稳定，默认不要写边标签；必须写边标签时只能使用简单英文单词或短语，不要在边标签里放 SQL 表达式、括号、加号、斜杠、`&` 或中文标点。复杂转换逻辑写到 `SQL 血缘` 的文字说明里。
- 未核到的调度或 transitive 关系只写在 caveat，不画成实线主链路。
- 目标站点 401 / 403 时，先检查登录状态并补登录；权限失败需要记录 caveat，不要用无关工具硬兜底。

# PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: pipeline
title: "{{pipeline_title}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
description: "{{中文一句话说明这条链路覆盖的完整 SQL 血缘、调度 / 基线和必要 caveat；不能写未追到日志表 / ETL 的缺口作为成品}}"
status: "verified"
tags:
  - pipeline
  - lineage
---

# Pipeline: `{{pipeline_title}}`

## 血缘图

```mermaid
flowchart TD
    classDef sync fill:#E7F6EA,stroke:#2E7D32,stroke-width:1.5px,color:#111
    classDef dataset fill:#7E57C2,stroke:#4E2AA8,stroke-width:1.5px,color:#fff
    classDef etl fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111

    log_table["log_db.log_table"]
    etl_task["ETL task / stream pipeline"]
    dwd_table["dwd_db.dwd_table\nfilter / normalize"]

    subgraph synced_target["target_db.target_table 机房同步组"]
        target_table["target_db.target_table\njoin filter aggregate if needed"]
        us_table["US.target_db.target_table"]
        eu_table["EU.target_db.target_table"]
    end

    downstream_dataset["downstream dataset name"]

    log_table --> etl_task
    etl_task --> dwd_table
    dwd_table --> target_table
    us_table --> target_table
    eu_table --> target_table
    target_table --> downstream_dataset

    class etl_task etl
    class target_table,us_table,eu_table sync
    class downstream_dataset dataset

    click log_table "/wiki/{{business}}/tables/log-table.md" "打开日志表页面"
    click dwd_table "/wiki/{{business}}/tables/dwd-table.md" "打开 DWD 表页面"
    click target_table "/wiki/{{business}}/tables/target-table.md" "打开 target 表页面"
    click downstream_dataset "/wiki/{{business}}/datasets/downstream-dataset.md" "打开 dataset 页面"
```

## SQL 血缘

- {{从上到下列出每个持久化节点：输入表 -> 关键转换 -> 输出表}}
- SQL caveat：{{哪些只是调度上游 / transitive / 未核到；机房同步任务明细见 table 页面}}

## 调度与基线

- 调度入口：{{Oceanus Global node / Dorado task / DataLeap task / unknown}}
- 基线链接：{{baseline relate URL；未获取到时写“未获取到：原因”}}
- 监控规则：{{alarm rules / SLA；无绑定写未绑定}}
- 简版基线口径：{{如未获取真实 baseline，说明样本日期、数据来源、是否为观察耗时}}

| 层级 | 资产 / 任务 | 频率 | 调度定时时间 | 理想产出时间 | 平均调度时间 / 观察耗时 | 状态与 caveat |
|---|---|---|---|---|---|---|
| {{0}} | {{upstream table / task}} | {{hourly / daily}} | {{HH:mm / every hour}} | {{HH:mm / unknown}} | {{avgConsumeTime or observed consumeTime}} | {{succeed / pending / unknown}} |
| {{1}} | {{downstream table / task}} | {{hourly / daily}} | {{HH:mm / every hour}} | {{HH:mm / unknown}} | {{avgConsumeTime or observed consumeTime}} | {{succeed / pending / unknown}} |

## 相关页面

- Tables：{{table wiki links}}
- Datasets：{{dataset wiki links}}
- Metrics / Dimensions：{{core metric / dimension wiki links}}

## 证据

- {{raw evidence links}}
