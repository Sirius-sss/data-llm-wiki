<title>Tech Design - <topic></title>

Author: <author>

Created Date: <YYYY-MM-DD>

Last Modified Date: <YYYY-MM-DD>

PRD: <prd_link>

# Background | 背景

<business / data background>

<current gap>

<delivery scope>

# Research | 调研

## 1 Data Research | 数据调研

| 调研对象 | 链接 / 资料 | 结论 |
| - | - | - |
| <table / dataset / metric / lineage / existing design> | <doc / wiki / platform link> | <one-line conclusion> |

## 2 Impact research | 影响调研

| 影响对象 | 链接 / 资料 | 影响说明 |
| - | - | - |
| <downstream dataset / dashboard / task / consumer> | <link or asset name> | <impact, compatibility, migration, or no-impact conclusion> |

# Tech Design | 技术设计

## 1 Data Flow | 数据流图

<Feishu whiteboard lineage diagram generated through painting-blood>

## 2 Data Model | 数据模型

### Table1 <table_name>

#### Metadata

| Item | Value |
| - | - |
| Data Center | <region / data center> |
| Timezone | <timezone> |
| Grain | <table grain> |
| Primary Key | <primary key or unique key> |
| Partition | <partition strategy> |
| Lifecycle | <lifecycle / retention> |
| Producer Task | <task link / owner / schedule> |
| Upstream | <source table / dataset / task> |
| Downstream | <consumer table / dataset / dashboard> |

#### Schema

| Field | Type | Description | Source | Logic / Notes |
| - | - | - | - | - |
| <field_name> | <data_type> | <business meaning> | <source field / formula> | <calculation, mapping, filter, compatibility notes> |

### Table2 <table_name>

#### Metadata

| Item | Value |
| - | - |
| Data Center | <region / data center> |
| Timezone | <timezone> |
| Grain | <table grain> |
| Primary Key | <primary key or unique key> |
| Partition | <partition strategy> |
| Lifecycle | <lifecycle / retention> |
| Producer Task | <task link / owner / schedule> |
| Upstream | <source table / dataset / task> |
| Downstream | <consumer table / dataset / dashboard> |

#### Schema

| Field | Type | Description | Source | Logic / Notes |
| - | - | - | - | - |
| <field_name> | <data_type> | <business meaning> | <source field / formula> | <calculation, mapping, filter, compatibility notes> |

## 3 DECC合规工单

| Scope | Requirement | 工单链接 | Status | Notes |
| - | - | - | - | - |
| <region / table / dataset> | <compliance requirement or not applicable> | <ticket link / 待创建，创建后回填真实工单链接 / N/A> | <待申请 / 审批中 / 已通过 / N/A> | <notes> |

## 4 Dataset | 数据集

| Dataset | Change | Source | Formula / Mapping | Downstream Impact |
| - | - | - | - | - |
| <dataset link or name> | <add / modify / deprecate metric or dimension> | <table / field / formula source> | <calculation or mapping> | <dashboard / API / consumer impact> |

# Tech Review | 技术评审

| Reviewer | Area | Opinion | Status |
| - | - | - | - |
| <reviewer> | <data model / stability / compliance / downstream> | <review opinion> | <open / resolved / TBD> |

# Test | 测试

## 1 Test Result | 测试结果

### Data Quality | 数据质量

| Case | Method | Expected | Result |
| - | - | - | - |
| <freshness / completeness / reconciliation / uniqueness> | <SQL / platform check / comparison> | <expected result> | <actual result or TBD> |

### Business Quality | 业务质量

| Case | Method | Expected | Result |
| - | - | - | - |
| <metric / dimension business validation> | <comparison target> | <expected result> | <actual result or TBD> |

### Stability | 稳定性

| Case | Method | Expected | Result |
| - | - | - | - |
| <SLA / cost / retry / backfill / monitoring> | <validation method> | <expected result> | <actual result or TBD> |

## 2 Test Case｜测试用例

```sql
-- <validation SQL>
```

# Backfill | 回填

| Scope | Strategy | Owner | Status | Rollback / Risk |
| - | - | - | - | - |
| <partition / date range / asset> | <backfill or no-backfill strategy> | <owner> | <TBD / planned / done> | <rollback and risk notes> |
