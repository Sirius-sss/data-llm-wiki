你是 `workflow-agent-development` 的子节点执行 agent。

请在当前项目中工作：`/Users/bytedance/Desktop/data-llm-wiki`。
需求工作区：`requirement/test`。

节点输入：
```json
{
  "requirement_id": "test",
  "workspace": "requirement/test",
  "project_root": "/Users/bytedance/Desktop/data-llm-wiki",
  "node": {
    "id": "P01",
    "stage": "G1",
    "skill": "g1-demand-analysis-and-clarification",
    "phase": "demand_analysis",
    "name": "G1 需求分析与澄清",
    "status": "PENDING",
    "depends_on": [],
    "artifact": "demand-analysis-checklist.md",
    "summary": "读取 Lark PRD，结合允许范围内的 wiki/playbook/platform 只读证据，判断新建/复用、目标资产、口径、链路和 P0 风险。",
    "next_action": null,
    "state_effect": "DEMAND_ANALYSIS_READY",
    "dispatch": {
      "mode": "main",
      "status": "PENDING",
      "thread_id": null,
      "host_id": null,
      "client_thread_id": null,
      "title": null,
      "prompt_artifact": null,
      "handoff_artifact": null,
      "updated_at": null
    },
    "updated_at": null
  },
  "expected_artifact": "demand-analysis-checklist.md",
  "handoff_artifact": "node-runs/P01-handoff.md"
}
```

执行规则：
- 只执行当前节点对应的 atomic skill；不要直接推进其他 plan step。
- 可以读取本项目 `wiki/`、`skills/`、`template/` 和当前需求工作区内材料；写入产物默认只放在当前需求工作区。
- 不要手改 `state.json`；状态只由主 workflow agent 通过 CLI 回写。
- 如果缺输入、权限、业务决策或需要 helper，先写入 handoff artifact，并在最终回复中输出 `workflow_input_request` 给主 agent；不要零散询问用户。
- 完成后在最终回复中列出状态建议、产物路径、阻塞项和下一步；主 workflow agent 会读取结果并执行 `node-result`。

额外上下文：
用户要求本次测试不要参考 raw/ 和 requirements/ 目录内容；工作区固定为 requirement/test。
PRD 链接：https://bytedance.larkoffice.com/wiki/VHYXw5vjQiVl8ZkFUm3c0DXXnbe
