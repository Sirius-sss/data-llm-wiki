# common-dimension-definition 使用说明

## 1. 输入

### 必填参数

| 参数 | 说明 |
|---|---|
| `query` | 要查询的维度名，例如 `object_type`、`creative_id`、`app_id` |

### 可选参数

| 参数 | 默认值 | 说明 |
|---|---|---|
| `baseline_bp` | 空 | 当前业务方向，用于缩小多候选结果 |
| `table_type` | 空 | 当前目标表类型，例如 `方向主题维表` |
| `format` | `text` | `text` / `json` / `wiki` |
| `api_key` | 环境变量 | Datapi workflow API key |
| `base_url` | `http://datapulse-dify-inner.byteintl.net/v1` | Datapi workflow 基础地址 |
| `user` | `codex_common_dimension_definition` | 发给 Datapi 的调用者标识 |
| `timeout` | `60` | 超时秒数 |
| `top` | `5` | 返回的排序候选上限 |

### 环境变量

```bash
export DATAPI_WORKFLOW_API_KEY='<your_key>'
export DATAPI_WORKFLOW_BASE_URL='http://datapulse-dify-inner.byteintl.net/v1'
```

### 本地免传参配置

脚本会按以下顺序自动读取 `.env.local`：

1. 当前工作目录
2. `gezhipeng_skills/` 仓库根目录
3. `skills/common-dimension-definition/` 目录

可以从 [env.example](/Users/bytedance/Documents/ai_good_buddy/gezhipeng_skills/skills/common-dimension-definition/env.example) 复制一份成本地 `.env.local`：

```bash
cp skills/common-dimension-definition/env.example .env.local
```

然后把 `DATAPI_WORKFLOW_API_KEY` 填上去即可。`.env.local` 已被 gitignore，不会进仓库。

## 2. 标准流程

1. 标准化输入字段名和上下文。
2. 调 Datapi workflow 查询通用维度候选。
3. 解析 `data.outputs.result`，兼容：
   - `dict`
   - `list`
   - stringified `dict`
   - stringified `list`
4. 抽取候选列表。
5. 判定结果类型：
   - `single_candidate`
   - `multi_candidate`
   - `no_data`
   - `raw_text`
6. 若存在多候选：
   - 先按 `baseline_bp` 缩小
   - 再按 `table_type` 缩小
   - 若仍然多条，则标记为 `ambiguous`
7. 输出结构化结果，供 wiki ingest 或人工判断使用。

## 3. 最小示例

### 示例 1：单候选字段

```bash
python3 skills/common-dimension-definition/scripts/query_common_dimension_definition.py \
  --query object_type \
  --format json
```

预期：

- `result_kind=single_candidate`
- `selection_status=direct_hit`
- `selected_candidate` 非空

### 示例 2：多候选字段

```bash
python3 skills/common-dimension-definition/scripts/query_common_dimension_definition.py \
  --query app_id \
  --baseline-bp "Web Ads&Open Loop" \
  --format json
```

预期：

- `result_kind=multi_candidate`
- 若筛后仍多条，`selection_status=ambiguous`
- 返回 `recommended_candidate` 和 `top_candidates`

## 4. 输出

### 核心字段

| 字段 | 含义 |
|---|---|
| `query` | 查询词 |
| `result_kind` | Datapi 返回结果形态 |
| `candidate_count` | 候选数量 |
| `selection_status` | `direct_hit` / `selected_by_context` / `ambiguous` / `no_candidate` |
| `selection_reason` | 当前筛选结论说明 |
| `selected_candidate` | 已选中的唯一候选；若仍有歧义则为空 |
| `recommended_candidate` | 当前最值得继续核验的候选 |
| `top_candidates` | 排序后的前 N 个候选 |
| `candidates` | 全量候选 |

### 单个 candidate 常见字段

- `table_name`
- `column_name`
- `column_comment`
- `table_owner`
- `baseline_bp`
- `table_type`
- `simply_code`
- `definition_table`
- `definition_column`
- `source_simply_code`
- `downstream_cnt`

## 5. 失败处理

- 缺少 API key：立即报错，不假装“无数据”。
- Datapi 返回 `No data found`：输出 `no_candidate`。
- Datapi 返回原始文本但不可解析：保留 `raw_result`，标记弱证据。
- 业务方向过滤后仍多条：输出 `ambiguous`，不自动选中。
- HTTP 错误、超时、权限问题：保留错误，不转换成“无候选”。

## 6. 常见错误

- 把 `recommended_candidate` 当成最终 canonical 结论。
- 多候选时直接取第一条，不看 `baseline_bp` 和 `table_type`。
- 只看 `column_comment`，不看 `simply_code` / `definition_table`。
- 用 Datapi 替代 repo SQL / Hive / Dorado 做最终实现判断。
