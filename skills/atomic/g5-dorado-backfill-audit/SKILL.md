---
name: g5-dorado-backfill-audit
description: "审计和发起 Dorado/DataLeap 普通回溯。用户提到回溯、补数、rerun、分区检查、上游实例状态检查、deep backfill、实例缺失、上游是否满足或跨机房回溯时使用。默认走普通 rerun / single_task_rerun，并拼接分区检查和上游实例状态检查参数；只有必要时才询问并调用 deep backfill。"
packageType: data-dev
---

# G5 Dorado Backfill Audit

用于 Dorado 回溯的只读发现、计划确认和执行提交。

核心规则一句话：**默认普通 rerun，不默认 deep backfill；普通 rerun 也要拼接分区检查和上游实例状态检查参数。**

## 默认策略

- 默认执行类型：`triggerType=rerun` + `backfillScope/scope=single_task_rerun`。
- 默认检查项：`checkTypes=["hive-table-partition","upstream-instance-status"]`。
- `hive-table-partition` 对应 UI 的“表分区检查”。
- `upstream-instance-status` 对应 UI 的“上游实例状态检查”。
- 不默认使用 `triggerType=backfill` / `single_task_backfill`。
- 不默认传复查人；平台明确要求复查人时停止，向用户索要账号。
- 不默认传 `--skip-check`；调度依赖默认遵循平台检查，等价于 `skipCheck=false`。
- 用户明确要求“只返回链接 / 不核验”时，提交成功后只返回详情链接和必要 ID，不做实例、分区、上游等慢速核验。

## 经验复用与 fast path

当同一任务或同一类任务已经在当前对话、历史本地记录或平台返回中完成过一次成功提交验证，且以下关键字段保持一致时，可以走 fast path，跳过重复探索：

- `taskId`、`projectId`、`region`、`dc`、`cluster`、`queue` 已确认。
- 任务参数形态已确认，例如 SQL/任务定义需要显式传 `zone=<value>`。
- 普通 `/task/lookBack` payload 已验证能同时携带 `inputParams` 和 `checkTypes`。
- 已确认当前 `bytedcli dorado task rerun` 路径不能满足本次检查项或参数要求，例如会固定 `checkTypes=[]`。
- 已确认本需求不需要 deep backfill，除非用户明确要求或平台拒绝普通 rerun 并明确要求 deep backfill。

fast path 可以跳过：

- 重复搜索任务名到 taskId/projectId 的映射。
- 重复解析已确认过的 SQL 参数形态。
- 重复试错不满足能力的 CLI 路径。
- 重复讨论是否默认 deep backfill。
- 默认生成本地 `raw/references/回溯计划_*.md` 文件。

fast path 仍必须保留：

- 每个新日期或新日期范围的最终执行前确认；旧日期的确认不能迁移到新日期。
- 同任务、同业务日期、同关键参数的活跃 `rerun/backfill` 轻量查重。
- 提交后最小核验：详情链接、`backfillId`、`triggerId/taskTriggerId`、目标业务日期实例是否展开、`checkTypes` 是否包含表分区检查和上游实例状态检查、`inputParams` 是否包含目标参数、队列/集群是否正确。

本地文档规则：除非用户明确要求“保存/沉淀成本地报告/生成回溯计划文档”，或外层 workflow 明确要求产物落盘，否则不要创建本地回溯计划文件。普通单任务回溯默认只在对话中展示确认配置，并在提交成功后返回链接和关键 ID。

## 何时使用 deep backfill

只有以下情况才考虑 deep backfill：

- 用户明确说“深度回溯”、“deep backfill”或指定 `single_task_backfill`。
- 普通 `rerun + single_task_rerun + checkTypes` 被平台拒绝，且错误明确提示必须使用 deep backfill。
- 多任务链路、跨机房或平台策略明确要求 deep backfill。

使用 deep backfill 前必须先向用户说明原因，并重新确认执行计划。未经确认不得自动从普通 rerun 切到 deep backfill。

deep backfill 形态：

```json
{
  "triggerType": "backfill",
  "backfillScope": "single_task_backfill",
  "checkTypes": ["hive-table-partition", "upstream-instance-status"]
}
```

## 执行前确认

任何线上写操作前必须先展示一份中文最终计划，并等待用户明确回复“确认执行 / 按这个执行 / 可以执行”。

最终计划要优先写给人看，避免只展示裸参数名。技术字段可以放在括号里辅助追踪。检查项、依赖策略和复查人策略必须用“已勾选 / 不勾选 / 无需 / 遵循”等中文状态表达清楚。

