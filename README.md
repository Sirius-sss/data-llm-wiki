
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

### 一次 ingest 需求流程

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryTextColor": "#263238", "lineColor": "#9aa4b2", "background": "#ffffff"}}}%%
flowchart TD
    A["用户明确发起 ingest"]:::start --> B{"是否能判定唯一 business"}:::decide
    B -->|否| B1["先澄清业务方向<br/>不写 wiki"]:::fix
    B -->|是| C["回答两个问题并选择最小必要 raw 证据集<br/>为什么写这页<br/>为什么落这个业务和分类"]:::raw

    C --> D1["raw/code<br/>SQL / task config / DDL / repo fragment"]:::raw
    C --> D2["raw/references<br/>平台查询 / 人工调查 / 流程记录"]:::raw
    C --> D3["raw/prds 或 raw/onepagers<br/>需求意图 / 背景范围"]:::raw
    C --> D4["编译证据补充<br/>平台只读查询 / 既有 wiki 对照"]:::raw

    D1 --> F{"按 template 判断要写 / 更新的 wiki 页"}:::decide
    D2 --> F
    D3 --> F
    D4 --> F

    F -->|业务入口 / 导航| T["topics"]:::wiki
    F -->|稳定事实资产| TB["tables"]:::wiki
    F -->|指标定义 / 口径| M["metrics"]:::wiki
    F -->|过滤 / 分组 / 枚举| Dim["dimensions"]:::wiki
    F -->|消费数据集| DS["datasets"]:::wiki
    F -->|血缘 / 调度 / 同步| P["pipelines"]:::wiki
    F -->|排障 / 开发 / 审查方法| PB["playbooks"]:::wiki

    T --> G["写入 wiki/&lt;business&gt;/...<br/>正文只保留可复用结论"]:::wiki
    TB --> G
    M --> G
    Dim --> G
    DS --> G
    P --> G
    PB --> G

    G --> H["在 wiki 页回链 raw evidence<br/>补齐相关页面互链"]:::link
    H --> I["追加 WIKI-LOG.md<br/>记录来源 / 修改 / 原因"]:::log
    I --> J["运行 scripts/ingest_check.py<br/>传入本次触达路径"]:::check
    J -->|通过| OK["ingest 闭环完成"]:::done
    J -->|失败| Fix["补 evidence / 修链接 / 修分类后重跑"]:::fix
    Fix --> J

classDef start fill:#f7f7f7,stroke:#8f9aa8,color:#263238;
classDef decide fill:#fff8df,stroke:#dfc56f,color:#4f4218;
classDef collect fill:#f1f5f9,stroke:#b8c0cc,color:#263238;
classDef source fill:#f8fbff,stroke:#bdd4ea,color:#27496b;
classDef raw fill:#eaf4ff,stroke:#9cc3e6,color:#214768;
classDef wiki fill:#edf8f1,stroke:#a9d6b8,color:#25543a;
classDef link fill:#f5efff,stroke:#c9b6e4,color:#49335f;
classDef log fill:#fff3e6,stroke:#e9bd8a,color:#5c3b1f;
classDef check fill:#f1f5f9,stroke:#9aa4b2,color:#263238;
classDef done fill:#edf8f1,stroke:#79bf90,color:#25543a;
classDef fix fill:#fff0f0,stroke:#e3aaa7,color:#6b2c2c;
```


```text
data-llm-wiki/
├── README.md
├── AGENTS.md
├── WIKI-LOG.md
├── skills/
│   ├── INDEX.md
│   ├── diff-show/
│   │   ├── SKILL.md
│   │   ├── agents/
│   │   ├── memory/
│   │   └── references/
│   └── grilling/
│       ├── SKILL.md
│       ├── agents/
│       ├── memory/
│       └── references/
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
│   ├── ingest_check.py
│   └── inite_business.py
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
- `skills/<skill-name>/agents/`：记录这个 skill 可调用或参考的 agent 角色说明。
- `skills/<skill-name>/memory/`：记录这个 skill 沉淀的长期偏好、坑点或上下文。
- `skills/<skill-name>/references/`：记录这个 skill 的真实执行拆解、注意事项和可复用参考。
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
bytedcli：
	bytedance-aeolus
	bytedance-dorado
	bytedance-hive
	`lark docs fetch`lark相关的工具

## 请用命令和 Agent 对话

### `inite`

`inite` 用来初始化新的 `wiki/<business>/` 子 wiki，例如后续新增 `app` 方向时，由 Agent 运行：

```bash
python3 scripts/inite_business.py app
```

脚本会创建固定的 `topics / tables / metrics / dimensions / datasets / pipelines / playbooks` 子目录，并执行 `git add wiki/<business>`。如果业务目录已存在，默认失败；确认只是补齐缺失目录时才使用 `--allow-existing`。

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

- 执行前必澄清业务方向 `<business>`
- 一次 `ingest` 只允许动一个业务方向
- `ingest` 过程会触发 `WIKI-LOG.md` 追加
- `ingest` 过程会触发 `scripts/ingest_check.py` 的硬规则检查；该检查只要求用于 ingest，普通查询、import 或模板 / 脚本 / 文档维护不需要跑
- `scripts/ingest_check.py` 检查通过后会在项目内保存本次 ingest 的可回滚版本；如果审查后需要完整回退，可对 Agent 发出 `ingest roll back`，其他情况下不要随意回滚，避免覆盖后续人工微调


只有本次确实修改了 `wiki/` 且硬规则检查通过，才允许追加 `WIKI-LOG.md` 并真实写入 `wiki/`。如果本次没有改 `wiki/`，就不要写 log；如果检查不通过，本次 `ingest` 直接视为失败，不追加 log，也不落盘真实 `wiki/` 修改。检查通过后需要告知用户已保存可回滚版本；如果用户明确要求 `ingest roll back`，Agent 才能调用最近一次保存版本做完整回退。

### `lint`（TBD）

周期性仓库检查指令（维护使用）

- 如果仓库目录结构发生变动，或新增了全局脚本 / 模板，需要通过 `agent change` 同步更新 `AGENTS.md` 中的仓库目录结构说明。
- 如果新增 `raw/` 一级子目录，必须先补齐对应的 ingest 规则；规则没定死之前，不允许 ingest。
