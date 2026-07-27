# Log Entry Template 使用规则（AGENT-ONLY，不写入 WIKI-LOG entry）

本文件分两部分：

- 本段 `AGENT-ONLY` 是追加日志的规则，只给 agent / 人工编写日志时使用，禁止复制到最终 `WIKI-LOG.md`。
- 下方 `PAGE TEMPLATE` 才是最终追加到 `WIKI-LOG.md` 的单次 ingest 记录结构。保留其中固定三级标题和两个表头，`scripts/ingest_check.py` 会检查这些固定文本。

## WIKI-LOG 写入位置硬规则

- 新增日志块必须插入 `WIKI-LOG.md` 的 `# Change Log` 标题后、已有日志块前。
- 禁止把新增日志块追加到文件末尾。
- 如果 `# Change Log` 下方已有内容，仍必须保持最新日志在最上方。
- 本规则只约束日志写入位置，不改变单条日志的内容结构。

## 日志成品边界

最终 log entry 只保留这些正文栏目：

1. `本次 ingest 的来源文件`
2. `本次修改 / 新增的 wiki 文件`
3. `本次修改的原因`
4. `本次修改的冲突点和解决方式`
5. `本次检查记录（可选）`

只有本次变更同时触达 `wiki/` 时才允许写日志；只改 `raw/`、`scripts/`、`template/`、`README.md`、`AGENTS.md` 时禁止写日志。

## Frontmatter 规则

- `WIKI-LOG.md` 不使用 frontmatter。
- 单次追加标题必须使用 `## YYYY-MM-DD-timestamp` 形式。
- 日志中的 wiki 文件必须落在 `wiki/<business>/<category>/`，其中 `<category>` 只能是 `topics / tables / metrics / dimensions / datasets / pipelines / playbooks`；指标 / 维度页面必须进一步落在 `metrics/core`、`metrics/other`、`dimensions/core` 或 `dimensions/other`。
- 来源文件优先来自全局 `raw/onepagers/`、`raw/prds/`、`raw/references/`、`raw/code/`。

## 取证顺序

1. 先确认本次 ingest 的唯一业务方向；一次 ingest 最多只动一个业务方向。
2. 列出最小必要 `raw/` 来源文件。
3. 列出本次修改 / 新增的 `wiki/` 文件和具体改动。
4. 写清为什么需要从 raw 编译到 wiki，为什么落在这个 business 和 category。
5. 如果存在 wiki / raw / PRD / SQL / 平台元数据冲突，写清冲突点、解决方式和仍待验证的结论。
6. 写入检查命令和结果；`scripts/ingest_check.py` 通过后才算 ingest 完成。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐记录的补证据入口：

- 飞书 CLI / Lark、DataHub、DataPi、Coral、Hive、Dorado、Oceanus、DECC、Aeolus、insearch 等平台工具。
- 如果本次使用平台工具补证据，请在“本次修改的原因”或“冲突点和解决方式”里写清工具名称、关键命令和它支撑的结论。

```bash
# TODO: 真实 ingest 后补齐 log entry 中工具记录的稳定写法
python3 scripts/ingest_check.py <changed-wiki-paths> WIKI-LOG.md
```

## CLI 调用规则

- 默认使用全局 `bytedcli`；不要把 `npx -y @bytedance-dev/bytedcli@latest` 写进日常模板，除非环境完全无法全局安装。
- 结构化输出写 `bytedcli --json <domain> ...`，不要写成 `<domain> ... --json`。
- 不确定命令或参数时先跑 `bytedcli <domain> --help` / `bytedcli <domain> <subdomain> --help`，不要猜。
- `bytedcli --site` 不是表机房 `region`；跨站点时先确认 `--site` / `BYTEDCLI_CLOUD_SITE`，再传 domain 自己的 `--region`。
- 平台工具只用于补证据；不得把未核实的平台结果直接包装成 wiki 中已有的 canonical 结论。
- 默认只读线上信息；没有用户在当前消息里的明确授权，不执行测试运行、回填、重跑、上线、提交审批、发布或修改草稿等写操作。
- 目标站点 401 / 403 时，先检查登录状态并补登录；权限失败需要记录 caveat，不要用无关工具硬兜底。

# PAGE TEMPLATE（只复制本段追加到 WIKI-LOG.md）

## YYYY-MM-DD-timestamp

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `<source-file-name>` | [<source-file-name>](</raw/<raw-category>/<source-file-name>>) |
| `<source-file-name>` | [<source-file-name>](</raw/<raw-category>/<source-file-name>>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `<wiki-file-name>` | [<wiki-file-name>](</wiki/<business>/<category-path>/<wiki-file-name>>) | `<本次新增了什么 / 删除了什么 / 改了哪些结论或结构>` |
| `<wiki-file-name>` | [<wiki-file-name>](</wiki/<business>/<category-path>/<wiki-file-name>>) | `<本次新增了什么 / 删除了什么 / 改了哪些结论或结构>` |

### 本次修改的原因

`<为什么要这么修改；为什么需要从 raw 编译到 wiki；为什么本次只落在这个 business 和 category；本次用哪些平台工具补证据，例如 Lark / DataHub / DataPi / Coral / Hive / Dorado / Oceanus / DECC / Aeolus / insearch>`

### 本次修改的冲突点和解决方式

`<冲突点是什么；例如 wiki 与 raw 不一致、PRD 与生产 SQL 不一致、DataPi 与 SQL 不一致、Coral/Hive/Dorado/Aeolus 元数据互相冲突；最后怎么解决；哪些结论仍保留为待验证>`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py <changed-wiki-paths> WIKI-LOG.md
```
