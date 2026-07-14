# Data ADK 用户指南

- source: https://bytedance.sg.larkoffice.com/docx/WrsedSTw1ozIvoxQij9lVRFjg6f
- imported_at: 2026-07-10
- imported_by: Codex
- import_reason: 用户要求导入到当前 data-llm-wiki 的 `raw/references/`，作为后续数据开发工具链判断依据

> **Data ADK** — 数仓工程师的 AI 能力工具包
>
> 让每个 Agent 秒变数仓专家，懂数仓、能排障、会巡检。

## 什么是 Data ADK

**Data ADK（Agent Development Kit）是数据研发场景的 AI 能力装配平台。它将 Skills、MCP、Hooks、模型和知识库统一注入 Trae / Claude / Codex，让通用 AI 快速具备查数、开发、排障、分析和知识问答能力。**

**5 分钟内拥有一个生产级 AI 工程环境** — 这是它的核心承诺。

### 它解决什么问题

- 多工具反复配置：换一个 Agent（Claude / Codex / Trae / Coco）就要重写一遍 Skill / MCP / Hook 配置
- 能力来源散乱：Skills 分散在 engine_build_skills、dleap-cli、bytedcli、Skills 市场、本地目录
- 团队规范难落地：新人不知道该装哪些 Skill、依赖哪个 CLI、Hook 怎么配
- 环境 / 鉴权链路长：ByteSSO、bnpm 源、模型网关、git 凭证很容易卡住
- 数仓知识 AI 用不上：Runbook、SQL 方言、错误目录、领域规范躺在 wiki / Git 里，AI 看不到
- PM / DS / 业务方零门槛：不懂原理，也想用 AI 查表、跑 SQL、分析实验
- 配备丰富的数据组件 Skills，让常用数据平台能力更像可视化操作

### 场景

场景：数据开发、数据分析、找知识。

## 快速开始

### 前置：一键安装 Data ADK

```bash
bash -c "$(curl -L https://tt-dp-competition.tos-ap-southeast-1.bytepluses.com/dataadk_app_install.sh)"

# 确认安装成功
data-adk --version
```

也可以通过内部 npm 源全局安装：

```bash
npm install -g @byted/data-adk@latest --registry=https://bnpm.byted.org
```

### 方式一：一键启动 Agent

```bash
mkdir my_project && cd my_project
data-adk code -t traecli -p engine-build-skills,byted-cli
```

延伸示例：

```bash
data-adk code -t claude -p engine-build-skills,byted-cli-collection
data-adk code -t traecli
data-adk code -t traecli -a "-c permission_mode=bypass_permissions"
data-adk code -t traecli -a "-c model.name=Doubao-Seed-2.0-Code"
```

### 方式二：引导式初始化

```bash
mkdir my_project && cd my_project
data-adk init .
data-adk code -t traecli
```

## 使用场景示例

文档给出的示例说明：Data ADK 不是一个单点工具，而是一个把多个 skill 组合起来的安装和启动层。

### 开发运维类示例

- `/hive-add-column-propagation`
  - 在 sg 机房给 Hive 表新增维度字段时，给出整体回溯和变更方案
- `/dw-hive-sql-review`
  - 对 Dorado 任务进行 SQL 审查
- `/hive-column-lineage-tracer`
  - 对 Hive 表字段做口径溯源
- 不指定 skill，让模型自主决策
  - 分析上游哪个任务耗时
  - 分析某分区未就绪原因
- `/manta-data-quality-hub`
  - 创建对比任务做表间数据质量对比
- `/flinksql-dorado-prd-builder`
  - 从需求文档自动生成 FlinkSQL Dorado 任务

### 查数分析类示例

- `/bytedance-aeolus`
  - 查询 Aeolus 图表与趋势，并做异常分析
- `/libra-skill`
  - 分析实验与指标组效果
- `/tea-query`
  - 做 TEA 事件与转化分析

## 命令速查

### 项目管理

```bash
data-adk init
data-adk code -t claude
data-adk sync . --force --no-cache
data-adk sync . --update-skills-all
data-adk cache clear --all
```

### Skill 管理

#### 从 Git 仓库安装

```bash
data-adk skill add code.byted.org/dp/engine_build_skills dw-hive-sql-review
data-adk skill add code.byted.org/dp/engine_build_skills@dw-hive-sql-review
data-adk skill add code.byted.org/dp/engine_build_skills dw-hive-sql-review hive-column-lineage-tracer
data-adk skill add code.byted.org/dp/engine_build_skills --all
data-adk skill add code.byted.org/dp/engine_build_skills --all -b master
```

#### 从 Skills 市场安装

```bash
data-adk skill search "tea"
data-adk skill add skills.byted.org/default/public@tea-open-api
data-adk skill collection add iYrkTRRY -a trae
```

#### 从本地目录安装

```bash
data-adk skill add --local ~/Downloads/local-skills/skill_A
data-adk skill add --local ~/Downloads/local-skills --all
```

#### 查看与移除

```bash
data-adk skill list
data-adk skill remove <name>
```

### 知识库装载

#### 装载远端 git 知识库

```bash
data-adk knowledge add code.byted.org/<org>/<repo>
data-adk knowledge add code.byted.org/<org>/<repo> -b dev
data-adk knowledge list
data-adk knowledge remove <name>
data-adk sync
```

#### 本地知识库构建

```bash
data-adk skill add code.byted.org/dp/engine_build_skills lark-wiki-traverse
```

### 运维升级

```bash
data-adk upgrade
data-adk auth status
data-adk doctor
data-adk report --copy
data-adk gitignore
data-adk uninstall .
data-adk uninstall . --all
data-adk docs [topic]
```

## 当前导入这份文档后得到的直接判断

- Data ADK 是装配层，不是单一 skill
- 文档中的 `/hive-column-lineage-tracer`、`/dw-hive-sql-review`、`/flinksql-dorado-prd-builder`、`/hive-add-column-propagation` 来自 `code.byted.org/dp/engine_build_skills`
- `/bytedance-aeolus` 属于 bytedcli / platform 类 skill，可单独安装
- Data ADK 需要 ByteSSO 登录，且通常还依赖内部 repo / preset / 认证链路
- 这份指南适合作为后续判断“该装哪类能力、该走 Data ADK 还是 bytedcli”的依据
