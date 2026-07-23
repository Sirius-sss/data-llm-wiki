# 硬约束
**【最高优先级，不可绕过】只有当用户在当前这条消息中明确使用指令 `agent change：...` 时，才允许修改 `AGENTS.md`。该指令只对当前这一次修改生效；下一次若还要修改，必须在新的消息里重新按同样格式声明。除 `agent change` 外，其他任何说法都不构成修改授权，包括但不限于“请修改 AGENTS.md”“明确要求修改”“更新 agent 规则”“帮我改一下 agent”。未出现该指令时，禁止自动修改本文件。使用指令时，只能修改用户本次明确点名的部分；禁止顺手重写、扩写、清理、迁移、重构或改动其他未被点名的内容。**

- `raw/` 全局共用，不按业务拆分。
- `wiki/` 按业务拆分，所有编译页都必须落在 `wiki/<business>/...`。
- 一个页面只属于一个业务，不能同时承担多个业务的 canonical 角色。
- 一次 `ingest` 最多只动一个业务方向。
- 后续新增业务时，只能新增 `wiki/<business>/...`，不能改 `raw/` 的一级目录集合。
- 平台线上操作保护规则：默认只允许读取线上版本、线上代码、线上配置和线上元数据用于分析；禁止默认执行、测试运行、回填、重跑、上线、提交审批、发布、commit、online、修改草稿或任何会改变平台状态的操作。只有用户在当前消息中明确授权“写草稿 / 修改草稿 / 提交 / 上线 / 跑测试 / 跑线上任务”等具体动作时，才允许执行对应写操作。读取线上信息用于思考不等于获得写入或运行授权。

# 仓库目录结构

**如果仓库目录结构发生变动，或增加了全局脚本和模板需要提示修改agents.md中的仓库目录结构**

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
│   └── ingest_check.py
├── raw/
│   ├── onepagers/
│   ├── prds/
│   ├── references/
│   └── code/
└── wiki/
    └── <business>/
        ├── topics/
        ├── tables/
        ├── metrics/
        ├── dimensions/
        ├── datasets/
        ├── pipelines/
        └── playbooks/
