---
name: datapi-metadata-query
description: "只读查询 DataPi 平台的指标、维度、别名和 adlog 元数据，支持按名称、DataPi ID、关键词以及项目ID检索，并按需获取 origin、flat、subQuery 与 usageAliasList 真实口径。Use when users明确要求查询、查找或核对 DataPi/DataPI 的字段、指标、维度、别名、adlog、字段 ID、项目ID、业务空间、字段血缘、字段生成逻辑或真实表达式，或显式点名 datapi-metadata-query；仅普通提及 DataPi 而没有查询意图时不要触发。"
---

# DataPi 元数据查询

使用 `scripts/query.py` 执行确定性的只读查询。不要自行拼接 DataPi 请求，也不要调用新增、修改、审批或工单接口。

## 补齐输入

- 始终确定类型：`metric`、`dimension`、`alias` 或 `adlog`。用户未说明且无法从“指标/维度/别名/adlog”等措辞判断时，先询问。
- 查询指标、维度或别名时，始终确定“项目ID”。与用户交互时，字段名必须称为“项目ID”，可选值只展示：`指南针`、`投后广告数据`、`自然流量数据`、`度量数据`。不要向用户展示内部英文 key 或后端数字。
- adlog 不使用项目ID；用户提供项目ID时说明该参数不适用于 adlog。
- 精确查询只使用名称或 ID 其中一个。关键词或相似名称查询使用 `search`。
- 仅在用户明确询问口径、表达式、生成逻辑、拍平逻辑或子查询时使用 `expression`。

## 执行

从本技能目录运行：

```bash
python3 scripts/query.py get --type metric --project '投后广告数据' --name <name>
python3 scripts/query.py search --type dimension --project '自然流量数据' --keyword <keyword> --limit 20
python3 scripts/query.py expression --type metric --project '投后广告数据' --name <name>
python3 scripts/query.py get --type adlog --id <id> --format json
```

常用选项：

- `--env office|production`：默认 `office`；生产网失败时不得回退办公网。
- `--format markdown|json`：默认 `markdown`。
- `--raw`：在标准结果后附加每一步上游响应，仅用于排障。

脚本退出非零时，向用户转述错误及候选项，不要绕过参数校验或改用写接口。

## 交付

- 保留字段类型、项目ID、DataPi ID、名称、原始编码和可读标签。
- 精确查询存在多个候选时列出候选 ID 并停止，不擅自选择。
- `get` 和 `search` 不额外展开指标、维度或别名口径。
- `expression` 原样保留 `origin`、`flat`、`subQuery` 和 `usageAliasList`。字段名直通口径是有效结果，不要解释为缺失。
- 同名 adlog 记录全部返回。
- 将超时、认证失败、业务错误或结果可能不完整的警告明确展示给用户。

修改脚本或排查接口契约时，先完整阅读 [references/api-contract.md](references/api-contract.md)。
