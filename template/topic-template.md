# Topic Index Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/topics/index.md`。
- 下方 `PAGE TEMPLATE` 才是最终 topic index wiki page 的结构。最终页面只保留分类说明、使用边界、打标规则和必要的主标签冲突处理，不写取证命令、编译前检查、证据缺口、负责人兜底项、关联页面或全量资产清单。

## 页面成品边界

最终 topic index page 只保留这些正文栏目：

1. `分类说明`
2. `使用边界`
3. `打标规则`
4. `主标签冲突处理`
5. `表资产打标`
6. `数据集打标`

Topic index 只承担分类和轻量介绍角色，不承担表字段、指标 SQL、dataset model、链路或排障细节的 canonical 角色；这些细节分别下沉到 `tables/metrics/dimensions/datasets/pipelines/playbooks/`。

Topic index 不是资产目录页，不需要为每类资产硬凑链接；关联页面暂时不进入 topic 模板，需要时由具体资产页反链 topic。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/topics/...` 一致。
- `type` 固定为 `topic`。
- `slug` 固定为 `index`。
- `description` 用中文一句话说明这个业务方向的 topic index 主要用于什么分类判断。
- `priority` 默认 `P1`；只有明确是辅助主题才降级。
- `tags` 保留少量稳定短词，不写日期、owner、一次性需求名、字段全集或长句；建议包含 `topic-index` 和 `classification`。
- `owner` 默认不写；只有该业务方向 topic 分类本身有明确维护人或业务 owner 时才保留。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/topics/index.md`；业务 topic 分类必须集中维护在该文件，不要拆成多个单 topic 页。
3. 缺证据时补查飞书 CLI / Lark、DataHub / 数据集白皮书、DataPi、Aeolus、Coral、Dorado 等，并先写入 `raw/`。
4. 页面只写已有证据能支持的分类规则和边界；不确定的判断写成“需要结合证据判断”，不要包装成 canonical。
5. 不为了 topic index 创建 table / dataset / metric / dimension / pipeline stub；topic index 只沉淀分类规则，资产关系由具体资产页维护。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- 飞书 CLI / Lark：业务背景、PRD、需求说明、看板说明、FAQ。
- DataHub / 数据集白皮书：主题说明、数据集说明、资产关系。
- Aeolus：dataset / dashboard / report 入口和消费关系。
- Coral / Dorado：只在需要核实分类边界、核心表语义或链路入口时补证据。

```bash
# TODO: 真实 ingest 后补齐 topic 取证的稳定命令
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
- 目标站点 401 / 403 时，先检查登录状态并补登录；权限失败需要记录 caveat，不要用无关工具硬兜底。

# PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: topic
title: "{{business_display_name}} Topic 分类规则"
slug: "index"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
priority: "P1"
description: "{{中文一句话说明该业务方向的表和数据集 ingest 如何使用本页做 topic 分类}}"
status: "{{verified / partial / draft / deprecated}}"
tags:
  - topic
  - topic-index
  - classification
---

# Topic: {{business_display_name}} Topic 分类规则

## 分类说明

{{用 1-2 段说明这个业务方向为什么需要 topic 分类、分类主要服务哪些资产类型，以及主 topic / 辅助标签分别怎么使用。}}

## 使用边界

- 适用：{{哪些 wiki 资产类型和 ingest 场景必须读取本 index，例如 table / dataset}}
- 不适用：{{哪些业务方向或资产细节不由 topic index 承担}}
- 易混淆 topic：{{本业务内最容易冲突的 topic 组合及判断原则；没有则写无}}

## 打标规则

| 标签 | 判定规则 | 常见辅助标签 / 排除规则 |
|---|---|---|
| {{topic_label}} | {{基于核心对象、SQL 语义、字段语义、消费场景或模型语义的命中条件}} | {{可并存的辅助标签、互斥标签、仅靠名称不能命中的排除条件}} |

### 主标签冲突处理

{{说明多个 topic 同时命中时如何选择主 topic；优先按核心输出对象 / dataset 消费语义判断，必要时给出业务内优先级顺序。}}

### 表资产打标

- 命中条件：{{表资产优先使用哪些证据，例如 producer SQL、DDL、metadata、直接上游、字段语义和 raw 证据}}
- 主 topic：{{什么时候写入 table frontmatter topic}}
- 辅助标签：{{什么时候写入 table frontmatter tags}}
- 排除规则：{{哪些情况下不能只按表名、任务名或字段词命中}}

### 数据集打标

- 命中条件：{{dataset 优先使用哪些证据，例如 dataset model、source nodes、backing tables、字段语义、required filters、白皮书、典型看板使用方式和 raw 证据}}
- 主 topic：{{什么时候写入 dataset frontmatter topic}}
- 辅助标签：{{什么时候写入 dataset frontmatter tags}}
- 排除规则：{{哪些情况下不能直接照搬 backing table 的 topic}}