```

### `raw/` 

- `raw/onepagers/`：背景概览、系统摘要、业务综述。
- `raw/prds/`：PRD、需求说明、设计意图、计划中的改动。
- `raw/references/`：流程说明、工具用法、设计分析、外部参考资料、人工调查记录，以及其他原始证据。
- `raw/code/`：SQL、脚本、代码片段、配置文件，以及可执行实现相关材料。

### `template/`

- `template/topic-template.md`：`topics/` 页面模板。
- `template/table-template.md`：`tables/` 页面模板。
- `template/metric-template.md`：`metrics/` 页面模板。
- `template/dimension-template.md`：`dimensions/` 页面模板。
- `template/dataset-template.md`：`datasets/` 页面模板。
- `template/pipeline-template.md`：`pipelines/` 页面模板。
- `template/playbook-template.md`：`playbooks/` 页面模板。
- `template/log-entry-template.md`：`WIKI-LOG.md` 的单次追加模板，保留表格格式。

### `skills/`

- `skills/`：保存当前使用者的私人 skills，不属于 `wiki/` 编译知识。
- `skills/INDEX.md`：索引 `skills/` 下可用的私人 skills。
- `skills/<skill-name>/SKILL.md`：单个 skill 的入口说明。
- `skills/<skill-name>/agents/`：该 skill 可调用或参考的 agent 角色说明。
- `skills/<skill-name>/memory/`：该 skill 沉淀的长期偏好、坑点或上下文。
- `skills/<skill-name>/references/`：该 skill 的参考材料、流程证据或示例。
- 只有当用户明确提及要使用某个 skill 时，才可按 `INDEX.md` 路由使用；未提及则不要默认使用。

### `wiki/` 
- `topics/`：业务主题入口、范围边界、规范资产导航、负责人、核心关联表 / 指标 / 数据集 / 看板链接。编译知识补充优先来自飞书 CLI、DataHub。
- `tables/`：表描述、表粒度、主键、分区、开发任务链接、表机房信息、一级上下游、相近表差异；如有同步任务或传输表也在这里标明。编译知识补充优先来自 Coral、Dorado、DECC。
- `metrics/`：核心指标与其他指标的原子指标 / 业务定义、口径、SQL 证据片段、边界说明。编译知识补充优先来自 DataPi、Coral、Dorado。
- `dimensions/`：维度定义、拆分规则、枚举含义、取值口径、适用范围，并关联到相关 `datasets/` 和 `tables/`。编译知识补充优先来自 DataPi、Coral、Dorado。
- `datasets/`：数据集 ID、模型关系、默认过滤、底表、业务场景、链接。编译知识补充优先来自 Aeolus、DataHub。
- `pipelines/`：SQL 血缘、调度依赖、同步链路、刷新链路、回填链路。编译知识补充优先来自 Coral、Dorado。
- `playbooks/`：排障手册、开发套路、审查清单、常见问题、历史复盘。编译知识补充优先来自飞书 CLI、值班 FAQ。


# 使用规则

- 使用 `data-llm-wiki` 前，先读一遍 `AGENTS.md`。
- `README.md` 是面向使用者的快速手册；`AGENTS.md` 是 Agent 执行时的硬约束。
- 如果用户诉求和本文件冲突，以 `AGENTS.md` 为准；如果要改规则，只能走 `agent change`指令

## 查询规则

1. 先判断是不是哪个方向的业务问题；业务方向不清时先要求澄清。
2. 优先查 `wiki/<business>/...`，再按问题类型路由到 `topics / tables / metrics / dimensions / datasets / pipelines / playbooks`。
3. 只有编译页缺失、过时或证据不够时，才回退到 `raw/`。
4. 如果 `wiki/` 和 `raw/` 仍不足以支撑结论，不得凭经验补全；可参考 `template/` 中对应页面的模板中获取信息的方式继续调用平台工具获取信息。`template/` 具有定义信息获取和页面成形的最低要求的功能。
5. 平台查询优先使用以下工具，并且按问题类型路由，不要混用：
   - `bytedance-hive`：查库表、schema、字段、分区、producer task、lineage、表元数据。
   - `bytedance-dorado`：查 Dorado / DataLeap 开发任务、task / node、实例、草稿 SQL、上线版本、依赖、运行日志、backfill。
   - `bytedance-aeolus`：查 Aeolus dataset / dashboard / report、字段、model info、viz-query、report query、query-editor。
6. 这些平台工具的角色是“补证据”，不是替代知识库；通过工具拿到的信息，只有在当前问题需要时才能引用，不能把未核实的平台结果直接包装成 wiki 中已有的 canonical 结论。

## import 规则
### 指令流程

1. 先确认这次任务是不是 `import only`，还是 `import + ingest`。
2. 如果只是 `import`，不要提前写 `wiki/`，也不要提前下 canonical 结论。
3. 判断原始材料属于 `raw/` 的哪个一级目录。
4. 以“保留原始证据”为目标写入 `raw/`，不要把原始材料提前改写成结论页。
5. 补齐最小必要元信息，例如来源、导入时间、导入原因。
6. 如果同一请求后续还要 `ingest`，顺序必须是先 `import`，再 `ingest`。

### import 阶段禁止事项

- 不要因为看起来“已经懂了”就跳过 `raw/` 直接写 `wiki/`。
- 不要把 `raw/` 当成编译页来写。
- 不要在业务方向不清楚时强行决定 `<business>`。

## ingest 规则

- 必须在用户给出`ingest`指令时才能进行知识编译
- `ingest` 的编译目标不是搬运材料，而是参考template/下的知识页模板把raw/中的知识沉淀成可复用的知识页
- `ingest` 只允许从 `raw/` 走到一个明确的业务方向： `wiki/<active_business>/...`。
- `ingest` 前必须回答两个问题：为什么写这页；为什么落在这个业务和这个分类；ingest后需要一并写入 `WIKI-LOG.md`
- `WIKI-LOG.md` 只能在同一次变更同时触达 `wiki/` 时更新；只改 `raw/`、`scripts/`、`template/`、`README.md`、`AGENTS.md` 时禁止写日志
- `scripts/ingest_check.py` 只在执行 `ingest` 规则时是必跑检查；非 `ingest` 的普通查询、import、脚本/模板/README/AGENTS 维护不要求运行该检查，除非用户明确要求。
- `ingest_check.py` 检查通过后会保存本次 ingest 的可回滚版本；如果用户明确发出 `ingest roll back`，才允许按最近一次保存版本完整回滚本次 ingest，其他时候不要主动回滚，避免覆盖用户后续微调。

### 指令流程

1. 判定唯一的业务方向 `<business>`；不能高置信度判断时先进行澄清确认。
2. 选出最小必要 `raw/` 证据集。
3. 根据本文档中`raw/` 各子目录的 ingest 规则选出最小必要 `wiki` 页面集。
4. 根据具体的template/下页面模板写入 `wiki/<active_business>/...`。
5. 同步更新根目录的日志文件 `WIKI-LOG.md`。
6. 运行`scripts/ingest_check.py`强规则检查脚本；检查通过后脚本会在项目内保存本次 ingest 的回滚版本。
7. 通过后，向用户说明已保存版本；如果审查不满意且需要完整回退，可使用 `ingest roll back` 命令触发版本回退。
8. 通过后，才算本次 `ingest` 完成。

### ingest 阶段禁止事项

- 不要在同一次 `ingest` 里同时改两个业务目录。
- 不要在没有 `active_business` 的情况下写 `wiki/`。
- 不要跳过脚本scripts/ingest_check.py。
- 不要在用户未明确发出 `ingest roll back` 时主动回滚；用户可能会在 ingest 后手工微调页面。

## lint 规则（待完善）

定期维护规则：TBD

# `raw/` 各子目录的 ingest 规则

## 基本原则

- 证据强度优先级默认是：`raw/code` > 可核对的平台元数据或调查证据 > `raw/prds` > `raw/onepagers`。
- 证据强度不够时，页面可以写，但必须降级表述，明确标注页面“待验证”。
- 不同 `raw/` 类型可以组合使用，但不能把弱证据包装成强事实。

## `raw/onepagers/`

- 适合产出：`topics/`、部分 `dimensions/`、部分 `playbooks/`。
- 适合承载：背景、范围、系统边界、主题入口。
- 不适合单独支撑：精确 metric 口径、表粒度、字段 derivation、严格 lineage。

## `raw/prds/`

- 适合产出：`topics/`、`metrics/`、`dimensions/`、`datasets/`、`pipelines/`、`playbooks/` 中与“设计意图”或“计划变更”直接相关的部分。
- 适合承载：计划中的指标、维度、过滤条件、预期数据集 / 看板消费改动、预期链路变更、开发或审查套路。
- 如果没有实现证据或平台证据，只能写成 PRD 口径，不能写成“已上线事实”。

## `raw/references/`

- 适合产出：`topics/`、`dimensions/`、`pipelines/`、`playbooks/`，以及带明确 caveat 的 `tables/` / `metrics/` / `datasets/` 支撑材料。
- 适合承载：工具流程、分析方法、排障步骤、调查结论、外部参考、人工梳理的链路线索。
- 如果来源是二手总结或人工分析，必须避免把它写成未经核实的 canonical 真相。

## `raw/code/`

- 适合产出：`tables/`、`metrics/`、`pipelines/`。
- 适合承载：SQL 逻辑、表粒度、字段来源、过滤条件、转换步骤、脚本行为、实现细节。
- 只要问题涉及“实际怎么算”“字段从哪来”“真正执行了什么”，优先相信 `raw/code/` 证据。

# 使用案例

- 可以基于 `data-llm-wiki` 给出开发建议，例如选表建议、指标实现建议、链路排查入口、字段口径风险提醒。
- 可以进行取数问表，例如先定位 canonical table、确认关键字段和过滤条件、给出 starter SQL 的方向。
- 可以做方案判断，例如该沉淀成 `metric`、`dataset` 还是 `table` 页面，或该优先补哪类 wiki 页面。
- 所有建议都必须回到知识库已有证据，不允许脱离 `wiki/` 和 `raw/` 给结论。
