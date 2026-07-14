# KDB Wiki 维护契约

## 使命

`kdb-wiki` 的存在目的只有一个：为数仓开发场景快速、准确地回答这一类问题：

- 哪张表是权威表
- 哪个指标定义才是 canonical 版本
- 哪段 SQL 或哪个任务真正证明了这个定义
- 哪个 dashboard 或 dataset 消费了这套逻辑

不要先追求文档数量。先追求从问题到可信答案的最短路径。

这是一个**本地编译型 wiki**：

- `raw/` 存源材料
- `wiki/` 存编译后的知识
- `AGENTS.md` 定义未来 agent 如何维护这套系统

## 固定目录

目录结构是固定的。不要重命名、移动，或新增顶层目录。

```text
kdb-wiki/
├── AGENTS.md
├── raw/
│   ├── onepagers/
│   ├── prds/
│   ├── requirements/
│   ├── ddls/
│   ├── task-sql/
│   ├── dashboards/
│   ├── datasets/
│   └── lineage/
└── wiki/
    ├── topics/
    ├── concepts/
    ├── tables/
    ├── metrics/
    ├── playbooks/
    ├── dashboards/
    ├── datasets/
    ├── pipelines/
    ├── skills/
    └── sources/
```

目录含义：

- `raw/onepagers/`：子系统概览、业务背景、产品摘要
- `raw/prds/`：PRD 和设计意图，适合理解动机，不适合作为最终真相
- `raw/requirements/`：临时需求、需求澄清、ticket、笔记
- `raw/ddls/`：表结构证据
- `raw/task-sql/`：指标和表逻辑的最强证据源
- `raw/dashboards/`：dashboard 导出、截图、owner 备注、元数据
- `raw/datasets/`：dataset 元数据、字段、语义模型导出
- `raw/lineage/`：lineage 导出、影响分析、Mermaid 草图
- `wiki/topics/`：面向模糊问题和业务域导航的路由页
- `wiki/concepts/`：业务定义和歧义消解页
- `wiki/tables/`：表权威说明页
- `wiki/metrics/`：按“一个业务问题一页”维护的指标页
- `wiki/playbooks/`：可复用的分析或排障套路
- `wiki/dashboards/`：dashboard 登记页和使用说明
- `wiki/datasets/`：dataset 登记页和取数入口说明
- `wiki/pipelines/`：DWD 到 DWM 到 APP 的链路页和血缘总结
- `wiki/skills/`：用于 2-3 跳检索的短路由卡
- `wiki/sources/`：大型 raw 材料的低成本摘要页

## 真相优先级

当不同来源冲突时，按下面顺序信任：

1. `raw/task-sql/`
2. `raw/ddls/` 加上 `raw/lineage/` 中已验证的证据
3. `raw/datasets/` 和 `raw/dashboards/` 导出
4. `raw/onepagers/`
5. `raw/prds/`
6. `raw/requirements/`
7. agent 推断

硬规则：意图类文档解释“人想做什么”；生产 SQL 才解释“系统实际上做了什么”。

## 本地维护生命周期

### 1. `import`

把新材料放进正确的 `raw/` 子目录。

对于数仓开发里“引入一张新表”的场景，先走 Oceanus Global 环境做开发任务侧检索：
- 优先环境：Oceanus Dorado `global`
- 优先项目：`NCMD - Data Warehouse Global`，即 `project=global_1156`
- 优先链路：`BYTEDCLI_CLOUD_SITE=i18n-tt` + `bytedcli oceanus ...`，不要再把 Oceanus Global 当普通 `dorado --region global` 去试探
- 接口认知：Oceanus Global 背后是 `dorado-global-api`，能稳定命中的通常是 `oceanus project/tree-node/node` 这一套命令面
- 目标：优先确认这张表在该项目下是否已有同名或强相关开发任务
- 标准查找顺序：先 `oceanus tree-node search --project-id 1156 --keyword <table_or_task_name>`，再 `oceanus node get --node-id <uid>`，最后 `oceanus node local-task-id get --global-node-uid <uid>` 映射各区 local task
- 默认把 Oceanus Global 页面当成首选开发入口；如果还需要追某个单区生产 task，再补 regional local task 链接，不要反过来
- 如果 Oceanus Global 没命中，再回退到其他已知环境继续查，不要反过来

不要为了“更整洁”去重写已有源文件
如果源材料发生变化，要么加入新版本，要么明确带着时间语义替换
选择最接近的已有分类，不要随手发明新目录

### 2. `ingest`

从 `raw/` 读取，再只编译受影响的 `wiki/` 页面。

- `raw` 是输入，`wiki` 是输出
- 只更新必要页面，不要整库重写
- `wiki/` 中每个重要结论都必须能回指到 raw 证据
- 如果某个源很大、重复读成本高，就在 `wiki/sources/` 里做一个摘要页，然后让下游页面引用它

