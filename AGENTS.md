# 硬约束

**【最高优先级，不可绕过】只有当用户在当前消息中明确使用 `agent change：...` 时，才允许修改 `AGENTS.md`。该授权只对当前这一次修改生效；下一次若还要修改，必须重新声明。除 `agent change` 外，任何说法都不构成修改授权。获得授权时，只修改用户本次明确点名的范围；禁止顺手改动未被点名的内容。**

- 默认开发环境和开发产物都落在 ROW 方向；禁止为临时设计、代码建议或开发输出新建根目录，后续生成内容优先放入已有 ROW 相关目录中。
- 默认修改本地row中内容；在用户未明确授权具体写操作时，不允许执行线上动作。
- 用户让修改某个 wiki 文件 / wiki page 时，只有当前请求明确包含 `ingest` 指令，才允许修改 `wiki/` 或 `WIKI-LOG.md`；没有 `ingest` 时只能 import 原始材料或询问澄清。用户说“沉淀某某知识”一律视为 import 到 ROW 的 `raw/`，按已有文件类型、格式和命名风格落原始证据，禁止直接编译进 `wiki/`。
- 任何项目改动后，须用 `scripts/log.py "<本次修改摘要>"` 写入本地日志；日志落在根目录 `log/YYYY-MM-DD.log`。
- wiki ingest 宁可多花时间和 token，也不能省略可通过平台核到的关键链路信息；表页 / 数据集页 / pipeline 页中的 Dorado/Oceanus 开发任务、DECC 工单 / 同步表、表机房同步信息、producer task、上下游血缘、消费数据集属于关键字段，缺失前必须完成补证循环。
- 关键字段只有在穷尽当前 scope 内合理工具和来源后才允许写 `未获取到` / `未核到`；同时必须写明已尝试的证据来源、关键命令或平台入口、失败原因、下一步人工核验方向，禁止因为时间、token 或批量页面数量多而直接留空。
- 批量 ingest 表页时必须做覆盖率审计：finish 前用搜索 / 脚本检查本批页面是否存在空链接、错误 project、缺失 `表机房同步信息`、缺失 Dorado/Oceanus、缺失 DECC caveat 等问题；发现缺口要回到补证循环，不能直接通过。

# 目录结构

- `raw/`：原始证据，只保留来源、导入时间、取证命令、平台返回摘要或原文
- `wiki/<business>/`：经过编译的知识库知识，默认分类为： 
	- `/topics`
	- `/ tables` 
	- `/ metrics` 
		- `/core`：核心指标
		- `/other`：其他指标
	- `/ dimensions` 
		- `/core`：核心维度
		- `/other`：其他维度	
	- `/ datasets` ``
	- `/ pipelines` 
	- `/ playbooks`
- `template/`：页面成形和最低取证要求；写 wiki 时按对应模板
- `scripts/`：脚本
- `skills/`：项目技能
	- `/atomic/`：原子 skill，只处理单一、可复用能力。
	- `workflows/`：流程化skill，包含对

# import workflow

import 阶段禁止写 `wiki/`、禁止写 `WIKI-LOG.md`、禁止在业务方向不清时强行决定 `<business>`

1. 判断用户要的是 `import only` 还是 `import + ingest`；不清楚时先澄清。
2. 判断原始材料属于 `raw/` 的哪个既有一级目录。
3. 写入 对应的`raw/`，保留原始证据和最小元信息：来源、导入时间、导入原因、取证链接。

# ingest workflow

只有用户明确给出 `ingest` 指令/或者相关skill调用ingest指令时，才允许进行知识编译。

## 主流程（必须严格执行）

1. 判定唯一业务方向 `<business>`；不能判断时先grilling用户，要求其必须澄清业务边界，一次 ingest 里只能修改一个业务方向wiki。
2. 确认已有最小必要证据来源 `raw/`并结合用户提供的上下文信息
3. 选出最小必要触达页面集合：`wiki/<business>/...` 页面和 `WIKI-LOG.md`；写入前说明为什么写这些页、为什么落在该业务和分类。
	1. 根据下面pipeline ingest 判断是否需要落pipeline页面
	2. 根据下面metircs 和dimensions的是否核心判定规则，判断落/core还是/other
	3. 根据下面的规则判断pipeline 页面是否需要新增或更新
