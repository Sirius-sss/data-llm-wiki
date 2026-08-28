<title>Tech Design - <topic></title>

<!-- Author rule: resolve author open_id first, then render a real Feishu @ mention with `<cite type="user" user-id="open_id"></cite>`. Never output plain text like `@name`. Prefer `lark-cli contact +search-user --query "<name_or_email>" --as user`; if scope is missing, use verified owner_id / edit_user_id from Feishu docs or search results. -->
Author: <cite type="user" user-id="<author_open_id>"></cite>

Created Date: <YYYY-MM-DD>

Last Modified Date: <YYYY-MM-DD>

PRD: <prd_link>

# BackGround

<1-2 sentences: business / data background and current gap. Keep it brief. Do not describe the implementation chain here.>

交付：

<!-- BackGround delivery rule: write only the stable G1 goal package / final business deliverable. Say what the business user will be able to consume after delivery: business goal, consumption form, final target asset or interface, key metrics, key dimensions, required fields, filters, date range, expected grain, expected output, and known exclusions. Do not list implementation tables, producer tasks, SQL edits, DDL/schema work, sync tasks, rollout steps, or per-layer development assets here. Put those details in Data Models / Tables&Datasets / metric口径 / Test Case / Backfill. If the technical方案 changes but the PRD-facing goal package is unchanged, keep this list unchanged except to remove accidental implementation detail. -->

- <business deliverable 1: final consumption capability and the key metrics users need to observe>
- <business deliverable 2: key dimensions / filters / acceptance-visible behavior>

# Research

<!-- Research rule: include only related Feishu documents. Do not include PRD, local wiki pages, Coral / Dorado / Aeolus / DataHub / Hive table / dataset links. Put platform evidence in `Tables&Datasets`, metric definitions, or Test Case instead. Keep this table short. -->

| 飞书文档 | 简要说明 |
| - | - |
| <related Feishu doc/wiki doc link> | <one-line conclusion from this document> |

# Data Models

## 血缘图

<Feishu whiteboard lineage diagram generated through `pipeline-painting` / painting-blood. Draw the complete known chain from source facts / labels to producer, target table, dataset, and maintained downstream data interface.

Lineage diagram hard rules:
- Layout: keep the main development chain centered and top-to-bottom; place side inputs next to the node they feed; order nodes and edges by layer to minimize crossing lines. If the first render has obvious crossing lines, rearrange nodes / edge order or split the diagram before publishing. The final diagram must be easy to read, not just technically correct.
- Node text: every node label must end with SLA text. Existing assets use `（SLA:<T/T-1/T-N/未知>）`; new assets use `（预计SLA:<T/T-1/T-N/未知>）`. Do not omit SLA on any node.
- SLA source: for existing assets, first read SLA from the asset's local wiki page properties / page content. If the wiki page is missing or has no SLA, check online operation / producer evidence such as Dorado/DataLeap latest output, schedule, partition freshness, or dataset refresh status, and infer the closest `T` / `T-1` / `T-N` form from latest output time vs current time. If still unresolved, write `未知`.
- Node color: only newly created data assets use light blue; existing assets that require development modification, SQL/schema change, sync/schema approval, dataset configuration, DataPi configuration, or maintained data-interface configuration use orange; other context/source assets use gray.
- Sync node: cross-region / multi-DC sync is drawn as one sync carrier asset node, and the node label must say `3机房 + 同步任务`. Do not split the diagram by SG / US / EU, partition, or sync task, and do not use a sync subgraph.
- Edge style: use only solid arrows (`-->`) for verified lineage. Do not use dashed / dotted edges such as `-.->`; uncertain or proposed relationships go in the text, not in the diagram.
- Asset coverage: include the complete known development chain, but do not turn the diagram into a full wiki pipeline graph. Keep only assets needed to understand this Tech Design.
- Wiki hygiene: if a new asset appears in the Tech Design and no corresponding wiki page exists, explicitly recommend adding / ingesting that asset into the wiki in the local working doc and final note. Do not silently invent a wiki link.>

## Tables&Datasets

`Tables&Datasets` 只写本需求需要开发、Schema/DECC、Aeolus 配置、DataHub 配置或上线发布的承载点；不开发的来源表、上下文表、BMQ/日志、只读 view、现有 query info 表不要单独成行，放到血缘图或对应开发说明里。

每个开发承载资产必须单独成一个小节和一张表，不要把多个表 / 数据集 / DataPi asset 放进同一个大表格。一个资产内如果有多个字段、指标、维度、配置项或发布项，用同一张资产表的多行表达。下面只保留一个资产表格模板；如有多个开发资产，按同样格式复制整个资产小节。

