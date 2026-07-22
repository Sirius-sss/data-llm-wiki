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

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/dimensions/`，确认是否已有同口径维度页。
3. 用 DataPi 查维度定义、枚举、适用指标和 owner。
4. 用 Coral / Hive 查字段、DDL、枚举来源表、分区、字段注释和 lineage。
5. 用 Dorado / Oceanus 查维度生成 SQL、CASE WHEN、join 映射、草稿与上线版本差异。
6. 用 Aeolus / DataHub 验证维度在 dataset 或看板里是否已暴露、展示名是否改写、默认过滤是否影响取值。
7. 写 table 链接前先扫描 `wiki/<business>/tables/`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。

## 编译知识补充工具

- DataPi：维度定义、枚举、适用指标、owner。
- Coral / Hive：字段、DDL、枚举来源表、分区、字段注释、lineage。
- Dorado / Oceanus：CASE WHEN、join 映射、生成任务、草稿/上线差异。
- Aeolus / DataHub：dataset 暴露、展示名、默认过滤、白皮书说明。

## PAGE TEMPLATE（只复制本段到 wiki page）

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
