# Table Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/tables/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 table wiki page 的结构。所有 table 页面必须按 `PAGE TEMPLATE` 的栏目顺序产出；不要把本段取证规则、CLI 命令、踩坑说明写进 wiki page 正文。

## 页面成品边界

最终 table page 只保留这些正文栏目：

1. `表描述`
2. `表粒度`
3. `主键`
4. `分区`
5. `开发任务链接`
6. `表机房信息`
7. `上下游（1级）`
8. `相近表差异`
9. `相关页面`
10. `证据`

Frontmatter 已经表达的信息，不要在正文机械重复。例如：

- `dorado_task_url` 已经有主开发链接时，正文 `开发任务链接` 只补充 local task mapping、global/local 关系、fallback 说明；如果没有补充信息，可写一句“主链接见 frontmatter”。
- `region` 已经列出机房时，正文 `表机房信息` 只补充平台展示 label、dc / zone、副本 / 同步、各机房 task id、同步表 / 传输任务链接、DECC 链接 / 工单等 frontmatter 没有的细节；不要简单重复同一串 region。
- `owner`、`data_layer`、`status`、`tags` 不要在正文单独开段重复。
- `上下游（1级）` 要区分 SQL 直接读表、scheduler direct upstream task、direct downstream；不要把 transitive source 写成一级上下游。能链接到已有 wiki 页面时，优先使用 wiki 页面链接。
- `证据` 只放 raw 页面链接和每个证据支撑的结论；证据强度优先级默认是 `raw/code` > 可核对的平台元数据或调查证据 > `raw/prds` > `raw/onepagers`。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/tables/...` 一致。
- `type` 固定为 `table`。
- `description` 必须是中文一句话，说明业务角色、数据层级、粒度和使用边界；不要写英文描述。
- `region` 只写当前这张表通过 CLI / 平台证据实际核到的机房 / CLI region key，多个用英文逗号分隔；不要照抄平台通用枚举，也不要只写主机房。
- `dorado_task_url` 必须优先写 Oceanus Global / Global node URL；只有通过表名、任务名、producer task、local task mapping 都找不到 global 入口时，才按 `sg -> us-ttp -> eu-ttp2 -> 其他已核到机房` 的顺序写一个最可靠的 local Dorado URL，并在正文 `开发任务链接` 说明 fallback。
- 所有表相关开发链接都遵循“Global first”：主生产表、同步表、传输表、DES-HDFS / DECC outbound task、replica 任务，只要能定位 Oceanus Global node，就把 Global URL 写成主链接；最终 wiki 页的任务链接文字直接用表内任务名，例如 `[des_hdfs_us_outbound_xxx](global_url)`。local Dorado task id、regional task URL、Dorado Transfer Task Link 只放 raw 证据或 caveat 摘要，不要作为最终页链接。
- `tags` 保留用于低成本召回辅助，不是 canonical 事实来源。默认保留 `table`；可追加少量稳定短词，例如数据层 `dim/dwd/dwm/dwa/ads`、主题 `intent/adgap/traffic/lineage`、角色 `source/canonical/consumer`。不要写 owner、日期、task id、region、字段全集、一次性需求名或长句。

## 页面命名规则

- 文件名优先使用物理表名的 kebab-case；有库名前缀时默认使用 `table_name`，例如 `ad_dwa.dwa_search_traffic_adgap_di_utc0` -> `dwa-search-traffic-adgap-di-utc0.md`。
- 不要篡改、缩写、扩写或新增表名中没有的内容；不要追加 owner、task id、日期、业务词或一次性需求名。
- 只有同业务下存在不同库的同名表冲突时，才允许追加最小冲突消解信息，例如 `db_name`。

## 取证顺序

写 table page 前先完成取证；取证结果需要先进入 `raw/code/` 或 `raw/references/`，然后再编译进 `wiki/`。

1. 先确认目标业务 `<business>`，不能确定时先澄清；一次 ingest 只允许触达一个业务。
2. 先查已有 `wiki/<business>/tables/`，如果页面已存在，按本模板更新且保留已有有效内容。
3. 用 Coral / Hive / DataLeap Catalog 查表 metadata、DDL、分区、owner、producer task、一级 lineage。
4. 用 Dorado / Oceanus 查开发任务、Global node、regional local task ids、草稿 SQL、上线版本、scheduler dependency、task outputs。
5. 如果拿到的是 local Dorado task id 或 regional Dorado Transfer Task Link，必须反查 Oceanus Global：优先用 `oceanus node local-task-id get` 或按表名 / 任务名 `tree-node search`，再 `node get` 确认 node uid、name、type、project id 和 local mapping。能找到 Global node 时，页面主链接写 Global URL，local 链接只作补充。
6. 如果表存在多机房、副本、同步表或传输表，必须继续查 Dorado 下游 / 上游、task outputs、Oceanus Global node 和 DECC 信息；最终页面必须给出已核到的同步方向、同步/传输任务 Global 链接、local task mapping、目标表、DECC Link、DECC Transfer Job ID / 工单信息。没有核到时写“未核到”，不要省略。
7. 写入 `相近表差异`、`相关页面`、`上下游（1级）` 的 table 链接前，先扫描当前业务的 `wiki/<business>/tables/`。如果要链接的表页不存在，先在同目录创建一个最小 stub 页面，再写链接；后续真正写这张表时，先扫描是否已有 stub，有则在原页面上补齐内容，不要另建重复文件。
8. 只写已经由 `raw/` 或平台证据支持的结论；证据不足的内容必须写成“未核到 / 待验证”，不要包装成 canonical。

## 缺失表页 stub 规则

当 table page 需要链接到另一张表，但 `wiki/<business>/tables/<target-file>.md` 不存在时，先创建同目录最小 stub，避免 Obsidian 点击链接时生成错误路径或空文件。

Stub 只保留最小 frontmatter 和标题，不写未验证结论：

```markdown
---
business: "{{business}}"
type: table
title: "{{db_name}}.{{table_name}}"
created: "YYYY-MM-DD"
description: "待补充：该表页由链接占位自动创建，尚未完成取证。"
status: "stub"
tags:
  - table
  - stub