推荐展示格式：

```text
请确认本次回溯配置：
- 回溯日期：<YYYY-MM-DD> 至 <YYYY-MM-DD>
- 目标任务：<任务名>（taskId=<task_id>，projectId=<project_id>，region=<region>）
- 任务参数：<例如 zone=row；无参数则写“无”>
- 执行资源：集群 <cluster>，队列 <queue>
- 最大并行数：<n>（默认 5）
- 执行方式：普通重跑，非深度回溯（rerun / single_task_rerun）
- 表分区检查：已勾选（hive-table-partition）
- 上游实例状态检查：已勾选（upstream-instance-status）
- 调度依赖检查：遵循依赖，上游完成后再执行（skipCheck=false）
- 回溯不影响例行调度：不勾选（notAffectSysDownstreamSchedule=false）
- 回溯不影响例行数据：不勾选（notAffectSysDownstreamData=false）
- 复查人：无需；如果平台强制要求复查人，会停止并请你提供账号
- 提交后处理：<只返回链接 / 需要核验实例与分区>

请回复“确认执行”后我再提交；如果要改配置，请直接指出字段和值。
```

最终计划至少包含上述信息；如果用户要求“只返回链接 / 不核验”，提交后处理写成“只返回链接，不做实例、分区、上游等慢速核验”。

用户在计划展示前说过的“拉起 / 开始 / 直接跑 / 不用纠结”不能替代最终确认。

## 只读发现

执行前用只读命令补齐必要事实：

```bash
bytedcli --site <site> -j dorado task get <task_id> --region <region>
```

记录：

- `taskId`、`projectId`、`region`、`dc`。
- 任务名、状态、是否 deployed、`lookbackNoteType`。
- `cluster`、`queue`。
- 任务依赖。
- SQL 或任务定义里是否存在 `{{zone}}`、`${date}` 等参数。

如需轻量重复检查，可查同任务实例列表：

```bash
bytedcli --site <site> -j dorado instance list \
  --region <region> \
  --project-id <project_id> \
  --task-id <task_id> \
  --page 1 --page-size 80
```

重复检查只用于发现同任务、同日期、同关键参数是否已有活跃 `rerun/backfill`；不要把历史成功 system 实例自动当作本轮完成。

## 链路回溯审计与执行顺序

当用户要求“回溯一条链路”“整条链路补数”“上游到下游一起跑”时，先做链路级只读审计，再给执行顺序；不要把“执行顺序”默认写成本地“回溯计划”文件。

链路审计至少覆盖：

- 识别链路节点：上游源任务、中间任务、cross-region / remote view、下游任务或 dataset sync 节点。
- 按业务日期检查每个节点的任务资格、实例覆盖、上游状态和必要的分区可读性。
- 递归检查直接和间接依赖；跨机房链路必须确认远端本地源数据先完成，再执行 cross-region，再执行本地/下游任务。
- 按“已满足 / 阻断 / 未确认 / 已忽略”分类，不只输出成功率或缺失天数。
- 下游可执行日期取所有未忽略上游可用日期的交集。

链路输出默认是对话内的“审计结论 + 下一步执行顺序”，例如：

```text
链路回溯审计结论：
- 日期范围：<start> 至 <end>
- 已满足节点：<tasks>
- 阻断节点：<tasks/dates/reasons>
- 未确认节点：<tasks/reasons>
- 已忽略链路：<tasks/reasons>
- 建议执行顺序：先上游，再 cross-region / remote view，再下游 / dataset sync
- 写操作确认：每一阶段提交前都需要用户确认
```

链路中每个阶段如果涉及线上写操作，仍按“执行前确认”要求单独展示最终配置并等待确认；上一阶段的确认不能自动授权下一阶段。

## 普通 rerun 提交方式

优先级固定如下，后续不要为同一问题重复翻 `bytedcli` 源码确认 `checkTypes` 能力：

1. 首选 native `/task/lookBack` 请求，显式传 `checkTypes` 和 `inputParams`。
2. 只有确认某个 CLI 命令同时支持 `inputParams` 与两个检查项时，才可用 CLI 直提。
3. 当前已知 `bytedcli dorado task rerun` 可带 `--input-params`，但其 lookBack 实现会固定 `checkTypes: []`；不要用它提交需要“表分区检查 / 上游实例状态检查”的普通回溯。
4. `task commit` / `task commit-approval` 的 `triggerConfig.checkTypes` 属于发布链路，不用于“只拉起历史分区回刷”的默认路径。

