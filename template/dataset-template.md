---
business: "{{business}}"
type: dataset
title: "{{dataset_title}}"
created: "YYYY-MM-DD"
description: "{{一句话说明这个 dataset 的消费目标和使用边界}}"
owner: "{{owner}}"
aeolus_region: "{{aeolus_region_or_delete}}"
aeolus_app_id: "{{aeolus_app_id_or_delete}}"
aeolus_dataset_id: "{{aeolus_dataset_id_or_delete}}"
aeolus_report_url: "{{aeolus_report_url_or_delete}}"
tags:
  - dataset
---

> 使用说明：复制到 `wiki/{{business}}/datasets/` 后，替换所有 `{{...}}` 占位符。owner、关键字段或指标、backing tables/datasets、默认过滤条件 / caveats 至少要写全。Aeolus 数据集页面默认先按下方“信息获取规则（Aeolus）”补证据，再写结论。额外 tags 请在复制后手工追加合法值，不要把 `{{...}}` 形式占位符留在 `tags` 里。

# Dataset: `{{dataset_title}}` (`{{aeolus_dataset_id_or_delete}}`)

## 这页回答什么问题

当你问“{{这个 dataset 给谁用 / 基于哪张表 / 能不能直接拿来分析}}”时，先看这页。

## 信息获取规则（Aeolus）

先用 `bytedcli aeolus` 补平台元数据，再写这页。不要凭页面印象或二手转述直接下结论。

### 1. 先确定数据集入口

- 如果手里只有 dataset 名称 / owner / app 线索，先查：

```bash
bytedcli aeolus list-authorized -r {{aeolus_region_or_delete}} -t data_set --keyword "{{dataset_title_or_keyword}}"
```

- 如果手里是 dataset id：直接进入第 2 步。
- 如果手里是 Aeolus report / dataQuery URL：

```bash
bytedcli aeolus resolve-report --url "{{aeolus_report_url_or_delete}}"
bytedcli aeolus report resolve --url "{{aeolus_report_url_or_delete}}"
```

填写要求：

- `resolve-report` 用来确认 `dataset id` / `app id`。
- `report resolve` 用来确认报表保存时实际使用的 `dim / metric / reqJson`，不要把页面展示层误当成数据集事实。

### 2. 固定拉两份核心元数据

```bash
bytedcli aeolus dataset-fields -r {{aeolus_region_or_delete}} {{aeolus_dataset_id_or_delete}}
bytedcli aeolus dataset-model-info -r {{aeolus_region_or_delete}} --app-id {{aeolus_app_id_or_delete}} --dataset-id {{aeolus_dataset_id_or_delete}}
```

填写要求：

- `dataset-fields` 用来写“关键字段 / 关键指标 / 分区字段 / 默认过滤条件”。
- `dataset-model-info` 用来写“backing tables or datasets / source logic / lineage / caveats”。
- 如果 `dataset-fields` 和 `dataset-model-info` 对不上，优先保守表述，不要脑补统一。

### 3. 需要复现已保存报表时

```bash
bytedcli aeolus report query --url "{{aeolus_report_url_or_delete}}"
bytedcli aeolus report query --format sql --url "{{aeolus_report_url_or_delete}}"
```

填写要求：

- `report query --format data` 用来确认当前保存报表实际跑出来的列和行。
- `report query --format sql` 用来确认保存报表落到的底层 SQL，不要只看前端字段名。

### 4. 需要复现前端可视化查询时

```bash
bytedcli aeolus viz-query -r {{aeolus_region_or_delete}} --app-id {{aeolus_app_id_or_delete}} --dataset-id {{aeolus_dataset_id_or_delete}} --dim-met '{{dim_or_metric_json}}'
```

填写要求：

- 当用户问题本质上是“前端报表怎么查出来的”，优先走 `viz-query`，而不是跳到手写 SQL。
- `hrbi_mycis` 这类 Query Editor 不通的 region，优先用 `viz-query`。

### 5. SQL 直查失败时的 fallback

如果出现以下信号，不要停在“这个 dataset 不能用”：

- `unknownTable`
- `unknownIdentifier`
- `SELECT * LIMIT 1` 只返回 `dummy`

先用：

```bash
bytedcli aeolus query -r {{aeolus_region_or_delete}} {{aeolus_dataset_id_or_delete}} "SELECT event_time, query FROM system.query_log WHERE query LIKE '%aeolus_data_table_%' ORDER BY event_time DESC LIMIT 20"
```

再改查定位到的物理表，并在页面里明确写“当前 canonical 证据来自 Aeolus physical table fallback”。

## Owner / Team

- Owner: `{{owner}}`
- Aeolus region: `{{aeolus_region_or_delete}}`
- Aeolus app id: `{{aeolus_app_id_or_delete}}`
- Aeolus dataset id: `{{aeolus_dataset_id_or_delete}}`
- 关联 report / dataQuery URL：{{aeolus_report_url_or_delete}}

## Backing Table / Dataset

- [{{backing_table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{backing_table_1_file}}.md)
- [{{backing_dataset_1}}](/absolute/path/to/wiki/{{business}}/datasets/{{backing_dataset_1_file}}.md)

## 关键字段

- `{{field_1}}`：{{作用}}
- `{{field_2}}`：{{作用}}
- `{{field_3}}`：{{作用}}

## 关键指标

- `{{metric_1}}`：{{定义}}
- `{{metric_2}}`：{{定义}}

## 已知默认过滤条件 / Caveats

- 默认过滤：{{例如 p_date、zone、region、tag、intent、experiment}}
- 使用 caveat：{{哪些条件不说清就会误用}}
- 当前还看不到 / 不能确认：{{哪些字段或口径不能假定已经存在}}

## 使用边界

- 适合回答：{{什么消费问题}}
- 不适合回答：{{什么精细重算问题}}
- 需要回退时：{{应回到哪张 backing table / pipeline / metric 页}}

## 相关页面

- [{{table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{table_1_file}}.md)
- [{{metric_3}}](/absolute/path/to/wiki/{{business}}/metrics/{{metric_3_file}}.md)
- [{{pipeline_1}}](/absolute/path/to/wiki/{{business}}/pipelines/{{pipeline_1_file}}.md)

## Evidence

- [{{evidence_1}}](/absolute/path/to/raw/{{raw_category_1}}/{{evidence_1_file}}.md)
- [{{evidence_2}}](/absolute/path/to/raw/{{raw_category_2}}/{{evidence_2_file}}.md)

## 取证命令记录

```bash
bytedcli aeolus dataset-fields -r {{aeolus_region_or_delete}} {{aeolus_dataset_id_or_delete}}
bytedcli aeolus dataset-model-info -r {{aeolus_region_or_delete}} --app-id {{aeolus_app_id_or_delete}} --dataset-id {{aeolus_dataset_id_or_delete}}
```

如果本页还依赖 report / dataQuery 证据，再补：

```bash
bytedcli aeolus report resolve --url "{{aeolus_report_url_or_delete}}"
bytedcli aeolus report query --format sql --url "{{aeolus_report_url_or_delete}}"
```
