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
    "id": "P02",
    "stage": "G2",
    "skill": "g2-tech-design",
    "phase": "tech_design_prerun",
    "name": "G2 Tech Design 写入",
    "status": "PENDING",
    "run_count": 1,
    "rerun_count": 0,
    "depends_on": [
      "P01"
    ],
    "artifact": "开发文档-eui-search-daily-keyword-search-codex.md",
    "summary": "写入用户指定线上 Tech Design，并在本地工作文档记录 write verification；未闭合项作为 TBD/WARN 跟踪。",
    "next_action": null,
    "state_effect": "TECH_DESIGN_READY",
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
  "expected_artifact": "开发文档-eui-search-daily-keyword-search-codex.md",
  "handoff_artifact": "node-runs/P02-handoff.md",
  "allow_waiting_prereqs": false
}
```

执行规则：
- 只执行当前节点对应的 atomic skill；不要直接推进其他 plan step。
- 可以读取本项目 `wiki/`、`skills/`、`template/` 和当前需求工作区内材料；写入产物默认只放在当前需求工作区。
- 不要手改 `state.json`；状态只由主 workflow agent 通过 CLI 回写。
- 如果缺输入、权限、业务决策或需要 helper，先写入 handoff artifact，并在最终回复中输出 `workflow_input_request` 给主 agent；不要零散询问用户。
- 完成后在最终回复中列出状态建议、产物路径、阻塞项和下一步；主 workflow agent 会读取结果并执行 `node-result`。


额外上下文：
用户已确认 G1 先通过；线上 Tech Design 写入目标为 https://bytedance.larkoffice.com/wiki/XVsXwW1FuilQLUkvNkBczfujnab；写入授权来自用户“写这里”。
作者使用当前 lark user：李卓芮，open_id=ou_5fd5176823da8e31ef63b16c7a38e5de。
