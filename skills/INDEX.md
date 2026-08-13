# Skills Index

This directory stores private skills for the current user.

Use each skill according to its registered trigger. Most skills require an explicit invocation; `datapi-metadata-query` may also be routed when the user clearly asks to query or verify DataPi metadata.

## Atomic Skills

| Skill | Trigger | File | 描述 |
| --- | --- | --- | --- |
| `grilling` | The user explicitly asks to grill/stress-test a data-llm-wiki task, or a higher-level project skill needs a reusable clarification subroutine. | [atomic/grilling/SKILL.md](atomic/grilling/SKILL.md) | 用来做需求澄清和边界确认；当任务有 P0 决策、写入范围或证据边界不清时使用，一次只问一个关键问题。 |
| `diff-show` | The user explicitly asks for `diff-show`, or asks to see the diff between two text/code/document files or pasted text/code blocks. | [atomic/diff-show/SKILL.md](atomic/diff-show/SKILL.md) | 用来展示两个文本、代码或文档片段的 Codex 原生 diff；当用户明确要比较两个文件或两段粘贴内容时使用。 |
| `datapi-metadata-query` | The user explicitly invokes it, a higher-level project skill calls it, or the user clearly asks to query or verify DataPi fields, metrics, dimensions, aliases, adlog metadata, lineage, or real expressions; ordinary DataPi mentions without query intent do not trigger it. | [atomic/datapi-metadata-query/SKILL.md](atomic/datapi-metadata-query/SKILL.md) | 用来只读查询 DataPi 指标、维度、别名、adlog 和真实表达式；当用户要核对 DataPi 字段、口径、ID、血缘或生成逻辑时使用。 |
| `ncmd-dw-code-review` | The user explicitly invokes `ncmd-dw-code-review`, asks for NCMD/data-warehouse code review, or asks to check Hive SQL, DDL, Dorado task changes, field/metric naming, metadata, SLA, baseline, monitoring, backfill, or layered modeling risks. | [atomic/ncmd-dw-code-review/SKILL.md](atomic/ncmd-dw-code-review/SKILL.md) | 用来按 NCMD 数仓研发规范做上线前审查；当用户要 review Hive SQL、DDL、Dorado 任务、字段命名、SLA、监控、回刷或分层建模风险时使用。 |
| `dorado-backfill-audit` | The user explicitly invokes `dorado-backfill-audit`, asks whether Dorado/DataLeap backfill can run, why instances are missing or blocked, whether upstream tasks/partitions are ready, or whether cross-region and multi-DC backfill order is satisfied. | [atomic/dorado-backfill-audit/SKILL.md](atomic/dorado-backfill-audit/SKILL.md) | 用来只读审计 Dorado 回溯条件、实例覆盖、上游依赖、跨机房顺序和目标分区可读性；当用户要判断补数/回刷能否执行或定位阻断日期时使用。 |
| `pipeline-painting` | The user explicitly invokes `pipeline-painting`, asks to draw a pipeline/data lineage graph, or a project template needs a reusable bloodline diagram method for Mermaid `flowchart TD`. | [atomic/pipeline-painting/SKILL.md](atomic/pipeline-painting/SKILL.md) | 用来绘制数据生产血缘图；当用户要单独画 pipeline lineage，或 pipeline template 需要生成 `## 血缘图` 时使用。 |

## Workflow Skills

| Skill | Trigger | File | 描述 |
| --- | --- | --- | --- |
| `workflow-dataset-to-fields` | The user explicitly asks for `workflow-dataset-to-fields`, dataset field heat, hot dimensions, an Aeolus dataset field inventory, or the legacy name `dataset-field-check`. | [workflows/workflow-dataset-to-fields/SKILL.md](workflows/workflow-dataset-to-fields/SKILL.md) | 用来导出单个 Aeolus 数据集的字段清单、角色、表达式、描述和热度；当用户要看数据集字段热度、热门维度或字段盘点时使用。 |
| `workflow-dataset-to-fields-from-log` | The user explicitly asks for `workflow-dataset-to-fields-from-log`, log-based dataset field PV/UV, or field ingest/classification for the four Search traffic datasets from the Aeolus usage log sheet. | [workflows/workflow-dataset-to-fields-from-log/SKILL.md](workflows/workflow-dataset-to-fields-from-log/SKILL.md) | 用来基于 Aeolus 使用日志里的字段 PV/UV 做字段分类和差异报告；当用户要处理四个 Search traffic 数据集的日志版字段热度或 ingest 前分类时使用。 |
| `workflow-prd-dev-items` | The user explicitly asks for `workflow-prd-dev-items`, gives a PRD and asks to 拆解开发项, fill 需求开发项, or write field-level development rows into a Lark/Feishu spreadsheet. | [workflows/workflow-prd-dev-items/SKILL.md](workflows/workflow-prd-dev-items/SKILL.md) | 用来从 PRD 中抽取需要开发的指标、维度或字段，并按目标需求开发项表格的现有表头、样式和合并格式追加字段级开发项。 |
| `workflow-table-to-fields` | The user explicitly asks for `workflow-table-to-fields`, Coral/Hive table field heat, schema inventory, or table field usage signals. | [workflows/workflow-table-to-fields/SKILL.md](workflows/workflow-table-to-fields/SKILL.md) | 用来导出单个 Coral/Hive 表的字段清单、分区字段、注释、AI 描述和字段热度；当用户要看表 schema、字段使用热度或表字段盘点时使用。 |
| `workflow-tech-design` | The user explicitly asks for `workflow-tech-design`, or asks to write, grill, review, or improve a KDB Tech Design for Search Ads data-platform work. | [workflows/workflow-tech-design/SKILL.md](workflows/workflow-tech-design/SKILL.md) | 用来撰写、更新、审查或改进 Search Ads 数据平台 Tech Design；当需求涉及 Hive、Aeolus/Fabric、DataHub、Dorado/Oceanus、DataPi、DECC、血缘、回刷或上线方案时使用。 |