---

# Table: `{{db_name}}.{{table_name}}`

> Stub page. 尚未完成取证；后续写表时在本页直接补齐，不要新建重复页面。
```

Stub 命名规则：遵循上方页面命名规则；如果同名可能冲突，再补库名。Stub 不替代 ingest，不能写 canonical 结论，也不能跳过后续 raw 证据沉淀。

## 多机房 / 同步 / DECC 取证规则

这部分只用于取证，不要复制到 wiki page 正文。目标是让最终 table page 的 `表机房信息` 既简洁又可追溯。

### 判断入口

- 先用 `hive search/detail` 或 Coral 查当前表实际存在的 region、`PRIMARY / SECONDARY`、`producerDoradoTasks`、`globalTables`、`replicaCids`；不要用平台通用枚举猜 region。
- 对每个 producer task 跑 `dorado task get`，记录真实 `projectId`。后续 `dorado task downstream/upstream` 必须使用这个 local Dorado `projectId`，不要误用 Oceanus Global project id。
- 对主生产 task 跑 `dorado task downstream --depth 1`，重点识别 `replica_sync`、`global_hsql`、`des_hdfs_*`、`*_cross_region`、`distcp_*`、`common-dts-*`、`hive_to_*` 等同步 / 传输候选。
- 对候选 task 跑 `dorado task get` + `dorado task data-outputs` + 必要时 `dorado task upstream`，确认它是实际同步任务、跨区汇聚任务、传输表，还是只是不应写成主证据的手动 / 历史 / 空代码 shell 任务。

### 最终页面必须沉淀什么

如果核到同步/传输信息，最终 table page 的 `表机房信息` 必须至少写清：

- 同步方向：例如 `SG PRIMARY -> VA SECONDARY`、`US_TTP -> SG(zone=us)`、`EU_TTP2 -> SG(zone=eu)`。
- 同步 / 传输任务：最终页只写 Global URL，链接文字直接用 Global node 的任务名；local task id、local Dorado URL、Dorado Transfer Task Link 留在 raw 证据页，不要塞进最终 wiki 页的任务链接行。
- 传输表 / 目标表：source table、target table、storageRegion、分区映射；`data-outputs` 能确认时以它为准。
- DECC 信息：`DECC Link`、`DECC Transfer Job ID`、`DECC Channel Data ID`、`DECC Channel ID`、DECC 工单 / ticket 链接或编号；查不到的字段写 `未核到`，不要空着。
- Caveat：例如 `sourceRegionInfos.deccTransferJobId` 为空但 SQL 注释里有 Transfer Job ID、shell task 代码为空、TTP region 鉴权失败、US/EU local transfer task 未登录无法打开等。

### 识别规则

- `replica_sync` 且 task code 出现 `copy overwrite ... from primary ... to (...)`：可写成副本同步任务；目标表和分区优先用 `data-outputs` 确认。
- `global_hsql` / `des_hdfs_*` 且 SQL 注释包含 `DECC Link`、`Dorado Transfer Task Link`、`DECC Transfer Job ID`：可写成 DECC / DES-HDFS outbound 传输链路；还必须反查 Oceanus Global node，把 Global URL 作为最终 wiki 页主入口。DECC / local transfer 链接和 ID 原样沉淀到 raw 证据页；最终 wiki 页只保留必要的 DECC ID 摘要和 Global 任务链接。
- `global_hsql` / `*_cross_region` 只从远端表 `US.*` / `EU2.*` / 其他跨区别名读取并写回主表，但没有明确 DECC Job ID：写成跨区汇聚任务；不要强行写成 DECC 工单已核到。
- `distcp_*` / `shell` / `common-dts-*` 只有名字像同步任务但 `code` 为空或 upstream 不完整时，只能写“疑似 / 历史 / 手动补数任务”；除非 `data-outputs`、脚本、实例日志或 owner 证据能确认，不要作为主同步链路。
- 同一张表同时有 `replica_sync` 和 `des_hdfs_*` 时，分别写清：`replica_sync` 负责主表到副本，`des_hdfs_*` 负责远端机房数据传输/汇聚，不能合并成一个任务。
- 如果 Dorado task 注释和 `sourceRegionInfos` 冲突，优先保留两者并写 caveat；例如注释里有 `DECC Transfer Job ID`，但 `sourceRegionInfos.deccTransferJobId` 为空，要写明“Job ID 来自 task code 注释”。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果落入 `raw/` 后再编译。

```bash
# 表搜索 / metadata / DDL / 分区 / lineage / producer task
bytedcli --json coral search --region {{candidate_region}} --query "{{table_name}}" --type-name HiveTable --limit 10
bytedcli --json coral hive table get --region {{candidate_region}} --db-name {{db_name}} --table-name {{table_name}}
bytedcli --json coral hive table ddl --region {{candidate_region}} --db-name {{db_name}} --table-name {{table_name}}
bytedcli --json coral hive table partitions --region {{candidate_region}} --db-name {{db_name}} --table-name {{table_name}} --limit 20
bytedcli --json coral hive table lineage --region {{candidate_region}} --db-name {{db_name}} --table-name {{table_name}} --direction BOTH
bytedcli --json coral hive table dorado-tasks --region {{candidate_region}} --db-name {{db_name}} --table-name {{table_name}}

