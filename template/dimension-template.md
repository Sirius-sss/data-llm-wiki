# Dimension Template 使用规则（AGENT-ONLY，不写入 wiki page）

本文件分两部分：

- 本段 `AGENT-ONLY` 是编译规则，只给 agent / 人工编写页面时使用，禁止复制到最终 `wiki/<business>/dimensions/{core,other}/*.md`。
- 下方 `PAGE TEMPLATE` 才是最终 dimension wiki page 的结构。最终页面只保留维度定义、拆分规则、枚举含义、取值口径、适用范围、同名 / 近似字段差异、相关页面、证据，不写取证命令、编译前检查或过程说明。

## 维度维护类型判定硬规则

Ingest dimension page 前，必须先判断 `dimension_maintenance_type`，并作为最终页面 frontmatter 的 `tags` 写入。未完成该判断时，不允许继续编写 dimension page。

`dimension_maintenance_type` 只能三选一：

1. `public_large`：公共大维度。适用于分区字段、时间字段、技术过滤字段，或出现在大量表 / 数据集中的超通用维度。维护重点是统一口径、时区、格式、过滤方式；链接策略是只链接 1-2 个最核心 dataset / table 作为代表，不做全量反链。
2. `shared_core`：共享核心维度。适用于常用业务切分维度，或被多个核心 dataset / table / dashboard 复用的维度。维护重点是业务含义、枚举或映射来源、适用范围、近似字段差异；链接策略是链接权威来源和少量核心消费资产，并在字段口径不一致时进行链接和写清差异。
3. `local`：局部维度。适用于单表、单数据集、单场景使用的低频维度、实验维度、debug 维度、临时标签。维护重点是上下文、来源资产、使用限制；链接策略是链接所有已知相关 dataset / table wiki页面。

判定顺序：先判断是否命中 `public_large`；否则判断是否命中 `shared_core`；都不命中则判为 `local`。`core / other` 只决定维护优先级，`dimension_maintenance_type` 决定链接范围和差异说明深度。

## 页面成品边界

最终 dimension page 只保留这些正文栏目：

1. `维度定义`
2. `拆分规则`
3. `枚举含义`
4. `取值口径`
5. `适用范围`
6. `同名 / 近似字段差异`
7. `相关页面`
8. `证据`

Dimension page 沉淀核心维度和其他维度的业务定义、拆分规则、枚举含义、取值路径和使用边界。一个页面只属于一个业务，不要把跨业务同名维度写成通用 canonical。
Dimension page 必须链接相关 dataset wiki page 和 table wiki page；如果暂时缺少对应页面，先补齐最小 stub 或明确阻塞，不能产出没有数据集 / 表链接的孤立维度页。

## Frontmatter 规则

- `business` 必须和路径 `wiki/<business>/dimensions/{core,other}/...` 一致。
- `type` 固定为 `dimension`。
- `description` 用中文一句话说明维度定义、拆分方式、取值口径和用途。
- `tags` 必须包含 `dimension`，以及 `public_large / shared_core / local` 之一；其他 tag 保留少量稳定短词，不写字段全集、任务 id、日期或一次性需求名。

## core / other 目录规则

- 核心维度落在 `wiki/<business>/dimensions/core/`，并纳入定期维护。
- 其他维度落在 `wiki/<business>/dimensions/other/`，只在具体需求触发时 ingest，不纳入定期维护。
- 不允许把 dimension 页面直接写在 `wiki/<business>/dimensions/` 根目录。

## 页面命名规则

- 文件名优先使用维度原始名称 / canonical 字段名的 kebab-case，例如 `is_ecom_intent` -> `is-ecom-intent.md`。
- 不要篡改、缩写、扩写或新增维度名称中没有的内容；不要追加表名、dataset id、日期、业务词或一次性需求名。
- 同业务下同名维度使用同一页 page 维护，不因出现在多个 dataset / table 中而拆页；必须在 `相关页面` 链接所有相关 dataset / table，并在 `同名 / 近似字段差异` 写清各来源差异。
- 近似但非同名字段优先分别建页，并在 `同名 / 近似字段差异` 互相链接；只有用户或证据明确它们是同一 canonical 维度时，才合并到同一页。

## 取证顺序

1. 先确认唯一业务 `<business>`；一次 ingest 只允许触达一个业务。
2. 优先查已有 `wiki/<business>/dimensions/core/` 和 `wiki/<business>/dimensions/other/`，确认是否已有同口径维度页。
3. 用 DataPi 查维度定义、枚举、适用指标和 owner。
4. 用 Coral / Hive 查字段、DDL、枚举来源表、分区、字段注释和 lineage。
5. 用 Dorado / Oceanus 查维度生成 SQL、CASE WHEN、join 映射、草稿与上线版本差异。
6. 用 Aeolus / DataHub 验证维度在 dataset 或看板里是否已暴露、展示名是否改写、默认过滤是否影响取值。
7. 写 dataset / table 链接前先扫描 `wiki/<business>/datasets/` 和 `wiki/<business>/tables/`；目标页不存在时，按对应模板的 stub 规则先创建同目录 stub。

## 工具与命令

工具结果是补证据，不直接替代知识库结论。关键结果必须先落入 `raw/`，再从 `raw/` 编译进 `wiki/`。本节先保留工具入口和命令占位；真实 ingest 验证后再补齐稳定命令、参数和 caveat。

推荐补证据入口：

