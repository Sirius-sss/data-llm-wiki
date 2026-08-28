# common-dimension-definition

## 定位

`common-dimension-definition` 是一个面向通用维度语义判定的只读 Skill。它的目标不是单纯“调一下 Datapi 接口”，而是把 Datapi 返回的候选维表结果整理成 wiki ingest 可直接消费的结构，并明确：

- 当前字段是单候选还是多候选。
- 哪些候选更接近当前业务方向。
- 哪种情况下可以直接沉淀到 dimension 页，哪种情况下必须继续保留歧义。

## 适用场景

- 给 `data_llm_wiki` 的 `dimension` 页补上游通用维表证据。
- 判断一个字段是不是高价值通用维度。
- 处理 `app_id` 这种 Datapi 会返回多条候选的字段。
- 给 `dataset` / `table` 页补关键维度语义，但不想误把多候选拍成唯一真相。

## 文件

- `SKILL.md`：运行时规则和判定边界。
- `README.md`：能力概览。
- `USAGE.md`：输入、执行流程、输出契约和示例。
- `scripts/query_common_dimension_definition.py`：独立可执行脚本。

## 快速入口

最小查询：

```bash
export SOURCE_TABLE_WORKFLOW_API_KEY='<your_dify_app_key>'

python3 skills/atomic/common-dimension-definition/scripts/query_common_dimension_definition.py \
  --query object_type \
  --format json
```

如果不想每次手传 `--api-key`，先在仓库根目录或当前 skill 目录放一个本地 `.env.local`。可直接从 [env.example](env.example) 复制。

带业务方向筛选：

```bash
python3 skills/atomic/common-dimension-definition/scripts/query_common_dimension_definition.py \
  --query app_id \
  --baseline-bp "Web Ads&Open Loop" \
  --format wiki
```

DataPulse Dify app 默认走：

```text
SOURCE_TABLE_WORKFLOW_BASE_URL=http://datapulse.tiktok-row.net/dify/v1
DATAPI_DIFY_APP_MODE=auto
```

`auto` 会探测 `/info` 和 `/parameters`，自动识别 workflow / chat / completion；如果网络 ACL 拦截，脚本会明确提示这是 endpoint/network 权限问题。

## 能力边界

- 默认只读。
- 只负责“通用维度候选”和“保守筛选建议”，不负责最终 SQL 真相判定。
- 不替代 Hive / Dorado / Aeolus / repo SQL。
- 多候选情况下默认保留歧义，除非显式上下文把结果缩成单条。
- 本 skill 支持自动读取本地 `.env.local`，但不会把 Datapi key 写进 git 文件。