# DataLeap Catalog / Hive 补查
bytedcli --json hive search --query "{{table_name}}" --type HiveTable --region {{candidate_region}}
bytedcli --json hive detail {{db_name}} {{table_name}} --region {{candidate_region}}
bytedcli --json hive rows {{db_name}} {{table_name}} --region {{candidate_region}}
bytedcli --json hive lineage {{guid_or_delete}} --region {{candidate_region}} --depth 2

# Oceanus Global node 与 local task mapping
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id {{project_id_or_delete}} --keyword "{{table_name_or_task_keyword}}"
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node get --node-id {{global_node_uid_or_delete}}
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus node local-task-id get --global-node-uid {{global_node_uid_or_delete}}
# 传输表 / 同步任务如果按完整任务名搜不到，改用表名搜，再从结果里选择 des_hdfs_* / replica / transfer global node
BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli --json oceanus tree-node search --project-id {{project_id_or_delete}} --keyword "{{table_name}}"

# Dorado local task；若有多个 local task，逐个实际 region 查，不要只查第一个
bytedcli --json dorado task get {{local_task_id_or_delete}} --region {{actual_region}}
bytedcli --json dorado task code --task-id {{local_task_id_or_delete}} --region {{actual_region}}
bytedcli --json dorado task data-outputs --task-id {{local_task_id_or_delete}} --region {{actual_region}}
bytedcli --json dorado task upstream --task-id {{local_task_id_or_delete}} --project-id {{local_dorado_project_id}} --depth 1 --region {{actual_region}}
bytedcli --json dorado task downstream --task-id {{local_task_id_or_delete}} --project-id {{local_dorado_project_id}} --depth 1 --region {{actual_region}}

