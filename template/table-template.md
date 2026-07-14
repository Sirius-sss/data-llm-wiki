---
business: "{{business}}"
type: table
title: "{{table_name}}"
created: "YYYY-MM-DD"
description: "{{一句话说明这张表的角色、层级和使用边界}}"
owner: "{{owner}}"
dorado_task_id: "{{task_id_or_delete}}"
dorado_project_id: "{{project_id_or_delete}}"
dorado_task_url: "{{task_url_or_delete}}"
tags:
  - table
---

> 使用说明：复制到 `wiki/{{business}}/tables/` 后，替换所有 `{{...}}` 占位符。没有经过证据验证的列、粒度或上下游，不要写成 canonical。定位开发任务时，默认先按下方“开发任务定位规则”走 Oceanus Global 流程；只有能明确证明这是 legacy Dorado 本地任务时，才退回旧路径。额外 tags 请在复制后手工追加合法值，不要把 `{{...}}` 形式占位符留在 `tags` 里。

# Table: `{{table_name}}`

## 这张表回答什么问题

当你要确认“{{这张表能解决什么问题 / 能不能安全使用 / 适合什么粒度分析}}”时，先看这页。

## 开发任务定位规则

### 默认环境

- 优先用 `BYTEDCLI_CLOUD_SITE=i18n-tt + bytedcli oceanus ...`。
- 只要开发链接是 `dataleap-oceanus.tiktok-row.net/dorado/development/node/...`，或者任务 id 是类似 `zkWTwT3r` 这种 node uid，就先按 **Oceanus Global** 处理。
- Oceanus Global 背后走的是 `dorado-global-api`；不要把它当成单机房本地 Dorado task 去查。

### 标准查找顺序

固定顺序：`tree-node search -> node get -> node local-task-id get`

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id {{project_id_or_delete}} --keyword "{{table_name_or_task_keyword}}"
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id {{task_id_or_delete}}
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid {{task_id_or_delete}}
```

填写要求：

- `tree-node search`：先定位 global node uid，不要先猜本地 task id。
- `node get`：确认开发页对应的 draft 元数据、project、regions、owner、当前代码入口。
- `node local-task-id get`：把 global node uid 映射到各 region 的 local task id，再写进页面。
- 只有在以上 3 步都无法成立时，才补充 legacy Dorado task 入口。

### 写入页面时要保留的信息

- `dorado_task_id`：如果是 Oceanus Global，这里填 **global node uid**；如果是 legacy Dorado，才填数字 task id。
- `dorado_project_id`：Oceanus Global 填 `global_xxx` 里的 project 数字部分；legacy Dorado 填原 project id。
- `dorado_task_url`：保留可直接打开的开发页链接。
- 页面正文里要写清是否已经拿到 `regional local task ids`；没有拿到就明确写“未核到”。

## 行粒度

- 粒度：{{一行代表什么}}
- 时间粒度：{{day / hour / real-time / snapshot}}
- 为什么这件事重要：{{错误理解粒度会造成什么 silent wrong}}

## 关键列 / Join Keys

- 分区：{{p_date / hour / zone / region}}
- 主键族：{{key_1}}, {{key_2}}, {{key_3}}
- 常用 join keys：{{join_key_1}}, {{join_key_2}}
- 高风险字段：{{最容易被误用的列}}

## Data Layer

`{{ODS / DWD / DWM / DWA / ADS / DIM / 其他}}`

## Entry Condition

- 至少带：{{必须带的过滤条件}}
- 不要忽略：{{容易被漏掉的分区 / 区域 / 模式字段}}
- 使用前先确认：{{模式切分 / 去重方式 / 时间口径 / region 口径}}

## 开发入口

- 优先入口：{{Oceanus Global / legacy Dorado}}
- 生产任务 / 开发任务：{{task_name_or_id}}
- Global node uid / Dorado task id：{{task_id_or_delete}}
- 项目 / project id：{{project_id_or_delete}}
- Regional local task ids：{{region_1}}={{local_task_id_1}}, {{region_2}}={{local_task_id_2}}
- 链接：{{task_url_or_delete}}
- 备注：{{如果仓库不保留 task-level SQL，这里要明确说明回哪里核对；如果是 Oceanus Global，注明是否已完成 local-task-id 映射}}

## 上下游 Lineage

- 直接上游：{{upstream_1}}, {{upstream_2}}
- 直接下游：{{downstream_1}}, {{downstream_2}}
- 当前角色：{{在链路里承担什么转换或承接作用}}

证据：

- [{{evidence_1}}](/absolute/path/to/raw/{{raw_category_1}}/{{evidence_1_file}}.md)
- [{{evidence_2}}](/absolute/path/to/raw/{{raw_category_2}}/{{evidence_2_file}}.md)

## 最容易 silent wrong 的地方

- {{误用点 1}}
- {{误用点 2}}
- {{误用点 3}}

## 和相近表的区别

- 相比 [{{similar_table_1}}](/absolute/path/to/wiki/{{business}}/tables/{{similar_table_1_file}}.md)：{{差异}}
- 相比 [{{similar_table_2}}](/absolute/path/to/wiki/{{business}}/tables/{{similar_table_2_file}}.md)：{{差异}}

## 相关页面

- [{{metric_1}}](/absolute/path/to/wiki/{{business}}/metrics/{{metric_1_file}}.md)
- [{{dataset_1}}](/absolute/path/to/wiki/{{business}}/datasets/{{dataset_1_file}}.md)
- [{{pipeline_1}}](/absolute/path/to/wiki/{{business}}/pipelines/{{pipeline_1_file}}.md)
