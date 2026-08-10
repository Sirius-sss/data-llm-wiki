---
business: search
type: dimension
title: "is_local_intent"
created: "2026-08-07"
updated: "2026-08-07"
description: "标识当次搜索请求是否为生服强意图的 DataPi adlog / ad_core_etl 维度，当前仅记录已核实的 DataPi 注册、分流和 ETL 绑定信息。"
owner: "lizhuorui.7716"
status: "verified"
tags:
  - dimension
  - "shared_core"
  - datapi
  - adlog
  - ad-core-etl
---

# Dimension: `is_local_intent`

## 维度定义

- 定义：标识当次搜索请求是否为生服意图。当搜索结果中 `local_service_intent` 为 `strong` 时为 true，否则为 false。
- 业务对象：adlog request / event 字段。
- 默认口径：DataPi adlog 字段 `is_local_intent`；DataPi 维度真实表达式为 passthrough，即 `origin=is_local_intent`、`flat=is_local_intent`。
- 维护类型：`shared_core`。
- core / other 判定：`core`。这是 intent 类主要业务下钻维度，后续会影响 Search Ads 相关需求的生服意图切分。

## 拆分规则

- 拆分方式：按 boolean 值分组或过滤。
- 生成逻辑：DataPi adlog 字段直出；DataPi 维度 subQuery 为 `CREATE VIEW target AS SELECT is_local_intent FROM adlog;`。
- 新增值处理：当前 DataPi 类型为 boolean；如后续下游表需要 `BIGINT` / `STRING` 展示，需要在开发文档中单独声明类型转换，不改变本页 canonical 口径。

## 枚举含义

- `true`：当次搜索请求为生服意图；字段说明中对应 `local_service_intent = "strong"`。
- `false`：当次搜索请求不是生服意图。
- 默认值 / 兜底值：DataPi 当前未在字段详情中给出额外默认值；下游如出现 NULL，应按具体落表链路和时间覆盖范围解释。
- 枚举 caveat：本页只记录 DataPi 当前 boolean 口径；不预设后续 Hive 表或 Aeolus dataset 中会以 `1/0`、`true/false` 还是字符串展示。

## 取值口径

- 来源字段 / 表达式：DataPi adlog `is_local_intent`；DataPi 维度表达式 `is_local_intent`。
- 来源表：当前未核到具体已接入的 Search 下游 Hive 表；已核到 DataPi 关联数据源为 `ad_core_etl`，datasource id `2319`。
- 过滤条件：DataPi 字段属性为 `traffic=[ad]`、`flowType=TT` / `flowTypeCode=INTERIOR`、`fieldSource=服务端上报`。
- 时间 / 分区要求：当前 DataPi detail 未返回历史可用起始分区；后续落入具体表或 dataset 时需要在对应 table / pipeline 页补充时间覆盖。
- 生成任务：DataPi / adlog 元数据已核到 ByteIO 分流 lineage 和 ETL lineage；未在本页绑定具体下游 Hive producer task。

## 适用范围

- 适用业务问题：用于 Search Ads 相关需求中判断或切分“是否生服意图”。
- 适用统计粒度：以 adlog request / event 字段为基础；落到下游表或 dataset 后，以该资产的行粒度为准。
- 适用过滤条件：只在已接入 `is_local_intent` 的 ETL / 表 / dataset 中使用；当前页面不代表所有 Search 数据集都已暴露该维度。
- 不适用范围：不能把 DataPi 已注册事实直接等同为任意下游 Hive 表、Aeolus dataset 或 DataHub 看板已上线。
- 常见误解：`is_local_intent` 已绑定 `ad_core_etl`，不等于已绑定 `ad_stats_etl`；DataPi 维度已上线，也不等于后续需求目标表已经完成字段透传。

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `is_local_intent` | DataPi adlog field `38188` | boolean adlog 字段 | 已登记；包含 PB、Hive 字段和扩展字段属性；有 ByteIO / 分流 lineage。 |
| `is_local_intent` / `是否生服意图` | DataPi `投后广告数据` dimension `12505` | `is_local_intent` | 已上线；绑定 `ad_core_etl`；owner 为 `lizhuorui.7716`。 |
| `is_local_inten` | 用户截图 / 截断展示 | 未作为 canonical 字段名核实 | 视为截图截断或 typo；本页 canonical 字段名为 `is_local_intent`。 |

## 相关页面

- 相关 datasets：当前不写入具体下游 dataset；待后续需求真实开发并核到 dataset 暴露后再补。
- 相关 tables：当前不写入具体下游 Hive 表；待后续字段真实落入表 schema / SQL 后再补。
- 相关指标：暂无本次新增反链。
- 相关 pipeline / 血缘：暂无本次新增反链；本页仅沉淀 DataPi 字段注册和 ETL 绑定事实。

## 证据

- raw 证据：[playbook-etl.md](/raw/references/playbook-etl.md)
- DataPi adlog：`id=38188`，`name=is_local_intent`，状态 `已登记`，类型 `boolean`，owners `liujiaxuan.1115` / `xuduo.kyota` / `jingtang`。
- DataPi dimension：项目 `投后广告数据`，`id=12505`，标准名 `是否生服意图`，状态 `已上线`，owner `lizhuorui.7716`，关联数据源 `ad_core_etl`。
- DataPi tickets：adlog 工单 `45051509` / `45205167` 已完成；dimension 工单 `46767112` 已完成。
- ByteIO / 分流：已核到 `ad.stats_dispatch_ttp1_pb`、`ad.stats_dispatch_pb_gcp`、`ad.stats_dispatch_ttp2_pb`、`ad.stats_dispatch_sg_pb` 等规则；详见 raw 证据。
