---
business: "{{business}}"
type: pipeline
title: "{{pipeline_title}}"
created: "YYYY-MM-DD"
description: "{{一句话说明这条链路覆盖的主干路径和最终产物}}"
tags:
  - pipeline
  - lineage
---

> 使用说明：复制到 `wiki/{{business}}/pipelines/` 后，替换所有 `{{...}}` 占位符。如果还拿不准主干路径，不要画假血缘；把未验证环节明确标成“待确认”。额外 tags 请在复制后手工追加合法值，不要把 `{{...}}` 形式占位符留在 `tags` 里。

# Pipeline: `{{pipeline_title}}`

## 这页回答什么问题

当你问“{{这条链路从哪来、经过什么转换、最后产出什么}}”时，先看这页。

## 主干路径

```mermaid
flowchart LR
    A["{{upstream_1}}"] --> B["{{transform_1}}"]
    B --> C["{{transform_2}}"]
    C --> D["{{output_entity_or_metric}}"]
    E["{{optional_unverified_branch}}"] -.-> C
```

## 关键转换步骤

1. {{第一步做了什么转换}}
2. {{第二步做了什么转换}}
3. {{第三步产出了什么}}

## 产出实体 / 指标

- 实体：{{table / dataset / dashboard / model / topic}}
- 指标：{{metric_1}}, {{metric_2}}
- 当前已验证产出：{{哪些字段 / 指标 / 口径已确认}}
- 当前未验证产出：{{哪些字段 / 指标 / 口径还不能下结论}}

## 分支 / Caveats

- 已验证主干：{{哪些环节可信}}
- 待确认分支：{{哪些环节仍需回到 SQL / task / raw 核对}}
- 最容易误解的地方：{{例如把聚合层误认成明细层、把 PRD 误认成现网}}

## 当前使用结论

- 如果目标是 {{消费层解释}}：这条链路 {{是否足够}}
- 如果目标是 {{细粒度重算}}：需要回到 {{更细上游}}
- 当前最安全的结论：{{一句话总结}}

## 相关页面

- [{{table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{table_1_file}}.md)
- [{{dataset_1}}](/absolute/path/to/wiki/{{business}}/datasets/{{dataset_1_file}}.md)
- [{{metric_1}}](/absolute/path/to/wiki/{{business}}/metrics/{{metric_1_file}}.md)
- [{{dashboard_1}}](/absolute/path/to/wiki/{{business}}/dashboards/{{dashboard_1_file}}.md)

## Evidence

- [{{evidence_1}}](/absolute/path/to/raw/{{raw_category_1}}/{{evidence_1_file}}.md)
- [{{evidence_2}}](/absolute/path/to/raw/{{raw_category_2}}/{{evidence_2_file}}.md)