`开发平台` 列必须写真实开发入口和链接：命中 Terminal 清单的表写 `[Terminal / AIME 字段开发入口](https://aime.tiktok-row.net/chat?source=3&order=3&listType=Template&spaceId=f8ec9fda-caae-4f4e-9dc3-4df44a96aa4b)`；普通 Dorado / Oceanus 生产任务写开发节点链接，优先使用 wiki 表页里已核到的 Oceanus Global 开发节点（如 `https://dataleap-oceanus.tiktok-row.net/dorado/development/node/<node_uid>?project=global_<project_id>`）。如果只知道 local Dorado task id 和 project/region，先用 `bytedcli --json dorado node resolve-uid --task-id <task_id> --project-id <project_id> --region <region>` 反查 verified node uid，再写 local 开发节点链接 `https://dataleap-<region>.tiktok-row.net/dorado/development/node/<node_uid>?project=<region>_<project_id>`；只有反查失败时才写“待确认，owner 回填开发链接”。Aeolus / DataHub 配置写对应 dataset / portal 链接；待确认资产写清“待确认，owner 回填链接”，不要留空。Dorado 运维 / 任务搜索链接只允许出现在 Backfill，不要写入本列。

DECC / 跨区同步字段变更必须检查 `sourceRegionInfos`。如果 `sourceRegionInfos` 指向的 DECC / DES-HDFS 底表和业务目标表不同，且新增字段需要跨区同步或 schema 注册，则这个 DECC 底表也是开发承载资产，必须在 `Tables&Datasets` 单独建一个资产小节。该资产的 `开发平台` 写真实 schema / catalog / HSQL 开发入口或 DECC schema 工单链接；`开发说明` 写明它来自哪个 task 的 `sourceRegionInfos`、对应 endpoint/dataId、需要新增哪些字段、工单状态或“待创建，创建后回填真实工单链接”。不要只在目标业务表资产里一句 caveat 带过。

### <asset name: table / view / sync target / dataset / DataPi asset>

| Data Center | Timezone | Asset | 开发平台 | 开发项目 | 开发说明 |
| - | - | - | - | - | - |
| <region / data center> | <timezone> | <developed table / dataset / downstream asset link or name> | <Terminal / AIME 字段开发入口，或 Dorado/Oceanus 开发节点链接，或 Aeolus / DataHub / DataPi 配置链接> | <新增 / 修改的物理字段、dataset 指标、维度、展示字段、配置项或发布项> | 表 / 视图改动：说明字段来源、透传方式、表结构是否调整、分区 / 时效要求、需要校验的字段，并在本单元格内写 DECC / schema / sync 结论：<已有 outbound / cross-region / DECC link 保留；字段新增是否需单独工单；ticket link 或“待创建，创建后回填真实工单链接”；未发现 DECC 时写明已核 code / outputs>。<br/>Dataset 改动：说明 numerator / denominator 分别来自哪些上游表或视图字段、公式、过滤条件，以及沿用的既有口径；ratio 只在 dataset 层计算时，不要写成 Hive DDL 字段。<br/>DataPi / maintained downstream interface 改动：说明字段发布后的配置、展示方式、筛选 / 下钻要求、验收口径。 |

## 新增字段口径 / 指标口径

| Type | Name | Description | Data Source | Calculation Logic |
| - | - | - | - | - |
| <dimension / metric> | <field_or_metric_name> | <business meaning> | <source table / dataset / formula source> | <calculation / mapping / filter logic> |

# Test Case

- <data validation / reconciliation case>
- <dataset / DataPi / downstream interface acceptance case>

```sql
-- <validation SQL>
```

# Backfill

<!-- Backfill rule: if PRD / requirement mentions backfill, or the new field / metric requires historical data to be usable, first read the PRD / delivery-detail sheet for explicit Data Center / region / zone scope and constrain the backfill plan to those PRD-backed机房. If the PRD says US-TTP only, do not list SG / EU producer backfills unless they are required aggregation or sync carriers for the US-TTP data path, and explain the carried scope as `zone='us'`. If PRD机房 is missing or conflicts with platform lineage, write the affected row as `待确认：需确认 PRD 回溯机房` instead of guessing. Then list every producer node that must be rerun along the scoped development chain from upstream to downstream. Do not only write the final target table when upstream fields are newly produced. Use exactly the 3 columns below: `表名`, `运维链接（尽量提供）`, `需要回溯多久`. If task id + project/region are known, build the Dorado ops link directly: `https://dataleap-<region>.tiktok-row.net/dorado/task?searchType=content&keyword=<task_id>&taskStatus=default&scheduleType=default&taskType=default&taskAlarmRuleType=0&onlyQuerySelf=false&nodeType=task_flow&taskTag=&frequency=default&env=prod&project=<region>_<project_id>`. If a dataset also needs historical refresh/backfill, list the dataset as a row and put the Aeolus / 风神 dataset link directly in `运维链接（尽量提供）`; do not fabricate a Dorado task link for datasets. Do not calculate day count; write the date range, e.g. `<YYYY-MM-DD> 至 上线日`. Even if only one node needs backfill, still render this table with one row. Only when backfill is truly not mentioned and cannot be inferred, write exactly `TBD` and no table. Do not add strategy, risk, rollback, or validation details here. -->

| 表名 | 运维链接（尽量提供） | 需要回溯多久 |
| - | - | - |
| <table / producer node that must be rerun> | <Dorado 运维 / 任务搜索链接；未核到写“待确认”> | <YYYY-MM-DD> 至 <YYYY-MM-DD / 上线日> |
