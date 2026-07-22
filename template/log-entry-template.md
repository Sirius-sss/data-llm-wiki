> 使用说明：本模板只用于追加 `WIKI-LOG.md` 的单次 ingest 记录。只有本次变更同时触达 `wiki/` 时才允许写日志；只改 `raw/`、`scripts/`、`template/`、`README.md`、`AGENTS.md` 时禁止写日志。保留下面四个三级标题和两个表头，`scripts/ingest_check.py` 会检查这些固定文本。
>
> 当前目录规则：一次 `ingest` 最多只动一个业务方向，所有 wiki 文件必须落在 `wiki/<business>/<category>/`，其中 `<category>` 只能是 `topics / tables / metrics / dimensions / datasets / pipelines / playbooks`。来源文件优先来自全局 `raw/onepagers/`、`raw/prds/`、`raw/references/`、`raw/code/`。
>
> 工具记录规则：如果本次使用了飞书 CLI、DataHub、DataPi、Coral、Hive、Dorado、Oceanus、DECC、Aeolus、insearch 等平台补证据，请在“本次修改的原因”或“冲突点和解决方式”里写清工具名称、关键命令和它支撑的结论；不要把工具结果包装成 wiki 旧有结论。

## YYYY-MM-DD-timestamp

### 本次 ingest 的来源文件

| 文件名 | 链接 |
|---|---|
| `<source-file-name>` | [<source-file-name>](</raw/<raw-category>/<source-file-name>>) |
| `<source-file-name>` | [<source-file-name>](</raw/<raw-category>/<source-file-name>>) |

### 本次修改 / 新增的 wiki 文件

| 文件名 | 链接 | 具体修改内容 |
|---|---|---|
| `<wiki-file-name>` | [<wiki-file-name>](</wiki/<business>/<category>/<wiki-file-name>>) | `<本次新增了什么 / 删除了什么 / 改了哪些结论或结构>` |
| `<wiki-file-name>` | [<wiki-file-name>](</wiki/<business>/<category>/<wiki-file-name>>) | `<本次新增了什么 / 删除了什么 / 改了哪些结论或结构>` |

### 本次修改的原因

`<为什么要这么修改；为什么需要从 raw 编译到 wiki；为什么本次只落在这个 business 和 category；本次用哪些平台工具补证据，例如 Lark / DataHub / DataPi / Coral / Hive / Dorado / Oceanus / DECC / Aeolus / insearch>`

### 本次修改的冲突点和解决方式

`<冲突点是什么；例如 wiki 与 raw 不一致、PRD 与生产 SQL 不一致、DataPi 与 SQL 不一致、Coral/Hive/Dorado/Aeolus 元数据互相冲突；最后怎么解决；哪些结论仍保留为待验证>`

### 本次检查记录（可选）

```bash
python3 scripts/ingest_check.py <changed-wiki-paths> WIKI-LOG.md
```
