---
artifact_status: DRAFT
development_type: "" # 新增 / 存量 / 待确认（新增/存量）
business_direction: ""
pending_confirmations: 0
---

<!--
Template generation rules:

1. This template is the single visible shape for G1 `demand-analysis-checklist.md`. Do not add visible sections outside this template, especially `结论概览`, `详细分析`, `过程确认项`, `Evidence`, `Open Questions`, `G1 Gate Decision`, `开发范围契约`, or `证据索引`.
2. The generated checklist is only for user confirmation. Do not include internal audit notes, hidden reasoning, implementation SQL, DDL, validation SQL, rollout batches, rollback mechanics, full field inventories, platform dumps, or long evidence indexes.
2a. Generate the checklist from goal package -> existing SQL/model口径补齐 -> complete lineage -> upstream source tracing -> requested metrics/dimensions route judgment -> safest route. Do not follow the PRD's proposed table / dataset / new-asset plan unless evidence proves it is the right route.
2b. The business goal package must be stabilized before route design. It includes business goal, consumption form, target / candidate assets, dimensions, metrics, fields, filters, date range, grain, expected output, and known exclusions. If target fields or assets are missing, supplement them from provided context / read-only evidence and necessary SQL/model evidence when possible; if still missing, write `待确认`.
2c. When the goal package or metric口径 is incomplete, supplement from existing SQL / DataPi expression / dataset model / producer code when evidence exists; unsupported formula details remain `待确认`.
2d. Dimensions are route-driving items after the lineage path is visible. Before choosing the carrier asset, check requested dimensions for grain, join path, row expansion, metric additivity, required filters, and downstream contract impact.
2e. New assets or new data sources are last-resort routes. Ask about them only after existing lineage cannot cover the requested metrics / dimensions or reuse is unsafe.
3. Keep the checklist compact and readable. Target 35-70 lines and avoid exceeding 90 lines unless the user explicitly asks for a longer checklist.
4. Cite the most relevant wiki pages and playbooks inline in the row or sentence they support. The complete playbook scan belongs in `playbook-list.json`, not in this checklist.
5. Frontmatter is the note-property area. Keep only `artifact_status`, `development_type`, `business_direction`, and `pending_confirmations` unless the user explicitly asks for more properties.
6. `development_type` must be only `新增` or `存量` when known. If unsafe to decide, write `待确认（新增/存量）` and add a matching risk block.
7. `business_direction` must use the wiki business directory name such as `search`; if uncertain, write `待确认` and add a matching risk block.
8. `pending_confirmations` must equal unresolved user-owned confirmation items in `风险与确认项`.
9. `三、涉及的数据链路` must include exactly one Mermaid `flowchart LR` with exactly three nodes before the action table. The full lineage must be analyzed internally; the visible diagram is only the compact route summary.
10. Each lineage node label must contain only asset name and SLA as `<asset_name>(<SLA>)`. New assets must be prefixed with `（新）`, for example `（新）dwd_xxx(SLA未知)`.
11. Tables use table names; datasets use dataset names. Do not put asset type, IDs, owners, arrow labels, notes, or other metadata inside lineage nodes.
12. Read SLA only from the corresponding wiki page frontmatter/header. If the page has no SLA or the asset has no page, write `SLA未知`.
13. Do not add a visible caption or explanatory note around the lineage diagram; the diagram itself is the route summary.
14. `二、指标 / 维度与口径` must use fixed columns `名称 | 类型 | 口径 | 公式`; every row must have exactly four cells.
15. `口径` is a concise natural-language business meaning. `公式` contains only formula / expression text; if no formula exists, write `不涉及`.
16. `三、涉及的数据链路` must describe what the development will do, not only where evidence came from.
17. The lineage action table writes one concrete action per row in execution order. Each row names exactly one carrier asset in `载体 / 资产`, prefixed by asset type such as `表：` / `数据集：` / `DataPi：`.
18. For new-table or new-dataset plans, state the 3-5 main dimensions / metrics that define the route in the action sentence.
19. `四、数据来源` is the source table for the metrics / dimensions listed in section two, not a general evidence list.
20. `四、数据来源` uses fixed columns `名称 | 类型 | 数据来源 | 来源说明`; include one row per metric / dimension that matters to the proposed route.
21. `数据来源` should name the source table / dataset / field path when known. If the source is conflicting or missing, write `待用户确认` and add a matching risk block.
22. Do not list PRD, wiki, raw, or platform pages as generic sources unless they are the actual source-of-truth for a metric / dimension.
23. Do not ask the user to reconfirm a source merely because it appears in the requirement. Ask only when the source is absent, not found, conflicting, or semantically incomplete.
24. Make uncertainty explicit. If a route-changing choice cannot be safely decided from PRD, wiki, raw, read-only platform evidence, SQL/model code, or user wording, put it under `风险与确认项` or `执行前置条件`.
25. Confirmation items must be derived from the analysis, not copied as a fixed checklist. Include only uncertain, source-conflicting, permission-sensitive, or route-changing decisions.
26. Standard confirmation domains include `development_type`, `reuse_vs_new_asset`, `target_development_assets`, `change_intent`, `metrics_dimensions_and_paths`, `involved_data_lineage`, `data_sources`, `existing_asset_safety`, and `business_direction`.
27. Ask only scheme-level questions that can change whether the route is valid, such as data source availability, source-of-truth conflict, dataset dimension-add feasibility, grain changes, metric additivity, missing wiki business direction, or new-vs-existing asset choice.
28. Ask whether to create a new asset only when existing assets are mismatched, unsafe, missing required grain / theme, semantically unsuitable, or too risky to modify because of downstream impact.
29. Before adding a risk block, state the exact user decision that would close it. If multiple findings require the same decision, merge them into one block.
30. Treat “whether an existing dataset can add the dimension” plus grain, row expansion, metric additivity, total diff, and stable-consumer impact as one confirmation item unless separate decisions are truly required.
31. Treat “whether to reuse existing asset or build a new asset” plus theme mismatch, grain mismatch, semantic mismatch, downstream impact, and public-layer suitability as one confirmation item unless separate assets require separate decisions.
32. Minimize confirmation count. A risk observation is not automatically a user question; keep it in `当前判断` under the single decision it supports.
33. Do not ask implementation-detail questions in G1, such as clone gray dataset, exact publish batch, SQL expression details, field order, validation SQL, or rollback procedure.
34. When generating the real checklist, remove this entire comment block.
-->