# 多机房 / DECC / 传输表补查；只读 list/detail，不要 apply / update
bytedcli --json dorado decc endpoints --database {{db_name}} --decc-region {{source_decc_region}} --target-region {{target_decc_region}} --region {{actual_region}}
bytedcli --json dorado decc datas --endpoint-id {{endpoint_id}} --decc-region {{source_decc_region}} --target-region {{target_decc_region}} --region {{actual_region}}
bytedcli --json decc hdfs-channel --help
bytedcli --json decc hdfs-data --help
bytedcli --json decc ticket --help
```

## CLI 调用规则

- 默认使用全局 `bytedcli`；不要把 `npx -y @bytedance-dev/bytedcli@latest` 写进日常模板，除非环境完全无法全局安装。
- 结构化输出写 `bytedcli --json <domain> ...`，不要写成 `<domain> ... --json`。
- 不确定命令或参数时先跑 `bytedcli <domain> --help` / `bytedcli <domain> <subdomain> --help`，不要猜。
- `bytedcli --site` 不是表机房 `region`；跨站点时先确认 `--site` / `BYTEDCLI_CLOUD_SITE`，再传 domain 自己的 `--region`。
- TikTok ROW / SG / VA / TTP 等跨站点命令需要确认 `BYTEDCLI_CLOUD_SITE` 或 `--site`；生产网环境先 `export BYTEDCLI_NETWORK_PROFILE=prod`。
- Oceanus Global 链接优先走 `BYTEDCLI_CLOUD_SITE=i18n-tt bytedcli oceanus ...`；不要把 global node uid 当成本地 Dorado task id。
- 如果 local task 或 Dorado Transfer Task Link 已经拿到，但 Global node 还没拿到，必须继续用表名 / 任务名搜索 Oceanus Global 并核对 `node local-task-id get`；只有 Global 确实找不到，才能把 local URL 写成 fallback 主入口。
- Oceanus Global project id 只用于 Global node；Dorado `downstream/upstream` 必须使用 `dorado task get` 返回的 local `projectId`。例如 Global project `1156` 不能替代 local Dorado project `150000021`。
- 目标站点 401 / 403 时，先 `bytedcli --json auth status`，再对目标站点单独 `auth login`；Dorado 某些 region 需要 session / titan 鉴权。
- Dorado 权限失败不要用 Hive / IAM 兜底；实例日志里如果是 `NoPrivilegeException`，后续走 Coral 权限申请流程。

# PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: table
title: "{{db_name}}.{{table_name}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
description: "{{中文一句话说明这张表的业务角色、数据层级、粒度和使用边界；不要写英文描述}}"
owner: "{{owner}}"
region: "{{当前表实际核到的多个机房 / CLI region key，例如 sg, us-ttp, eu-ttp2；未知则写 unknown}}"
data_layer: "{{ODS / DWD / DWM / DWA / ADS / DIM / other}}"
dorado_task_id: "{{global_node_uid_or_local_task_id_or_delete}}"
dorado_project_id: "{{project_id_or_delete}}"
dorado_task_url: "{{优先 Oceanus Global URL；没有 global 时写 fallback local URL；没有则删除本行}}"
status: "{{verified / partial / draft / deprecated}}"
tags:
  - table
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
- 任务 caveat：{{global/local id 是否容易混淆、是否未核到代码版本等}}

## 表机房信息

- 平台展示机房：{{例如 Singapore / US-TTP / EU-TTP2；未知则删除}}
- DC / Zone：{{如 sg, row, my2, useast 等；未知则写未核到}}
- 副本 / 同步：{{同步方向、replica_sync / DECC / DTS / Blade / hive->ch 等；未核到则写未核到}}
- 同步表 / 传输表：{{source -> target 表、storageRegion、分区映射；无则写未核到}}
- 同步 / 传输任务链接：{{只写 Oceanus Global 任务链接，链接文字用任务名；例如 [des_hdfs_us_outbound_<db>_<table>](<global_url>)；无则写未核到}}
- DECC 工单与链接：{{DECC Link、DECC Transfer Job ID、DECC Channel Data ID、DECC Channel ID、ticket / 工单链接；无则写未核到}}
- 同步 caveat：{{例如 code 注释与 sourceRegionInfos 不一致、shell code 为空、跨站点鉴权失败}}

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
