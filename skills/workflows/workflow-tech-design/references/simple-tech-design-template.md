<title>Tech Design - <topic></title>

Author: <author>

Created Date: <YYYY-MM-DD>

Last Modified Date: <YYYY-MM-DD>

PRD: <prd_link>

# BackGround

<business / data background>

<current gap>

<delivery scope>

# Research

| 调研文档 | 简要说明 |
| - | - |
| <related doc / wiki / platform evidence link> | <one-line reason this source matters> |

# Data Models

## 血缘图

<Feishu whiteboard lineage diagram generated through painting-blood>

## Tables&Datasets

| Data Center | Timezone | Table / Dataset Name | 开发说明 |
| - | - | - | - |
| <region / data center> | <timezone> | <source view / upstream table link or name> | 新增 / 修改 <具体物理字段名>，说明字段来源、透传方式、表结构是否调整、分区 / 时效要求、需要校验的字段。若为表或视图改动，必须写 DECC / schema / sync 结论：<已有 outbound / cross-region / DECC link 保留；字段新增是否需单独工单；未发现 DECC 时写明已核 code / outputs>。多条说明用 `<br/>` 换行。 |
| <region / data center> | <timezone> | <second table / sync target link or name if another source owns part of the metric> | 新增 / 修改 <具体物理字段名>，说明它承接哪个分子 / 分母 / 分支，避免把所有字段笼统写到同一张表。若不需要该行则删除。仍需写 DECC / schema / sync 结论。 |
| <region / data center> | <timezone> | <dataset link or dataset name> | 新增 / 修改 <具体 dataset 指标 / 维度展示名>，说明 numerator / denominator 分别来自哪些上游表或视图字段、公式、过滤条件，以及沿用的既有口径。ratio 只在 dataset 层计算时，不要写成 Hive DDL 字段。多条说明用 `<br/>` 换行。 |
| <region / data center> | <timezone> | <dashboard / downstream link or asset name> | 字段发布后的看板配置、展示方式、筛选 / 下钻要求、验收口径。多条说明用 `<br/>` 换行。 |

## DECC / Schema 工单

| Scope | 变更类型 | DDL / 字段变更 | 工单链接 | 状态 | Notes |
| - | - | - | - | - | - |
| <db.table / sync target> | <ADD COLUMNS / MODIFY COLUMN / N/A> | <按 `references/decc-ddl-template.md` 生成的 DDL / raw/code DDL artifact link / N/A> | <ticket link / 待创建，创建后回填真实工单链接 / N/A> | <待申请 / 审批中 / 已通过 / N/A> | <先 schema 工单后开发任务；多机房同步说明；若无需工单，写明已核来源和原因> |

## 新增字段口径 / 指标口径

| Type | Name | Description | Data Source | Calculation Logic |
| - | - | - | - | - |
| <dimension / metric> | <field_or_metric_name> | <business meaning> | <source table / dataset / formula source> | <calculation / mapping / filter logic> |

# Test Case

- <data validation / reconciliation case>
- <dataset or dashboard acceptance case>

```sql
-- <validation SQL>
```

# Backfill

<backfill scope, strategy, owner, status, or TBD>
