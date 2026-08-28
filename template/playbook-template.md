# Playbook Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/playbooks/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 playbook wiki page 的基础结构。最终页面优先补齐模板已有栏目；如果某类教程 / 开发知识需要模板没有的子内容，可以在最贴近的正文栏目下新增二级或三级子标题，但不要写取证命令、编译前检查或过程说明。

## 页面成品边界

最终 playbook page 默认保留这些正文栏目：

1. `信息/教程文档`
2. `排障手册`
3. `开发套路`
4. `审查清单`
5. `常见问题`
6. `历史复盘`
7. `相关证据`

Playbook page 沉淀可复用的排障、开发、审查、FAQ 和复盘知识。没有真实案例、平台证据、值班 FAQ 或可执行步骤时，不要写成 canonical playbook。

模板里的栏目尽量补齐；确实没有内容时可以写 `暂无已核到案例` / `不适用`，不要删栏目。不同来源格式差异较大时，允许新增更贴近内容的子标题，例如 `平台概念`、`接入流程`、`命令入口`、`字段规则`、`上线风险`，但新增内容仍必须有 raw 或线上来源支撑。

新增、重命名、废弃或改变核心适用场景的 playbook，必须同步更新同目录 `index.md`。索引行需要注册 playbook 名称、触发 / 适用场景、文件链接和一句话描述；不要只新增单页而遗漏索引。

`信息/教程文档` 必须放在正文最前，只列最相关、最能直接指导读者执行的核心教程、官方手册或平台入口，不堆证据材料：

- 表格固定列为：`文档 / 入口`、`链接`、`适用场景`、`状态 / 备注`。
- 只放当前 playbook 的 P0 / P1 核心教程或开发入口，通常 1-5 行；平台只读证据、案例 raw、二级补证和权限缺口不要放在这里。
- 没有已核到的核心教程时保留本节，写 `暂无已核到核心教程文档`，并提示证据见页末 `相关证据`。
- `适用场景` 用一句话说明什么时候优先看这个教程 / 入口。
- `状态 / 备注` 写已读取、权限缺口、待补证等状态。

`相关证据` 必须放在页面最后，用表格收口所有支撑材料，包括 raw、平台只读证据、案例复盘、二级教程和待补证入口：

- 表格固定列为：`来源`、`raw 证据`、`一级线上链接`、`支撑内容`、`状态 / 备注`。
- 每行先给本地 `raw/` 证据页链接，再给该 raw 对应的一级线上链接、平台入口或只读证据说明。
- 若一个 raw 整合了多个线上页面，只列对当前 playbook 有支撑作用的关键一级链接；次级链接留在 raw 页面里。
- `支撑内容` 用一句话说明该来源支撑了什么结论，例如平台流程、字段新增、故障复盘、表清单。
- `状态 / 备注` 写已读取、平台只读证据、权限缺口、待补证等证据状态。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/playbooks/...` 一致。
- `type` 固定为 `playbook`。
- `description` 用中文一句话说明这个 playbook 解决什么排障、开发、审查、FAQ 或复盘问题。
- `tags` 保留少量稳定短词，例如 `troubleshooting/development/review/faq/postmortem`。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/playbooks/` 和相关 topic/table/metric/dataset/pipeline 页。
3. 用飞书 CLI / Lark 查 PRD、值班 FAQ、群公告、排障文档、历史复盘。
4. 用 bytedcli / insearch 搜内部知识、DataHub 白皮书、FAQ、工具文档。
5. 按问题类型补查 Dorado、Coral、Aeolus 等平台证据；关键结果先落入 `raw/`。
6. 写 table 链接前先扫描 `wiki/<business>/tables/`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- 飞书 CLI / Lark：PRD、值班 FAQ、群公告、排障文档、历史复盘。
- insearch / DataHub：内部知识、白皮书、FAQ、工具文档。
- Dorado：任务失败、慢任务、实例日志、Spark History、backfill、权限失败。
- Coral：Hive 表/列权限、metadata、DDL、lineage。
- Aeolus：dataset/report 查询失败、Query Editor / viz-query / physical table fallback。

```bash
# TODO: 真实 ingest 后补齐 playbook 取证的稳定命令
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
- Playbook 必须来自真实案例、平台证据、值班 FAQ 或可执行步骤；只有想当然经验时写成待验证，不写 canonical。
- 目标站点 401 / 403 时，先检查登录状态并补登录；权限失败需要记录 caveat，不要用无关工具硬兜底。

# PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: playbook
title: "{{playbook_title}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
description: "{{中文一句话说明这个 playbook 解决什么排障、开发、审查、FAQ 或复盘问题}}"
owner: "{{owner_or_delete}}"
status: "{{verified / partial / draft / deprecated}}"
tags:
  - playbook
---

# Playbook: `{{playbook_title}}`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| {{core_doc_or_entry_1}} | {{link_1}} | {{什么时候优先看这个教程 / 入口}} | {{已读取 / 权限缺口 / 待补证}} |
| {{core_doc_or_entry_2}} | {{link_2}} | {{什么时候优先看这个教程 / 入口}} | {{已读取 / 权限缺口 / 待补证}} |

## 排障手册

- 适用问题：{{问题现象、错误码或失败信号}}
- 定位路径：{{按顺序查哪些 wiki / raw / 平台入口}}
- 判断标准：{{如何判断根因}}
- 修复 / 升级：{{怎么修、何时升级给 owner}}

## 开发套路

- 适用开发：{{新需求、SQL 修改、dataset 变更、同步链路变更等}}
- 标准步骤：{{从查 wiki、补 raw、改草稿、验证到回写知识库}}
- 必查资产：{{topic/table/metric/dataset/pipeline links}}
- 常见 caveat：{{region、权限、Global/local task、PRD-only 等}}

## 审查清单

- [ ] 业务方向唯一，未跨多个 `wiki/<business>/`。
- [ ] 先查过已有 `wiki/`，缺证据时才回 raw / 平台。
- [ ] SQL / 字段 / lineage 类结论有 `raw/code` 或平台 metadata 支撑。
- [ ] PRD-only 内容明确标注，未写成已上线事实。
- [ ] 新增、重命名、废弃或改变核心适用场景的 playbook，已同步更新同目录 `index.md`。
- [ ] 需要写 `wiki/` 时同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：{{问题 1}}
  A：{{答案 1}}
- Q：{{问题 2}}
  A：{{答案 2}}

## 历史复盘

- 历史案例：{{事故、返工、误判或成功路径}}
- 根因：{{当时为什么出错或成功}}
- 修正动作：{{后来改了什么规则、页面或流程}}
- 遗留风险：{{还没有解决的风险}}

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| {{source_name_1}} | [{{raw_evidence_1}}](/raw/{{raw_category_1}}/{{raw_evidence_1_file}}.md) | {{一级最重要线上链接}} | {{支撑结论}} | {{已读取 / 平台只读证据 / 待补证}} |
| {{source_name_2}} | [{{raw_evidence_2}}](/raw/{{raw_category_2}}/{{raw_evidence_2_file}}.md) | {{一级最重要线上链接}} | {{支撑结论}} | {{已读取 / 平台只读证据 / 待补证}} |
