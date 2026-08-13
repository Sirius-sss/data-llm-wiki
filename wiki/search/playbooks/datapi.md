---
business: "search"
type: playbook
title: "datapi"
created: "2026-08-07"
updated: "2026-08-11"
description: "沉淀 DataPi / DataService 字段开发、adlog 依赖、分流链路、工单和 dimension_data 相关答疑路径。"
owner: "lizhuorui.7716"
status: "partial"
tags:
  - playbook
  - datapi
  - dataservice
  - adlog
  - decc
---

# Playbook: `datapi`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| Data Service 新增&修改维度/指标全流程 | [Lark wiki](https://bytedance.larkoffice.com/wiki/B6XvwsYjHie5qtkHXQ3cYDb7nnh) | 理解 `ad_log -> ETL -> Core Data -> DataService -> Crux` 主链路和字段新增全流程。 | 已读取，latest revision `6427`。 |
| DataPi 需求管理（ETL 加字段）使用手册 | [Lark wiki](https://bytedance.larkoffice.com/wiki/D8eewnAHziYJ6ik5sjRciB3fnqc) | 需要新建需求、做字段拆解、依赖检测、测试、转正和绑定生产任务时优先看。 | 已读取。 |
| DataPi Ticket Center 使用手册 | [Lark wiki](https://bytedance.larkoffice.com/wiki/SX9PwTOOHipl92kO4zmceSoYneg) | 需要理解预登记、上线、schema / octopus 工单、规则 ID 和审批窗口时优先看。 | 已读取。 |

## 排障手册

- 适用问题：用户问 DataPi / DataService 新增或修改维度、指标、adlog 字段、ETL 字段、分流依赖、Core Data / DataService / Crux 下游链路，或问 `dimension_data` / `dimension_data_string` 字段是否一定来自 adlog。
- 定位路径：先看 [DataPi raw 证据](/raw/references/playbook-datapi-2026-08-07.md)，再按字段追 DataPi adlog、dimension / metric 元数据、上游依赖检测、schema / octopus 工单、ETL 任务、Core Data / DataService / Crux 下游。
- 判断标准：只有当具体字段在 DataPi adlog 记录、依赖检测、分流 / schema 工单、ETL 代码和下游表 / 数据源中能串起来，才写成确定血缘；仅凭字段在 `dimension_data` 或 `dimension_data_string` 中出现，不能判定它一定来自 adlog。
- 修复 / 升级：缺少字段名、表名、需求 ID 或数据源时，先把 P0 教程给用户并要求补具体对象；需要提交工单、发布、重跑、审批时升级给 owner 或平台同学，agent 默认只读核验。

## 开发套路

### 主链路

DataService 教程给出的主链路是：

```text
ad_log -> ad_log 出流 / 分流 source -> 分流任务 -> 分流 sink -> ETL -> Core Data -> DataService -> Crux
```

开发判断时先拆层：`ad_log` 是字段上报 / 生成入口；`ETL` 负责分流与加工原子字段；`Core Data` 通常透传 ETL 字段到公共层宽表；`DataService` 可基于 CoreData / full view / HSQL 加工复杂口径；`Crux` 配置衍生指标和数据源。

### 能不能拿到 DataPi 上所有分流

基于已读取教程，可以回答“按字段 / 按需求核分流依赖”，但不能写成 DataPi 有一个可导出全量所有分流规则的入口。

DataPi Requirement 的上游依赖检测包含四段：

| 检测项 | 含义 | 能回答的问题 |
|---|---|---|
| `ad_log` | 判断 `ad_log` 中是否存在字段。 | 字段是否在 adlog 层就绪。 |
| `octopus_inflow` | 判断分流任务入流，即 `ad_log` 出流 schema 中是否存在字段。 | 字段是否能进入分流任务 source。 |
| `octopus_transform` | 判断分流任务内部 schema 是否存在字段。 | 字段是否已在分流任务内可用。 |
| `octopus_outflow` | 判断分流任务出流 schema 是否存在字段。 | 字段是否能从分流 sink 出流给 ETL。 |

因此，字段级需求可以按 `ad_log -> octopus_inflow -> octopus_transform -> octopus_outflow -> ETL` 逐项确认；若目标是广告空间全量 Octopus / ByteIO 分流规则清单，当前 DataPi / DataService 教程没有给出全量枚举入口，需要回 Octopus / ByteIO / 分流平台 source of truth 或平台接口核验。

### 实时 ETL 新增字段

Stats ETL 主流程：在 DataPi Requirement 新建需求，选择 `adlog->ad指标`，关联 `ad_stats_etl` / `ad_core_etl` / `ad_organic_etl` 等任务；拆解修饰词、原子指标、维度或别名；做四段上游依赖检测；依赖缺失时通过“一键添加依赖”或工单详情补 schema / octopus；依赖齐全后提交测试、生成 Dorado 测试任务、看 DIFF、转正、字段绑定、任务发布。

Stats ETL caveat：指标上线 ETL 前必须先注册 DECC 合规通道；维度建议上线前注册，紧急时至少在上线 Core Data 前完成。主教程明确写“维度不能加入到 `dimension_data` 中”。任务发布后要到 Oceanus / Dorado 草稿确认自动生成代码是否符合预期，以及是否夹带他人修改。

Organic ETL caveat：主教程提示当前 Organic ETL 没有在流程中打通测试，且有独立部署的 DR 链路未接入 DataPi，风险较大；需要找 Core Data 同学充分评估，不建议自助直接操作。

### ETL 出流 schema 新增维度

新增维度需要确保 ETL 出流 schema 包含维度字段。教程给出两种路径：一是在 DataPi `Management -> Schema Management` 中给 `stats_etl` / `ad_stats_etl_i18n_pb` 提 schema 字段工单；二是手动修改 `ad/addrd_stats_draco_overseas` 仓库的 proto，再在 schema 平台关联和审批。新增指标若只通过 `metric_data` 透传，通常不走这一步。

### Core Data / Full View / DataService

离线 Core Data：新增指标提交 DES 工单即可，指标通过 `metric_data` 透传；新增维度需要找 Core Data 在 3 个 view 表添加维度字段，并注册 DES 通道。

Full View：新增维度需要修改 full view 表，把新增维度加入 `dimension_data_string` 透传；新增指标不需要修改 full view，直接通过指标 map 透传。

离线 DataService：主教程引用的 SOP 明确写“维度和指标分别通过 `dimension_data_string` 和 `metrics_sata` 透传，不需要每张表都修改，只需要修改 ES mapping 和 Crux 数据源”。其中 `dimension_data_string` 类型是 `map<string,string>`，传入参数如果不是 string，要先转成 string。`metrics_sata` 是教程原文写法，不要在未核 ES mapping / Crux / HSQL 前自动改成其他字段名。

### 实时 DWD / DWS

实时 DWD / DWS 新增字段优先参考 `Streaming Analysis Runbook v2.0 | 非中国区核心链路开发手册 v2.0`。维度需要在 DWD 和 DWS 中新增字段，或在 DWS 通过维度拼接实现；指标可自动通过 `metric_data` 透传过 DWD，但 DWS 中仍要新增白名单式透传指标，避免未过 DES 导致合规通道报错。

### 本地 DataPi metadata query skill

本仓库已有 `skills/atomic/datapi-metadata-query/SKILL.md`，可作为只读查询 DataPi 元数据的本地 skill 入口。使用时先看该 skill 的 api contract 和脚本说明；结果必须先落 raw，再编译进 wiki。缺字段或 API 无权限时写清接口、参数、失败原因和下一步人工核验方向。

## 审查清单

- [ ] 已拿到具体字段名、目标表 / 数据源、需求 ID 或业务场景；没有具体对象时只给教程和核验路径，不下确定血缘结论。
- [ ] 已区分 `ad_log` 字段存在、adlog 出流存在、分流 source / transform / sink 存在、ETL 能消费字段这几个不同状态。
- [ ] 已检查 DataPi Requirement 的 `ad_log`、`octopus_inflow`、`octopus_transform`、`octopus_outflow` 四段依赖。
- [ ] 涉及指标上线时已检查 DECC；涉及维度时已检查主教程关于不要加入 `dimension_data` 的 caveat。
- [ ] 涉及 `dimension_data_string` 时已确认类型是 `map<string,string>`，非 string 参数已设计为转 string。
- [ ] 涉及 `metrics_sata` 时已回源核 ES mapping / Crux / HSQL，没有凭经验改字段名。
- [ ] 涉及工单、审批、发布、重启、回填时，已确认用户明确授权；否则只保留只读核验和教程指引。
- [ ] 如果本次修改了 `wiki/`，已同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：`dimension_data[]` 里某个字段一定来自 adlog 吗？
  A：不能直接这么判定。`dimension_data` / `dimension_data_string` 只能说明字段在某个扩展 map 中暴露，不等于字段一定从 adlog 来。要按具体字段追 DataPi adlog、dimension / metric 元数据、上游依赖、schema / octopus 工单、ETL 任务和 Core Data / DataService / Crux。

- Q：能拿到 DataPi 上所有分流吗？
  A：当前教程能支持字段级 / 需求级分流依赖核验，四段是 `ad_log`、`octopus_inflow`、`octopus_transform`、`octopus_outflow`；但没有证据显示 DataPi 有全量导出所有 Octopus / ByteIO 分流规则清单的入口。

- Q：`dimension_data_string` 传非 string 可以吗？
  A：不建议直接传。教程明确写 `dimension_data_string` 是 `map<string,string>`，非 string 参数要先转成 string。

- Q：`metrics_sata` 是不是写错了？
  A：playbook 不自动纠正。`metrics_sata` 是当前主教程离线 DataService 章节原文写法，实际开发前必须回 ES mapping、Crux 数据源、DataService HSQL 或 SOP 核验字段名。

## 历史复盘

- 历史案例：用户曾问 `dimension_data[]` 表中使用特定格式的字段是否一定来自 adlog，并进一步要求沉淀 DataPi 平台、DataPi 调用 skill、上下游、绑定规则和工单申请。
- 根因：早期材料中既有“维度默认会添加到 `dimension_data`，类型为 string”的老手册，也有新 SOP / DataService 教程明确提示“维度不能加入到 `dimension_data` 中”；不同链路和时期规则存在冲突。
- 修正动作：本页将 `dimension_data` 结论降级为字段级核验问题，把 P0 教程放在最前，并把 `dimension_data_string map<string,string>`、`metrics_sata` 原文 caveat、四段分流依赖检测和工单路径沉淀为审查规则。
- 遗留风险：`Datapi 新增维度指标操作 SOP` 当前账号无权限；分流全量枚举入口未在已读 DataPi 教程中核到，需继续回 Octopus / ByteIO / 分流平台 source of truth。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| DataPi / DataService 教程整合 | [playbook-datapi-2026-08-07.md](/raw/references/playbook-datapi-2026-08-07.md) | [Data Service 新增&修改维度/指标全流程](https://bytedance.larkoffice.com/wiki/B6XvwsYjHie5qtkHXQ3cYDb7nnh)<br>[DataPi 需求管理（ETL 加字段）使用手册](https://bytedance.larkoffice.com/wiki/D8eewnAHziYJ6ik5sjRciB3fnqc)<br>[DataPi Ticket Center 使用手册](https://bytedance.larkoffice.com/wiki/SX9PwTOOHipl92kO4zmceSoYneg) | DataPi / DataService 字段新增、adlog -> ETL -> Core Data -> DataService -> Crux 主链路、依赖检测和工单路径。 | 已读取；DataPi 平台入口和 SOP 权限缺口记录在 raw。 |
