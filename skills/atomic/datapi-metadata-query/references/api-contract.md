# DataPi 元数据查询接口契约

## 目录

1. 固定映射
2. 只读接口
3. 请求与响应
4. 归一化规则
5. 已验证边界

## 固定映射

### 环境

| 环境 | 域名 |
|---|---|
| `office` | `https://ttads-data-pi.tiktok-row.net` |
| `production` | `https://ttads-data-pi.byteintl.net` |

只允许以上两个域名。环境间不得自动回退。

### 项目ID

| 前端展示枚举值 | 内部 key | DataPi API `projectId` |
|---|---|---:|
| `指南针` | `compass` | 1 |
| `投后广告数据` | `ad` | 5 |
| `自然流量数据` | `organic` | 6 |
| `度量数据` | `msp` | 7 |

与用户交互时，字段名固定为“项目ID”，枚举值只展示上表的四个中文名称。
内部英文 key 仅用于兼容旧命令和代码映射，不得作为交互选项展示。

### 字段类型

| 类型 | fieldType |
|---|---:|
| dimension | 1 |
| metric | 2 |
| alias | 3 |
| adlog | 5 |

### 状态

`0=已关闭`、`2=待修改`、`4=审核中`、`5=已上线`、`6=待下线`、`7=已下线`、`8=测试中`。

adlog 使用独立状态枚举：`1=待审批`、`2=待修改`、`3=已登记`、`4=已下线`、`5=已上线但待 Kafka 审批`、`6=Kafka 已上线且 Hive 待审批`、`7=待下线`、`8=Hive 驳回待修改`、`9=Kafka 驳回待修改`、`10=已关闭`。

### 链路

`0=统计链路`、`1=投放链路`、`2=实验链路`、`3=pangle链路`、`4=bingo`、`5=维表服务`、`6=穿山甲高维`、`7=站内高维`、`8=商城广告`、`9=libra_base`。

## 只读接口

| 用途 | 方法 | 路径 |
|---|---|---|
| 指标精确查询 | POST | `/api/open/v2/metrics/` |
| 维度精确查询 | POST | `/api/open/v2/dimensions/` |
| 指标模糊搜索 | POST | `/api/v2/metadata/metric/list` |
| 维度模糊搜索 | POST | `/api/v2/metadata/dim/list` |
| 别名模糊搜索 | POST | `/api/v2/metadata/alias/list` |
| adlog 模糊搜索 | POST | `/api/v2/metadata/adlog/list` |
| 指标详情 | POST | `/api/metadata/metric/detail` |
| 维度详情 | POST | `/api/metadata/dim/edit` |
| 别名详情 | POST | `/api/metadata/alias/edit` |
| adlog 名称精确查询 | GET | `/api/v2/metadata/adlog/queryEventTrack` |
| adlog ID 详情 | POST | `/api/metadata/eventTrack/event/queryDetail` |
| 真实口径 | POST | `/api/metadata/insight/real-expression` |

禁止扩展到未列出的 endpoint，尤其禁止名称中含 insert、update、delete、save、approve、close 或 bind 的接口。

## 请求与响应

所有接口外层均为：

```json
{"data": {}, "code": 0, "message": null}
```

必须同时满足 HTTP 成功、响应为 JSON 对象且 `code == 0`。

指标精确请求：

```json
{
  "projectId": 5,
  "identifiers": ["metric_name"],
  "pageNo": 1,
  "pageSize": 100,
  "needConvertFormulaToIds": false,
  "returnAtomMetricFormula": true,
  "useCompassStyle": false
}
```

按 ID 时将 `identifiers` 替换为 `metricIds`。维度对应使用 `identifiers` 或 `dimensionIds`，并设置 `returnRecord=false`。

OpenAPI 分页数据位于 `data.data`；v2 搜索数据位于 `data.resultList`。不得混用。

真实口径请求：

```json
{"id": 27149, "fieldName": "metric_name", "fieldType": 2, "projectId": 5}
```

响应数据字段固定为 `origin`、`flat`、`subQuery`、`usageAliasList`。

## 归一化规则

- 指标与维度先通过 OpenAPI 确认 ID、名称及 projectId，再查详情并合并。
- 详情未返回 projectId 时保留 OpenAPI 值。
- OpenAPI 指标字段 `dateTypeId` 是数据类型编码；不要按名称理解为日期类型。
- 数据类型同时输出整数编码和可读名称。当前核心映射：`1=string`、`2=bigint`、`3=float`、`4=double`、`6=boolean`、`13=int`。
- 状态与链路同时保留原始编码和可读名称；未知编码以 `unknown(<code>)` 展示。
- `get` 与 `search` 的标准结果不携带 metric/dimension/alias 的公式字段；使用 `--raw` 时原始响应仍可见。
- 别名 v2 列表当前忽略 projectId，且列表结果不包含 projectId。必须逐项调用详情接口并在客户端过滤。
- adlog 同一字段名可能对应多条记录，不做自动去重或选择。

## 已验证边界

2026-07-28 办公网真实验证：

- 指标 `26378` 的 OpenAPI `formula/formulaStr` 和详情 `statsScale` 为空，但 `real-expression` 返回有效直通口径：`origin` 与 `flat` 均为字段名，`usageAliasList=[]`。
- 指标 `27149` 返回展开后的 `flat`、多层 `subQuery`，并依赖 `valid`、`attribution_source_nonshop`、`first_event`、`subscribe_event`、`report_attribution_event_count`。
- 因此不得以 OpenAPI 或详情公式是否为空决定是否调用 `real-expression`。
- `26378` 的状态为 `4=审核中`；`27149` 的状态为 `5=已上线`，链路为 `1=投放链路`。
