# Metric Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/metrics/{core,other}/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 metric wiki page 的结构。最终页面只保留原子指标、业务定义、口径、SQL 证据片段、边界说明、同名 / 近似字段差异、相关页面、证据，不写取证命令、编译前检查、置信度表或过程说明。

## 指标维护类型判定硬规则

Ingest metric page 前，必须先判断 `metric_maintenance_type`，并作为最终页面 frontmatter 的 `tags` 写入。未完成该判断时，不允许继续编写 metric page。

`metric_maintenance_type` 只能二选一：

1. `foundation`：基础公共指标。适用于 PV/UV、send/show/click/convert、cost/revenue/GMV，以及 CTR/CVR/CPA/CPM/PVR/CPPV 等通用指标。维护重点是统一业务定义、分子分母、聚合方式、过滤边界、时间口径；链接策略是只链接权威来源表 / 任务和少量核心 dataset / dashboard，不做全量反链。
2. `local`：局部指标。适用于单表、单数据集、单看板、单需求使用的低频指标、实验指标、debug 指标、临时组合指标。维护重点是上下文、来源资产、计算方式、使用限制；链接策略是链接所有已知相关 dataset / table / dashboard wiki 页面。

判定顺序：先判断是否命中 `foundation`；否则判为 `local`。`core / other` 只决定维护优先级，`metric_maintenance_type` 决定链接范围和差异说明深度。

## 页面成品边界

最终 metric page 只保留这些正文栏目：

1. `原子指标`
2. `业务定义`
3. `口径`
4. `SQL 证据片段`
5. `边界说明`
6. `同名 / 近似字段差异`
7. `相关页面`
8. `证据`

Metric page 沉淀核心指标和其他指标的复用口径。若只有 PRD、没有生产 SQL / DataPi / Coral / Dorado / dataset 证据，必须明确写成 PRD 口径，不要写成已上线事实。
Metric page 必须链接相关 dataset wiki page 和 table wiki page；如果暂时缺少对应页面，先补齐最小 stub 或明确阻塞，不能产出没有数据集 / 表链接的孤立指标页。
DataPi 指标清单中的 `metric_id`、`metric_name_cn/en`、`field_name`、`business_definition`、`calculation_logic`、`unit`、`source_tables` 可作为 metric page 的取证来源；`metric_layer`、`primary_category_id`、`classification_confidence`、`classification_evidence`、`classification_status`、`metadata_updated_at` 属于外部清单 / 分类流水线元信息，不作为 wiki metric 页必填正文栏目。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/metrics/{core,other}/...` 一致。
- `type` 固定为 `metric`。
- `description` 用中文一句话说明指标回答什么业务问题、适用什么口径。
- `metric_level` 可写 `core / normal / derived / experimental`。
- `tags` 必须包含 `metric`，以及 `foundation / local` 之一；其他 tag 保留少量稳定短词，不写字段全集、任务 id、日期或一次性需求名。

## core / other 目录规则

- 核心指标落在 `wiki/<business>/metrics/core/`，并纳入定期维护。
- 其他指标落在 `wiki/<business>/metrics/other/`，只在具体需求触发时 ingest，不纳入定期维护。
- 不允许把 metric 页面直接写在 `wiki/<business>/metrics/` 根目录。

## 页面命名规则

- 文件名优先使用指标原始名称 / canonical 字段名的 kebab-case，例如 `search_pv` -> `search-pv.md`。
- 不要篡改、缩写、扩写或新增指标名称中没有的内容；不要追加表名、dataset id、日期、业务词或一次性需求名。
- 同业务下同名指标使用同一页 page 维护，不因出现在多个 dataset / table 中而拆页；必须在 `相关页面` 链接所有相关 dataset / table，并在 `同名 / 近似字段差异` 写清各来源差异。
- 近似但非同名指标优先分别建页，并在 `同名 / 近似字段差异` 互相链接；只有用户或证据明确它们是同一 canonical 指标时，才合并到同一页。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/metrics/core/` 和 `wiki/<business>/metrics/other/`，确认是否已有同口径指标页。
3. 用 DataPi 查官方指标定义、owner、适用维度和口径。
4. 用 Coral / Hive 查来源表、字段、DDL、分区、producer task 和 lineage。
5. 用 Dorado / Oceanus 查生产任务、草稿 SQL、上线版本、diff 和调度依赖。
6. 用 Aeolus / DataHub 只验证消费层是否已暴露指标、默认过滤和看板使用方式；不能替代表/任务层 SQL 口径。
7. 如果 raw 来自 DataPi / 公共层 / 数据集指标清单，先区分“DataPi 平台字段”和“清单加工字段”：平台字段可回 DataPi skill 复核，分类置信度、分类证据和清单更新时间只保留在 raw 证据说明，不写入最终 metric 正文。
8. 写 dataset / table 链接前先扫描 `wiki/<business>/datasets/` 和 `wiki/<business>/tables/`；目标页不存在时，按对应模板的 stub 规则先创建同目录 stub。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- DataPi：指标 ID、名称、描述 / 定义、指标类型、单位、owner、状态、链路、关联数据源、真实口径 `origin` / `flat` / `subQuery` / `usageAliasList`。
- Coral / Hive：来源表、字段、DDL、分区、producer task、lineage。
- Dorado / Oceanus：生产 SQL、草稿 SQL、上线版本、依赖。
- Aeolus / DataHub：消费层暴露、看板过滤、dataset 字段名。