如果当前 CLI 支持透传检查项，可用支持检查项的普通 rerun 命令，例如旧 `dleap-cli`：

```bash
dleap dorado task batch rerun \
  --task-ids <task_id> \
  --project-id <project_id> \
  --start-biz-day <YYYY-MM-DD> \
  --end-biz-day <YYYY-MM-DD> \
  --max-parallelism 5 \
  --message '数据回刷' \
  --specify-queue \
  --cluster <cluster> \
  --queue <queue> \
  --check-hive-partition \
  --check-upstream-dependency \
  --region <region>
```

注意：旧 `dleap-cli` 的该命令可能没有 `inputParams` 入口。目标任务需要 `zone=row` 等参数时，优先使用 native `/task/lookBack` payload，避免参数丢失。

当前 `bytedcli dorado task rerun` 直跑路径可能会固定 `checkTypes: []`；如果用户要求勾选检查项，不要用它声称“已勾选分区检查和上游检查”。

## 普通 rerun native payload

需要检查项或任务参数时，优先用普通 `/task/lookBack` payload：

```json
{
  "opId": "<task_id>",
  "opName": "<task_name>",
  "insOpType": null,
  "backfillCheckType": "reviewPolicy",
  "backfillScope": "single_task_rerun",
  "startBizDay": "<YYYY-MM-DD>",
  "endBizDay": "<YYYY-MM-DD>",
  "rerunPriority": 1,
  "maxParallelism": 5,
  "message": "数据回刷",
  "name": "<task_name>",
  "reviewUserName": "",
  "rootTaskIds": ["<task_id>"],
  "skipCheck": false,
  "runtimeConfig": "{}",
  "taskLevels": [{"taskId": "<task_id>", "level": 0}],
  "triggerNodes": [
    {
      "taskId": "<task_id>",
      "projectId": "<project_id>",
      "taskTime": "<YYYY-MM-DD> 00:00:00.000"
    }
  ],
  "triggerType": "rerun",
  "notAffectSysDownstreamSchedule": false,
  "notAffectSysDownstreamData": false,
  "checkTypes": ["hive-table-partition", "upstream-instance-status"],
  "enableInstanceStatusMonitor": true,
  "specifyQueueForLookback": true,
  "lookBackQueueMode": "multi_queues",
  "lookBackTimeDivisionQueues": [
    {
      "startTime": "00:00",
      "endTime": "23:59",
      "region": "<region>",
      "dc": "<dc>",
      "clusterName": "<cluster>",
      "queue": "<queue>"
    }
  ],
  "cluster": "<cluster>",
  "inputParams": [
    {"name": "zone", "paramValue": "<zone>", "type": "task_custom"}
  ]
}
```

关键判定：

- `triggerType` 必须是 `rerun`。
- `backfillScope` 必须是 `single_task_rerun`。
- `checkTypes` 必须包含 `hive-table-partition` 和 `upstream-instance-status`。
- 仅因为有 `checkTypes`，不能判定为 deep backfill。

### 已验证 native 调用模板

可直接复用 bytedcli 安装包中的 Dorado API 认证与 HTTP 工具发起 `/task/lookBack`，无需重复查找 `checkTypes` 字段。下面模板只展示调用形态；实际执行前仍必须先展示最终计划并等用户确认。

```bash
node - <<'NODE'
const root = '/Users/bytedance/Library/Application Support/fnm/node-versions/v24.15.0/installation/lib/node_modules/@bytedance-dev/bytedcli/dist';
const dorado = require(root + '/api/dorado');
const http = require(root + '/utils/http');

async function main() {
  const region = '<region>';
  const projectId = <project_id>;
  const taskId = <task_id>;
  const taskName = '<task_name>';
  const bizDate = '<YYYY-MM-DD>';
  const cluster = '<cluster>';
  const queue = '<queue>';
  const dc = '<dc>';
  const inputParams = [
    { name: 'zone', paramValue: '<zone>', type: 'task_custom' }
  ];

  const body = {
    opId: taskId,
    opName: taskName,
    insOpType: null,
    backfillCheckType: 'reviewPolicy',
    backfillScope: 'single_task_rerun',
    startBizDay: bizDate,
    endBizDay: bizDate,
    rerunPriority: 1,
    maxParallelism: 5,
    message: '数据回刷',
    name: taskName,
    reviewUserName: '',
    rootTaskIds: [taskId],
    skipCheck: false,
    runtimeConfig: '{}',
    taskLevels: [{ taskId, level: 0 }],
    triggerNodes: [{ taskId, projectId, taskTime: `${bizDate} 00:00:00.000` }],
    triggerType: 'rerun',
    notAffectSysDownstreamSchedule: false,
    notAffectSysDownstreamData: false,
    checkTypes: ['hive-table-partition', 'upstream-instance-status'],
    enableInstanceStatusMonitor: true,
    specifyQueueForLookback: true,
    lookBackQueueMode: 'multi_queues',
    lookBackTimeDivisionQueues: [{
      startTime: '00:00',
      endTime: '23:59',
      region,
      dc,
      clusterName: cluster,
      queue
    }],
    cluster,
    inputParams
  };

  const headers = await dorado.getHeaders(region);
  const url = `${dorado.getDoradoApiBaseUrl(region)}/task/lookBack?projectId=${projectId}`;
  const raw = await http.httpPostJson(url, body, headers);
  const triggerId = dorado.handleDoradoResponse(raw, url);
  console.log(JSON.stringify({ triggerId, body }, null, 2));
}

main().catch((error) => {
  console.error(error && error.stack ? error.stack : String(error));
  process.exit(1);
});
NODE
```

