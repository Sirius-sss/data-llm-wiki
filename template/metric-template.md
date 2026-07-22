# Metric Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/metrics/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 metric wiki page 的结构。最终页面只保留原子指标、业务定义、口径、SQL 证据片段、边界说明，不写取证命令、编译前检查、置信度表或过程说明。

## 页面成品边界

最终 metric page 只保留这些正文栏目：

1. `原子指标`
2. `业务定义`
3. `口径`
4. `SQL 证据片段`
5. `边界说明`

Metric page 沉淀核心指标和其他指标的复用口径。若只有 PRD、没有生产 SQL / DataPi / Coral / Dorado / dataset 证据，必须明确写成 PRD 口径，不要写成已上线事实。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/metrics/...` 一致。
- `type` 固定为 `metric`。
- `description` 用中文一句话说明指标回答什么业务问题、适用什么口径。
- `metric_level` 可写 `core / normal / derived / experimental`。
- `tags` 保留少量稳定短词，不写字段全集、任务 id、日期或一次性需求名。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/metrics/`，确认是否已有同口径指标页。
3. 用 DataPi 查官方指标定义、owner、适用维度和口径。
4. 用 Coral / Hive 查来源表、字段、DDL、分区、producer task 和 lineage。
5. 用 Dorado / Oceanus 查生产任务、草稿 SQL、上线版本、diff 和调度依赖。
6. 用 Aeolus / DataHub 只验证消费层是否已暴露指标、默认过滤和看板使用方式；不能替代表/任务层 SQL 口径。
7. 写 table 链接前先扫描 `wiki/<business>/tables/`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。

## 编译知识补充工具

- DataPi：指标定义、口径、owner、适用维度。
- Coral / Hive：来源表、字段、DDL、分区、producer task、lineage。
- Dorado / Oceanus：生产 SQL、草稿 SQL、上线版本、依赖。
- Aeolus / DataHub：消费层暴露、看板过滤、dataset 字段名。

## PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: metric
title: "{{metric_title}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
metric_level: "{{core / normal / derived / experimental}}"
description: "{{中文一句话说明这个指标回答什么业务问题、适用什么口径}}"
owner: "{{owner_or_delete}}"
status: "{{verified / partial / prd-only / deprecated}}"
tags:
  - metric
---

# Metric: `{{metric_title}}`

## 原子指标

- 原子指标：{{最底层可复用度量，如 pv、uv、show_count、cost}}
- 来源表 / 字段：{{source table / field links}}
- 聚合方式：{{sum / count distinct / avg / ratio / percentile / bucket distribution}}

## 业务定义

- 定义：{{这个指标统计的对象、动作、聚合方式和业务目标}}
- 指标类型：{{core / normal / derived / experimental}}
- 统计粒度：{{PV / UV / request / query / session / day / hour / bucket}}

## 口径

- 分子：{{如适用，写清字段 / 表达式 / 过滤}}
- 分母：{{如适用，写清字段 / 表达式 / 过滤}}
- 时间 / 分区：{{p_date / hour / zone / timezone}}
- 过滤条件：{{默认过滤、必须排除、去重方式}}
- 消费层默认口径：{{DataPi / Aeolus / 看板是否有默认 filter}}

## SQL 证据片段

```sql
-- {{说明：生产 SQL 片段 / 草稿 SQL / PRD 示意 SQL；必须标明证据类型}}
{{sql_evidence_snippet}}
```

## 边界说明

- 适用范围：{{哪些场景、dataset、表或看板可以复用}}
- 不适用范围：{{哪些问题不能用这个指标回答}}
- 相近指标差异：{{和容易混淆的指标有什么不同}}
- 证据状态：{{verified / partial / prd-only；缺哪些证据}}
