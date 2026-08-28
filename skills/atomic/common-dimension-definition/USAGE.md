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
| `api_key` | 环境变量 | Datapi / DataPulse Dify app API key |
| `base_url` | `http://datapulse.tiktok-row.net/dify/v1` | Datapi / DataPulse Dify API 基础地址 |
| `user` | `common_dimension_source_table` | 发给 Datapi 的调用者标识 |
| `timeout` | `60` | 超时秒数 |
| `top` | `5` | 返回的排序候选上限 |
| `mode` | `auto` | Dify app 模式：`auto` / `workflow` / `chat` / `completion` |
| `query_input_name` | 自动探测后默认 `query` | workflow 输入变量名 |
| `send_context_inputs` | `false` | 是否把 `baseline_bp` / `table_type` 也发给 Dify app |

### 环境变量

```bash
export SOURCE_TABLE_WORKFLOW_API_KEY='<your_key>'
export SOURCE_TABLE_WORKFLOW_BASE_URL='http://datapulse.tiktok-row.net/dify/v1'
export SOURCE_TABLE_WORKFLOW_USER='common_dimension_source_table'
export DATAPI_DIFY_APP_MODE='auto'
```

### 本地免传参配置

脚本会按以下顺序自动读取 `.env.local`：

1. 当前工作目录
2. 当前项目仓库根目录
3. `skills/atomic/common-dimension-definition/` 目录

可以从 [env.example](env.example) 复制一份成本地 `.env.local`：

```bash
cp skills/atomic/common-dimension-definition/env.example .env.local
```

然后把 `SOURCE_TABLE_WORKFLOW_API_KEY` 填上去即可。`.env.local` 已被 gitignore，不会进仓库。不要把真实 key 写进 `env.example`、README、wiki 或 commit。

## 2. 标准流程

1. 标准化输入字段名和上下文。
2. 调 Datapi / DataPulse Dify app 查询通用维度候选。
3. 解析 workflow 的 `data.outputs.result` 或 chat/completion 的 `answer`，兼容：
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
python3 skills/atomic/common-dimension-definition/scripts/query_common_dimension_definition.py \
  --query object_type \
  --format json
```

预期：

- `result_kind=single_candidate`
- `selection_status=direct_hit`
- `selected_candidate` 非空

### 示例 2：多候选字段

```bash
python3 skills/atomic/common-dimension-definition/scripts/query_common_dimension_definition.py \
  --query app_id \
  --baseline-bp "Web Ads&Open Loop" \
  --format json
```

如果 Dify workflow 的输入变量不是 `query`：

```bash
python3 skills/atomic/common-dimension-definition/scripts/query_common_dimension_definition.py \
  --query app_id \
  --mode workflow \
  --query-input-name '<input_variable>' \
  --format json
```

如果 Dify app 是 chat 或 completion：

```bash
python3 skills/atomic/common-dimension-definition/scripts/query_common_dimension_definition.py \
  --query app_id \
  --mode chat \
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
- 403 且页面提示“网络权限受限”：这是网络 ACL 或 endpoint 权限问题，不是 key 无效或无数据。

## 6. 常见错误

- 把 `recommended_candidate` 当成最终 canonical 结论。
- 多候选时直接取第一条，不看 `baseline_bp` 和 `table_type`。
- 只看 `column_comment`，不看 `simply_code` / `definition_table`。
- 用 Datapi 替代 repo SQL / Hive / Dorado 做最终实现判断。
