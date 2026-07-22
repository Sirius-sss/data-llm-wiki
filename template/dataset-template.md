# Dataset Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/datasets/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 dataset wiki page 的结构。最终页面只保留数据集 ID、模型关系、默认过滤、底表、业务场景、链接，不写取证命令、编译前检查、Query Editor 坑位或过程说明。

## 页面成品边界

最终 dataset page 只保留这些正文栏目：

1. `数据集 ID`
2. `模型关系`
3. `默认过滤`
4. `底表`
5. `业务场景`
6. `链接`

Dataset page 沉淀 Aeolus / DataHub / report / dashboard 消费层知识，不替代表、指标、维度或链路的 canonical 结论。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/datasets/...` 一致。
- `type` 固定为 `dataset`。
- `description` 用中文一句话说明 dataset 的消费目标、模型来源、默认过滤和使用边界。
- `aeolus_dataset_id`、`aeolus_app_id`、`aeolus_region` 已核到就写；未核到时删除对应行或写 `unknown`。
- `tags` 保留少量稳定短词，不写字段全集、任务 id、日期或一次性需求名。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/datasets/`，确认是否已有同 dataset 页。
3. 用 Aeolus resolve / dataset-fields / dataset-model-info / report query / viz-query 核 dataset id、model、字段、默认过滤和看板使用。
4. 用 DataHub / 数据集白皮书补 owner、业务场景、资产解释。
5. 需要核 backing table schema、producer SQL、lineage 或同步任务时，再用 Coral / Hive / Dorado。
6. 写 table 链接前先扫描 `wiki/<business>/tables/`；目标表页不存在时，按 `table-template.md` 的 stub 规则先创建同目录 stub。

## 编译知识补充工具

- Aeolus：dataset / report / dashboard / query / viz-query 的主工具。
- DataHub / 数据集白皮书：owner、业务场景、模型解释、资产白皮书。
- Coral / Hive / Dorado：backing table、producer SQL、lineage、同步任务。

## PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: dataset
title: "{{dataset_title}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
description: "{{中文一句话说明这个 dataset 的消费目标、模型来源、默认过滤和使用边界}}"
owner: "{{owner_or_delete}}"
aeolus_region: "{{aeolus_region_or_delete}}"
aeolus_app_id: "{{aeolus_app_id_or_delete}}"
aeolus_dataset_id: "{{aeolus_dataset_id_or_delete}}"
aeolus_report_url: "{{aeolus_report_url_or_delete}}"
status: "{{verified / partial / draft / deprecated}}"
tags:
  - dataset
---

# Dataset: `{{dataset_title}}`

## 数据集 ID

- Dataset ID：`{{aeolus_dataset_id_or_unknown}}`
- App ID：`{{aeolus_app_id_or_unknown}}`
- Region：`{{aeolus_region_or_unknown}}`
- Owner：{{owner_or_team}}

## 模型关系

- 模型类型：{{single table / SQL node / hybrid model / joined sources / unknown}}
- Source nodes：{{source nodes / model nodes}}
- Join keys：{{join keys；未核到写未核到}}
- Computed fields：{{关键派生字段；未核到写未核到}}

## 默认过滤

- Required row filters：{{dataset model 中的 required filters}}
- Report filters：{{保存报表中的 filters}}
- Dashboard filters：{{看板层默认筛选}}
- 分区 / region / zone：{{p_date / date / region / zone}}

## 底表

- Backing tables：{{table links}}
- Backing datasets：{{dataset links}}
- Physical table fallback：{{如有，写物理表；无则写未使用}}
- Caveat：{{model info、fields、report query 是否存在不一致}}

## 业务场景

- 适合回答：{{什么消费问题}}
- 不适合回答：{{什么精细重算或底层口径问题}}
- 典型用户：{{PM / DS / DE / dashboard consumer}}
- 需要回退时：{{应回到哪张 table / metric / pipeline 页}}

## 链接

- Dataset URL：{{dataset_url_or_delete}}
- Report / dataQuery URL：{{report_url_or_delete}}
- Dashboard URL：{{dashboard_url_or_delete}}
- DataHub / 白皮书 URL：{{datahub_url_or_delete}}
