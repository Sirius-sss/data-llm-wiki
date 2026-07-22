# Playbook Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/playbooks/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 playbook wiki page 的结构。最终页面只保留排障手册、开发套路、审查清单、常见问题、历史复盘，不写取证命令、编译前检查或过程说明。

## 页面成品边界

最终 playbook page 只保留这些正文栏目：

1. `排障手册`
2. `开发套路`
3. `审查清单`
4. `常见问题`
5. `历史复盘`

Playbook page 沉淀可复用的排障、开发、审查、FAQ 和复盘知识。没有真实案例、平台证据、值班 FAQ 或可执行步骤时，不要写成 canonical playbook。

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
