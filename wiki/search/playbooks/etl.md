---
business: "search"
type: playbook
title: "ETL 字段注册与取数"
created: "2026-08-07"
updated: "2026-08-11"
description: "当链路上游出现 ad_core_etl、ad_stats_etl、ad_organic_etl 或 xxx_etl 时，核验 DataPi 字段注册、ETL 绑定和 SQL 取数字段形式。"
owner: "lizhuorui.7716"
status: "partial"
tags:
  - playbook
  - development
  - etl
  - datapi
---

# Playbook: `ETL 字段注册与取数`

## 信息/教程文档

| 文档 / 入口 | 链接 | 适用场景 | 状态 / 备注 |
|---|---|---|---|
| Data Service 新增&修改维度/指标全流程 | [Lark wiki](https://bytedance.larkoffice.com/wiki/B6XvwsYjHie5qtkHXQ3cYDb7nnh) | 需要判断 ETL 字段如何进入 Core Data / DataService / 下游服务时优先看。 | 已读取。 |
| DataPi 需求管理（ETL 加字段）使用手册 | [Lark wiki](https://bytedance.larkoffice.com/wiki/D8eewnAHziYJ6ik5sjRciB3fnqc) | 需要核 DataPi 需求、字段拆解、依赖检测、测试和转正链路时优先看。 | 已读取。 |

## 排障手册

当目标表或数据集上游出现 `ad_core_etl`、`ad_stats_etl`、`ad_organic_etl` 或类似 `xxx_etl` 节点时，新增字段不能只按 Hive SQL 透传设计。需要先在 DataPi 核验字段是否已经作为 adlog 字段登记，是否注册为维度 / 指标，是否绑定到目标 ETL 数据源，是否存在 ByteIO / 分流 lineage，以及下游应该取物理列、`dimension_data[...]`、`metric_data_*[...]` 还是 `external_json`。

核心判断：预登记工单不等于字段已经上线；adlog 字段存在也不等于已经绑定到目标 ETL。必须用 DataPi adlog detail、dimension / metric detail、`relatedDatasources`、`etlLineage` 和 expression 共同确认。

## 开发套路

### 先查 adlog 字段登记

用字段名搜索 DataPi adlog，确认字段 ID、状态、类型、来源、owner、traffic、flowType、是否进入 PB / Hive / ext，以及新增 / 修改工单是否完成。没有登记或没有 lineage 时，不要写成已进入 ETL。

```bash
python3 skills/atomic/datapi-metadata-query/scripts/query.py search --type adlog --keyword <field_name> --limit 20 --format json
python3 skills/atomic/datapi-metadata-query/scripts/query.py get --type adlog --id <adlog_field_id> --format json
```

### 再查维度 / 指标和 ETL 绑定

如果字段要在数据集里作为筛选器、分组维度或指标，继续查 DataPi dimension / metric。重点看项目、pipeline、状态、表达式、`relatedDatasources` 和 `etlLineage`。只有绑定到 `ad_core_etl` 的证据，不能顺手写成也绑定了 `ad_stats_etl`。

```bash
python3 skills/atomic/datapi-metadata-query/scripts/query.py search --type dimension --project '<project>' --keyword <field_name> --limit 20 --format json
python3 skills/atomic/datapi-metadata-query/scripts/query.py get --type dimension --project '<project>' --id <dimension_id> --format json
python3 skills/atomic/datapi-metadata-query/scripts/query.py expression --type dimension --project '<project>' --id <dimension_id> --format json
```

### 判断 SQL 取数形式

如果 expression 是 passthrough，且字段已经作为 PB / Hive 物理列存在，优先取物理列，例如 `is_local_intent`。如果字段默认进入维度 map，按 `dimension_data['<dimension_name>']` 取；指标按 `metric_data['<metric_name>']`、`metric_data_int[...]` 或 `metric_data_double[...]` 取。DataPi 文档提示当前新增到离线 `ad_stats_hourly` 的字段可能只支持进入 `external_json`，这种情况需要在设计里写清楚。

```sql
dimension_data['<dimension_name>']
CAST(dimension_data['<dimension_name>'] AS BIGINT)
metric_data['<metric_name>']
metric_data_int['<metric_name>']
metric_data_double['<metric_name>']
is_local_intent
```

### 评估下游粒度变化

新增维度进入事实表或数据集后，通常会改变 group by 粒度。上线前要做回卷校验：按新增维度切分后的指标汇总，应能回到原未切分口径；不能只看单个维度值样例。

## 审查清单

- [ ] DataPi adlog 字段 ID、状态、owner、字段类型、字段来源、traffic、flowType 已核。
- [ ] ByteIO / 分流 lineage 已核，包含 region、ruleId、jobs 或明确写出未获取到。
- [ ] DataPi 维度 / 指标 ID、项目、pipeline、状态、owner 已核。
- [ ] `relatedDatasources` 和 `etlLineage` 已核，能说明字段绑定到哪个 ETL。
- [ ] expression 已核，明确取数是物理列、`dimension_data[...]`、`metric_data_*[...]` 还是 `external_json`。
- [ ] 如果字段要下游跨机房同步，另补充说明 DECC / DES-HDFS / sourceRegionInfos / 工单链接。
- [ ] 新增维度导致 group by 粒度变化时，已做回卷校验。

## 常见问题

- Q：adlog 已登记，能不能直接在下游表取？
  A：不能直接这么推断。还要确认字段是否分流、是否进入对应 ETL、是否在目标离线表中落成物理列或 map 字段。
- Q：`ad_core_etl` 已绑定，是否等于 `ad_stats_etl` 也能用？
  A：不是。每个 ETL 绑定要单独核证。
- Q：维度默认一定是物理列吗？
  A：不是。DataPi 维度常见会进入 `dimension_data`，特殊配置或 passthrough 才可能直接作为物理列取数。

## 历史复盘

`is_local_intent` 样例中，DataPi adlog 字段 `id=38188` 已登记，字段来源为服务端上报；ByteIO / 分流 lineage 存在；DataPi 维度 `id=12505` 已在“投后广告数据”项目上线，绑定数据源为 `ad_core_etl` / datasource id `2319`，expression 为 passthrough `is_local_intent`。因此当前只能写成“已绑定 `ad_core_etl`”，不能扩写成已绑定 `stats_etl`。

来源 raw：[playbook-etl.md](/raw/references/playbook-etl.md)。

## 相关证据

| 来源 | raw 证据 | 一级线上链接 | 支撑内容 | 状态 / 备注 |
|---|---|---|---|---|
| ETL 字段注册样例 | [playbook-etl.md](/raw/references/playbook-etl.md) | [Data Service 新增&修改维度/指标全流程](https://bytedance.larkoffice.com/wiki/B6XvwsYjHie5qtkHXQ3cYDb7nnh) | `xxx_etl` 上游字段注册、DataPi 绑定、`is_local_intent` 样例、SQL 取数字段形式和回卷校验规则。 | 已读取；字段级样例来自 DataPi / 平台只读证据。 |
| DataPi 上游补证路径 | [playbook-datapi-2026-08-07.md](/raw/references/playbook-datapi-2026-08-07.md) | [DataPi 需求管理（ETL 加字段）使用手册](https://bytedance.larkoffice.com/wiki/D8eewnAHziYJ6ik5sjRciB3fnqc)<br>[DataPi Ticket Center 使用手册](https://bytedance.larkoffice.com/wiki/SX9PwTOOHipl92kO4zmceSoYneg) | DataPi adlog / dimension / metric / requirement / ticket 的上游补证路径。 | 已读取；作为 ETL playbook 的二级补证。 |