```bash
# TODO: 真实 ingest 后补齐 metric 取证的稳定命令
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
- DataPi metadata query skill 只能查询 `metric`、`dimension`、`alias`、`adlog` 四类只读元数据；不能用它替代 Hive / Dorado / Aeolus 去证明所有上游表、实时链路、看板消费或回填能力。
- 指标口径涉及生产 SQL、DataPi、dataset 或 PRD 冲突时，保留冲突来源和证据强度，不要把弱证据改写成已上线事实。
- 如果指标在 Aeolus dataset 中只是同名字段透出，必须区分“消费层字段表达式”和“生产表/SQL 计算口径”；dataset 表达式不能单独替代生产 SQL 证据。
- `count(DISTINCT search_id)`、`sum(field)` 这类 SQL 聚合要写清统计粒度、过滤条件、分区和 group by 维度；如果最终表已经预聚合，页面要说明 metric 是读取预聚合字段还是现场重算。
- `边界说明` 中的适用范围只写适用业务问题、统计粒度、过滤条件和使用边界；不要在这里写 dataset / table 链接。
- dataset / table wiki 链接必须统一写在 `相关页面`；raw 证据链接必须统一写在 `证据`。
- 同名指标不拆多页；多 dataset / table 的字段表达式、聚合方式、默认过滤或预聚合状态不一致时，在 `同名 / 近似字段差异` 按来源列清，不要强行合并成无差异口径。
- 目标站点 401 / 403 时，先检查登录状态并补登录；权限失败需要记录 caveat，不要用无关工具硬兜底。

# PAGE TEMPLATE（只复制本段到 wiki page）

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
  - "{{foundation / local}}"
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

- 适用范围：{{哪些业务问题、统计粒度、过滤条件或消费场景可以复用}}
- 不适用范围：{{哪些问题不能用这个指标回答}}
- 相近指标差异：{{和容易混淆的指标有什么不同}}
- 证据状态：{{verified / partial / prd-only；缺哪些证据}}

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 计算或聚合口径 | 差异说明 |
| --- | --- | --- | --- |
| `{{field_or_display_name}}` | {{dataset_or_table_link}} | {{expression_or_aggregation}} | {{与当前 canonical 指标的差异；无差异则写“同口径”}} |

## 相关页面

- 相关 datasets：{{必须链接相关 dataset wiki page；没有则先补 stub 或说明阻塞}}
- 相关 tables：{{必须链接相关 table wiki page；没有则先补 stub 或说明阻塞}}
- 相关维度：{{dimension wiki links or delete}}
- 相关 pipeline / 血缘：{{pipeline wiki links or delete}}

## 证据

- raw 证据：{{raw/ 中的平台检查、字段导出、PRD、SQL 证据页面链接}}
- 线上入口：{{DataPi / Aeolus / DataHub / Coral / Dorado link or delete}}