### 3. `query`

优先从 `wiki/` 回答。只有在编译页缺失、过时、或质量不够时，才回退到 `raw/`。

- 点名指标的问题：先看 `wiki/metrics/`
- 点名表的问题：先看 `wiki/tables/`
- 模糊业务域问题：先看 `wiki/topics/`
- 可复用分析或排障请求：先看 `wiki/playbooks/`

如果一次 query 暴露了真实缺口，先把缺口补回 wiki，再算工作完成。

### 4. `lint`

只要新增或修改页面，就做一次健康检查。

至少检查：

- 页面是否没有证据
- wikilink 是否断链，是否存在明显孤儿页
- 是否有空 section 或占位文字
- 原始材料更新后，对应 wiki 页面是否已经 stale
- 同一事实是否在多页里出现矛盾版本

## 需求驱动更新规则

这是当前 `kdb-wiki` 的强制工作方式。

### 开发前

每个新需求开始前，必须先过一遍当前 wiki。

目标不是“把 wiki 全读一遍”，而是确认这次需求是否已经有可复用的：

- topic 路由页
- metric 定义页
- table 使用页
- concept 定义页
- playbook 或 skill 卡

如果 wiki 已经能回答 70% 以上的问题，优先复用，不要从零重新整理。

### 开发中

开发过程中只做两类写入：

- 新证据进入 `raw/`
- 已确认结论进入 `wiki/`

不要把未验证的猜测写入 wiki。

### 开发后

每个需求结束后，必须再过一遍 wiki，判断是否需要反哺。

满足任一条件就更新：

- 这次新增了可复用的 raw 材料
- 这次确认了某个指标真实口径
- 这次确认了某张表的 grain、entry condition、join key、上下游
- 这次澄清了一个以前模糊的业务概念
- 这次形成了可复用的 SQL 模板或排障套路
- 这次发现原有 topic 或 skill 卡路由不准

### 用户显式指定时

如果用户明确说“这个注意点要写进 wiki”“把这次结论沉淀到 wiki”“把这份材料保留到 raw”，则必须执行对应更新，不再做是否值得沉淀的二次判断。

## 审查与回报规则

每次对 `kdb-wiki` 发生实际写入后，最终回复必须明确列出：

- 更新了哪些文件
- 每个文件为什么改
- 是否只更新了 `raw/`、只更新了 `wiki/`，还是两者都更新

如果这次没有更新 wiki，也要明确说明“本次未更新 wiki”，不要让状态留在暗处。

## Git 工作方式

`kdb-wiki` 应作为 git 项目维护。

推荐工作流：

1. `main` 只保留确认过的知识
2. 每个需求单开分支
3. 需求过程中所有 raw/wiki 改动先落在需求分支
4. 自查无误后再合并回 `main`

原则：

- 未确认的知识不要直接写进 `main`
- 需求分支允许试错，但合并前必须收敛
- 合并前必须能清楚回答“这次新增了哪些 raw 证据、哪些 wiki 结论”

## 页面契约

每个页面都必须只解决一个明确的检索问题。没有独特检索价值的页面，不要创建。

### `wiki/topics/`

用途：业务子域路由页，不是百科全书。

必须包含：

- 这个 topic 覆盖什么，不覆盖什么
- 该子域的 canonical tables
- 常见分析入口或常见问题入口
- 指向主指标页、表页、概念页、pipeline 页、dashboard 页或 playbook 页的链接

禁止包含：

- 大段复制 schema
- 从 metric 页面抄过来的长指标清单
- 把所有“沾点边”的内容都塞进来形成大杂烩

### `wiki/metrics/`

用途：一个业务问题一页。

只有在业务问题完全不变时，多个时间窗口才能合并到同一页。
只要过滤边界变了、计量单位变了、或粒度变了，就应该拆页。

每个指标页都必须写清楚：

- 业务定义
- canonical source table 或 tables
- 对应的 producing task 或 task SQL 证据
- 精确过滤条件、边界和 edge cases
- 可运行 SQL 示例
- confidence 等级
- 相关 dashboards、datasets、concepts 或 playbooks

如果没有 `raw/task-sql/`，不要只靠 PRD 语言去宣布某个指标是 canonical。

### `wiki/tables/`

用途：解释如何安全使用一张表。

每个表页都必须写清楚：

- 行粒度
- 关键列或 join keys
- data layer
- 如果该表天然带过滤条件，必须写 entry condition
- 上下游 lineage
- 和相近表之间最容易误用的差异

不要把整份 DDL 全量倒进页面，除非结构本身就是讨论重点。
页面要聚焦在未来分析师或 agent 最容易 silent wrong 的地方。

### `wiki/concepts/`

用途：把业务术语定义到足以驱动正确 SQL。

每个概念页结尾都必须落到下面二选一：

- SQL implication
- operational implication

