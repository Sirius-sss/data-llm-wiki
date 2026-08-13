---
business: "search"
type: playbook
title: "Shuttle 平台开发入口"
created: "2026-08-07"
updated: "2026-08-12"
description: "记录 Shuttle 模板任务、TTP 合规取数、DECC schema、例行数据集和跨机房排查路径。"
owner: "lizhuorui.7716"
status: "partial"
tags:
  - playbook
  - development
  - shuttle
  - aeolus
  - decc
---

# Playbook: `Shuttle 平台开发入口`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| Shuttle User Guide | [Lark docx](https://bytedance.larkoffice.com/docx/NUpndmK7Bot1gbxjojYc1sTpnNc) | 需要理解 Shuttle 产品定位、模板创建、数据中心、DECC、风险等级和 Visual Query / routine dataset 时优先看。 | 已读取，revision `2366`。 |
| Shuttle 产品使用说明 | [Lark docx](https://bytedance.larkoffice.com/docx/QqJyd3d6pobfvdxDajpcBvKhnab) | 需要中文步骤、即时查询模式、模板关联数据集后的更新方式时优先看。 | 已读取，revision `5987`。 |
| Shuttle 合规培训 / Compliance Training | [Lark docx](https://bytedance.larkoffice.com/docx/RB93dZCK3oYf3Dx2WJFcTYgfnQt) | 涉及 TTP 合规、`detection_uv`、用户聚合数据阈值和违规规则时优先看。 | 已读取，revision `2044`。 |
| Shuttle Oncall Help | [Lark docx](https://bytedance.sg.larkoffice.com/docx/NS1bdELtdoz5m5x8XIilkLIZgje) | 需要按 taskId / datasetId 排查失败、日志权限、常见错误和升级路径时优先看。 | 已读取，revision `4195`。 |

## 排障手册

- 适用问题：Aeolus / DataHub 数据集或看板开发中出现 Shuttle 链接、Shuttle template、Shuttle task、跨机房合规取数、TTP 合规取数、`userAggregatedData`、DECC schema 绑定、`detection_uv` 阈值、例行数据集同步或任务分 region 成功 / 失败不一致。
- 定位路径：先看 [Shuttle latest raw](/raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md) 和 [Shuttle 平台 raw](/raw/references/playbook-shuttle-platform-development-2026-08-07.md)，再按 template -> task -> region / child task -> DECC schema -> 输出 dataset / CK 表 -> 看板消费链路拆解。
- 判断标准：Shuttle template / task 不是 Dorado 生产任务，也不是普通 Aeolus dataset 字段编辑入口。排查时先拆 region，看 US / SG / EU-TTP2 等 `infos`、task status、child task、YARN queue、diagnoseMessage、resultLine；不要把 overall failed 直接理解为所有 region 都失败。
- 修复 / 升级：SQL / 字段 / filter 变更按 Shuttle template 审核流程；DECC 字段名、类型、tag 或 `detection_uv` 问题找 DECC / Shuttle owner；Hive / CK 执行失败按 tracking URL、applicationId、CK taskId 升级给对应 SRE。agent 默认只读核验，不提交审核、回填、重跑或审批。

## 开发套路

### 产品定位 / 租户 / 数据区域

Shuttle 是 Aeolus VA 下的子模块 / 全球数据查询工具，建立在合规框架之上。它支持 USTTP、EUTTP、VA、SG 等数据区域，支持 Hive、ClickHouse、RDS 等数据源，并可将查询结果用于 Aeolus 可视化和例行数据集。

Shuttle 通过租户隔离 SQL 模板、队列、DECC 配置和审核流程。开发前先选择业务线租户，并申请目标数据中心访问权限。Shuttle 控制面和任务数据区域要分开看；模板 overall 状态、region 状态和 child task 状态都需要分别核。

常用只读命令：

```bash
bytedcli --json aeolus shuttle project list --keyword <keyword> --limit 20
bytedcli --json aeolus shuttle template search --project-id <project_id> --keyword <keyword>
bytedcli --json aeolus shuttle template get --template-id <template_id>
bytedcli --json aeolus shuttle task get --task-id <task_id>
bytedcli --json aeolus shuttle task result --task-id <task_id> --limit 5
bytedcli --json aeolus shuttle queue get --project-id <project_id>
```

### 模板创建 / 即时查询

标准模板创建路径：选择租户、数据源、engine、数据中心、DECC Data，编写 SQL，解析字段，提交审核。风险等级包括 Normal、Warning、Critical：Normal 自动审批；Warning 需要 USDS 或 tenant auditor review；Critical 不允许提交。

即时查询模式默认自动运行，系统会先做合规评估；如果需要人工审核，会弹出 appeal 窗口。系统会自动填充最近使用的 queue、region、data source 和 DECC 参数。如果 SQL template 已经关联 dataset，模板审批通过后还要去 dataset 页面 edit，更新 Shuttle data source；需要立即生效时再做回填。

### DECC / `detection_uv` 合规

Shuttle 输出字段必须注册在 DECC 中，且 SELECT 输出字段名和类型必须与 DECC schema 匹配，否则字段会被过滤或审核失败。表达式必须显式 alias，避免输出 `EXPR`、`EXPR$2`。

User Aggregated Data 规则：USTTP 要求 `detection_uv > 1000`；EUTTP 要求 `detection_uv > 20`，并带 differential privacy / noise。所有输出字段都要注册在 DECC。如果存在多个标记为 `detection_uv` 的字段，每个都必须满足阈值。

不能 mock `detection_uv`。风险写法包括常数 `1001`、`count(1)`、`count(*)`、`xxx + 1000`、非用户字段计数、受保护数据如 `max(user_id)` 或 `concat(product_id, user_id)`。USTTP 特殊降低阈值到 `detection_uv > 250` 需要业务、USDS、DECC owner 审批，由 Shuttle 发 BPM。

角色包括 tenant admin、tenant POC / template reviewer、normal user。提交者高风险或恶意绕过会被封禁并要求对齐 / 考试，重复违规永久封禁；reviewer 或 admin 未履责也会被撤销角色或列入黑名单。

### Local Table Query / Global Table Query

Local Table Query 适合单数据中心，可避开 global table 缺字段；Global Table Query 适合多数据中心，要求维护 global / local table associations。出现 global table missing 或 field missing 时，回 Coral global environment 维护本地表关联或更新 global 表结构。

Local query 表不存在时，先确认数据中心是否选错，例如 Norway 是 EUTTP2；也可能是 metadata 未同步，需要找 Coral 或 Hive SRE。表权限是个人用户权限，按 region / table 生效；申请理由可写 `Querying data in Shuttle`。

### Shuttle 中间表 / 输出到数据集

如果交付物是 Aeolus dataset / DataHub 看板，但中间通过 Shuttle 查询或传输结果，开发建议不能只停在 SQL。要同步核 Shuttle 输出 schema、DECC schema、目标 Aeolus dataset 字段、CK 物理字段、看板筛选器和排序字段。

Shuttle 查询结果可以保存 chart 到 Visual Query，并创建 Aeolus routine dataset。保存时要选择 project、dataset name、storage path、resource group、risk level、TikTok personal info、location 等参数。

修改 routine dataset SQL template 的路径：dataset edit -> edit template -> Shuttle template editing page -> 修改 SQL -> submit / run with review -> 审批通过后采用新 template。建议 SQL 修改后重新 edit / save dataset。如果只改模板逻辑，可能不需要改 dataset；如果新增或删除结果字段，必须重新保存 dataset，使 CK 表字段同步变化。无 routine 的 dataset 不能编辑，也没有 sync status 面板。

切换队列走 dataset 页面 More / Switch Queue，并为每个 cluster 选择队列。一个 query task 对应一个 dataset，重复点击 new chart 仍是同一个 dataset。Dorado 不支持跨 DC fetching，相关上游依赖任务需要按教程另行设置。

### Oncall / Debug

没有页面权限时，Oncall 可通过 Shuttle 链接中的 `taskId` 或 `datasetId` 查基础信息：

```text
https://aeolus-va.tiktok-row.net/shuttle/web/api/v1/misc/info?taskId=<taskId>
https://aeolus-va.tiktok-row.net/shuttle/web/api/v1/misc/info?datasetId=<datasetId>
```

Hive 任务需要 YARN tracking URL / applicationId；ClickHouse 任务需要 CK taskId。日志可见性：EUTTP 对海外员工含 EU / ROW 可见；USTTP 仅 USDS 可见；VA / SG 可见。失败或慢任务升级路径：Hive SRE ROW -> Hive SRE USDS -> Yarn USDS。

常见排查点：DECC 未注册输出 alias；字段描述或 tag 被拒；历史字段变更未 update data references / approve / Applied；表达式缺 alias 导致 `EXPR`；外层 SELECT 字段变化触发 re-review；例行数据集无数据可能缺依赖配置；无结果可能是分区未 ready、filter 为空、`detection_uv` 被过滤、row limit；Shuttle 默认 5k，单 partition / region 和 dataset 上限 50k，可加 `limit 50000`；CK timeout 可避开高峰、减少计算量或加 `SETTINGS max_execution_time=...`；中间表 `shuttle_tmp_xxx` 失败时看 View Query Log / View SQL / TQS taskId / tracking URL。

## 审查清单

- [ ] PRD / 开发文档里出现 Shuttle、跨机房、TTP、合规取数、DECC schema、`detection_uv` 阈值、routine dataset 时，已进入本 playbook。
- [ ] 已确认 Shuttle project / tenant 权限；无权限时记录 applyLink，不把权限失败写成平台无数据。
- [ ] 已核 template 的 `infos`，逐 region 检查 `templateStatus`、`deccSchemaId`、`deccChannelType`。
- [ ] 已核 task overall status 和每个 region / child task status，未把 overall failed 简化成所有 region 都失败。
- [ ] 已核输出字段 alias、类型、DECC schema、tag 与 SELECT 字段一致，表达式没有 `EXPR` / `EXPR$2`。
- [ ] 涉及用户聚合数据时，已确认 `detection_uv` 阈值、多个 detection 字段、不可 mock 规则和业务指标日期口径。
- [ ] 已区分 Local Table Query 与 Global Table Query，并确认数据中心、global/local association、metadata 和个人表权限。
- [ ] 输出到数据集时，已核 Shuttle 输出、DECC schema、Aeolus dataset、CK 表字段、看板筛选器 / 排序字段、routine dataset 保存状态。
- [ ] 如果修改 SQL template 的结果字段，已提醒重新保存 dataset；只改逻辑时仍需看是否需要 re-review / backfill。
- [ ] agent 未主动提交审核、回填、重跑、审批或线上写操作。
- [ ] 如果修改 `wiki/`，已同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：Shuttle overall failed，是不是所有 region 都没数据？
  A：不是。必须逐 region / child task 看 status、resultLine、diagnoseMessage 和 task result。历史 adgap case 中 overall failed，但 US region succeed 且有 2240 行结果。

- Q：`detection_uv` 可以写常数或 `count(*)` 吗？
  A：不可以。教程明确禁止 mock `detection_uv`，需要基于真实用户维度计数，并满足 USTTP / EUTTP 阈值和 DECC schema。

- Q：Shuttle template 审批通过后，关联 dataset 会自动变更吗？
  A：不一定。已关联 dataset 的 template 审批通过后，需要去 dataset 页面 edit 并更新 Shuttle data source；结果字段新增 / 删除时必须重新保存 dataset，使 CK 字段同步变化。

- Q：为什么结果字段被过滤或审核失败？
  A：常见原因是输出 alias 没注册到 DECC、字段类型不匹配、描述 / tag 不合规、表达式缺 alias、`detection_uv` 阈值不满足或多 detection 字段中某个不满足。

## 历史复盘

- 历史案例：2026-08-07 adgap PV mingap 与意图筛选需求中，用户给出 Shuttle template `996571` / task `3769065` 的审核失败链接。该需求表面是 TTSA Adgap & Start Position 数据集和看板字段开发，但实际流程包含 Shuttle 模板、DECC 合规 schema、多 region 执行和结果接入数据集。
- 根因：task `3769065` overall failed，但 region 级状态不一致；US succeed 且可预览 2240 行，SG failed，EU-TTP2 timeout。若只看 overall，会误判为“任务完全无数据”。本次还暴露两个真实风险：DECC 工单不能走 HDFS 工单替代，必须走 Shuttle template 的工单 / schema 注册，否则三机房联动查询无法正常对齐；Shuttle to dataset 过程中也可能出现 routine dataset 依赖绑定报错或无数据。
- 修正动作：本页要求按 template -> infos -> task -> region / child task -> result -> dataset 字段链路排查，并把 `detection_uv` 合规门槛与业务指标日期口径拆开说明。遇到 DECC 申请时先核 template 侧工单 / schema，不用 HDFS 工单绕过；输出到数据集时同步检查 Shuttle 输出、DECC schema、Aeolus dataset、CK 物理字段、队列、sync status 和上游依赖绑定 / custom dependency config。
- 遗留风险：SG `deccSchemaId` 为空是排查线索，但不能单独证明就是失败根因；dataset 依赖绑定报错也不能只从 Shuttle task 状态判断，需要结合 Shuttle 页面、routine dataset sync status、dependency config、Oncall misc info API 和上游 task ready 状态继续核验。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| Shuttle 最新教程整合 | [playbook-shuttle-latest-tutorials-2026-08-07.md](/raw/references/playbook-shuttle-latest-tutorials-2026-08-07.md) | [Shuttle User Guide](https://bytedance.larkoffice.com/docx/NUpndmK7Bot1gbxjojYc1sTpnNc)<br>[Shuttle 产品使用说明](https://bytedance.larkoffice.com/docx/QqJyd3d6pobfvdxDajpcBvKhnab)<br>[Shuttle 合规培训 / Compliance Training](https://bytedance.larkoffice.com/docx/RB93dZCK3oYf3Dx2WJFcTYgfnQt)<br>[Shuttle Oncall Help](https://bytedance.sg.larkoffice.com/docx/NS1bdELtdoz5m5x8XIilkLIZgje)<br>[Shuttle 例行数据集看板](https://bytedance.sg.larkoffice.com/docx/ToK8dtdzhoafa2xDbH5lfuQEgqd) | Shuttle 产品定位、模板创建、DECC schema、`detection_uv`、Local / Global Table Query、routine dataset 和 Oncall 排查路径。 | 已读取。 |
| Shuttle 平台开发取证 | [playbook-shuttle-platform-development-2026-08-07.md](/raw/references/playbook-shuttle-platform-development-2026-08-07.md) | [Shuttle 教程入口](https://aeolus.arcosite.bytedance.net/2060/262599) | Shuttle 平台入口、CLI 能力、adgap PV mingap case 和 task / dataset 只读排查样例。 | 平台入口记录；Arcosite 教程读取权限受限，详见 raw。 |
