---
business: "{{business}}"
type: concept
title: "{{concept_title}}"
created: "YYYY-MM-DD"
description: "{{一句话说明这个术语在当前业务下的定义和用途}}"
tags:
  - concept
---

> 使用说明：复制到 `wiki/{{business}}/concepts/` 后，替换所有 `{{...}}` 占位符。这个模板要求你至少把定义落到 `SQL implication` 或 `operational implication` 之一；两个都能写更好。额外 tags 请在复制后手工追加合法值，不要把 `{{...}}` 形式占位符留在 `tags` 里。

# Concept: `{{concept_title}}`

## 这页回答什么问题

当你问“{{这个术语到底是什么意思 / 会影响什么 SQL 或操作判断}}”时，先看这页。

## 定义

- 定义：{{这个概念在当前业务下是什么意思}}
- 适用范围：{{在哪些场景下成立}}
- 不适用范围：{{在哪些场景下不能直接沿用}}

## SQL implication

- 这个概念在 SQL 上意味着：{{会影响哪些字段、过滤条件、group by、join、去重逻辑}}
- 如果写错，最可能错成：{{常见错误 SQL 解释}}

## Operational implication

- 这个概念在使用 / 对接 / 看板消费上意味着：{{会影响什么 operational decision}}
- 如果理解错，最可能造成：{{最典型的沟通或使用错误}}

## 常见误解 / 不等于什么

- 不等于：{{概念 A}}
- 不等于：{{概念 B}}
- 最常见混淆：{{一句话解释}}

## 相关页面

- [{{metric_1}}](/absolute/path/to/wiki/{{business}}/metrics/{{metric_1_file}}.md)
- [{{table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{table_1_file}}.md)
- [{{pipeline_1}}](/absolute/path/to/wiki/{{business}}/pipelines/{{pipeline_1_file}}.md)
- ...

## Evidence

- [{{evidence_1}}](/absolute/path/to/raw/{{raw_category_1}}/{{evidence_1_file}}.md)
- [{{evidence_2}}](/absolute/path/to/raw/{{raw_category_2}}/{{evidence_2_file}}.md)
