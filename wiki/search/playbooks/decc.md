---
business: "search"
type: playbook
title: "DECC / DES-HDFS 表同步与合规工单"
created: "2026-08-11"
updated: "2026-08-11"
description: "沉淀 Search 表跨 VGeo / 跨合规区同步时 DECC / DES-HDFS 工单、Transfer Job、表结构链接和字段变更审查规则。"
owner: "未获取到"
status: "partial"
tags:
  - playbook
  - decc
  - des-hdfs
  - compliance
  - sync
---

# Playbook: `DECC / DES-HDFS 表同步与合规工单`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| DECC 是什么 / DECC 3.0 是什么 | [Lark wiki](https://bytedance.larkoffice.com/wiki/RFiRwXUibihNmGk1C6NcIg7VnQb) | 需要先理解 DECC 平台定位、合规注册和审批主体时优先看。 | 已读取。 |

| DECC Quick Start 2026 | [Lark wiki](https://bytedance.larkoffice.com/wiki/M7kkwL1tOipLBzkXA0ucK6Jlnz0) | 需要按最新入口完成 DECC / DES-HDFS 基础接入时优先看。 | 已读取。 |
| DECC / DES-HDFS 网关用户手册 V3 | [Lark wiki](https://bytedance.larkoffice.com/wiki/Fcv2wCDS7iug01kQSTQchGETnpc) | Search Hive 表跨 VGeo / 跨合规区同步、DataVersion、Transfer Job 和 apply 流程的核心手册。 | 已读取。 |

## 排障手册

- 适用问题：Search 业务表涉及跨 VGeo / 跨合规区同步、DES-HDFS、DECC data 链接缺失、字段新增后同步失败、Transfer Job 和 Dorado GlobalETL 混淆、DECC data 名称与当前表页名称不一致。
- 定位路径：先看表页的 `表机房同步信息` 和本 playbook；再回 raw 证据、主 Global producer task 的 `sourceRegionInfos`、restore / transfer / `des_adapt` 同步任务、DECC data 页面、Coral / Hive 表结构元信息。
- 判断标准：DECC 只处理跨 VGeo / 跨合规区数据传输；Hive 离线表走 DES-HDFS。字段 / schema 变更主入口优先以主 Global producer task 的 `sourceRegionInfos` 中 `deccEndpointId`、`deccDataId`、`deccDataName` 为准；restore / task-specific dataId 只能作为物理同步补证。
- 修复 / 升级：字段或 schema 变更时确认是否需要新 DataVersion、审批和 apply；自动检测拦截或审批拒绝时按 DECC helper / Oncall 修正；需要创建、提交、apply、上线、回填、审批时升级给 owner 或平台同学，agent 默认只读核验。

## 开发套路

### 平台概念

DECC 是跨境合规注册、审批和风险治理平台，不是资产元信息平台。DECC 接入前，Hive 库表定义、DDL、owner、Global / local table 信息需要先在 Coral / Hive / DataLeap Catalog 等资产平台完成。

Search 表场景默认关注 DES-HDFS：`Channel = Hive Database`，`Data = Hive Table`，`DataVersion / Annotation = 字段与传输方向的合规标注版本`，`Compliance Ticket = 合规审批工单`，`Transfer Job = 物理同步任务`。RPC / MQ / TOS / OG 属于其他网关，除非需求明确涉及，不要把它们的操作步骤写进 Hive 表同步流程。

### DES-HDFS 标准接入流程

1. 需求评估：确认是否跨 VGeo，判断 Texas / Clover / CN / NonTT 场景，确认传输方向在互通规则内。
2. 资产准备：先在 Coral / Hive 完成库表定义和表结构；DECC 登记时会从资产平台检索库表。
3. 注册 Hive Database：选择当前库所在 VGeo、库名、owner、场景；漏选场景后续要编辑库补充。
4. 注册 Hive Table：选择 VRegion、Hive 表名、owner、涉及的跨境场景。
5. 标注与审批：按传输方向和政策标注字段；提交工单后进入 PreCheck / 合规区审批。
6. Apply 标注版本：审批通过后需要 apply；applied version 是后续 schema / 传输校验的 source of truth。
7. 创建 Transfer Job：在库 / 表下创建物理链路，填写 source / target VRegion、目标库表、Dorado project 等。
8. 配置 Dorado 任务：补机房设置、跨地区依赖、调度属性，解析、调试、上线。

### 表页取证流程

写 Search 表页时按 [table template](/template/table-template.md) 的 `同步 / DECC 规则` 执行：先判定跨机房 / 跨区链路，再找主 DECC 入口，再补 restore / transfer / `des_adapt` / replica 证据，最后输出可点击 DECC data 链接和必要 caveat。

`DECC 工单与链接` 必须写成可点击链接：`[DECC data <dataId>](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=<dataId>)`。只写 data id 不算完成；每个链接要写明来源层级、endpoint 和 table。

### DECC data 名称不一致

如果 `deccDataName` / DES-HDFS Hive Table 与当前表页表名或实际开发表名不一致，必须继续查 DECC 同名 Hive 表的 Global 表结构 / 元信息开发链接。这个链接必须是 Oceanus 元数据 `catalog/edit/...` 链接，不是 Dorado / Oceanus task node 链接。

查找顺序：优先用 Coral / Hive 精确 metadata 的 `globalTables[].cid=100` 或等价 Global qualified table 信息构造 / 获取 Global catalog edit 链接；找不到时再查 Oceanus / Coral Global metadata。仍找不到时写 `无法获取`，并说明已尝试 Coral / Hive / Oceanus / DECC data 来源。

### Terminal / AIME 边界

如果目标表命中 [Terminal 字段开发入口](/wiki/search/playbooks/terminal.md)，字段开发和 DECC 工单注册必须走 Terminal / AIME。Dorado / Oceanus / Coral 只用于只读核证 producer、同步、lineage 或历史任务信息，不作为 Terminal 表的 DECC 注册入口。

### 命令入口

只读核验优先；创建 / 提交 / apply / 上线类动作需要用户明确授权，并优先 dry-run / preview。

```bash
bytedcli --json decc ticket list --id <ticket_id>
bytedcli --json decc ticket get --ticket-id <ticket_id>
bytedcli decc hdfs-channel create --help
bytedcli decc hdfs-data create --help
bytedcli decc data-transfer-config create --help
```

## 审查清单

- [ ] 已判断是否跨 VGeo / 跨合规区，未把同区机房流转误判为 DECC。
- [ ] 已判断资产类型；Hive 离线表走 DES-HDFS，未混入 RPC / MQ / TOS / OG 步骤。
- [ ] 已从 Coral / Hive / DataLeap Catalog 核到表结构、owner、producer task、Global table 信息。
- [ ] 已从主 Global producer task 的 `sourceRegionInfos` 查主 DECC data；没有时才补 restore / transfer / `des_adapt` / replica 证据。
- [ ] `DECC 工单与链接` 写了可点击 dataId 链接，并说明 dataId 来源层级、endpoint 和 table。
- [ ] 如果 `deccDataName` 与当前表名不一致，已补 DECC 同名表的 Global `catalog/edit/...` 表结构链接，或写明无法获取与尝试来源。
- [ ] 字段或 schema 变更时，已确认 DataVersion、审批、apply 和实际传输校验版本。
- [ ] 如果涉及 Terminal 表，已走 Terminal / AIME 注册或更新 DECC 工单，未绕到 Dorado / Oceanus 单独注册。
- [ ] 需要创建、提交、apply、上线、回填、审批时，已确认用户明确授权；否则只保留只读核验和教程指引。
- [ ] 如果修改 `wiki/`，已同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：DECC data 链接和 Dorado task 链接能互相替代吗？
  A：不能。DECC data 是合规标注 / 审批主体；Dorado task 是生产或传输任务。表页里 `DECC 工单与链接` 必须给 DECC data 链接，开发任务链接另写。

- Q：主 task 没有 `sourceRegionInfos`，能不能按表名相似度硬找 DECC？
  A：不能。应继续查 restore / transfer / `des_adapt` / replica 等同步证据。仍无配置时写 `无 DECC 工单` 或 `无法获取`，并说明尝试来源和下一步人工核验方向。

- Q：DECC data 名和当前表名不同，为什么还要找表结构链接？
  A：因为字段 / schema 开发对象可能是 DECC data 同名表，而不是当前表页展示的消费表或同步目标表。名称不一致时必须补 DECC 同名表的 Global `catalog/edit/...` 元信息开发入口，避免把 task node 当表结构入口。

- Q：审批通过就能传了吗？
  A：不一定。审批通过后还要 apply 对应 DataVersion，实际传输校验以 applied version 为 source of truth；随后还要创建 / 配置 Transfer Job。

## 历史复盘

- 历史案例：Search 表页曾出现只写 DECC dataId、把 restore / task-specific dataId 覆盖为主字段变更入口、或 DECC data 名称与当前表名不一致但未补 Global 表结构链接的问题。
- 根因：DECC 合规主体、DES-HDFS 物理同步任务、Dorado producer、Coral / Hive 表结构入口混在同一段描述里，容易把低优先级同步补证反写成主入口。
- 修正动作：`table-template.md` 已将同步 / DECC 规则流程化：先判定链路，再查主 `sourceRegionInfos`，再补同步证据，再输出 DECC 链接，再检查 DECC data 名称是否等于当前表名。
- 遗留风险：`DECC / DES 互通规则列表` 是 sheet 类型，本次 raw 中未完成表格读取；如果需要判断具体方向 / 网关支持范围，需继续用 sheet / drive 工具补证。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| DECC 教程整合 | [playbook-decc-source-integration-2026-08-11.md](/raw/references/playbook-decc-source-integration-2026-08-11.md) | [DECC 是什么 / DECC 3.0 是什么](https://bytedance.larkoffice.com/wiki/RFiRwXUibihNmGk1C6NcIg7VnQb)<br>[DECC Quick Start 2026](https://bytedance.larkoffice.com/wiki/M7kkwL1tOipLBzkXA0ucK6Jlnz0)<br>[DECC / DES-HDFS 网关用户手册 V3](https://bytedance.larkoffice.com/wiki/Fcv2wCDS7iug01kQSTQchGETnpc)<br>[自动检测 & 审核用户手册](https://bytedance.larkoffice.com/wiki/Bb17wpm5Vidgz2kJsUZcjtwcnqe)<br>[DECC / DES TTP <> NonTT 接入手册](https://bytedance.larkoffice.com/wiki/TSa5wsqTFi49qRkbW3bcUDPbnMf) | DECC 3.0 平台定位、DES-HDFS 标准流程、自动检测审核、TTP <> NonTT 边界、DECC data 与表结构开发链接区分。 | 已读取核心页面；`DECC/DES互通规则列表` 为 sheet，待用 sheet / drive 补证。 |
| Search 表 DECC 同步链路取证 | [playbook-search-table-decc-sync-source-setting-2026-07-27.md](/raw/references/playbook-search-table-decc-sync-source-setting-2026-07-27.md) | Oceanus Global / Dorado / DECC / Coral 只读平台证据 | Search 表页中 DECC / DES-HDFS 同步链路、`sourceRegionInfos` 优先级、字段新增主入口和源机房设置取证规则。 | 平台只读证据。 |
| Terminal / AIME DECC 关联 | [playbook-terminal-latest-tutorials-2026-08-07.md](/raw/references/playbook-terminal-latest-tutorials-2026-08-07.md) | [DataTerminal New Update (26Q3)](https://bytedance.larkoffice.com/wiki/PwjywidjiiMCCOkdlSocJsyCnfh) | Terminal / AIME 中 DECC channel access/update 与字段开发联动。 | 已读取。 |
