# Table Template 使用规则（AGENT-ONLY，不写入 wiki page）

本段只给 agent / 人工编译页面使用，禁止复制到最终 `wiki/<business>/tables/*.md`。下方 `PAGE TEMPLATE` 才是 table wiki page 的固定结构；不要改栏目顺序。

## 成品边界

- 最终页只保留 `PAGE TEMPLATE` 中的正文栏目；取证过程、命令、踩坑说明只进入 `raw/` 或规则，不写进 wiki 正文。
- Frontmatter 已表达的信息不要在正文机械重复；正文只补充抬头没有的 local/global 关系、同步链路、lineage caveat、证据解释等。
- `上下游（1级）` 必须区分 SQL 直接读表、scheduler direct upstream task、direct downstream；不要把 transitive source 写成一级上下游。
- `证据` 只放 raw 链接和其支撑结论；证据强度默认 `raw/code` > 平台元数据 / 调查证据 > `raw/prds` > `raw/onepagers`。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/tables/...` 一致；`type` 固定为 `table`。
- 模板列出的抬头字段必须保留；未获取到直接写 `未获取到`，不要删除字段、留空或只在正文解释。确认不适用时写 `不适用`。
- `description` 用中文一句话说明业务角色、数据层级、粒度和使用边界。
- `region` 只写实际核到的机房 / CLI region key，多个用英文逗号分隔；不要照抄平台枚举。
- `dorado_task_url` 遵循 Global first：优先 Oceanus Global URL；Global 确实找不到时按 `sg -> us-ttp -> eu-ttp2 -> 其他已核到机房` 写最可靠 local fallback；仍未获取到则写 `未获取到`。
- 表相关开发链接都遵循 Global first。主生产表、同步表、传输表、DES-HDFS / DECC outbound、replica 任务只要能定位 Global node，最终页链接就写 Global URL；local task id / regional URL / Dorado Transfer Link 只放 raw 或 caveat 摘要。
- `sla` 是表页硬要求，必须保留。常规生产表必须优先按 producer 最新成功实例与表最新可读分区判断，写成消费方可理解的时效，例如 `T-1`、`T-1 12:00 前`、`T+0 hourly`、`SG=T-1, US=T-2`、`最近成功实例距当前约 3h`。不能只根据表名后缀、schedule 配置、经验或下游 dataset SLA 推断。查不到 producer / 实例 / 分区、权限不足或接口不支持时写 `未获取到`，并在正文 SLA 说明写清原因；只有确认是静态维表、手工表、无独立调度 view 或该资产无 SLA 语义时才写 `不适用`，并说明依据。
- `topic` 必须从当前业务已有 topic 页面中选择：先扫描 `wiki/<business>/topics/*.md`，取 topic 文件名 stem 或页面 frontmatter 中的稳定 topic slug；只允许写已存在的 topic 分类。没有匹配 topic、topic 目录为空或尚未完成 topic ingest 时写 `未获取到`，不要在模板或页面中临时发明 topic。
- `tags` 只保留少量稳定召回词，例如 `table`、数据层、主题或角色；不要写 owner、日期、task id、region、字段全集或长句。
- Terminal 平台表必须在 `tags` 中追加 `terminal`。判断方式：用 frontmatter `title` 或待写物理表的完整 `db.table` 精确匹配 `raw/references/terminal-tables-by-bp-2026-08-07.md` 的 `库.表名` 清单；命中即加，不命中不要猜测。

## Terminal 平台表规则

- 写表页或审查表开发入口前，先用完整 `db.table` 对照 `raw/references/terminal-tables-by-bp-2026-08-07.md`。
- 如果命中 Terminal 清单，字段新增、维度新增、指标新增、字段描述 / 暴露变更等表开发动作优先走 Terminal / AIME 入口，不直接把 Dorado 作为开发链接或改链路入口。
- Terminal 老入口：[mis.tiktok-row.net group view](https://mis.tiktok-row.net/group/t6mfcyxoq/defaultGroup/view)。
- Terminal + AIME 字段新增入口：[aime.tiktok-row.net chat](https://aime.tiktok-row.net/chat?source=3&order=3&listType=Template&spaceId=f8ec9fda-caae-4f4e-9dc3-4df44a96aa4b)。
- Terminal 清单里的外部视图、合规视图和平台物理表都按 Terminal 表处理；只有需要只读核 producer、同步、lineage 证据时，才补查 Dorado / Oceanus / Coral，并在页面 caveat 中说明不是开发入口。

## 命名规则

- 文件名优先使用物理表名的 kebab-case；有库名前缀时默认用 `table_name`，例如 `ad_dwa.dwa_search_traffic_adgap_di_utc0` -> `dwa-search-traffic-adgap-di-utc0.md`。
- 不要篡改、缩写、扩写或新增表名中没有的内容；只有同业务下不同库同名冲突时，才追加最小消歧信息，例如 `db_name`。

## 取证规则

写表页前先取证，关键结果先落 `raw/code/` 或 `raw/references/`，再编译进 `wiki/`。

1. 确认唯一业务 `<business>`；一次 ingest 只触达一个业务。
2. 先查已有 `wiki/<business>/tables/`；页面已存在时在原页更新，保留有效内容。
3. 用 Coral / Hive / DataLeap Catalog 查 metadata、DDL、分区、owner、producer task、一级 lineage。
4. 用 Dorado / Oceanus 查开发任务、Global node、regional local task ids、代码 / SQL、scheduler dependency、task outputs。
5. 核 SLA：优先用 producer task 的最近成功实例、表最新可读分区、task outputs 分区配置共同判断。先查最近一段业务时间范围内的实例，找到最新成功实例，确认该实例对应的业务日期 / 小时和目标表分区已经落盘可读；再比较该业务时间与当前时间，写成 `T` / `T-1` / `T-N` 或 hourly 口径。多机房表按机房分别核，frontmatter 可写最保守 SLA，正文写分机房明细。没有 producer 的 view，应追到主 backing table / producer 后判断；追不到写 `未获取到`。不要只根据 schedule、表名后缀或下游 dataset SLA 猜测。
6. 已有 local task id 时，先用 `oceanus node global-node-uid get --local-task-id ... --region <平台展示 region>` 反查 Global；`region` 用 `Singapore` 这类平台展示值，不要直接用 `sg`。短 region 返回空不能判定无 Global。
7. local 反查为空时，继续用表名 / 任务名 `tree-node search`；拿到候选 Global 后，用 `node get` 和 `local-task-id get --global-node-uid ...` 核 node 信息和 local mapping。
8. 多机房、副本、同步表或传输表必须补查同步链路；最终页写清已核到的同步方向、Global 任务链接、local mapping、目标表、DECC / 工单信息。没核到的字段写 `未核到`，不要省略。
9. 只写有 `raw/` 或平台证据支撑的结论；证据不足写 `未核到 / 待验证`。

## 链接与 stub

- 写 `相近表差异`、`相关页面`、`上下游（1级）` 的表链接前，先扫描 `wiki/<business>/tables/`。
- 目标表页不存在时，在同目录创建最小 stub，后续补表时直接更新 stub，不要另建重复页。
- Stub 只保留 frontmatter、标题和一句占位说明；不得写未验证结论，也不能替代正式 ingest。

最小 stub：

```markdown
---
business: "{{business}}"
type: table
title: "{{db_name}}.{{table_name}}"
created: "YYYY-MM-DD"
description: "待补充：该表页由链接占位自动创建，尚未完成取证。"
sla: "未获取到"
status: "stub"
tags:
  - table
  - stub
---

# Table: `{{db_name}}.{{table_name}}`

> Stub page. 尚未完成取证；后续写表时在本页直接补齐，不要新建重复页面。
```

## 同步 / DECC 规则

按下面流程取证和写页，禁止跳步或用低优先级证据覆盖高优先级结论：

1. 判定是否存在跨机房 / 跨区链路。
   - 先核表实际 region、`PRIMARY / SECONDARY`、producer task、global table、replica 信息，不用平台通用枚举猜。
   - 识别 `replica_sync`、`global_hsql`、`des_hdfs_*`、`*_cross_region`、`distcp_*`、`common-dts-*`、`hive_to_*` 等候选；task code / data outputs 只用于确认任务角色、输入输出和分区方向，不能反推 DECC 工单。
   - Dorado upstream / downstream 必须使用 local Dorado `projectId`，不要用 Oceanus Global project id 代替。
2. 找主 DECC 入口。
   - 优先看主 Global producer task 的 `sourceRegionInfos`；字段 / schema 变更主 DECC 入口以其中 `deccEndpointId`、`deccDataId`、`deccDataName` 为准。
   - 如果主 task 没有 `sourceRegionInfos`、字段为空、权限失败或平台返回不完整，才进入第 3 步补证。
3. 补同步链路证据。
   - 查 restore task、同步表、`des_adapt`、同步任务名、endpoint、`dorado decc datas` 等来源。
   - restore / 同步表里可能出现 task-specific dataId；它们只能作为物理同步补证，不能覆盖第 2 步的字段 / schema 变更主入口。
   - 如果第 2 步和第 3 步都确认没有 DECC / restore / DES-HDFS 配置，写 `无 DECC 工单`；如果入口不可用或信息不完整，写 `无法获取` 并说明失败来源和下一步人工核验方向。
4. 输出 DECC 链接。
   - `DECC 工单与链接` 必须写可点击链接：`[DECC data <dataId>](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=<dataId>)`。
   - 每个链接同时写明来源层级（主 Global `sourceRegionInfos` / restore task `sourceRegionInfos` / `dorado decc datas` 补证）、endpoint 和 table；只有 data id 没有链接不算完成。
   - 正文只保留主 DECC data、同步补证 data 和必要 caveat；Transfer Job ID、Channel ID、local URL 默认放 raw，除非用户明确要求正文展示。
5. 检查 DECC data 名称是否等于当前表名。
   - 如果 `deccDataName` / DES-HDFS Hive Table 与当前表页 `{{table_name}}` / 实际开发表名一致，只写 DECC data 链接。
   - 如果二者不一致，必须补查 DECC 同名 Hive 表的 Global 表结构 / 元信息开发链接，并写在 `DECC 工单与链接` 或 caveat 中。
   - 该补充链接必须是 Oceanus 元数据 `catalog/edit/...` 链接，不是 Dorado / Oceanus task node 链接；优先用 Coral / Hive 精确 metadata 的 `globalTables[].cid=100` 或等价 Global qualified table 信息构造 / 获取 Global catalog edit 链接。
   - 找不到时写 `无法获取`，并说明已尝试 Coral / Hive / Oceanus / DECC data 来源。
6. 分开描述链路角色。
   - `replica_sync`、`des_hdfs_*`、`*_cross_region`、restore、`des_adapt` 角色不同，分别写清；不要把副本同步、跨区汇聚和 DECC / DES-HDFS outbound 合并成一条链路。

## 工具与命令

工具只用于补证据，关键结果落 `raw/` 后再编译。结构化输出统一写 `bytedcli --json <domain> ...`；不确定参数先看 `--help`。

```bash
# Coral / Hive：表搜索、metadata、DDL、分区、lineage、producer task
bytedcli --json coral search --region {{region}} --query "{{table_name}}" --type-name HiveTable --limit 10
bytedcli --json coral hive table get --region {{region}} --db-name {{db_name}} --table-name {{table_name}}
bytedcli --json coral hive table lineage --region {{region}} --db-name {{db_name}} --table-name {{table_name}} --direction BOTH
bytedcli --json coral hive table dorado-tasks --region {{region}} --db-name {{db_name}} --table-name {{table_name}}

# Oceanus Global：Global node、local mapping、同步/传输任务搜索
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node global-node-uid get --local-task-id {{local_task_id}} --region {{platform_region，例如 Singapore}}
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id {{global_project_id}} --keyword "{{table_or_task_name}}"
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id {{global_node_uid}}
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid {{global_node_uid}}

# Dorado：local task、代码、outputs、调度依赖、同步链路
bytedcli --json dorado task get {{local_task_id}} --region {{actual_region}}
bytedcli --json dorado task code --task-id {{local_task_id}} --region {{actual_region}}
bytedcli --json dorado task data-outputs --task-id {{local_task_id}} --region {{actual_region}}
bytedcli --json dorado task upstream --task-id {{local_task_id}} --project-id {{local_project_id}} --depth 1 --region {{actual_region}}
bytedcli --json dorado task downstream --task-id {{local_task_id}} --project-id {{local_project_id}} --depth 1 --region {{actual_region}}

# Dorado 实例 / SLA：精确查业务日期实例，再结合目标表分区可读性判断 SLA
bytedcli --json dorado instance record {{local_task_id}} --project-id {{local_project_id}} --schedule "{{YYYY-MM-DD}}+{{HH:mm}}:00" --region {{actual_region}}
bytedcli --json dorado instance list --region {{actual_region}} --project-id {{local_project_id}} --task-id {{local_task_id}}

# Hive 分区：用于确认最新成功实例是否已经产出可读分区；具体命令按 bytedance-hive skill / 当前 CLI 能力选择
bytedcli --json hive detail {{db_name}} {{table_name}} --region {{actual_region}}
```

## CLI 调用规则

- 默认使用全局 `bytedcli`；不要把 `npx -y @bytedance-dev/bytedcli@latest` 写进模板。
- `bytedcli --site` 不是表机房 `region`；跨站点先确认 `--site` / `BYTEDCLI_CLOUD_SITE`，再传 domain 自己的 region。
- Oceanus Global 优先走 `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli oceanus ...`；不要把 Global node uid 当 local Dorado task id。
- Oceanus `global-node-uid get` 的 `--region` 用 `Singapore` 这类平台展示值，不要用 `sg` 这类短 key。
- Oceanus Global project id 只用于 Global node；Dorado upstream / downstream 使用 `dorado task get` 返回的 local `projectId`。
- 401 / 403 先查 `bytedcli --json auth status` 并按目标站点登录；Dorado 权限失败不要用 Hive / IAM 兜底。

# PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: table
title: "{{db_name}}.{{table_name}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
description: "{{中文一句话说明这张表的业务角色、数据层级、粒度和使用边界；不要写英文描述}}"
owner: "{{owner_or_未获取到}}"
region: "{{当前表实际核到的多个机房 / CLI region key，例如 sg, us-ttp, eu-ttp2；未获取到则写 未获取到}}"
data_layer: "{{ODS / DWD / DWM / DWA / ADS / DIM / other；未获取到则写 未获取到}}"
dorado_task_id: "{{global_node_uid_or_local_task_id_or_未获取到}}"
dorado_project_id: "{{project_id_or_未获取到}}"
dorado_task_url: "{{优先 Oceanus Global URL；没有 global 时写 fallback local URL；仍未获取到则写 未获取到}}"
sla: "{{例如 T-1 / T-1 12:00 前 / T+0 hourly / SG=T-1, US=T-2 / 未获取到 / 不适用}}"
topic: "{{topic_slug_from_wiki_business_topics_or_未获取到}}"
status: "{{verified / partial / draft / deprecated}}"
tags:
  - table
  - "{{terminal_if_table_in_terminal_platform_or_delete}}"
  - "{{data_layer_lower_or_delete}}"
  - "{{stable_topic_or_role_tag_or_delete}}"
---

## Table: `{{db_name}}.{{table_name}}`

## 表描述

{{表描述正文}}

## 表粒度

- 粒度：{{一行代表什么；如果未验证，写“预期 / 待验证”，不要写死}}
- 时间粒度：{{daily / hourly / realtime / snapshot / unknown}}
- 粒度证据：{{来自 SQL / DDL / 平台 metadata / owner 说明 / raw 证据}}

## 主键

- 主键 / 去重键：{{key_1, key_2；没有强主键时写常用去重键或待验证}}
- 常用 join key：{{join_key_1, join_key_2}}
- 唯一性 caveat：{{如同一分区是否可能多行；没有证据则写待验证}}

## 分区

- 分区字段：{{p_date / date / hour / zone / region 等}}
- 必带过滤：{{查询时必须带的分区 / 过滤条件}}
- 分区 caveat：{{zone / region / timezone / dynamic partition 等容易误用处}}

## 开发任务链接

- 优先入口：{{Oceanus Global / legacy Dorado / Hive metadata / unknown}}
- Regional local task ids：{{只在已核到时填写，例如 Singapore=304571239, US-TTP=102418830, EU-TTP2=100003842；未核到则写未核到}}
- SLA：{{例如 T-1 / T-1 12:00 前 / T+0 hourly / SG=T-1, US=T-2；未获取到或不适用时写清原因}}
- SLA 证据：{{最新成功实例业务时间、完成时间、目标分区、查询时间、失败 / pending caveat；未核到时写已尝试的证据来源}}
- 任务 caveat：{{global/local id 是否容易混淆、是否未核到代码版本等}}

## 表机房同步信息

- 平台展示机房：{{例如 Singapore / US-TTP / EU-TTP2；未知则删除}}
- DC / Zone：{{如 sg, row, my2, useast 等；未知则写未核到}}
- 副本 / 同步：{{同步方向、replica_sync / DECC / DTS / Blade / hive->ch 等；未核到则写未核到}}
- 同步表 / 传输表：{{source -> target 表、storageRegion、分区映射；无则写未核到}}
- 同步 / 传输任务链接：{{只写 Oceanus Global 任务链接，链接文字用任务名；例如 [des_hdfs_us_outbound_<db>_<table>](<global_url>)；无则写未核到}}
- DECC 工单与链接：{{按三步法填写：1）主 Global task `sourceRegionInfos` 的字段 / schema 变更主 DECC data 链接；2）restore / 同步表 / `des_adapt` 的同步补证 data 链接；3）若两者都确认没有，写 `无 DECC 工单`。每个链接写明来源层级、endpoint、table 和 `[DECC data <dataId>](https://decc.tiktok-row.net/v3/des-hdfs/data?dataId=<dataId>)`；无链接不算完成}}
- 同步 caveat：{{只写会影响使用的差异或风险，例如 sourceRegionInfos 与其他证据不一致、入口权限失败；不要重复解释已写清的链路}}

## 上下游（1级）

- SQL 直接读表：{{upstream_table_1}}, {{upstream_table_2}}
- 调度直接上游：{{upstream_task_or_table_1}}, {{upstream_task_or_table_2}}
- 直接下游：{{downstream_table_or_task_1}}, {{downstream_table_or_task_2}}
- Lineage caveat：{{哪些只是 draft signal / transitive / 未核到}}

## 相近表差异

- 相比 [{{similar_table_1}}](/wiki/{{business}}/tables/{{similar_table_1_file}}.md)：{{核心差异和误用风险}}
- 相比 [{{similar_table_2}}](/wiki/{{business}}/tables/{{similar_table_2_file}}.md)：{{核心差异和误用风险}}

## 相关页面

- [{{topic_or_pipeline_or_metric_or_dataset}}](/wiki/{{business}}/{{category}}/{{file}}.md)：{{关系}}
- [{{related_table}}](/wiki/{{business}}/tables/{{file}}.md)：{{关系}}

## 证据

- [{{evidence_1}}](/raw/{{raw_category_1}}/{{evidence_1_file}}.md)：{{支撑了什么结论}}
- [{{evidence_2}}](/raw/{{raw_category_2}}/{{evidence_2_file}}.md)：{{支撑了什么结论}}
