---
name: pipeline-painting
description: "绘制数据生产血缘图。用于单独画 pipeline lineage，或被 pipeline-template / pipeline ingest 调用来生成 Mermaid flowchart TD：从上游日志表、ETL、同步组、Hive/CH/Doris 表到下游 dataset；只画真实资产、已核实 lineage、可点击 wiki 节点和必要 caveat。"
packageType: data-dev
---

# Pipeline Painting

用于绘制数据生产链路血缘图。这个 skill 只负责画清楚真实资产之间的 lineage，不负责完整 wiki ingest，也不负责改线上文档。

## 使用场景

- 用户明确调用 `pipeline-painting`，或要求“画血缘图 / pipeline 图 / 数据链路图 / 上下游图”。
- `template/pipeline-template.md` 生成 `## 血缘图` 时必须引用本 skill。
- 需求解释依赖来源表 -> 目标表 -> dataset / 消费资产的生产路径时，用本 skill 先出 Mermaid 图，再把调度、SQL 口径和证据写到正文。

## 输入边界

开始画图前，先确认或从上下文抽取：

| 字段 | 说明 |
|---|---|
| 目标资产 | 最下游 dataset / table / metric asset。 |
| 业务方向 | 如果要链接本地 wiki，必须知道 `wiki/<business>/...`。 |
| 已核实节点 | Hive/ClickHouse/Doris 表、Aeolus dataset、DataPi asset、BMQ/Kafka topic、LarkSheet、HDFS landed path、明确 ETL/sync task 等真实资产。 |
| 已核实边 | SQL direct read、producer output、scheduler direct upstream、跨机房同步、dataset model source 等证据支持的关系。 |
| 链路深度 | overview 还是某个分支 detail；超过 18 个节点应拆图。 |
| SLA | 每个资产节点的 SLA：已有资产优先从 wiki 页面属性 / 正文读取；没有 wiki 或 wiki 未写 SLA 时，从 Dorado/DataLeap 最新产出、调度、分区新鲜度或 dataset 刷新状态推断 `T` / `T-1` / `T-N`；仍无法判断写 `未知`。新增资产写预计 SLA。 |

如果缺少目标资产或无法区分已核实 / 推测关系，先追问或输出 caveat，不要把推测边画进图。

## 取证和链接获取

### 1. 取证顺序

1. 从最下游 dataset / table 逐层向上追，先确定一条主事实链路。
2. 用 Aeolus / DataHub model 获取消费层 source nodes；只作为消费层证据，不能替代表生产 lineage。
3. 用 Coral / Hive 查表级 lineage、DDL、producer task 和分区。
4. 用 Dorado / Oceanus 查 task/node、SQL、outputs、调度上游和上线版本。
5. 对可读 producer SQL，优先用 `FROM` / `JOIN` / `INSERT` 沉淀 SQL 直接血缘，再用平台 lineage 补充消费层或 transitive 关系。
6. 跨机房或同步链路只在图里表达真实表资产关系；同步任务明细放在 table 页或正文，不在图中堆任务节点。

### 2. Wiki click 链接

- 画图前先扫描 `wiki/<business>/tables/`、`wiki/<business>/datasets/`、`wiki/<business>/metrics/`、`wiki/<business>/dimensions/`、`wiki/<business>/pipelines/`。
- 节点已有 wiki page 时，必须追加 Mermaid `click <node_id> "<wiki path>" "打开页面"`。
- 节点没有 wiki page 时，不要假造路径，不要创建空链接。
- pipeline ingest 场景下，如果目标表页不存在，按 `table-template.md` 的 stub 规则先创建同目录 stub；单独画图场景下，除非用户明确要求写 wiki，否则不要新建页面。
- 外部平台链接，例如 Coral / Dorado / Aeolus / DataLeap / Feishu，不要塞进 DAG 节点 click；放在图下“证据 / 调度入口 / 相关链接”文字区。

推荐本地查找方式：

```bash
rg -n "<asset_name>|<dataset_name>" wiki/<business>/tables wiki/<business>/datasets wiki/<business>/metrics wiki/<business>/dimensions wiki/<business>/pipelines
```

## Mermaid 画法硬规则

- 固定使用 `flowchart TD`，方向自上而下。
- 节点 ID 只能使用英文字母、数字和下划线，例如 `dwd_search_stats`。
- 节点文案写业务可读资产名，并且每个节点必须带 SLA：已有资产写 `资产名（SLA:T-1）` / `资产名（SLA:未知）`，新增资产写 `（新）资产名（预计SLA:T-1）` / `（新）资产名（预计SLA:未知）`。需要说明关键转换时，可以放一行短说明，例如 `filter / join / aggregate`。
- 只画真实资产节点：表、view、dataset、DataPi asset、topic、HDFS landed path、LarkSheet、明确 ETL/sync task。
- 不画非持久化 CTE、临时聚合、透传步骤、report portal、dashboard 页面。
- 只允许实线 `-->` 表示已核实 lineage；禁止 `-.->`、虚线、dotted、dashed 边。
- 未核到或仅推测的关系写进 caveat，不进入图。
- 默认不要写边标签；必须写时只用简单英文短语，不写 SQL 表达式、括号、加号、斜杠、`&` 或中文标点。
- 聚合、透传、join、filter、分区写入等逻辑写在承载该逻辑的表 / dataset 节点文本或图下说明里。
- 颜色只分三类：存量且本需求需要开发修改的资产用橙色 `develop`；本需求新增的数据资产用淡蓝色 `newAsset`；其他来源、上下文或只读资产用灰色 `context`。新增资产即使也需要开发，也优先使用淡蓝色。
- 如果图中出现本次新增资产但本地 wiki 还没有对应页面，在图下 caveat / final note 中建议用户后续执行 wiki ingest；不要假造 click 链接或擅自创建 wiki 页面。

