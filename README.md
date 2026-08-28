
# 快速了解项目仓库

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

## 仓库使用前

### 仓库维护依赖（仅开发 / 维护需要）

| 工具         | 用途                   | 需要能访问的能力                                                                                                                           |
| ---------- | -------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `bytedcli` | 统一访问数据平台和内部搜索能力。     | `aeolus`、`coral`、`hive`、`dorado`、`oceanus`、`insearch`；跨区同步 / DECC 链路需要 `decc`。                                                     |
| `lark-cli` | 读写飞书文档、wiki、表格和云盘文件。 | `docs` / `docx`、`wiki`、`drive`、`sheets`；字段表导出和维护至少需要 `drive +inspect`、`sheets +workbook-info`、`sheets +csv-get`、`sheets +csv-put`。 |
| `python3`  | 执行本仓库维护脚本。           | `scripts/ingest_check.py`、`scripts/dataset_field_check.py` 等。                                                                      |
| `curl`     | 只读访问 DataPi 元数据接口。   | 仅用于调用已登记的 DataPi 只读 endpoint。                                                                                                      |
| `node`     | 导出 Aeolus 字段热度。      | `scripts/export_aeolus_field_heat.mjs`。                                                                                            |

### 平台权限（按需）

| 平台 / 能力          | 什么时候需要                                               |
| ---------------- | ---------------------------------------------------- |
| Aeolus / DataHub | ingest dataset、dataset 字段、消费层字段表达式、白皮书和模型关系。         |
| Coral / Hive     | ingest table、字段、DDL、分区、lineage、producer task。        |
| Dorado / Oceanus | ingest pipeline、生产任务、SQL、调度依赖、baseline、同步 / 传输任务。    |
| DataPi           | 补充官方指标 / 维度定义、owner、口径和适用范围。                         |
| insearch / 飞书搜索  | 查内部 FAQ、DataHub 白皮书、工具文档、历史说明。                       |
| DECC             | 查跨机房同步、DES-HDFS outbound、transfer job、channel 和工单信息。 |

### 仓库维护环境校验

