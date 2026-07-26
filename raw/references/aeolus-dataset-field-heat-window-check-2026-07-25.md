# Aeolus Dataset Field Heat Window Check

## 结论

- `heat` 来自 Aeolus `dataFactory/previewDimMetList` 字段预览接口。
- Aeolus dataManage 前端文案把 `heat` 标注为“数据集字段近 30 天查询次数”或“最近30天查询 TOP 10 高频维度/指标”。
- 接口响应本身只返回数值型 `heat`，不返回热度窗口元信息。
- 真实 dataManage 前端请求未携带 30/50/60/90 天等窗口参数。
- 当前未发现可通过 `previewDimMetList` 或 `bytedcli aeolus dataset-fields` 指定 50/60/90 天字段热度窗口的方法。

## 只读验证对象

- Dataset: `TTSA Vertical Traffic Dataset( Global ,UTC0)`
- Region: `sg`
- App ID: `801258`
- Dataset ID: `1274164`
- 验证时间: `2026-07-25 Asia/Shanghai`

## CLI / API 验证

`bytedcli aeolus dataset-fields --help` 只支持 `--region` 和 `datasetId`，没有 `heat` 或窗口参数。

直接调用 `previewDimMetList` 时，默认请求与常见候选窗口参数返回一致：

| 请求 | 字段数 | `p_date` | `search_pv` | `search_tab` | `zone` |
|---|---:|---:|---:|---:|---:|
| default | 450 | 5460 | 4439 | 3948 | 1216 |
| `days=50` | 450 | 5460 | 4439 | 3948 | 1216 |
| `durationDays=60` | 450 | 5460 | 4439 | 3948 | 1216 |
| `lastDays=90` | 450 | 5460 | 4439 | 3948 | 1216 |
| `heatDays=50` | 450 | 5460 | 4439 | 3948 | 1216 |

## 前端验证

使用本机 Chrome headless 加载真实 dataManage 页面，页面标题为 `TTSA Vertical Traffic Dataset( Global ,UTC0)`。抓到的字段请求是：

```text
GET https://aeolus-sg.tiktok-row.net/aeolus/api/v3/dataFactory/previewDimMetList?appId=801258&dataSetId=1274164
```

该请求没有携带 day/window 参数。

已加载前端资源中的相关文案包括：

```text
此处展示数据集字段近 30 天查询次数，支持排序
左侧为最近30天查询TOP 10的高频维度、右侧为最近30天查询TOP 10的高频指标
高热字段，近30天查询次数为${heat}
次高热字段，近30天查询次数为${heat}
```

## 后续写法规则

- 可以写：按 Aeolus dataManage 前端文案语义，`heat` 表示近 30 天字段查询次数。
- 不要写：已从后端实现确认 `heat` 一定是滚动 30 天。
- 不要写：可以通过当前接口获取 50/60/90 天自定义窗口的 Aeolus 数据集字段热度。
- 如果用户要求 50/60/90 天字段热度，需要说明当前接口未发现可用参数；除非后续发现新的平台接口或 CLI 能力。