## 布局规则

1. 主事实链路居中，自上而下排列。
2. side input 按“谁汇入谁旁边”就近放置，避免远距离斜插。
3. dataset / 消费资产单独放在最后层。
4. 有机房同步的一组表使用 `subgraph` 放在同一个框内；框内节点仍按三色规则选择 `develop` / `newAsset` / `context`，不要引入第四种同步颜色。
5. 节点声明顺序和边声明顺序都是布局约束：先写主链路节点，再按汇入层级写旁路节点；边按层级成组书写。
6. Mermaid 渲染后如果明显交叉，先调整节点顺序、边顺序、subgraph 分组或拆分旁路；目标是尽量没有交叉线。仍不可避免时，必须在图下说明主链路阅读顺序和交叉原因。
7. overview 图建议 6-18 个节点；超过 18 个节点拆为 overview + detail。

## 标准样式

```mermaid
flowchart TD
    classDef develop fill:#FFF4E5,stroke:#EF6C00,stroke-width:1.5px,color:#111
    classDef newAsset fill:#E3F2FD,stroke:#1565C0,stroke-width:1.5px,color:#111
    classDef context fill:#F5F5F5,stroke:#9E9E9E,stroke-width:1.2px,color:#111

    log_table["log_db.log_table（SLA:T）"]
    etl_task["ETL task / stream pipeline（SLA:T）"]
    dwd_table["dwd_db.dwd_table（SLA:T-1）\nfilter / normalize"]

    subgraph synced_target["target_db.target_table 机房同步组"]
        target_table["target_db.target_table（SLA:T-1）\njoin / aggregate"]
        us_table["US.target_db.target_table（SLA:T-1）"]
        eu_table["EU.target_db.target_table（SLA:T-1）"]
    end

    downstream_dataset["（新）downstream dataset name（预计SLA:T-1）"]

    log_table --> etl_task
    etl_task --> dwd_table
    dwd_table --> target_table
    us_table --> target_table
    eu_table --> target_table
    target_table --> downstream_dataset

    class target_table,us_table,eu_table develop
    class downstream_dataset newAsset
    class log_table,etl_task,dwd_table context

    click log_table "/wiki/search/tables/log-table.md" "打开日志表页面"
    click dwd_table "/wiki/search/tables/dwd-table.md" "打开 DWD 表页面"
    click target_table "/wiki/search/tables/target-table.md" "打开 target 表页面"
    click downstream_dataset "/wiki/search/datasets/downstream-dataset.md" "打开 dataset 页面"
```

## 输出格式

单独画图时，按以下格式回复：

1. 图的边界：一句话说明覆盖到哪里、没有覆盖什么。
2. Mermaid 图。
3. 图下说明：主链路、旁路输入、同步组、未画入的 caveat。
4. 相关链接：wiki 节点链接和外部平台链接；不要把外部平台链接塞进 DAG。

写入 pipeline page 时，只把 Mermaid 图放入 `## 血缘图`，把主链路说明、SQL 逻辑、调度和证据分别放入页面后续栏目。

## QA Checklist

- [ ] 图是 `flowchart TD`。
- [ ] 主链路自上而下，目标 / dataset 在最后层。
- [ ] 每个节点都是真实资产，不包含 CTE、临时步骤、看板或 report portal。
- [ ] 每条边都有证据，且全部使用 `-->` 实线。
- [ ] 线段已经通过节点顺序、边顺序、subgraph 分组或拆图尽量减少交叉。
- [ ] 颜色只使用三类：存量开发修改资产橙色、新增数据资产淡蓝色、其他资产灰色。
- [ ] 每个节点都带 `（SLA:...）` 或 `（预计SLA:...）`，且 SLA 已按 wiki 优先、线上运维 / 产出证据次之、无法判断再写未知的顺序核过。
- [ ] 新增但尚未进入 wiki 的资产已在图下说明建议后续 ingest，没有伪造 wiki click。
- [ ] 未核到的关系没有画边，已写 caveat。
- [ ] 已有 wiki page 的节点有 `click`，没有 wiki page 的节点没有假链接。
- [ ] 外部平台链接在图下文字区，不在 DAG click 里。
- [ ] 同步表组使用 `subgraph`，同步任务明细没有堆进图。
- [ ] 图在 18 个节点以内；更复杂时已拆图。
- [ ] Mermaid 里没有示例占位节点残留，例如 `source_table`、`target_table`、`downstream_dataset`。
