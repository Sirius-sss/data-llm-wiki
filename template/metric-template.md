---
business: "{{business}}"
type: metric
title: "{{metric_title}}"
created: "YYYY-MM-DD"
description: "{{一句话说明这个指标回答什么业务问题}}"
tags:
  - metric
---

> 使用说明：复制到 `wiki/{{business}}/metrics/` 后，替换所有 `{{...}}` 占位符。若当前只有 PRD、没有生产证据，必须明确写成“仅来自 PRD”，不要伪装成已落地事实。额外 tags 请在复制后手工追加合法值，不要把 `{{...}}` 形式占位符留在 `tags` 里。

# Metric: `{{metric_title}}`

## 这页回答什么问题

当你问“{{这个指标到底怎么算 / 适合在哪用 / 和相近指标差在哪}}”时，先看这页。

## 当前落地状态

- 状态：`{{已验证落地 / 部分验证 / 仅来自 PRD}}`
- 说明：{{为什么现在只能给到这个结论}}

## 业务定义

- 定义：{{这个指标统计的对象、动作、聚合方式}}
- 统计粒度：{{PV / UV / request / query / session / day / hour / bucket}}
- 业务目标：{{这个指标被拿来判断什么}}

## Canonical Source Tables

- [{{source_table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{source_table_1_file}}.md)：{{角色说明}}
- [{{source_table_2}}](/absolute/path/to/wiki/{{business}}/tables/{{source_table_2_file}}.md)：{{角色说明}}

## Producing Task / SQL 证据

- 生产任务：{{task_name_or_id}}
- 证据结论：{{哪些结论是被 SQL / task / dataset / PRD 直接证明的}}

Evidence:

- [{{evidence_1}}](/absolute/path/to/raw/{{raw_category_1}}/{{evidence_1_file}}.md)
- [{{evidence_2}}](/absolute/path/to/raw/{{raw_category_2}}/{{evidence_2_file}}.md)

## 精确过滤条件 / 边界

- 时间 / 分区：{{例如 p_date、hour、zone}}
- 对象过滤：{{例如 tag、country、placement、intent、experiment 等}}
- 必须排除：{{哪些记录必须排除}}
- 不能越界解释成：{{最常见的误读}}

## 可运行 SQL 示例

如果当前没有生产 SQL，明确标注原因；不要用猜出来的 SQL 伪装成现网 SQL。

```sql
-- {{说明：这是生产 SQL / 重算骨架 / PRD 对应的示意 SQL}}
SELECT
    {{dimension_or_bucket}},
    {{metric_expression}} AS {{metric_alias}}
FROM {{source_table}}
WHERE p_date = '${date}'
GROUP BY {{dimension_or_bucket}};
```

## Confidence

- 业务定义：`{{High / Medium / Low}}`
- 来源表判断：`{{High / Medium / Low}}`
- 过滤条件：`{{High / Medium / Low}}`
- SQL 落地状态：`{{High / Medium / Low}}`

## 相关页面

- [{{table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{table_1_file}}.md)
- [{{dataset_1}}](/absolute/path/to/wiki/{{business}}/datasets/{{dataset_1_file}}.md)
- [{{dashboard_1}}](/absolute/path/to/wiki/{{business}}/dashboards/{{dashboard_1_file}}.md)
- [{{pipeline_1}}](/absolute/path/to/wiki/{{business}}/pipelines/{{pipeline_1_file}}.md)
