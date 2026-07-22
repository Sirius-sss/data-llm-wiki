
# 快速了解

## 为什么要有这个仓库

这个仓库的目标不是让所有人一起改知识页，而是把“原始证据”和“可复用结论”分开维护，让不同角色都走最短路径。

- PM：直接用 `wiki/` 查指标定义、口径边界、相关表、相关数据集，不需要自己重读原始材料。
- DS：直接用 `wiki/` 找 canonical table、可复用 metric、上下游 lineage 和分析路径，避免拿错表或误读口径。
- DE：把新增事实先放进 `raw/`，再基于证据编译到 `wiki/`；`wiki/` 的维护和修改只由 DE 负责。
- Agent：默认先路由到 `wiki/` 回答问题，只有编译页缺失或质量不够时才回退到 `raw/`。

一句话说，这个仓库是给大多数角色“使用”的，给 DE “维护”的。`wiki/` 是编译结果区，不是多人随手编辑区。

## 这个仓库是什么

`data-llm-wiki` 采用两层模型：

- `raw/` 是共享证据层。
- `wiki/<business>/` 是编译后的知识层

```text
data-llm-wiki/
├── README.md
├── AGENTS.md
├── WIKI-LOG.md
├── skills/
│   ├── INDEX.md
│   └── <skill-name>/
│       ├── SKILL.md
│       ├── references/
│       └── scripts/
├── template/
│   ├── dataset-template.md
│   ├── dimension-template.md
│   ├── log-entry-template.md
│   ├── metric-template.md
│   ├── pipeline-template.md
│   ├── playbook-template.md
│   ├── table-template.md
│   └── topic-template.md
├── scripts/
│   └── ingest_check.py
├── raw/
│   ├── onepagers/
│   ├── prds/
│   ├── references/
│   └── code/
└── wiki/
    └── <business>/              # 当前已有：search/
        ├── topics/
        ├── tables/
        ├── metrics/
        ├── dimensions/
        ├── datasets/
        ├── pipelines/
        └── playbooks/
```

### `template/` 代表编译模板和日志模板

- `topic-template.md` / `table-template.md` / `metric-template.md` / `dimension-template.md` / `dataset-template.md` / `pipeline-template.md` / `playbook-template.md`：对应 `wiki/<business>/...` 各类页面的起稿模板。
- `log-entry-template.md`：`WIKI-LOG.md` 的表格版单次追加模板，格式必须和 `scripts/ingest_check.py` 的校验规则一致。

### `skills/` 代表用户私有技能目录

- `skills/INDEX.md`：索引当前可用的私人 skills。
- `skills/<skill-name>/SKILL.md`：skill 的主定义文件。
- `skills/<skill-name>/references/`：记录这个 skill 的真实执行拆解、注意事项和可复用参考。
- `skills/<skill-name>/scripts/`：仅放这个 skill 自己的辅助脚本；没有稳定自动化前，可以先只保留目录和说明文件。
- `skills/` 下的内容只在用户明确提到要使用某个 skill 时才启用；未提及时默认不用。

### `raw/` 代表证据，不代表发布内容

- `raw/onepagers/`: 背景摘要和系统概览
- `raw/prds/`: 需求文档和设计意图
- `raw/references/`: 工具使用、流程笔记、设计分析、外部参考材料、人工调查记录
- `raw/code/`: SQL、脚本、代码片段、配置文件，以及其他可执行实现相关材料

### `wiki/<business>/` 代表编译后的知识

- `topics/`: 业务主题入口、范围边界、规范资产导航、负责人、核心关联表 / 指标 / 数据集 / 看板链接。
- `tables/`: 表描述、表粒度、主键、分区、开发任务链接、表机房信息、一级上下游、相近表差异；如有同步任务或传输表也在这里标明。
- `metrics/`: 核心指标与其他指标的原子指标 / 业务定义、口径、SQL 证据片段、边界说明。
- `dimensions/`: 维度定义、拆分规则、枚举含义、取值口径、适用范围，并关联到相关 `datasets/` 和 `tables/`。
- `datasets/`: 数据集 ID、模型关系、默认过滤、底表、业务场景、链接。
- `pipelines/`: SQL 血缘、调度依赖、同步链路、刷新链路、回填链路。
- `playbooks/`: 排障手册、开发套路、审查清单、常见问题、历史复盘。

当前仓库已经存在的业务目录：

