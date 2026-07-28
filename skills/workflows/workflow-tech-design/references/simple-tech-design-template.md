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
| <region / data center> | <timezone> | <upstream table link or table name> | <字段来源、透传方式、表结构是否调整、分区 / 时效要求、需要校验的字段。多条说明用 `<br/>` 换行。> |
| <region / data center> | <timezone> | <dataset link or dataset name> | <dataset 需要新增 / 修改的指标、维度、公式、过滤条件，以及沿用的既有口径。多条说明用 `<br/>` 换行。> |
| <region / data center> | <timezone> | <dashboard / downstream link or asset name> | <字段发布后的看板配置、展示方式、筛选 / 下钻要求、验收口径。多条说明用 `<br/>` 换行。> |

## DECC / Schema 工单

| Scope | DDL / 字段变更 | 工单链接 | 状态 | Notes |
| - | - | - | - | - |
| <table / sync target> | <raw/code DDL artifact link or N/A> | <ticket link / 待创建，创建后回填真实工单链接 / N/A> | <待申请 / 审批中 / 已通过 / N/A> | <先 schema 工单后开发任务；多机房同步说明> |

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
