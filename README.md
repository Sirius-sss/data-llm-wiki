
# 快速了解

## 为什么要有这个仓库

不同角色使用这个仓库：

- PM：直接用 `wiki/` 查指标定义、口径边界、相关表、相关数据集，不需要自己重读原始材料。
- DS：直接用 `wiki/` 找 canonical table、可复用 metric、上下游 lineage 和分析路径，避免拿错表或误读口径。
- DE：把新增事实先放进 `raw/`，再基于证据和开发场景编译到 `wiki/`；`wiki/` 的维护和修改只由 DE 负责。
- Agent：默认先路由到 `wiki/` 回答问题，只有编译页缺失或质量不够时才回退到 `raw/`。

## 这个仓库是什么

`data-llm-wiki` 采用两层模型：

- `raw/` ：共享证据层。
- `wiki/<business>/` ：编译后的知识层。
- `template/` ：编译模板和日志模板。
- `skills/` ：用户私有技能目录，按 `atomic/` 和 `workflows/` 分层维护。
- `scripts/` ：导入、检查和维护脚本目录。

### 目前提供的Skills

Skill 文件按职责分两类存储：

- `skills/atomic/`：可被 workflow 复用的原子能力，只处理单一边界，例如澄清、diff 展示。
- `skills/workflows/`：面向完整场景的编排流程，可以调用 atomic skill，并负责 import / ingest 前后的边界控制。

Atomic skills：

- `grilling`：用于在执行 import / ingest / 规则修改前逐个澄清阻塞问题，确认边界后再继续。
- `diff-show`：用于把两份文本、代码或文档内容转成 Codex 原生 diff，方便审查差异。
- `datapi-metadata-query`：用户明确提出 DataPi 查询或核对需求时，自动提供指标、维度、别名、adlog 元数据及真实口径的只读查询。

Workflow skills：

- `workflow-dataset-to-fields`：用于导出 Aeolus dataset 的全量字段、维度 / 指标角色和字段库存热度，并在用户确认后支持继续 ingest。
- `workflow-dataset-to-fields-from-log`：用于基于 Aeolus 字段查询日志 PV/UV ingest 4 个 Search 流量数据集字段，并按 core / other 与维护类型分类。
- `workflow-table-to-fields`：用于导出 Coral / Hive 表字段、分区字段和字段使用热度，并在用户确认后支持继续 ingest。
- `workflow-tech-design`：用于围绕 KDB 开发需求进行澄清、起草和修订 tech design 文档。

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

# 开始使用

## 使用前

只阅读 `wiki/` 内容时，不需要安装本地脚本或数据平台 CLI；能打开仓库和相关飞书链接即可。只有需要执行 `import / ingest`、导出字段表、补平台证据或维护仓库时，才需要准备 Data ADK / CLI 环境和对应权限。

### 工具准备（仅开发 / 维护需要）

| 工具         | 用途                   | 需要能访问的能力                                                                                                                                |
| ---------- | -------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `bytedcli` | 统一访问数据平台和内部搜索能力。     | `aeolus`、`coral`、`hive`、`dorado`、`oceanus`、`insearch`；跨区同步 / DECC 链路需要 `decc`。                                                          |
| `lark-cli` | 读写飞书文档、wiki、表格和云盘文件。 | `docs` / `docx`、`wiki`、`drive`、`sheets`；字段表 workflow 至少需要 `drive +inspect`、`sheets +workbook-info`、`sheets +csv-get`、`sheets +csv-put`。 |
| `python3`  | 执行本仓库维护脚本。           | `scripts/ingest_check.py`、`scripts/dataset_field_check.py` 等。                                                                           |
| `curl`     | 只读访问 DataPi 元数据接口。     | `datapi-metadata-query` 仅允许调用技能内登记的 DataPi 只读 endpoint。                                                                        |
| `node`     | 导出 Aeolus 字段热度。      | `scripts/export_aeolus_field_heat.mjs`。                                                                                                 |

### 平台权限（按需）

| 平台 / 能力          | 什么时候需要                                               |
| ---------------- | ---------------------------------------------------- |
| Aeolus / DataHub | ingest dataset、dataset 字段、消费层字段表达式、白皮书和模型关系。         |
| Coral / Hive     | ingest table、字段、DDL、分区、lineage、producer task。        |
| Dorado / Oceanus | ingest pipeline、生产任务、SQL、调度依赖、baseline、同步 / 传输任务。    |
| DataPi           | 补充官方指标 / 维度定义、owner、口径和适用范围。                         |
| insearch / 飞书搜索  | 查内部 FAQ、DataHub 白皮书、工具文档、历史说明。                       |
| DECC             | 查跨机房同步、DES-HDFS outbound、transfer job、channel 和工单信息。 |

