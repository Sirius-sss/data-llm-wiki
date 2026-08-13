---
business: "search"
type: playbook
title: "Dorado Hive Partition Sensor"
created: "2026-08-07"
updated: "2026-08-11"
description: "识别 Dorado Hive Partition Sensor 等待任务，判断其等待表、分区表达式、存储区和真实 producer 追查路径。"
owner: "lizhuorui.7716"
status: "partial"
tags:
  - playbook
  - troubleshooting
  - dorado
  - hive
  - sensor
---

# Playbook: `Dorado Hive Partition Sensor`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| 暂无已核到核心教程文档 | 不适用 | 本 playbook 基于 Dorado task detail / sensor config 只读平台证据沉淀；支撑证据见页末。 | 待补证。 |

## 排障手册

Hive Partition Sensor 是 Dorado / DataLeap 调度链路里的分区等待任务，本身不生产数据。看到 `task_type = hive_partition-sensor` 或任务名形如 `HPSensor_<database>.<table>_#<seq>` 时，先把它理解为“等待某张 Hive 表某个分区 ready 的闸门”，不要当成这张表的 producer。

排查时优先读 task detail / sensor config，而不是找 SQL code。Sensor 没有业务 SQL 是正常现象，核心字段是 `databaseName`、`tableName`、`partitions` 和 `storageRegion`。如果要继续追真实产出链路，应回到被等待的 Hive 表，在 Coral / DataMap / Dorado lineage 中找 producer task、表血缘或跨区同步链路。

判断“地区”时要拆成三层：URL host、Dorado project、`engineRegion` 代表调度侧；sensor config 里的 `storageRegion` 代表 Hive 存储区；业务 region 只能来自分区字段或数据字段，例如 `region`、`country_code`、`app_region`。如果 `partitions` 只有 `date=${date}`，sensor 本身不能说明业务地区。

## 开发套路

### 识别 Sensor 任务

从 Dorado URL 解析 `task_id`、region 和 project 后，用只读命令查看任务详情和任务代码。代码为空时不要直接判定取证失败，应检查任务类型是否为 `hive_partition-sensor`。

```bash
bytedcli --json dorado task get <task_id> --region <region>
bytedcli --json dorado task code --task-id <task_id> --region <region>
```

如果任务名类似 `HPSensor_dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d_#5`，语义是等待 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 的分区 ready，而不是生产这张表。

### 判断等待对象和分区

以 sensor config 为准读取等待对象：`databaseName.tableName` 是被等待的表，`partitions` 是被等待的分区表达式，`storageRegion` 是被等待分区的 Hive 存储区。页面在 SG、任务 project 是 SG 或 engine 是 `alisg`，只能说明调度侧，不等于 Hive 存储区或业务地区。

推荐答疑话术：

```text
这是一个 Hive Partition Sensor，不是生产任务。它等待 <database>.<table> 的 <partition_expr> 分区；调度侧在 <task_idc / engineRegion>，但分区存储区以 storageRegion=<storageRegion> 为准。若要找真实产出链路，需要回到这张 Hive 表查 producer task / 血缘 / 同步链路。
```

### Sensor 失败或超时

Sensor 超时通常表示被等待分区没按时 ready。先核 `databaseName.tableName`、`partitions` 和 `storageRegion` 是否查对，再去 Hive / Coral / DataMap 查分区是否存在，最后追目标表真实 producer 或同步链路是否失败、延迟或跨区未完成。默认不直接修改 sensor，也不把 sensor 重跑当作根因修复。

## 审查清单

- [ ] 已确认任务类型是否为 `hive_partition-sensor`。
- [ ] 已读取 `databaseName`、`tableName`、`partitions`、`storageRegion`。
- [ ] 已区分调度侧 region、Hive 存储区和业务 region。
- [ ] 如果用户问 producer，已回到被等待 Hive 表追真实 producer / lineage / 同步链路。
- [ ] 如果 sensor 失败或超时，已先检查目标分区是否实际 ready。
- [ ] 如果修改 `wiki/`，已同步更新 `WIKI-LOG.md` 并运行 `scripts/ingest_check.py`。

## 常见问题

- Q：Sensor 名字里有表名，是不是它生产这张表？
  A：不是。名字里的表是被检查对象，Sensor 只等待分区 ready。
- Q：Dorado 页面在 SG，分区是不是 SG？
  A：不一定。页面 / project / engine 是调度侧信息，Hive 存储区看 `storageRegion`，业务地区看分区或数据字段。
- Q：`task code` 为空是不是任务坏了？
  A：对 Hive Partition Sensor 来说通常正常，它不是 SQL 生产任务。

## 历史复盘

2026-07-31 排查 Dorado task `307451139` 时，任务名为 `HPSensor_dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d_#5`，任务类型为 `hive_partition-sensor`。该任务等待 `dw_ies_search.dwm_flow_mt_merge_search_core_doc_sum_1d` 的 `date=${date}` 分区，`storageRegion=cn`；页面和调度侧在 SG / `alisg`，但不能据此判断业务地区。该案例说明：遇到 sensor 节点时应把它作为等待闸门，而不是生产链路终点。

来源 raw：[playbook-dorado-hive-partition-sensor-2026-07-31.md](/raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md)。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| Dorado Hive Partition Sensor 案例 | [playbook-dorado-hive-partition-sensor-2026-07-31.md](/raw/references/playbook-dorado-hive-partition-sensor-2026-07-31.md) | Dorado task detail / sensor config 只读平台证据 | Hive Partition Sensor 不是 producer、等待对象 / 分区 / storageRegion 判断和 Dorado task `307451139` 案例。 | 平台只读证据；无单一 Lark 教程链接。 |
