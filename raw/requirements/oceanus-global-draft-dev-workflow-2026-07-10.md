# Oceanus Global Draft 开发流程

适用对象：`dwa_search_traffic_adgap_di_utc0` 这类需要直接改 Oceanus Global 开发草稿、保存但不发布的需求。

## 目标

当需求明确要改某个 Dorado/Oceanus 开发任务时，按下面顺序执行，保证结果可审查、可回看、可继续开发：

1. 先读取当前线上开发页对应的最新草稿代码，并立刻落本地保存一份“线上原始 SQL”。
2. 所有修改必须基于这份原始 SQL 直接进行，不能脱离原稿另起一份。
3. 在线保存到指定 Global 节点。
4. 保存后再次读取代码，确认当前草稿确实包含本次修改。
5. 如果需要同步到各机房，先同步 region 本地代码位，再下发到各 local node，保存但不发布。
6. 检查 draft 历史，确认最新一条 commit 就是本次保存结果。
7. 交付时默认只给 3 个文件：线上原代码完整文档、修改后的完整文档、这两者的 `.diff` 文档。

## 本次需求的固定上下文

- 开发环境：Oceanus Global
- project：`global_1156`
- node id：`zkWTwT3r`
- 开发页：<https://dataleap-oceanus.tiktok-row.net/dorado/development/node/zkWTwT3r?project=global_1156>

## 标准操作

### 1. 读取当前节点元数据和代码

目的：拿到“保存前快照”，避免覆盖错版本。

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id zkWTwT3r
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node code get --node-id zkWTwT3r --region US-TTP
```

处理要求：

- 保存前代码必须落盘到 `raw/task-sql/`。
- 这份文件就是后续所有修改和审查的唯一基线，不允许脱离它另起一份 SQL 再改。
- 默认保留 3 份文件：原始 SQL、最新完整 SQL、完整 `.diff`。
- `.diff` 必须严格基于“原始 SQL”到“修改后完整 SQL”生成。
- 不再默认生成 HTML 审查文档。

### 2. 在当前代码上修改 SQL

本次需求新增两个维度：

- `is_ecom_intent`
- `is_local_service_intent`

实现口径：

- `is_ecom_intent`：由 `ecom_intent_cate IS NOT NULL` 推导。
- `is_local_service_intent`：从 `dw_ies_search.dwm_log_cons_query_intents_di` 按 `search_id` 聚合得到。

原则：

- 不要只改最外层 select，所有 union 分支都要透传并 group by。
- `start_position` 分支里的中间聚合也必须携带新字段。

### 3. 在线保存 draft

做法：

1. 不要直接拿 `oceanus node get` 的整份 metadata 回写。
2. 原因：这条路径会把 `configuration.template`、依赖、参数、调度等整份结构一起带回去，容易出现“代码变了，但页面渲染内容没同步”或“误改了非代码配置”。
3. 本次问题的根因就是：`C8usk8c7zL1k2aaPz` 的 `configuration.code` 已经有新字段，但 `configuration.template` 没同步，页面看到的是旧内容。
4. 结论：对 Oceanus 这类页面渲染依赖 `template` 的任务，CLI 保存时不能只改 `configuration.code`，必须同步 `configuration.template`。
5. 如果 `code` 和 `template` 不一致，页面上看到的内容可能还是旧 SQL，即使 draft payload 里的 `code` 已经是新的。
6. 以后如果要用 CLI 保存，必须走“只改代码相关字段”的最小 payload 思路，至少同步 `configuration.code` 和 `configuration.template`，不能用全量 metadata 覆盖。
7. 在未确认 CLI 会同步更新 `template` 前，优先使用页面编辑器保存，或使用已经验证会同步 `code + template` 的 payload。
8. 如果后续还要下发到各机房，仅同步 Global 顶层 `configuration.code` 还不够；还必须同步各 `regions[].taskConf.conf` 里的本地代码位，否则 `save-dispatch` 下发的仍然会是旧代码。

禁止事项：

- 禁止把 `oceanus node get` 的完整 `metadata` 直接作为 `--metadata-json` 回写。
- 禁止只改 `configuration.code` 却不改 `configuration.template`。
- 禁止只改 Global 顶层代码，却不改 `regions[].taskConf.conf` 的本地代码位后就直接 `save-dispatch`。
- 禁止顺手改依赖、参数、调度、regions、dispatch 等非代码内容。

成功标志：返回新的 commit id，且页面中实际渲染出的代码也同步更新。

本次成功保存的 commit id：`C8usk8c7zL1k2aaPz`

### 4. 保存后校验

不能只看 CLI 返回成功，必须做二次校验。

校验一：重新读取当前代码

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node code get --node-id zkWTwT3r --region US-TTP
```

确认点：

- 代码中存在 `is_ecom_intent`
- 代码中存在 `is_local_service_intent`
- 如果页面检索结果与 CLI 返回不一致，优先怀疑 `configuration.template` 未同步，而不是直接认为代码没保存。
- 必要时要直接检查最新 commit 的 `configuration.template` 中是否也包含本次新增 SQL 片段。
- 如果已经做了 regional dispatch，还要额外检查 `regions[].taskConf.conf` 或 local task draft 里的代码是否同步更新。

校验二：确认当前 draft 是最新版本

```bash
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node draft list --node-id zkWTwT3r --page 1 --page-size 20
```

确认点：

- 第一条 draft 的 `commitId` 就是本次保存返回的 commit id。
- 本次结果中，最新 draft 为 `C8usk8c7zL1k2aaPz`。

### 5. 生成完整 `.diff` 文档

默认做法：

```bash
diff -u <保存前原始.sql> <修改后完整.sql> > raw/task-sql/<任务名>-online-vs-draft-<date>.diff
```

要求：

- `.diff` 必须完整，不要只截取局部片段。
- `.diff` 左侧固定是保存前的原始 SQL。
- `.diff` 右侧固定是修改后的完整 SQL。
- 后续如果用户问开发建议，默认只给这 3 个文件，不再额外生成 HTML 审查文档。

### 6. 沉淀开发材料

每次真实开发后，默认沉淀这 3 份：

1. 保存前原始 SQL
2. 保存后的最新完整 SQL
3. 两者的完整 `.diff` 文档

本次对应文件：

- `raw/task-sql/dwa-search-traffic-adgap-di-utc0-snapshot-before-save-zkWTwT3r-2026-07-10.sql`
- `raw/task-sql/dwa-search-traffic-adgap-di-utc0-draft-global-zkWTwT3r-2026-07-10.sql`
- `raw/task-sql/dwa-search-traffic-adgap-di-utc0-online-vs-draft-2026-07-10.diff`

## 交付时必须返回给用户的内容

1. 开发页链接
2. 最新 commit id
3. “当前 draft 已是最新一条”的校验结果
4. 线上原代码完整文档链接
5. 修改后的完整 SQL 链接
6. 两者的 `.diff` 文档链接
7. 本次新增或修改了哪些本地文件

## 不做的事

- 不自动发布。
- 不自动补 schema。
- 不自动同步其他机房。
- 不默认改 `AGENTS.md`。

## 结论

以后凡是这种“直接改 Oceanus Global draft，保存但不发布”的需求，都按这份流程执行。核心不是“把 SQL 改对”，而是“保存成功后还能证明当前看到的就是最新草稿，并且能直接审查差异”。