如果一个定义不会改变查询逻辑，那它大概率不值得单独建概念页。

### `wiki/playbooks/`

用途：可复用的分析或排障流程。

每个 playbook 都必须包含：

- 适用场景
- 可运行 SQL 或明确的操作步骤
- 对所依赖 metric、table、concept 页的引用
- caveats 只在确有 silent-wrong 风险时才写

Playbook 负责引用指标定义，不负责重写指标定义。

### `wiki/pipelines/`

用途：解释跨层转换流程。

每个 pipeline 页应尽量覆盖：

- 主干上下游路径
- 关键转换步骤
- 该链路产出的实体或指标
- 如果有意义，写清关键分支或地域变体

### `wiki/dashboards/` 和 `wiki/datasets/`

用途：把分析侧页面重新桥接回数仓真相。

每页至少应记录：

- owner 或 owning team（如果已知）
- 关键指标或关键字段
- backing tables 或 backing datasets
- 已知默认过滤条件或语义 caveats

这两类页面不能替代 metric 页或 table 页。

### `wiki/sources/`

用途：给大型 raw 材料做低成本摘要节点。

只有当某份 raw 足够大、足够贵，不值得每次都重读时，才使用 `wiki/sources/`。

### `wiki/skills/`

用途：最短路径路由卡。

每张 skill 卡都应该短到 agent 可以先加载它，再跳到更深层页面。

每张卡只回答五件事：

1. 什么时候该用这张卡
2. canonical tables 是什么
3. starter SQL pattern 是什么
4. 通用过滤条件或业务边界是什么
5. 最大坑点是什么，下一步该打开哪些页面

## 过时规则

`raw` 更新并不会自动触发 `wiki` 更新。

这是本地文件系统模式的本质限制，所以必须显式处理 stale。

出现以下任一情况，就应视为某个 wiki 页面已经 stale：

- 它引用的 raw 文件更新时间晚于该 wiki 页最后更新时间
- 指标页引用的 SQL 已经过时，而 producing task 已经变更
- 表页已经不匹配最新 DDL 或 lineage 证据
- topic 页仍然路由到已经拆分、合并或废弃的页面

必须遵守：

- raw 变更后，要显式 re-ingest 受影响的 wiki 页面
- 不要把时间戳当作真相，时间戳只是 stale 信号
- 更新 wiki 页面时，要在 `sources`、`evidence` 或正文里记录本次使用的 raw 证据

实操上可以这样理解：`raw/` 是事实时间线，`wiki/` 是编译快照。

## 反模式

绝对不要做下面这些事：

- 创建带有 `TODO`、`待补`、`TBD` 或空 required section 的占位页
- 在没有 `raw/task-sql/` 或同等级强证据时宣布某个指标是 canonical
- 把 topic 页写成百科页
- 把同一事实复制到多个页面，却没有一个 canonical home
- 在只需要使用指导的地方复制整份 DDL 或 dashboard 字段清单
- 在没搞清 grain 和 entry condition 之前写表页
- 写出允许多种 SQL 解释的模糊 concept 页
- 写 generic filler 型的 playbook caveats
- 为了“更好看”重写 raw 材料
- 在能拿到直接 SQL 或 DDL 证据时还靠命名猜测

## 本地常用命令

可以直接用这些本地命令做盘点和 lint。

```bash
find raw -type f | sort
find wiki -type f | sort
rg -n "TODO|TBD|待补|占位" wiki
rg -n "raw/task-sql|raw/ddls|raw/lineage|raw/datasets|raw/dashboards" wiki
rg -n "^#|^##" wiki
```

解释：

- 前两个命令盘点源材料和编译页清单
- 第三个命令抓占位内容
- 第四个命令检查页面是否有 raw 证据锚点
- 第五个命令用于快速检查页面结构是否一致

## Agent 工作规则

在写或改 wiki 内容之前：

1. 先确认请求是否足够清晰，能否定位目标问题
2. 找出回答这个问题所需的最小 raw 证据集
3. 只决定最小必要页面集，不做额外扩写
4. 如果路由行为变了，要同步更新 `wiki/skills/`
5. 结束前跑一轮 lint

如果请求本身很模糊，就先停下来澄清目标，不要先生成一堆泛化页面。

如果存在比“加更多内容”更短的路径，就优先走短路径。例子：如果用户要的是更快路由，那就优先改 1 个 topic 页和 1 个 skill 卡，而不是新建 5 个页面。

## 完成定义

只有同时满足下面五条，才算真正完成：

1. 目标问题能在 2-3 跳内抵达正确页面
2. 页面上的答案能回溯到 raw 证据
3. 改动页面没有占位 section
4. 同一轮 source 变更所影响的 stale 页面被一并刷新
5. 改动确实减少了歧义，而不是把歧义换了个地方继续放着

只要缺一条，就还不算维护完成，只是页面看起来变多了。
