---
business: "{{business}}"
type: dashboard
title: "{{dashboard_title}}"
created: "YYYY-MM-DD"
description: "{{一句话说明这个 dashboard 解决什么消费问题}}"
owner: "{{owner}}"
tags:
  - dashboard
---

> 使用说明：复制到 `wiki/{{business}}/dashboards/` 后，替换所有 `{{...}}` 占位符。不能确认 owner、backing dataset/table、默认过滤条件时，不要写成 canonical dashboard 说明页。额外 tags 请在复制后手工追加合法值，不要把 `{{...}}` 形式占位符留在 `tags` 里。

# Dashboard: `{{dashboard_title}}` (`{{dashboard_id_or_delete}}`)

## 这页回答什么问题

当你问“{{这个 dashboard 是谁维护的 / 在看什么 / 应该怎么正确解读}}”时，先看这页。

## 关键指标

- `{{metric_1}}`：{{一句话定义}}
- `{{metric_2}}`：{{一句话定义}}

## 关键字段 / 维度

- `{{dimension_1}}`：{{作用}}
- `{{dimension_2}}`：{{作用}}

## Backing Datasets / Tables

- [{{dataset_1}}](/absolute/path/to/wiki/{{business}}/datasets/{{dataset_1_file}}.md)
- [{{table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{table_1_file}}.md)

## 默认过滤条件 / Caveats

- 默认过滤：{{例如 p_date、zone、region、tag、intent、experiment}}
- 使用 caveat：{{哪些限制必须先说清}}
- 不要直接解读成：{{最常见误读}}

## 使用边界

- 适合回答：{{什么问题}}
- 不适合回答：{{什么问题}}
- 需要下钻时：{{先跳到 dataset / table / metric / pipeline 哪一页}}

## 相关页面

- [{{metric_3}}](/absolute/path/to/wiki/{{business}}/metrics/{{metric_3_file}}.md)
- [{{dataset_2}}](/absolute/path/to/wiki/{{business}}/datasets/{{dataset_2_file}}.md)
- [{{pipeline_1}}](/absolute/path/to/wiki/{{business}}/pipelines/{{pipeline_1_file}}.md)

## Evidence

- [{{evidence_1}}](/absolute/path/to/raw/{{raw_category_1}}/{{evidence_1_file}}.md)
- [{{evidence_2}}](/absolute/path/to/raw/{{raw_category_2}}/{{evidence_2_file}}.md)