提交成功后如接口只返回 `triggerId`，用 related-backfill 接口解析计划 ID：

```bash
node - <<'NODE'
const root = '/Users/bytedance/Library/Application Support/fnm/node-versions/v24.15.0/installation/lib/node_modules/@bytedance-dev/bytedcli/dist';
const dorado = require(root + '/api/dorado');
const http = require(root + '/utils/http');

async function main() {
  const region = '<region>';
  const projectId = <project_id>;
  const triggerId = <trigger_id>;
  const headers = await dorado.getHeaders(region);
  const url = `${dorado.getDataleapOrigin(region)}/dorado-api/backfill/v1/backfills/instance-triggers/${triggerId}/related-backfill?projectId=${projectId}`;
  const raw = await http.httpGet(url, headers);
  console.log(JSON.stringify(dorado.handleDoradoResponse(raw, url), null, 2));
}

main().catch((error) => {
  console.error(error && error.stack ? error.stack : String(error));
  process.exit(1);
});
NODE
```

回溯详情里的验证字段应能看到：

```json
{
  "type": "rerun",
  "scope": "single_task_rerun",
  "backfillExecuteConf": {
    "skipCheck": false,
    "tablePartitionCheck": true,
    "checkTypes": ["hive-table-partition", "upstream-instance-status"],
    "inputParams": "[{\"name\":\"zone\",\"paramValue\":\"row\",\"type\":\"task_custom\"}]"
  }
}
```

## 成功输出

提交成功后，最终回复必须把第一个可点击详情链接放在最前面。

同时返回最小必要信息：

- `backfillId`。
- `triggerId` / `taskTriggerId`，如果接口返回。
- `region` / `projectId` / `taskId` / 业务日期。
- 执行类型：`rerun / single_task_rerun` 或 deep backfill。
- `checkTypes`。
- 任务参数，例如 `zone=row`。
- 队列和集群。

若用户要求“只返回链接 / 不核验”，不要追加慢速核验结论。

## 审计查询

当用户要求核验实例或排查失败时，再使用只读查询：

```bash
bytedcli --site <site> -j dorado instance record <task_id> \
  --region <region> \
  --project-id <project_id> \
  --schedule 'YYYY-MM-DD+00:00:00'
```

失败实例诊断：

```bash
bytedcli --site <site> -j dorado instance get <instance_id> --region <region>
bytedcli --site <site> -j dorado instance log-summary <instance_id> \
  --project-id <project_id> --region <region>
```

审计结论必须区分：

- `API_ERROR`：接口失败、超时、权限问题或响应结构异常。
- `NO_RECORD`：接口成功且明确无该日期实例。
- `PENDING` / `RUNNING` / `FAILED` / `SUCCEED`。
- `PARTITION_MISSING`：实例成功但目标表分区不可读。
- `UPSTREAM_BLOCKED`：上游实例或上游分区不满足。

不要把接口错误当成“无实例”；不要用实例成功替代表分区可读。

## 边界

- 本 skill 不负责修改任务代码、发布任务或提交审批。
- `task commit` / `task commit-approval` 是发布链路，不作为“只拉起数据回溯”的默认入口。
- `dorado backfill create` / `backfill draft` 不是普通单任务补数默认入口；只有用户明确要求 deep backfill 或平台要求时再讨论。
- 涉及 Aeolus/Fabric dataset sync 时，必须先发现并确认具体同步节点和真实分区格式，不默认全量同步。