# <需求名> G1 需求确认 Checklist

基于 <PRD / 用户输入 / raw / wiki 血缘 / 平台只读证据 / 必要 SQL 或模型证据> 做的预评估。本文件只用于用户确认；尚未执行字段写入、发布、回溯或线上文档更新。

## 一、目标开发资产

| 目标开发资产 | 资产类型 | 新增 / 存量 | 本次处理 |
|---|---|---|---|
| <表名 / 数据集名 / DataPi asset> | <表 / 数据集 / DataPi asset> | <新增 / 存量 / 待确认> | <新增 / 修改 / 暴露 / 不处理；只写方案级动作> |

## 二、指标 / 维度与口径

| 名称 | 类型 | 口径 | 公式 |
|---|---|---|---|
| <字段 / 指标 / 维度名> | <指标 / 维度 / 字段> | <文字描述；冲突时写待确认；不能写到公式列> | <公式 / 表达式；没有公式写“不涉及”> |

## 三、涉及的数据链路

```mermaid
flowchart LR
    A["<开发资产1>(<SLA / SLA未知>)"] --> B["<开发资产2>(<SLA / SLA未知>)"] --> C["<开发资产3>(<SLA / SLA未知>)"]
```

| Step | 链路动作 | 载体 / 资产 |
|---|---|---|
| Step 1 | <一句话写清楚本步要做什么，例如在表内新增维度 / 新增指标 / 聚合到新表；列 3-5 个核心字段即可> | <表：表名 / 数据集：数据集名 / DataPi：资产名> |
| Step 2 | <一句话写清楚本步要做什么，例如透传维度到数据集 / 暴露指标 / 调整分析类型> | <表：表名 / 数据集：数据集名 / DataPi：资产名> |
| Step 3 | <一句话写清楚本步要做什么；一行只写一个资产载体，不要把多个资产放在一起> | <表：表名 / 数据集：数据集名 / DataPi：资产名> |

## 四、数据来源

| 名称 | 类型 | 数据来源 | 来源说明 |
|---|---|---|---|
| <指标 / 维度名> | <指标 / 维度 / 字段> | <来源表 / 来源数据集 / 来源字段；未知写待用户确认> | <说明该指标 / 维度如何从来源进入本需求> |

## 五、风险与确认项

> **待确认 1：<一句话方案级风险标题>**  
> 当前判断：<已知事实，不擅自决定>。  
> 建议口径：<建议，但必须让用户确认>。  
> 需要你回答：<明确选择 / 链接 / 日期范围 / 字段定义>。

<!--
只保留真正需要用户决策的方案级问题，并按实际数量重复风险块：
1. PRD 已给来源且能由 wiki / raw SQL / 平台证据追溯时，直接采用，不再询问来源是否真实。
2. 只有来源缺失、资产搜不到、可信证据冲突或来源无法覆盖目标口径时，才询问来源。
3. 多个风险如果由同一个用户决策闭合，必须合并成一个问题；“数据集能否加维度”与粒度、行数、指标可加性、总量 diff、稳定消费影响默认合并。
4. 不写 clone 灰度、字段命名细节、发布批次、验收 SQL、回滚策略等实现细节。
5. 没有待确认项时，仅写：当前没有阻塞下一步的用户待确认项；实现细节不在 G1 展开。
-->

## 六、执行前置条件

只有在你明确回复确认后，才进入下一步：<继续 / 补证据 / 停止>。

- 必须确认：<汇总所有待确认项；没有则写“无阻塞项”>
- 不允许默认决定：<列出仍不能擅自决定的事项；没有则写“无”>
- 下一步动作：<确认后要做什么>
