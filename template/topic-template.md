# Topic Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/topics/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 topic wiki page 的结构。最终页面只保留业务主题入口、范围边界、规范资产导航、负责人、核心关联资产，不写取证命令、编译前检查、证据缺口或过程说明。

## 页面成品边界

最终 topic page 只保留这些正文栏目：

1. `业务主题入口`
2. `范围边界`
3. `规范资产导航`
4. `负责人`
5. `核心关联资产`

Topic 只承担入口和导航角色，不承担表字段、指标 SQL、dataset model、链路或排障细节的 canonical 角色；这些细节分别下沉到 `tables/metrics/dimensions/datasets/pipelines/playbooks/`。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/topics/...` 一致。
- `type` 固定为 `topic`。
- `description` 用中文一句话说明主题覆盖范围和导航对象。
- `priority` 默认 `P1`；只有明确是辅助主题才降级。
- `tags` 保留少量稳定短词，不写日期、owner、一次性需求名或长句。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/topics/` 和相关 `tables/metrics/dimensions/datasets/pipelines/playbooks/`。
3. 缺证据时补查飞书 CLI / Lark、DataHub / 数据集白皮书、DataPi、Aeolus、Coral、Dorado 等，并先写入 `raw/`。
4. 页面只写已有证据能支持的入口结论；不确定的资产写成“待编译 / 待验证”，不要包装成 canonical。
5. 写内部 table 链接前先扫描 `wiki/<business>/tables/`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- 飞书 CLI / Lark：业务背景、PRD、需求说明、owner、看板说明、FAQ。
- DataHub / 数据集白皮书：主题白皮书、数据集说明、资产关系。
- Aeolus：dataset / dashboard / report 入口和消费关系。
- Coral / Dorado：只在需要核实核心表、任务或链路入口时补证据。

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
title: "{{topic_title}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
priority: "P1"
description: "{{中文一句话说明这个主题覆盖什么业务范围、给谁导航}}"
owner: "{{owner_or_delete}}"
status: "{{verified / partial / draft / deprecated}}"
tags:
  - topic
---

# Topic: {{topic_title}}

## 业务主题入口

{{这个主题的业务背景、核心问题、常见使用者，以及本页作为入口应该先回答什么。}}

## 范围边界

- 覆盖：{{业务主题、资产、看板、常见分析问题}}
- 不覆盖：{{应跳到其他 topic、其他业务或其他页面类型的问题}}
- 边界 caveat：{{最容易跨主题误用的地方}}

## 规范资产导航

- Tables：{{核心表链接；只做导航，不展开字段细节}}
- Metrics：{{核心指标链接；只做导航，不展开 SQL 口径}}
- Dimensions：{{核心维度链接；只做导航，不展开枚举}}
- Datasets / 看板：{{核心 dataset、report、dashboard 链接}}
- Pipelines / Playbooks：{{核心链路页和手册页链接}}

## 负责人

- Owner：{{owner_or_team}}
- 业务咨询：{{person_or_group_or_delete}}
- 数据咨询：{{person_or_group_or_delete}}

## 核心关联资产

- 核心表：{{table links}}
- 核心指标：{{metric links}}
- 核心数据集：{{dataset links}}
- 核心看板：{{dashboard/report links}}