### 安装和校验步骤

1. 通过 Data ADK 安装 `bytedcli` 和本仓库需要的数据平台插件 / domain。安装文档可在飞书或内部搜索中查 `Data ADK bytedcli install`、`dleap CLI`、`bytedcli aeolus dorado coral oceanus`。[安装指南](https://bytedance.sg.larkoffice.com/docx/WrsedSTw1ozIvoxQij9lVRFjg6f)
2. 安装并登录 `lark-cli`，确保可以访问飞书 wiki / doc / drive / sheets。安装文档可在飞书或内部搜索中查 `lark-cli install`、`lark-cli sheets csv-put`、`lark docs fetch`。[安装指南](https://bytedance.larkoffice.com/docx/PxZadXlz2o4mCmxjAvfc30H3nQg)
3. 校验 `bytedcli`：
```bash
bytedcli --json auth status
bytedcli aeolus --help
bytedcli coral --help
bytedcli hive --help
bytedcli dorado --help
bytedcli oceanus --help
bytedcli insearch --help

lark-cli --help
lark-cli drive --help
lark-cli sheets --help
lark-cli docs --help

python3 --version
curl --version
node --version
python3 scripts/ingest_check.py --help
```

## 请用命令和 Agent 对话

### `inite`

`inite` 用来初始化新业务方向的 `wiki/<business>/` 子 wiki，例如后续新增 `app` 方向时，由 Agent 运行：

```bash
python3 scripts/inite_business.py app
```

### `import`

`import` 的作用是把新信息先放进 `raw/`，而不是直接改 `wiki/`。

- 背景概览、系统摘要：放 `raw/onepagers/`
- PRD、设计意图：放 `raw/prds/`
- 流程、工具用法、设计分析、外部参考：放 `raw/references/`
- 开发脚本、代码：放 `raw/code/`

示例：

- `import 这份广告过滤 PRD，放到 raw/prds/`
- `import 这份 Data ADK 使用说明，放到 raw/references/`

### `ingest`

`ingest` 的作用是把已经进入 `raw/` 的材料编译成 `wiki/<business>/...` 页面。也是唯一允许修改 `wiki/` 的入口。

- 执行前必澄清业务方向 `<business>`
- 一次 `ingest` 只允许动一个业务方向
- `ingest` 过程会触发 `WIKI-LOG.md` 追加
- `ingest` 过程会触发 `scripts/ingest_check.py` 的硬规则检查；该检查只要求用于 ingest，普通查询、import 或模板 / 脚本 / 文档维护不需要跑
- `scripts/ingest_check.py` 检查通过后会在项目内保存本次 ingest 的可回滚版本；如果审查后需要完整回退，可对 Agent 发出 `ingest roll back`

### `lint`（TBD）

周期性仓库检查指令（维护使用）

- 如果仓库目录结构发生变动，或新增了全局脚本 / 模板，需要通过 `agent change：...（具体修改内容）...` 同步更新 `AGENTS.md` 中的仓库目录结构说明。

# 当前仓库内容包含

当前 `wiki/` 已覆盖 `search` 业务方向，共 `2792` 个编译页面，约 `206,756` 行内容。

| 内容类型 | 页面数 | 说明 |
|---|---:|---|
| `metrics` | 2109 | Search 相关指标字段页，包含基础公共指标、局部指标、同名字段差异、来源 dataset / table 和 raw 证据链接。 |
| `dimensions` | 626 | Search 相关维度字段页，包含公共大维度、共享核心维度、局部维度、取值口径、适用范围和字段差异。 |
| `tables` | 33 | Search 相关底表 / 维表页面，覆盖表描述、分区、开发任务入口、上下游和关联 dataset。 |
| `datasets` | 12 | Search 相关 Aeolus / DataHub dataset 页面，覆盖数据集信息、模型关系、底表依赖、业务场景和证据。 |
| `pipelines` | 12 | Search 相关生产链路页面，覆盖 dataset / table 的血缘、调度、基线、同步和 caveat。 |

指标和维度当前分层如下：

| 分层目录 | 页面数 |
|---|---:|
| `wiki/search/metrics/core/` | 672 |
| `wiki/search/metrics/other/` | 1437 |
| `wiki/search/dimensions/core/` | 176 |
| `wiki/search/dimensions/other/` | 450 |

字段维护类型当前覆盖如下：

| 维护类型 tag | 页面数 |
|---|---:|
| `foundation` | 174 |
| `local` | 2379 |
| `shared_core` | 174 |
| `public_large` | 8 |

除 `wiki/` 外，仓库还包含 `raw/` 下的原始证据、`template/` 下的页面模板和 `skills/` 下的 atomic / workflow 技能说明。
