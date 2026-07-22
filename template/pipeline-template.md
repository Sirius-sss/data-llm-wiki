# Pipeline Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/pipelines/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 pipeline wiki page 的结构。最终页面只保留血缘图、SQL 血缘、调度依赖、同步链路、刷新链路、回填链路，不写取证命令、编译前检查或过程说明。

## 页面成品边界

最终 pipeline page 只保留这些正文栏目：

1. `血缘图`
2. `SQL 血缘`
3. `调度依赖`
4. `同步链路`
5. `刷新链路`
6. `回填链路`

Pipeline page 沉淀 SQL lineage、scheduler dependency、sync / refresh / backfill 路径，并必须先用一张自上而下的 Mermaid 血缘图展示从上游资产到下游资产的主链路。血缘图只放表、dataset 等真实资产；不要把非持久化 CTE、聚合步骤、透传步骤、report portal、dashboard 页面画成独立节点。不要把 SQL direct-read、scheduler upstream、transitive source、draft signal 混写成同一层。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/pipelines/...` 一致。
- `type` 固定为 `pipeline`。
- `description` 用中文一句话说明链路覆盖的 SQL 血缘、调度依赖、同步/刷新/回填路径和关键 caveat。
- `tags` 保留少量稳定短词，例如 `lineage/sync/backfill`。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/pipelines/` 和相关 table / dataset / metric 页。
3. 用 Coral / Hive 查表级 lineage、DDL、分区、producer task。
4. 用 Dorado / Oceanus 查 task/node、草稿 SQL、上线版本、依赖、实例、backfill、DECC endpoint/data。
5. 同步 / 传输任务链接遵循 `table-template.md` 的 Global first 规则；最终页只写 Oceanus Global 任务链接，local mapping 留在 raw 证据页。
6. 写 table 链接前先扫描 `wiki/<business>/tables/`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。
7. 画血缘图时只画当前页能解释的主链路；一级 SQL direct read 表、目标表、同步表 / 传输表、dataset 要分层表达，不能把 transitive lineage 全部塞进图里。
8. 聚合、透传、join、filter、分区写入等逻辑不要单独画节点；直接写进承载该逻辑的表或 dataset 节点文本，并在 `SQL 血缘` 中展开说明。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- Coral / Hive：表级 lineage、DDL、分区、producer task。
- Dorado / Oceanus：task/node、代码、依赖、实例、backfill。
- DECC / replica / DTS 相关工具：同步链路、传输任务、endpoint、data id、job id。

```bash
# TODO: 真实 ingest 后补齐 pipeline 取证的稳定命令
bytedcli --json {{domain}} --help
bytedcli --json {{domain}} {{subdomain}} --help
```

## CLI 调用规则

- 默认使用全局 `bytedcli`；不要把 `npx -y @bytedance-dev/bytedcli@latest` 写进日常模板，除非环境完全无法全局安装。
- 结构化输出写 `bytedcli --json <domain> ...`，不要写成 `<domain> ... --json`。
- 不确定命令或参数时先跑 `bytedcli <domain> --help` / `bytedcli <domain> <subdomain> --help`，不要猜。
- `bytedcli --site` 不是表机房 `region`；跨站点时先确认 `--site` / `BYTEDCLI_CLOUD_SITE`，再传 domain 自己的 `--region`。
- 平台工具只用于补证据；不得把未核实的平台结果直接包装成 wiki 中已有的 canonical 结论。
- 默认只读线上信息；没有用户在当前消息里的明确授权，不执行测试运行、回填、重跑、上线、提交审批、发布或修改草稿等写操作。
- SQL 直接读表、scheduler direct upstream、direct downstream 和 transitive lineage 必须分开取证和表达。
- 同步 / 传输任务链接遵循 `table-template.md` 的 Global first 规则；local mapping 留在 raw 证据页。
- Coral lineage 输出很大或包含大量无关 downstream 时，不要把完整 JSON 复制进 raw；先提取 input/output count、直接相关表、producer task 和关键 caveat，完整命令只作为可复跑记录。
- 对于能拿到 Dorado producer SQL 的链路，优先从 SQL 的 `FROM/JOIN/INSERT` 和 CTE 关系沉淀 SQL 直接血缘，再用 Coral lineage / Aeolus model 补充消费层或平台层关系。
- 血缘图必须使用 Mermaid `flowchart TD`，方向固定为自上而下；节点 ID 只能用英文字母、数字和下划线，节点文案写业务可读资产名称。
- 血缘图节点只允许放真实资产，例如 Hive 表、ClickHouse 表、Doris 表、Aeolus dataset、DataPi metric asset 等；非持久化 CTE、临时聚合、透传逻辑、report portal、dashboard 页面不要单独画节点。
- 如果存在聚合、透传、join、filter、分区写入等逻辑，写在对应表 / dataset 节点的框内，或写到 `SQL 血缘` 的文字说明里。
- `PAGE TEMPLATE` 中的 Mermaid 是合法示例图，不使用 `{{placeholder}}`；创建真实页面时必须把示例节点和边替换为真实资产，不能把 `source_table` / `target_table` / `downstream_dataset` 原样留在最终页。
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
description: "{{中文一句话说明这条链路覆盖的 SQL 血缘、调度依赖、同步/刷新/回填路径和关键 caveat}}"
owner: "{{owner_or_delete}}"
status: "{{verified / partial / draft / deprecated}}"
tags:
  - pipeline
  - lineage
---

# Pipeline: `{{pipeline_title}}`

## 血缘图

```mermaid
flowchart TD
    source_table["source_db.source_table"]
    target_table["target_db.target_table\njoin filter aggregate if needed"]
    downstream_dataset["downstream dataset name"]

    source_table --> target_table
    target_table --> downstream_dataset
```

## SQL 血缘

- SQL 直接读表：{{upstream table links}}
- 关键转换：{{字段来源、转换步骤、聚合逻辑}}
- 输出表 / 中间表：{{output/intermediate table links}}
- SQL caveat：{{哪些只是 draft signal / transitive / 未核到}}

## 调度依赖

- 调度入口：{{Oceanus Global node / Dorado task / DataLeap task / unknown}}
- 调度频率：{{daily / hourly / realtime / manual / unknown}}
- 直接上游：{{direct upstream tasks}}
- 直接下游：{{direct downstream tasks}}
- 监控 / 基线：{{alarms / baseline / SLA；未核到写未核到}}

## 同步链路

- 同步类型：{{DECC / replica_sync / DTS / Blade / hive->ch / other}}
- 源：{{source db.table / region / endpoint}}
- 目标：{{target db.table / region / endpoint}}
- 同步 / 传输任务链接：{{只写 Oceanus Global 任务链接；无则写未核到}}
- 同步 caveat：{{权限、跨区、sourceRegionInfos、data-outputs 等 caveat}}

## 刷新链路

- 正常刷新：{{触发方式、刷新窗口、依赖条件}}
- 手动刷新：{{如有，入口和限制；无则写未核到}}
- 状态检查：{{status / instance / result / logs}}

## 回填链路

- 回填入口：{{Dorado backfill / task rerun / dataset sync / other}}
- 回填参数：{{biz_date、start/end、并发、队列、region}}
- 回填风险：{{重算范围、下游污染、重复写入、权限}}
- 回填状态检查：{{instance / result / logs / downstream check}}