1. 通过 Data ADK 安装 `bytedcli` 和本仓库需要的数据平台插件 / domain。安装文档可在飞书或内部搜索中查 `Data ADK bytedcli install`、`dleap CLI`、`bytedcli aeolus dorado coral oceanus`。[安装指南](https://bytedance.sg.larkoffice.com/docx/WrsedSTw1ozIvoxQij9lVRFjg6f)
2. 安装并登录 `lark-cli`，确保可以访问飞书 wiki / doc / drive / sheets。安装文档可在飞书或内部搜索中查 `lark-cli install`、`lark-cli sheets csv-put`、`lark docs fetch`。[安装指南](https://bytedance.larkoffice.com/docx/PxZadXlz2o4mCmxjAvfc30H3nQg)
3. 校验仓库维护命令：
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

## 请使用指令与Agent对话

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

## 当前仓库内容页面包含

当前 `wiki/` 已覆盖 `search` 业务方向，共 `2792` 个编译页面，约 `206,756` 行内容。

| 内容类型         |  页面数 | 说明                                                                 |     |
| ------------ | ---: | ------------------------------------------------------------------ | --- |
| `metrics`    | 2109 | Search 相关指标字段页，包含基础公共指标、局部指标、同名字段差异、来源 dataset / table 和 raw 证据链接。 |     |
| `dimensions` |  626 | Search 相关维度字段页，包含公共大维度、共享核心维度、局部维度、取值口径、适用范围和字段差异。                 |     |
| `tables`     |   33 | Search 相关底表 / 维表页面，覆盖表描述、分区、开发任务入口、上下游和关联 dataset。                 |     |
| `datasets`   |   12 | Search 相关 Aeolus / DataHub dataset 页面，覆盖数据集信息、模型关系、底表依赖、业务场景和证据。   |     |
| `pipelines`  |   12 | Search 相关生产链路页面，覆盖 dataset / table 的血缘、调度、基线、同步和 caveat。           |     |

# 快速了解项目工具


## 安装 / 刷新项目 Skills 到本地（适用codex）

```bash
python3 scripts/install_skills.py --list
python3 scripts/install_skills.py --target ~/.agents/skills --force
```

如果只是修改已有 skill 文件内容，不需要重新安装软链；只有新增、删除或改名 skill 目录时才需要重新运行 `scripts/install_skills.py --force`。

## Atomic Skills清单

| Skill                                  | Trigger                                                                                                                                                                                                                                                                        | File                                                                                                                       | 描述                                                                                                |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `grilling`                             | A higher-level project skill has unresolved blocking P0 decisions and needs one concise user question round.                                                                                                                                                                   | [skills/atomic/grilling/SKILL.md](skills/atomic/grilling/SKILL.md)                                                         | 轻量 P0 提问器；只负责区分已知事实和用户必须回答的问题，把当前阻塞项组成一轮 checklist 式问题后停止。                                        |
| `diff-show`                            | The user explicitly asks for `diff-show`, or asks to see the diff between two text/code/document files or pasted text/code blocks.                                                                                                                                             | [skills/atomic/diff-show/SKILL.md](skills/atomic/diff-show/SKILL.md)                                                       | 用来展示两个文本、代码或文档片段的 Codex 原生 diff；当用户明确要比较两个文件或两段粘贴内容时使用。                                           |
| `datapi-metadata-query`                | The user explicitly invokes it, a higher-level project skill calls it, or the user clearly asks to query or verify DataPi fields, metrics, dimensions, aliases, adlog metadata, lineage, or real expressions; ordinary DataPi mentions without query intent do not trigger it. | [skills/atomic/datapi-metadata-query/SKILL.md](skills/atomic/datapi-metadata-query/SKILL.md)                               | 用来只读查询 DataPi 指标、维度、别名、adlog 和真实表达式；当用户要核对 DataPi 字段、口径、ID、血缘或生成逻辑时使用。                            |
| `common-dimension-definition`          | The user explicitly invokes it, a higher-level project skill calls it, or the user asks to query Datapi common dimension candidates, distinguish single vs. multi-candidate dimensions, or prepare dimension semantic evidence for wiki ingest.                                  | [skills/atomic/common-dimension-definition/SKILL.md](skills/atomic/common-dimension-definition/SKILL.md)                   | 用来只读查询 Datapi 通用维度候选并按业务方向 / 表类型保守筛选；调用前必须配置 `SOURCE_TABLE_WORKFLOW_API_KEY`，该 Dify app key 需要找 owner 获取，禁止写入 git。 |
| `ncmd-dw-code-review`                  | The user explicitly invokes `ncmd-dw-code-review`, asks for NCMD/data-warehouse code review, or asks to check Hive SQL, DDL, Dorado task changes, field/metric naming, metadata, SLA, baseline, monitoring, backfill, or layered modeling risks.                               | [skills/atomic/ncmd-dw-code-review/SKILL.md](skills/atomic/ncmd-dw-code-review/SKILL.md)                                   | 用来按 NCMD 数仓研发规范做上线前审查；当用户要 review Hive SQL、DDL、Dorado 任务、字段命名、SLA、监控、回刷或分层建模风险时使用。                |
| `dorado-backfill-audit`                | The user explicitly invokes `dorado-backfill-audit`, asks whether Dorado/DataLeap backfill can run, why instances are missing or blocked, whether upstream tasks/partitions are ready, or whether cross-region and multi-DC backfill order is satisfied.                       | [skills/atomic/dorado-backfill-audit/SKILL.md](skills/atomic/dorado-backfill-audit/SKILL.md)                               | 用来只读审计 Dorado 回溯条件、实例覆盖、上游依赖、跨机房顺序和目标分区可读性；当用户要判断补数/回刷能否执行或定位阻断日期时使用。                             |
| `pipeline-painting`                    | The user explicitly invokes `pipeline-painting`, asks to draw a pipeline/data lineage graph, or a project template needs a reusable bloodline diagram method for Mermaid `flowchart TD`.                                                                                       | [skills/atomic/pipeline-painting/SKILL.md](skills/atomic/pipeline-painting/SKILL.md)                                       | 用来绘制数据生产血缘图；当用户要单独画 pipeline lineage，或 pipeline template 需要生成 `## 血缘图` 时使用。                       |
| `eval-develop-recording`               | The user asks to record a completed development test case, evaluate Agent development results, fill the fixed 需求测试表, or explicitly use the legacy tracking-sheet format.                                                                                              | [skills/atomic/eval-develop-recording/SKILL.md](skills/atomic/eval-develop-recording/SKILL.md)                             | 统一记录 Agent 开发测试案例与效果评估；默认使用固定需求测试表，显式要求旧表格式时兼容原跟踪表，均先草稿确认再写入。                         |
| `eval-prd-dev-items`                   | The user gives a PRD and asks to 拆解开发项、填写需求开发项或追加字段级开发项。                                                                                                                                     | [skills/atomic/eval-prd-dev-items/SKILL.md](skills/atomic/eval-prd-dev-items/SKILL.md)                                     | 原子化拆解当前 PRD 中明确需要开发的指标、维度或字段，用户确认完整草稿后再追加到固定需求开发项表。                                               |
| `g1-demand-analysis-and-clarification` | The user explicitly invokes it, or `workflow-agent-development` needs the pre-Tech-Design demand analysis and required confirmation items from PRD/wiki/raw/platform evidence.                                                                                                 | [skills/atomic/g1-demand-analysis-and-clarification/SKILL.md](skills/atomic/g1-demand-analysis-and-clarification/SKILL.md) | 用来在 Tech Design 前基于 wiki 和证据分析需求类型、目标资产、指标维度路径、链路覆盖、数据来源和业务方向，并输出必要确认项与 grilling 合同清单。            |
| `g2-tech-design`                       | The user explicitly asks for online Tech Design work, or `workflow-agent-development` needs the online Tech Design drafting/review step after demand analysis is confirmed.                                                                                                    | [skills/atomic/g2-tech-design/SKILL.md](skills/atomic/g2-tech-design/SKILL.md)                                             | 用来撰写、更新、审查或改进线上 Search Ads 数据平台 Tech Design；作为 atomic skill 不内部调用 grilling，未确认 P0 返回给外层 workflow。 |

## Workflow Skills清单

| Skill                                 | Trigger                                                                                                                                                                                                      | File                                                                                                                           | 描述                                                                                                                                                              |
| ------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `workflow-wiki-dataset-to-fields`          | The user explicitly asks for `workflow-wiki-dataset-to-fields`, dataset field heat, hot dimensions, an Aeolus dataset field inventory, or the legacy name `dataset-field-check`.                                  | [skills/workflows/workflow-wiki-dataset-to-fields/SKILL.md](skills/workflows/workflow-wiki-dataset-to-fields/SKILL.md)                   | 用来导出单个 Aeolus 数据集的字段清单、角色、表达式、描述和热度；当用户要看数据集字段热度、热门维度或字段盘点时使用。                                                                                                  |
| `workflow-wiki-dataset-to-fields-from-log` | The user explicitly asks for `workflow-wiki-dataset-to-fields-from-log`, log-based dataset field PV/UV, or field ingest/classification for the four Search traffic datasets from the Aeolus usage log sheet.      | [skills/workflows/workflow-wiki-dataset-to-fields-from-log/SKILL.md](skills/workflows/workflow-wiki-dataset-to-fields-from-log/SKILL.md) | 用来基于 Aeolus 使用日志里的字段 PV/UV 做字段分类和差异报告；当用户要处理四个 Search traffic 数据集的日志版字段热度或 ingest 前分类时使用。                                                                       |
| `workflow-wiki-table-to-fields`            | The user explicitly asks for `workflow-wiki-table-to-fields`, Coral/Hive table field heat, schema inventory, or table field usage signals.                                                                        | [skills/workflows/workflow-wiki-table-to-fields/SKILL.md](skills/workflows/workflow-wiki-table-to-fields/SKILL.md)                       | 用来导出单个 Coral/Hive 表的字段清单、分区字段、注释、AI 描述和字段热度；当用户要看表 schema、字段使用热度或表字段盘点时使用。                                                                                      |
| `workflow-agent-development`                | The user explicitly invokes `workflow-agent-development`, or wants the development workflow that runs registered atomic skills for demand analysis, conditional grilling, and online Tech Design while maintaining state. | [skills/workflows/workflow-agent-development/SKILL.md](skills/workflows/workflow-agent-development/SKILL.md)                               | 当前开发 workflow 编排器；当前 registry 会执行 `g1-demand-analysis-and-clarification`，必要时执行 `grilling` 问阻塞 P0，再执行线上 `g2-tech-design`，并通过本地 CLI 维护 `requirement/<需求名>/state.json`。 |

## `workflow-agent-development` 重点说明

`workflow-agent-development` 是开发需求的主入口，当前只跑到 g2-Tech Design。它会负责维护开发目录 `requirement/<需求名>/state.json`。直接唤起适用/workflow-agent-development进行开发即可。G2 阶段只用于线上 Tech Design 写入 / 更新；目标文档、写入授权、作者、reviewer / owner 等 P0 未闭合时，必须先通过 `grilling` 统一询问并暂停。

| Gate                                   | 做什么                                                                  | 主要产物                                                                        |
| -------------------------------------- | -------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| `g0-workspace-init`                    | 初始化需求工作区，读取当前状态。                                                     | `requirement/<需求名>/state.json`（后续更新）                   |
| `g1-demand-analysis-and-clarification` | 基于 PRD / wiki / raw / 平台证据做需求分析，先给用户一个简单 checklist；详细证据和过程确认项放在文档后面。 | `requirement/<需求名>/demand-analysis-checklist.md`       |
| `g2-tech-design`                       | G1 通过或用户确认后，先闭合线上 Tech Design P0，再按 simple 模板写入线上 Tech Design。                          | `requirement/<需求名>/开发文档-<topic-slug>-codex.md`以及线上 Tech Design 链接 |

### 新增注册原子 skill 

如果后续要把新的原子 skill 加到开发流程里，先创建 `skills/atomic/<skill-name>/SKILL.md`，再用 `register-skill` 写入 `workflow-agent-development` registry：

```bash
python3 skills/workflows/workflow-agent-development/scripts/workflow_development.py register-skill \
  --name g3-implementation-plan \
  --stage G3 \
  --after g2-tech-design \
  --description 'Create an implementation plan after Tech Design is ready'
```

注册后再在 `workflow-agent-development` 的流程说明里补充这个 gate 的进入条件、主要动作和产物。

# 当前目录结构及简单说明

```text
.
├── AGENTS.md --wiki agent，使用指令更新和维护wiki
├── README.md
├── WIKI-LOG.md --wiki修改日志
├── requirement/ --workflow-agent-development自动生成
│   └── <需求名>/
│       ├── state.json
│       ├── demand-analysis-checklist.md
│       └── 开发文档-<topic-slug>-codex.md
├── raw/ --wiki原始证据
├── scripts/ --项目全局脚本
├── skills/ --项目工具（详情见上表，与wiki强相关的进行标注）
│   ├── INDEX.md
│   ├── atomic/
│   │   ├── datapi-metadata-query/
│   │   ├── diff-show/
│   │   ├── dorado-backfill-audit/
│   │   ├── eval-develop-recording/
│   │   ├── eval-prd-dev-items/
│   │   ├── g1-demand-analysis-and-clarification/
│   │   ├── g2-tech-design/ --（如有wiki会探索wiki+扫描/playbook，否则生成效果不佳）
│   │   ├── grilling/
│   │   ├── ncmd-dw-code-review/
│   │   └── pipeline-painting/
│   └── workflows/
│       ├── workflow-wiki-dataset-to-fields/
│       ├── workflow-wiki-dataset-to-fields-from-log/
│       ├── workflow-agent-development/
│       └── workflow-wiki-table-to-fields/
├── template/ --wiki页面模板和生成规则
└── wiki/ --经过编译的知识（建议playbook进行ingest）


## 最近更新

- Skill 命名已整理：wiki 资料采集类 workflow 统一使用 `workflow-wiki-*` 前缀；开发需求编排入口改为 `workflow-agent-development`。
- PRD 开发项拆解已从 workflow 调整为 atomic skill：`eval-prd-dev-items`；Agent 开发测试记录统一为 `eval-develop-recording`。
- `pipeline-painting`、Tech Design 血缘图和 `template/pipeline-template.md` 已统一画法：机房同步只画一个写明 `3机房 + 同步任务` 的同步承载节点；只有新增数据资产用淡蓝色，存量修改资产用橙色，其他上下文资产用灰色。
- `scripts/install_skills.py --force` 会刷新项目 skill 软链，并清理指向本项目的旧 skill 软链；新增、删除或改名 skill 目录后需要重新运行。
- `common-dimension-definition` 查询 Datapi 通用维度候选前需要配置 Dify API key；key 不写入 git，需要找 owner 获取后通过本地环境变量或 ignored 的 `.env.local` 配置。