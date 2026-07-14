---
business: "{{business}}"
type: topic
title: "{{topic_title}}"
created: "YYYY-MM-DD"
description: "{{一句话说明这个 topic 覆盖的业务主题和入口价值}}"
tags:
  - topic
---

> 使用说明：复制到 `wiki/{{business}}/topics/` 后，替换所有 `{{...}}` 占位符；没有证据不要硬写 canonical 结论。额外 tags 请在复制后手工追加合法值，不要把 `{{...}}` 形式占位符留在 `tags` 里。

# Topic: {{topic_title}}

## 这页回答什么问题

当你问“{{这个 topic 主要回答的问题}}”时，先看这页。

## 覆盖范围

- 覆盖：{{覆盖哪些主题 / 表 / 数据集 / 看板 / 分析问题}}
- 不覆盖：{{哪些问题应该跳到别的 topic 或其他类型页面}}

## Canonical Tables

- [{{table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{table_1_file}}.md)：{{为什么它是 canonical / 适合回答什么问题}}
- [{{table_2}}](/absolute/path/to/wiki/{{business}}/tables/{{table_2_file}}.md)：{{为什么它是 canonical / 适合回答什么问题}}

## 相关 Metrics

- [{{metric_1}}](/absolute/path/to/wiki/{{business}}/metrics/{{metric_1_file}}.md)：{{适用场景}}
- [{{metric_2}}](/absolute/path/to/wiki/{{business}}/metrics/{{metric_2_file}}.md)：{{适用场景}}

## 相关 Tables

- [{{table_3}}](/absolute/path/to/wiki/{{business}}/tables/{{table_3_file}}.md)：{{和 canonical table 的关系}}
- [{{table_4}}](/absolute/path/to/wiki/{{business}}/tables/{{table_4_file}}.md)：{{和 canonical table 的关系}}

## 相关 Concepts

- [{{concept_1}}](/absolute/path/to/wiki/{{business}}/concepts/{{concept_1_file}}.md)：{{为什么理解这个 topic 需要先理解它}}
- [{{concept_2}}](/absolute/path/to/wiki/{{business}}/concepts/{{concept_2_file}}.md)：{{为什么理解这个 topic 需要先理解它}}

## 相关 Pipelines

- [{{pipeline_1}}](/absolute/path/to/wiki/{{business}}/pipelines/{{pipeline_1_file}}.md)：{{这条链路解释了什么}}

## 相关 Dashboards

- [{{dashboard_1}}](/absolute/path/to/wiki/{{business}}/dashboards/{{dashboard_1_file}}.md)：{{这个 dashboard 解决什么消费问题}}

## 相关 Skills

- [{{skill_1}}](/absolute/path/to/wiki/{{business}}/skills/{{skill_1_file}}.md)：{{这套流程适用于什么场景}}

## 使用边界 / 进入下一跳

- 如果问题是“{{偏指标定义的问题}}”：先去 `metrics/`
- 如果问题是“{{偏表结构和粒度的问题}}”：先去 `tables/`
- 如果问题是“{{偏血缘和主干路径的问题}}”：先去 `pipelines/`
- 如果问题是“{{偏消费层配置和口径的问题}}”：先去 `dashboards/` 或 `datasets/`

## Evidence

- [{{source_1}}](/absolute/path/to/raw/{{raw_category_1}}/{{source_1_file}}.md)
- [{{source_2}}](/absolute/path/to/raw/{{raw_category_2}}/{{source_2_file}}.md)
