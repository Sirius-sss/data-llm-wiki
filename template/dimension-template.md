# Dimension Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/dimensions/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 dimension wiki page 的结构。最终页面只保留维度定义、拆分规则、枚举含义、取值口径、适用范围，不写取证命令、编译前检查或过程说明。

## 页面成品边界

最终 dimension page 只保留这些正文栏目：

1. `维度定义`
2. `拆分规则`
3. `枚举含义`
4. `取值口径`
5. `适用范围`

Dimension page 沉淀核心维度和其他维度的业务定义、拆分规则、枚举含义、取值路径和使用边界。一个页面只属于一个业务，不要把跨业务同名维度写成通用 canonical。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/dimensions/...` 一致。
- `type` 固定为 `dimension`。
- `description` 用中文一句话说明维度定义、拆分方式、取值口径和用途。
- `tags` 保留少量稳定短词，不写字段全集、任务 id、日期或一次性需求名。

## 页面命名规则

- 文件名优先使用维度原始名称 / canonical 字段名的 kebab-case，例如 `is_ecom_intent` -> `is-ecom-intent.md`。
- 不要篡改、缩写、扩写或新增维度名称中没有的内容；不要追加表名、dataset id、日期、业务词或一次性需求名。
- 只有同业务下存在同名但口径不同的维度冲突时，才允许追加最小冲突消解信息。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/dimensions/`，确认是否已有同口径维度页。
3. 用 DataPi 查维度定义、枚举、适用指标和 owner。
4. 用 Coral / Hive 查字段、DDL、枚举来源表、分区、字段注释和 lineage。
5. 用 Dorado / Oceanus 查维度生成 SQL、CASE WHEN、join 映射、草稿与上线版本差异。
6. 用 Aeolus / DataHub 验证维度在 dataset 或看板里是否已暴露、展示名是否改写、默认过滤是否影响取值。
7. 写 table 链接前先扫描 `wiki/<business>/tables/`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- DataPi：维度定义、枚举、适用指标、owner。
- Coral / Hive：字段、DDL、枚举来源表、分区、字段注释、lineage。
- Dorado / Oceanus：CASE WHEN、join 映射、生成任务、草稿/上线差异。
- Aeolus / DataHub：dataset 暴露、展示名、默认过滤、白皮书说明。

```bash
# TODO: 真实 ingest 后补齐 dimension 取证的稳定命令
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
- 维度枚举、CASE WHEN、映射表和 dataset 展示名不一致时，保留冲突来源和适用范围，不要强行合并成单一口径。
- 如果维度是由底层枚举字段派生的布尔标识，例如 `is_ecom_intent = IF(ecom_intent_cate IS NOT NULL, 1, 0)`，页面必须同时保留源枚举字段和布尔派生逻辑，避免把枚举值直接等同于布尔字段。
- Dataset 中的维度展示名可能经过二次表达式包装；写 canonical 维度口径时优先锚定生产表字段 / SQL，再补充消费层展示名。
- 目标站点 401 / 403 时，先检查登录状态并补登录；权限失败需要记录 caveat，不要用无关工具硬兜底。

# PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: dimension
title: "{{dimension_title}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
description: "{{中文一句话说明这个维度的定义、拆分方式、取值口径和用途}}"
owner: "{{owner_or_delete}}"
status: "{{verified / partial / prd-only / deprecated}}"
tags:
  - dimension
---

# Dimension: `{{dimension_title}}`

## 维度定义

- 定义：{{这个维度在当前业务下是什么意思}}
- 业务对象：{{query / request / session / ad / user / country / experiment / dataset row / other}}
- 默认口径：{{默认值、默认 filter 或默认映射}}

## 拆分规则

- 拆分方式：{{按什么规则分组、分桶、分类}}
- 生成逻辑：{{字段、CASE WHEN、映射表、维表或 dataset 配置}}
- 新增值处理：{{遇到未列举值时怎么解释 / 是否需要回写 wiki}}

## 枚举含义

- `{{enum_value_1}}`：{{含义}}
- `{{enum_value_2}}`：{{含义}}
- 默认值 / 兜底值：{{Other / Unknown / -1 等}}
- 枚举 caveat：{{哪些枚举仅来自 PRD、哪些已在生产证据中验证}}

## 取值口径

- 来源字段 / 表达式：{{字段、CASE WHEN、映射逻辑}}
- 来源表：{{table links}}
- 过滤条件：{{取值前必须满足的条件}}
- 时间 / 分区要求：{{p_date、hour、zone 等}}
- 生成任务：{{Oceanus Global / Dorado task / unknown}}

## 适用范围

- 适用指标：{{metric links}}
- 适用 datasets：{{dataset links}}
- 适用 tables：{{table links}}
- 不适用范围：{{不能直接沿用的场景或其他业务口径}}
- 常见误解：{{不等于什么、最容易混淆什么}}