- `wiki/search/`: search 业务的编译知识目录，内部固定使用 `topics/`、`tables/`、`metrics/`、`dimensions/`、`datasets/`、`pipelines/`、`playbooks/` 七类子目录。
- 所有 wiki 页面必须落在 `wiki/<business>/<category>/` 下；不能直接放在 `wiki/` 或 `wiki/<business>/` 根目录。
- 页面 frontmatter 中的 `business` 必须和目录中的 `<business>` 一致，`type` 必须和所在分类目录一致。

# 开始使用

## 首次使用

需完善
必要的工具（通过data adk安装）
bytedance-aeolus
bytedance-dorado
bytedance-hive
`lark docs fetch`lark相关的工具

## 请用命令和 Agent 对话

### `import`

`import` 的作用是把新信息先放进 `raw/`，而不是直接改 `wiki/`。

- 背景概览、系统摘要：放 `raw/onepagers/`
- PRD、设计意图：放 `raw/prds/`
- 流程、工具用法、设计分析、外部参考：放 `raw/references/`
- 开发脚本、代码：放 `raw/code/`

硬约束：只要没有明确的 `ingest` 命令，所有操作都不允许修改 `wiki/`，只能修改 `raw/`。也就是说，`import` 阶段最好先定义“这份新信息应该落到哪个 `raw/` 子目录”。

示例：

- `import 这份广告过滤 PRD，放到 raw/prds/`
- `import 这份 Data ADK 使用说明，放到 raw/references/`

### `ingest`

`ingest` 的作用是把已经进入 `raw/` 的材料编译成 `wiki/<business>/...` 页面。也是唯一允许修改 `wiki/` 的入口。

-  执行前必澄清业务方向 `<business>`
-  一次 `ingest` 只允许动一个业务方向
- `ingest` 过程会触发 `WIKI-LOG.md` 追加
- `ingest` 过程会触发 `scripts/ingest_check.py` 的硬规则检查

只有本次确实修改了 `wiki/` 且硬规则检查通过，才允许追加 `WIKI-LOG.md` 并真实写入 `wiki/`。如果本次没有改 `wiki/`，就不要写 log；如果检查不通过，本次 `ingest` 直接视为失败，不追加 log，也不落盘真实 `wiki/` 修改。

### `lint`（TBD）

周期性仓库检查指令（维护使用）

- 如果仓库目录结构发生变动，或新增了全局脚本 / 模板，需要通过 `agent change` 同步更新 `AGENTS.md` 中的仓库目录结构说明。
- 如果新增 `raw/` 一级子目录，必须先补齐对应的 ingest 规则；规则没定死之前，不允许 ingest。
# 一个案例
- 从空模板（row/和wiki/为空文件）开始的一次需求开发对话，尝试了一下有没有问题，还有许多需要补充改进的地方：

![](https://bytedance.larkoffice.com/space/api/box/stream/download/asynccode/?code=Yzk3YzJkODI2YWVlMDI5MjdjNDBlOWMwZmQ5MDk1MzNfZ0F5NkFpZzYyYmZCUjQ3b2dPOTFFVXFXRVFmdVU0N3hfVG9rZW46Skk4d2IxeXZzb2dUSkZ4N1F5cGxNRnprZ2tlXzE3ODQwODMxMjc6MTc4NDA4NjcyN19WNA&add_watermark=true&scene_type=CCM&add_watermark=true&scene_type=CCM)

![](https://bytedance.larkoffice.com/space/api/box/stream/download/asynccode/?code=MDI4OGUwMzEwMjg4ZDZmYzdlZTk3NjM3YmU1YWUxOGVfd3hVRUFuNmI4SjNYT1EzaG9jTGltcmNBOE1pa1gyQVlfVG9rZW46V0N5MGJWOExNb1N5UEN4SU1OUmw4Q01JZ1NoXzE3ODQwODMxMjc6MTc4NDA4NjcyN19WNA&add_watermark=true&scene_type=CCM&add_watermark=true&scene_type=CCM)

- agent会先停下来确认业务方向，并确认只修改一个业务的wiki，本次知识编译内容如下（这边可能会需要一些时间，因为ingest规则需要严格，不能脏了知识库）：

![](https://bytedance.larkoffice.com/space/api/box/stream/download/asynccode/?code=MTIxOWQ2NTQ5NjIxYTc0YjAzMGQ5ZmNmMmY2NjBlYmFfTWlLODFISEJGYjYyMllVWFNsbmMzanIwY2UyUWNWTVZfVG9rZW46THRCcGJUSFY1b0RIYmR4bXNkaGwySnBXZ2xnXzE3ODQwODMxMjc6MTc4NDA4NjcyN19WNA&add_watermark=true&scene_type=CCM&add_watermark=true&scene_type=CCM)

检查生成的知识和链接以及log文档
