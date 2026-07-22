# Pipeline Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/pipelines/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 pipeline wiki page 的结构。最终页面只保留 SQL 血缘、调度依赖、同步链路、刷新链路、回填链路，不写取证命令、编译前检查、图示草稿或过程说明。

## 页面成品边界

最终 pipeline page 只保留这些正文栏目：

1. `SQL 血缘`
2. `调度依赖`
3. `同步链路`
4. `刷新链路`
5. `回填链路`

Pipeline page 沉淀 SQL lineage、scheduler dependency、sync / refresh / backfill 路径。不要把 SQL direct-read、scheduler upstream、transitive source、draft signal 混写成同一层。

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

## 编译知识补充工具

- Coral / Hive：表级 lineage、DDL、分区、producer task。
- Dorado / Oceanus：task/node、代码、依赖、实例、backfill。
- DECC / replica / DTS 相关工具：同步链路、传输任务、endpoint、data id、job id。

## PAGE TEMPLATE（只复制本段到 wiki page）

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