- DataPi：维度定义、枚举、适用指标、owner。
- Coral / Hive：字段、DDL、枚举来源表、分区、字段注释、lineage。
- Dorado / Oceanus：CASE WHEN、join 映射、生成任务、草稿/上线差异。
- Aeolus / DataHub：dataset 暴露、展示名、默认过滤、白皮书说明。

```bash
# TODO: 真实 ingest 后补齐 dimension 取证的稳定命令
bytedcli --json {{domain}} --help
bytedcli --json {{domain}} {{subdomain}} --help
```

## CLI 调用规则

- 默认使用全局 `bytedcli`；不要把 `npx -y @bytedance-dev/bytedcli@latest` 写进日常模板，除非环境完全无法全局安装。
- 结构化输出写 `bytedcli --json <domain> ...`，不要写成 `<domain> ... --json`。
- 不确定命令或参数时先跑 `bytedcli <domain> --help` / `bytedcli <domain> <subdomain> --help`，不要猜。
- `bytedcli --site` 不是表机房 `region`；跨站点时先确认 `--site` / `BYTEDCLI_CLOUD_SITE`，再传 domain 自己的 `--region`。
- 平台工具只用于补证据；不得把未核实的平台结果直接包装成 wiki 中已有的 canonical 结论。
- 默认只读线上信息；没有用户在当前消息里的明确授权，不执行测试运行、回填、重跑、上线、提交审批、发布或修改草稿等写操作。
- 维度枚举、CASE WHEN、映射表和 dataset 展示名不一致时，保留冲突来源和适用范围，不要强行合并成单一口径。
- 如果维度是由底层枚举字段派生的布尔标识，例如 `is_ecom_intent = IF(ecom_intent_cate IS NOT NULL, 1, 0)`，页面必须同时保留源枚举字段和布尔派生逻辑，避免把枚举值直接等同于布尔字段。
- Dataset 中的维度展示名可能经过二次表达式包装；写 canonical 维度口径时优先锚定生产表字段 / SQL，再补充消费层展示名。
- `适用范围` 只写适用业务问题、统计粒度、过滤条件、使用边界和常见误解；不要在这里写 dataset / table 链接。
- dataset / table wiki 链接必须统一写在 `相关页面`；raw 证据链接必须统一写在 `证据`。
- 同名维度不拆多页；多 dataset / table 的字段表达式、展示名、枚举或过滤条件不一致时，在 `同名 / 近似字段差异` 按来源列清，不要强行合并成无差异口径。
- 目标站点 401 / 403 时，先检查登录状态并补登录；权限失败需要记录 caveat，不要用无关工具硬兜底。

# PAGE TEMPLATE（只复制本段到 wiki page）

---
business: "{{business}}"
type: dimension
title: "{{dimension_title}}"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
description: "{{中文一句话说明这个维度的定义、拆分方式、取值口径和用途}}"
owner: "{{owner_or_delete}}"
status: "{{verified / partial / prd-only / deprecated}}"
tags:
  - dimension
  - "{{public_large / shared_core / local}}"
---

# Dimension: `{{dimension_title}}`

## 维度定义

- 定义：{{这个维度在当前业务下是什么意思}}
- 业务对象：{{query / request / session / ad / user / country / experiment / dataset row / other}}
- 默认口径：{{默认值、默认 filter 或默认映射}}

## 拆分规则

- 拆分方式：{{按什么规则分组、分桶、分类}}
- 生成逻辑：{{字段、CASE WHEN、映射表、维表或 dataset 配置}}
- 新增值处理：{{遇到未列举值时怎么解释 / 是否需要回写 wiki}}

## 枚举含义

- `{{enum_value_1}}`：{{含义}}
- `{{enum_value_2}}`：{{含义}}
- 默认值 / 兜底值：{{Other / Unknown / -1 等}}
- 枚举 caveat：{{哪些枚举仅来自 PRD、哪些已在生产证据中验证}}

## 取值口径

- 来源字段 / 表达式：{{字段、CASE WHEN、映射逻辑}}
- 来源表：{{table links}}
- 过滤条件：{{取值前必须满足的条件}}
- 时间 / 分区要求：{{p_date、hour、zone 等}}
- 生成任务：{{Oceanus Global / Dorado task / unknown}}

## 适用范围

- 适用业务问题：{{哪些业务问题可以使用这个维度拆分}}
- 适用统计粒度：{{query / request / session / ad / user / day / hour / dataset row / other}}
- 适用过滤条件：{{哪些默认 filter 或前置条件下可以复用}}
- 不适用范围：{{不能直接沿用的场景或其他业务口径}}
- 常见误解：{{不等于什么、最容易混淆什么}}

## 同名 / 近似字段差异

| 字段 / 展示名 | 所在 dataset / table | 取值或表达式 | 差异说明 |
| --- | --- | --- | --- |
| `{{field_or_display_name}}` | {{dataset_or_table_link}} | {{field_or_expression}} | {{与当前 canonical 维度的差异；无差异则写“同口径”}} |

## 相关页面

- 相关 datasets：{{必须链接相关 dataset wiki page；没有则先补 stub 或说明阻塞}}
- 相关 tables：{{必须链接相关 table wiki page；没有则先补 stub 或说明阻塞}}
- 相关指标：{{metric wiki links or delete}}
- 相关 pipeline / 血缘：{{pipeline wiki links or delete}}

## 证据

- raw 证据：{{raw/ 中的平台检查、字段导出、PRD、SQL 证据页面链接}}
- 线上入口：{{DataPi / Aeolus / DataHub / Coral / Dorado link or delete}}