4. 严格对照触达页面在`template/`下的对应模板：对页面集合中的所有页面进行新增/修改
	1. 补全和检查模板中全部信息，不可缺漏
	2. 对于页面中包含的链接进行2次检查，确保信息完备
5. 页面生层后写 `WIKI-LOG.md`，严格按照`template/`下的模板进行新日志快块生成。
6. 运行 `scripts/ingest_check.py --begin <触达路径...>` 保存 before 版本；后续写入和 finish 必须使用同一批路径，路径变化则重新 begin。
7. 运行 `scripts/ingest_check.py --finish-version <begin 输出版本号> <同一批路径...>`；通过后才算 ingest 完成，并向用户说明已保存版本。
8. 输出：
	1. 提示用户可以通过`ingest roll back`指令进行本次ingest操作的回滚；不要在用户未明确发出 `ingest roll back` 时主动回滚
	2. 向用户返回本次修改的全部页面链接及日志链接

## pipeline ingest 判断

探索 `wiki/<business>/pipelines/` 中已有 pipeline；如果已有相关链路，不要新落页面，优先完善原页面，在用户直接要求及以下情况需要判断新增/更新pipeline page：
1. 有数据集 ingest 时：需要从数据集向上追模型底表、producer task、上游来源和刷新 / 同步链路；如果链路复杂、复用高或涉及核心数据集，则需要 ingest 或完善 pipeline。
2. 有表 ingest 时：需要从表向下追消费数据集、核心指标 / 维度和同步下游；如果表支撑多个重要消费资产或存在跨机房同步 / 回填风险，则需要 ingest 或完善 pipeline。
3. 有需求相关信息 ingest 时：如果需求解释依赖从来源表到目标表 / 数据集 / 看板的生产路径，必须写入或完善 pipeline，不能只散落在 table / dataset / metric 页面里。

## metrics/core 或 metrics/other 判定

仅当本次 ingest 需要写 metric 页面时执行。字段热度只采用已 import 到 `raw/` 的字段表或字段 workflow 输出；没有可信热度时跳过热度条件。

1. 如果是纯技术统计、中间列、一次性展示列、低热长尾组合变体，且不承担复用口径，则判为 `other`。
2. 否则如果在 metric 内热度 / 使用量排名 Top 20% 且有明确业务含义，则判为 `core`。
3. 否则如果是基础经营或流量原子指标 / 通用派生指标，例如 PV/UV、收入、消耗、展现、点击、转化、GMV、CTR/CVR/CPA/PVR/CPM，则判为 `core`；但带垂类、位置、format、pseudo/promote、实验或其他强场景限定的低热长尾组合指标，不因为字段名包含 show/cost/pv 等词就自动判为 `core`。
4. 否则如果是核心派生指标的分子 / 分母，或被多个 dataset/table/dashboard 复用且口径需要统一，则判为 `core`。
5. 否则如果低热但口径复杂、容易误用、经常影响答疑或开发判断，则可判为 `core`，但必须写明原因。
6. 该指标判为 `other`。

## dimensions/core 或 dimensions/other 判定

仅当本次 ingest 需要写 dimension 页面时执行。字段热度只采用已 import 到 `raw/` 的字段表或字段 workflow 输出；没有可信热度时跳过热度条件。

1. if在数据集/表内热度排名 Top 20% 且有明确业务切分含义，则判为 `core`
2. else if是主要业务下钻维度，例如国家/区域、入口、app、行业、intent/tag、实验、流量类型、广告位置、用户/请求类型，则判为 `core`。
3. else if是 join key、required filter、主分组键，或决定指标口径边界，则判为 `core`。
4. else if枚举复杂、映射复杂、容易和近似字段混淆，且会影响答疑或开发判断，则可判为 `core`，但必须写明原因。
5. else 该维度字段判为 `other`
