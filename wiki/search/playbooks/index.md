---
business: "search"
type: playbook-index
title: "playbook-index"
created: "2026-08-26"
updated: "2026-08-26"
description: "索引并注册 search 业务下所有可复用 playbook，帮助需求分析、Tech Design、开发和排障阶段快速选择对应手册。"
owner: "Search Ads DE"
status: "partial"
tags:
  - playbook
  - index
---

# Playbook Index

本页注册 `wiki/search/playbooks/` 下的可复用 playbook。新增、重命名或废弃 playbook 时，必须同步更新本索引，保持注册名、文件路径和适用场景一致。

## Registered Playbooks

| Playbook | Trigger / Use When | File | 描述 |
|---|---|---|---|
| `datapi` | 需要核 DataPi / DataService 字段开发、adlog 依赖、分流链路、工单或 `dimension_data` / `dimension_data_string` 相关答疑。 | [datapi.md](/wiki/search/playbooks/datapi.md) | 沉淀 DataPi / DataService 字段开发、adlog 依赖、分流链路、工单和 dimension_data 相关答疑路径。 |
| `decc` | Search 表涉及跨 VGeo / 跨合规区同步、DES-HDFS、DECC data、Transfer Job、字段变更审查或同步工单。 | [decc.md](/wiki/search/playbooks/decc.md) | 沉淀 Search 表跨 VGeo / 跨合规区同步时 DECC / DES-HDFS 工单、Transfer Job、表结构链接和字段变更审查规则。 |
| `etl` | 链路上游出现 `ad_core_etl`、`ad_stats_etl`、`ad_organic_etl` 或类似 ETL 节点，需要核字段注册、ETL 绑定和 SQL 取数形式。 | [etl.md](/wiki/search/playbooks/etl.md) | 当链路上游出现 ad_core_etl、ad_stats_etl、ad_organic_etl 或 xxx_etl 时，核验 DataPi 字段注册、ETL 绑定和 SQL 取数字段形式。 |
| `fabric` | Aeolus / DataHub 数据集建设涉及 Fabric 模型、分析主题、指标、模型关联、聚合物化、冷热查询或字段 / 指标新增。 | [fabric.md](/wiki/search/playbooks/fabric.md) | 沉淀 Aeolus Data Fabric / Fabric 模型、分析主题、指标和性能优化的教程、开发与审查规则。 |
| `sensor` | Dorado 任务是 Hive Partition Sensor，或需要判断等待表、分区表达式、存储区、真实 producer 和 sensor 失败 / 超时原因。 | [sensor.md](/wiki/search/playbooks/sensor.md) | 识别 Dorado Hive Partition Sensor 等待任务，判断其等待表、分区表达式、存储区和真实 producer 追查路径。 |
| `shuttle` | Aeolus / DataHub 数据集或看板涉及 Shuttle template、task、跨机房合规取数、TTP、DECC schema、例行数据集或 region 分状态排查。 | [shuttle.md](/wiki/search/playbooks/shuttle.md) | 记录 Shuttle 模板任务、TTP 合规取数、DECC schema、例行数据集和跨机房排查路径。 |
| `terminal` | 目标表可能属于 Terminal / AIME 管理，需要判断字段新增、维度 / 指标开发、DECC 工单注册或 Terminal 表审查路径。 | [terminal.md](/wiki/search/playbooks/terminal.md) | 记录 Terminal 平台表清单、字段新增入口信息和开发审查规则。 |
| `traffic-dataset-fabric-model` | 四个 Search 流量数据集新增纯广告指标、判断指标走广告 Fabric view 还是原流量链路、解释新旧指标 diff 或广告维度边界。 | [traffic-dataset-fabric-model.md](/wiki/search/playbooks/traffic-dataset-fabric-model.md) | 沉淀四个 Search 流量数据集的 Fabric 广告节点建模、纯广告/流量指标分类、开发打平和验数规则。 |
| `traffic-transfer-truncation` | Search PV / PVR / ASN / Adload 跨数据集不一致，或 show / click / convert 拼接率、跨机房同步、DTS / Abase / Global Join 导致截断风险。 | [traffic-transfer-truncation.md](/wiki/search/playbooks/traffic-transfer-truncation.md) | 沉淀 Search 流量侧因机房同步、跨机房 Join、DTS / Abase 传输和数据集生产阈值导致的截断排障、开发和审查规则。 |

## Maintenance Rules

- 新增 playbook：先按 [playbook-template.md](/template/playbook-template.md) 创建页面，再在本页新增一行注册记录。
- 重命名 playbook：同步更新注册名、链接、触发描述，以及所有指向旧文件名的 wiki 引用。
- 废弃 playbook：优先保留历史页面并把状态改为 `deprecated`；本页说明替代入口，不直接删除历史知识。
- 更新 playbook 内容：如果触发场景、owner、状态或核心描述变化，同步更新本页对应行。

