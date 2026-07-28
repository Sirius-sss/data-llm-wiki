# 硬约束

**【最高优先级，不可绕过】只有当用户在当前消息中明确使用 `agent change：...` 时，才允许修改 `AGENTS.md`。该授权只对当前这一次修改生效；下一次若还要修改，必须重新声明。除 `agent change` 外，任何说法都不构成修改授权。获得授权时，只修改用户本次明确点名的范围；禁止顺手改动未被点名的内容。**

- `raw/` 全局共用，不按业务拆分；后续新增业务也不能新增 raw 一级目录。
- `wiki/` 按业务拆分，所有编译页必须落在 `wiki/<business>/...`。
- 默认开发环境和开发产物都落在 ROW 方向；禁止为临时设计、代码建议或开发输出新建根目录，后续生成内容优先放入已有 ROW 相关目录中。
- 一个页面只属于一个业务，不能同时承担多个业务的 canonical 角色。
- 一次 `ingest` 最多只动一个业务方向。
- 平台线上操作默认只读：允许读取线上版本、代码、配置、元数据用于分析；禁止默认执行、测试运行、回填、重跑、上线、提交审批、发布、commit、online、修改草稿或任何会改变平台状态的动作。只有用户在当前消息中明确授权具体写操作时，才允许执行对应动作。
- 每次修改本地文件后，必须用 `scripts/log.py "<本次修改摘要>"` 写入本地日志；日志落在 `log/YYYY-MM-DD.log`，不进入 git。

# 目录结构

- `raw/`：原始证据，只保留来源、导入时间、取证命令、平台返回摘要或原文；不要提前写 canonical 结论。
- `wiki/<business>/`：编译知识，固定分类为 `topics / tables / metrics / dimensions / datasets / pipelines / playbooks`。
- `wiki/<business>/metrics/{core,other}/`：核心 / 其他指标。
- `wiki/<business>/dimensions/{core,other}/`：核心 / 其他维度。
- `template/`：页面成形和最低取证要求；写 wiki 时按对应模板。
- `scripts/`：维护脚本；执行 ingest 时必须使用 `scripts/ingest_check.py`。
- `skills/`：项目技能目录，按职责分为 `skills/atomic/` 和 `skills/workflows/`。
- `skills/atomic/`：原子 skill，只处理单一、可复用能力，例如 `grilling` 用于确认边界、`diff-show` 用于展示差异。
- `skills/workflows/`：场景化 workflow。整 dataset 字段库存用 `workflow-dataset-to-fields`，4 个 Search 流量数据集的字段日志 PV/UV ingest 用 `workflow-dataset-to-fields-from-log`，整 Hive/Coral 表字段用 `workflow-table-to-fields`，Tech Design 用 `workflow-tech-design`；workflow 可以调用 atomic skill。不要把这些长流程展开写进本文件。

# import workflow

import 阶段禁止写 `wiki/`、禁止写 `WIKI-LOG.md`、禁止在业务方向不清时强行决定 `<business>`

1. 判断用户要的是 `import only` 还是 `import + ingest`；不清楚时先澄清。
2. 判断原始材料属于 `raw/` 的哪个既有一级目录。
3. 写入 对应的`raw/`，保留原始证据和最小元信息：来源、导入时间、导入原因、取证链接。

# ingest workflow

只有用户明确给出 `ingest` 指令/或者相关skill调用ingest指令时，才允许进行知识编译。
- 不要在同一次 ingest 里触达两个业务目录。
- 不要在没有 active business 的情况下写 `wiki/`。
- 不要跳过 `scripts/ingest_check.py --begin` / `--finish-version`。
- 不要把未落入 `raw/` 的临时信息包装成 wiki 已有 canonical 结论。
- 不要在用户未明确发出 `ingest roll back` 时主动回滚；用户可能会在 ingest 后手工微调页面。

## 主流程

1. 判定唯一业务方向 `<business>`；不能高置信判断时先grilling用户，要求其必须澄清业务边界。
2. 确认已有最小必要 `raw/` 证据和对应 `template/`。
3. 选出最小必要触达路径：`wiki/<business>/...` 页面和 `WIKI-LOG.md`；写入前说明为什么写这些页、为什么落在该业务和分类。
	1. 根据下面pipeline ingest 判断是否需要落pipeline页面
	2. 根据下面metircs 和dimensions的是否核心判定规则，判断落/core还是/other
4. 同步写 `WIKI-LOG.md`
5. 运行 `scripts/ingest_check.py --begin <触达路径...>` 保存 before 版本；后续写入和 finish 必须使用同一批路径，路径变化则重新 begin。
6. 运行 `scripts/ingest_check.py --finish-version <begin 输出版本号> <同一批路径...>`；通过后才算 ingest 完成，并向用户说明已保存版本。

## pipeline ingest 判断

仅当本次 ingest 需要解释跨资产链路时执行。先探索 `wiki/<business>/pipelines/` 中已有 pipeline；如果已有相关链路，不要新落页面，优先完善原页面，例如补充相关表 / 数据集信息、补齐缺失 wiki 链接、链接新的 raw 证据页。

1. 数据集 ingest 时，需要从数据集向上追模型底表、producer task、上游来源和刷新 / 同步链路；如果链路复杂、复用高或涉及核心数据集，则需要 ingest 或完善 pipeline。
2. 核心表 ingest 时，需要从表向下追消费数据集、核心指标 / 维度和同步下游；如果表支撑多个重要消费资产或存在跨机房同步 / 回填风险，则需要 ingest 或完善 pipeline。
3. 需求相关信息 ingest 时，如果需求解释依赖从来源表到目标表 / 数据集 / 看板的生产路径，必须写入或完善 pipeline，不能只散落在 table / dataset / metric 页面里。

## metrics/core 或 metrics/other 判定

仅当本次 ingest 需要写 metric 页面时执行。字段热度只采用已 import 到 `raw/` 的字段表或字段 workflow 输出；没有可信热度时跳过热度条件。

1. 如果是纯技术统计、中间列、一次性展示列、低热长尾组合变体，且不承担复用口径，则判为 `other`。
2. 否则如果在 metric 内热度 / 使用量排名 Top 20% 且有明确业务含义，则判为 `core`。
3. 否则如果是基础经营或流量原子指标 / 通用派生指标，例如 PV/UV、收入、消耗、展现、点击、转化、GMV、CTR/CVR/CPA/PVR/CPM，则判为 `core`；但带垂类、位置、format、pseudo/promote、实验或其他强场景限定的低热长尾组合指标，不因为字段名包含 show/cost/pv 等词就自动判为 `core`。
4. 否则如果是核心派生指标的分子 / 分母，或被多个 dataset/table/dashboard 复用且口径需要统一，则判为 `core`。
5. 否则如果低热但口径复杂、容易误用、经常影响答疑或开发判断，则可判为 `core`，但必须写明原因。
6. 其他 metric 判为 `other`。

## dimensions/core 或 dimensions/other 判定

仅当本次 ingest 需要写 dimension 页面时执行。字段热度只采用已 import 到 `raw/` 的字段表或字段 workflow 输出；没有可信热度时跳过热度条件。

1. if在数据集/表内热度排名 Top 20% 且有明确业务切分含义，则判为 `core`
2. else if是主要业务下钻维度，例如国家/区域、入口、app、行业、intent/tag、实验、流量类型、广告位置、用户/请求类型，则判为 `core`。
3. else if是 join key、required filter、主分组键，或决定指标口径边界，则判为 `core`。
4. else if枚举复杂、映射复杂、容易和近似字段混淆，且会影响答疑或开发判断，则可判为 `core`，但必须写明原因。
5. else 该维度字段判为 `other`
