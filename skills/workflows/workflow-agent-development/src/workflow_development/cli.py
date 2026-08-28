"""Command-line interface for the deterministic workflow-agent-development core."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from .model import GATE_ARTIFACTS, GATE_TARGET_STATES, PLAN_STEP_STATUSES, TERMINAL_STATES, GateResult, HarnessState, utc_now
from .state_machine import (
    StateTransitionError,
    bind_node_thread,
    dispatch_reuses_bound_thread,
    next_plan_node,
    record_gate,
    record_node_result,
    record_plan_step,
    reopen_from_gate,
    request_node_dispatch,
    set_dynamic_plan,
    set_terminal_state,
)
from .validator import has_online_tech_design_link, validate_workspace
from .workspace import initialize_workspace, load_state, save_state


REGISTRY_PATH = Path(__file__).resolve().parents[2] / "registry" / "atomic-skills.json"
REPO_ROOT = Path(__file__).resolve().parents[5]
ATOMIC_SKILL_ROOT = REPO_ROOT / "skills" / "atomic"


def registered_atomic_skills() -> list[str]:
    return sorted(path.parent.name for path in ATOMIC_SKILL_ROOT.glob("*/SKILL.md"))


def registered_atomic_skill(name: str) -> dict:
    registry_entry = next((item for item in load_registry().get("atomic_skills", []) if item.get("name") == name), {})
    if registry_entry:
        return registry_entry
    skill_path = ATOMIC_SKILL_ROOT / name / "SKILL.md"
    if not skill_path.is_file():
        return {}
    stage = infer_stage_from_skill_name(name)
    return {
        "name": name,
        "stage": stage,
        "required": False,
        "description": "discovered from skills/atomic/*/SKILL.md",
    }


def infer_stage_from_skill_name(name: str) -> str | None:
    if len(name) >= 2 and name[0].lower() == "g" and name[1].isdigit():
        return f"G{name[1]}"
    return None


def load_registry() -> dict:
    if not REGISTRY_PATH.is_file():
        return {"workflow": "workflow-agent-development", "atomic_skills": []}
    return json.loads(REGISTRY_PATH.read_text(encoding="utf-8"))


def save_registry(registry: dict) -> None:
    REGISTRY_PATH.write_text(json.dumps(registry, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def command_init(args: argparse.Namespace) -> int:
    mode = "STANDARD"
    reason = "workflow-agent-development default: G0/G1/G2 foundation, then dynamic plan.steps schedule G3 development/check/merge, G4 tests, and G5 backfill audit as needed"
    state = HarnessState(
        requirement_id=args.requirement_name,
        execution_mode=mode,
        mode_reason=reason,
        desired_terminal_state=args.terminal_state,
    )
    workspace = Path(args.root) / args.requirement_name
    initialize_workspace(workspace, state)
    print(json.dumps({"workspace": str(workspace), "mode": mode, "reason": reason}, ensure_ascii=False, indent=2))
    return 0


def command_status(args: argparse.Namespace) -> int:
    state = load_state(Path(args.workspace))
    print(json.dumps(state.to_dict(), ensure_ascii=False, indent=2))
    return 0


def command_compact(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    save_state(workspace, state)
    print(json.dumps({"state": state.current_state, "run_status": state.run_status}, ensure_ascii=False))
    return 0


def _load_plan_steps(args: argparse.Namespace) -> list[dict]:
    steps: list[dict] = []
    if args.steps_json:
        payload = json.loads(args.steps_json)
        if not isinstance(payload, list):
            raise ValueError("--steps-json must be a JSON array")
        steps.extend(payload)
    for item in args.step or []:
        payload = json.loads(item)
        if not isinstance(payload, dict):
            raise ValueError("--step must be a JSON object")
        steps.append(payload)
    return steps


def command_plan(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    try:
        steps = _load_plan_steps(args)
        set_dynamic_plan(state, steps=steps, summary=args.summary, actor=args.actor)
    except (json.JSONDecodeError, ValueError, StateTransitionError) as exc:
        print(f"Plan rejected: {exc}", file=sys.stderr)
        return 2
    save_state(workspace, state)
    print(json.dumps({"plan_status": state.plan["status"], "next_step_id": state.plan["next_step_id"]}, ensure_ascii=False))
    return 0


def command_plan_step(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    try:
        record_plan_step(
            state,
            step_id=args.id,
            status=args.status,
            actor=args.actor,
            artifact=args.artifact,
            summary=args.summary,
            next_action=args.next_action,
            state_effect=args.state_effect,
            allow_waiting_prereqs=args.allow_waiting_prereqs,
        )
    except StateTransitionError as exc:
        print(f"Plan step rejected: {exc}", file=sys.stderr)
        return 2
    save_state(workspace, state)
    print(
        json.dumps(
            {
                "plan_status": state.plan["status"],
                "next_step_id": state.plan["next_step_id"],
                "state": state.current_state,
                "run_status": state.run_status,
            },
            ensure_ascii=False,
        )
    )
    return 0


def command_node_next(args: argparse.Namespace) -> int:
    state = load_state(Path(args.workspace))
    node = next_plan_node(state)
    print(json.dumps({"next_node": node}, ensure_ascii=False, indent=2))
    return 0


def _node_prompt(state: HarnessState, workspace: Path, step: dict, args: argparse.Namespace) -> str:
    handoff_artifact = args.handoff_artifact or f"node-runs/{step['id']}-handoff.md"
    allow_waiting_prereqs = getattr(args, "allow_waiting_prereqs", False)
    prompt_payload = {
        "requirement_id": state.requirement_id,
        "workspace": str(workspace),
        "project_root": str(args.project_root),
        "node": step,
        "expected_artifact": step.get("artifact"),
        "handoff_artifact": handoff_artifact,
        "allow_waiting_prereqs": allow_waiting_prereqs,
    }
    extra_context = "\n".join(args.context or [])
    prereq_note = ""
    if allow_waiting_prereqs:
        prereq_note = "\n- 这是用户点名的节点预跑：按当前已有材料执行本节点；不要把未确认的前置 gate / plan step 改成 PASS 或 WARN。"
    return f"""你是 `workflow-agent-development` 的子节点执行 agent。

请在当前项目中工作：`{args.project_root}`。
需求工作区：`{workspace}`。

节点输入：
```json
{json.dumps(prompt_payload, ensure_ascii=False, indent=2)}
```

执行规则：
- 只执行当前节点对应的 atomic skill；不要直接推进其他 plan step。
- 可以读取本项目 `wiki/`、`skills/`、`template/` 和当前需求工作区内材料；写入产物默认只放在当前需求工作区。
- 不要手改 `state.json`；状态只由主 workflow agent 通过 CLI 回写。
- 如果缺输入、权限、业务决策或需要 helper，先写入 handoff artifact，并在最终回复中输出 `workflow_input_request` 给主 agent；不要零散询问用户。
- 完成后在最终回复中列出状态建议、产物路径、阻塞项和下一步；主 workflow agent 会读取结果并执行 `node-result`。
{prereq_note}

额外上下文：
{extra_context or "无"}
"""


def command_node_dispatch(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    step_id = args.id or (state.plan.get("next_step_id") if isinstance(state.plan, dict) else None)
    if not step_id:
        print("Node dispatch rejected: no next node is available", file=sys.stderr)
        return 2
    step = state.plan_step(step_id)
    if not step:
        print(f"Node dispatch rejected: unknown plan step: {step_id}", file=sys.stderr)
        return 2

    title = args.title or f"{state.requirement_id} - {step.get('skill') or step_id}"
    reuse_existing_thread = args.mode == "codex_thread" and dispatch_reuses_bound_thread(step)
    prompt_dir = workspace / "node-runs"
    prompt_artifact = f"node-runs/{step_id}-prompt.md"
    prompt_text = _node_prompt(state, workspace, step, args)
    try:
        request_node_dispatch(
            state,
            step_id=step_id,
            actor=args.actor,
            mode=args.mode,
            title=title,
            prompt_artifact=prompt_artifact,
            allow_waiting_prereqs=args.allow_waiting_prereqs,
        )
    except StateTransitionError as exc:
        print(f"Node dispatch rejected: {exc}", file=sys.stderr)
        return 2
    prompt_dir.mkdir(parents=True, exist_ok=True)
    (workspace / prompt_artifact).write_text(prompt_text, encoding="utf-8")
    save_state(workspace, state)
    dispatch = state.plan_step(step_id)["dispatch"]
    payload = {
        "node_id": step_id,
        "dispatch": dispatch,
    }
    if args.mode == "codex_thread" and reuse_existing_thread:
        payload["thread_reuse"] = {
            "thread_id": dispatch.get("thread_id"),
            "host_id": dispatch.get("host_id"),
            "client_thread_id": dispatch.get("client_thread_id"),
            "title": dispatch.get("title") or title,
            "project_root": str(args.project_root),
            "environment": "local",
            "prompt_artifact": prompt_artifact,
            "prompt": prompt_text,
            "action": "send_followup_to_existing_thread",
        }
    elif args.mode == "codex_thread":
        payload["thread_request"] = {
            "title": title,
            "project_root": str(args.project_root),
            "environment": "local",
            "prompt_artifact": prompt_artifact,
            "prompt": prompt_text,
        }
    else:
        payload["main_execution"] = {
            "prompt_artifact": prompt_artifact,
            "prompt": prompt_text,
            "action": "execute_in_current_workflow_thread",
        }
    print(json.dumps(payload, ensure_ascii=False, indent=2))
    return 0


def command_node_bind(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    try:
        bind_node_thread(
            state,
            step_id=args.id,
            actor=args.actor,
            thread_id=args.thread_id,
            host_id=args.host_id,
            client_thread_id=args.client_thread_id,
        )
    except StateTransitionError as exc:
        print(f"Node bind rejected: {exc}", file=sys.stderr)
        return 2
    save_state(workspace, state)
    print(json.dumps({"node_id": args.id, "dispatch": state.plan_step(args.id)["dispatch"]}, ensure_ascii=False))
    return 0


def command_node_result(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    try:
        record_node_result(
            state,
            step_id=args.id,
            status=args.status,
            actor=args.actor,
            handoff_artifact=args.handoff_artifact,
            artifact=args.artifact,
            summary=args.summary,
            next_action=args.next_action,
            state_effect=args.state_effect,
            allow_waiting_prereqs=args.allow_waiting_prereqs,
        )
    except StateTransitionError as exc:
        print(f"Node result rejected: {exc}", file=sys.stderr)
        return 2
    save_state(workspace, state)
    print(
        json.dumps(
            {
                "node_id": args.id,
                "plan_status": state.plan["status"],
                "next_step_id": state.plan["next_step_id"],
                "state": state.current_state,
                "run_status": state.run_status,
            },
            ensure_ascii=False,
        )
    )
    return 0


def command_gate(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    expected_artifact = GATE_ARTIFACTS[state.execution_mode].get(args.gate)
    artifact = args.artifact or expected_artifact
    if args.gate == "G2" and args.status in ("PASS", "WARN") and not artifact:
        print("Gate rejected: G2 requires --artifact pointing to the Tech Design working doc", file=sys.stderr)
        return 2
    if expected_artifact and artifact != expected_artifact:
        print(f"Gate rejected: {args.gate} requires artifact {expected_artifact}", file=sys.stderr)
        return 2
    if artifact and not (workspace / artifact).is_file():
        print(f"Gate rejected: artifact does not exist in workspace: {artifact}", file=sys.stderr)
        return 2
    if artifact and args.status in ("PASS", "WARN"):
        artifact_text = (workspace / artifact).read_text(encoding="utf-8")
        if "artifact_status: READY" not in artifact_text:
            print(f"Gate rejected: mark {artifact} with 'artifact_status: READY' after completing it", file=sys.stderr)
            return 2
        if args.gate == "G2" and not has_online_tech_design_link(artifact_text):
            print(
                "Gate rejected: G2 requires an online Tech Design link in '## 7. Final Tech Design Link / Write Verification'",
                file=sys.stderr,
            )
            return 2
    previous_result = state.gate_result(args.gate)
    if args.gate == "G1" and args.status in ("PASS", "WARN"):
        if not args.decision or not args.decider:
            print("Gate rejected: G1 approval requires --decision and --decider", file=sys.stderr)
            return 2
    elif previous_result.get("status") == "NEEDS_HUMAN" and args.status in ("PASS", "WARN"):
        if not args.decision or not args.decider:
            print("Gate rejected: resolving NEEDS_HUMAN requires --decision and --decider", file=sys.stderr)
            return 2
    human_decision = None
    if args.decision or args.decider:
        if not args.decision or not args.decider:
            print("Gate rejected: --decision and --decider must be provided together", file=sys.stderr)
            return 2
        human_decision = {"decision": args.decision, "decider": args.decider}
    result = GateResult(
        gate=args.gate,
        status=args.status,
        reviewer=args.reviewer,
        artifact=artifact,
        blocking_findings=args.blocking_finding or [],
        warnings=args.warning or [],
        next_action=args.next_action,
        human_decision=human_decision,
    )
    try:
        record_gate(state, result)
    except StateTransitionError as exc:
        print(f"Gate rejected: {exc}", file=sys.stderr)
        return 2
    save_state(workspace, state)
    print(json.dumps({"state": state.current_state, "run_status": state.run_status}, ensure_ascii=False))
    return 0


def command_validate(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    errors = validate_workspace(workspace, load_state(workspace))
    if errors:
        print("Validation failed:")
        for error in errors:
            print(f"- {error}")
        return 1
    print("Workspace is valid")
    return 0


def command_skill(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    at = utc_now()
    skill = registered_atomic_skill(args.skill)
    stage = skill.get("stage")
    if stage in state.gates:
        gate = state.gate_result(stage)
        gate["checked_at"] = at
        gate["reviewer"] = args.actor
        if args.artifact:
            gate["artifact"] = args.artifact
        if args.note:
            gate["summary"] = args.note
        elif args.status == "STARTED":
            gate["summary"] = f"{args.skill} 已开始"
        elif args.status == "COMPLETED":
            gate["summary"] = f"{args.skill} 已完成，等待 gate 记录"
        if args.status == "STARTED" and gate.get("status") == "PENDING":
            gate["status"] = "ACTIVE"
        elif args.status == "NEEDS_HUMAN":
            gate["status"] = "NEEDS_HUMAN"
            gate["next_action"] = args.note or "等待用户确认"
        elif args.status == "BLOCKED":
            gate["status"] = "BLOCK"
            gate["summary"] = args.note or "atomic skill blocked"
        state.set_gate(stage, gate)
    state.updated_at = at
    save_state(workspace, state)
    print(json.dumps({"skill": args.skill, "status": args.status}, ensure_ascii=False))
    return 0


def command_register_skill(args: argparse.Namespace) -> int:
    skill_path = REPO_ROOT / "skills" / "atomic" / args.name / "SKILL.md"
    if not skill_path.is_file():
        print(f"Register rejected: atomic skill not found: {skill_path}", file=sys.stderr)
        return 2

    registry = load_registry()
    skills = registry.setdefault("atomic_skills", [])
    existing_index = next((idx for idx, item in enumerate(skills) if item.get("name") == args.name), None)
    entry = {
        "name": args.name,
        "stage": args.stage,
        "required": args.required,
        "description": args.description,
    }

    if existing_index is not None:
        if not args.replace:
            print(f"Register rejected: skill already registered: {args.name}; use --replace to update", file=sys.stderr)
            return 2
        del skills[existing_index]

    insert_at = len(skills)
    if args.after:
        after_index = next((idx for idx, item in enumerate(skills) if item.get("name") == args.after), None)
        if after_index is None:
            print(f"Register rejected: --after skill is not registered: {args.after}", file=sys.stderr)
            return 2
        insert_at = after_index + 1

    skills.insert(insert_at, entry)
    save_registry(registry)
    print(json.dumps({"registered": args.name, "stage": args.stage, "required": args.required}, ensure_ascii=False))
    return 0


def command_target(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    try:
        set_terminal_state(state, args.terminal_state, args.reason, args.actor)
    except StateTransitionError as exc:
        print(f"Target update rejected: {exc}", file=sys.stderr)
        return 2
    save_state(workspace, state)
    print(json.dumps({"desired_terminal_state": state.desired_terminal_state}, ensure_ascii=False))
    return 0


def command_reopen(args: argparse.Namespace) -> int:
    workspace = Path(args.workspace)
    state = load_state(workspace)
    try:
        reopen_from_gate(state, args.gate, args.reason, args.actor)
    except StateTransitionError as exc:
        print(f"Reopen rejected: {exc}", file=sys.stderr)
        return 2
    save_state(workspace, state)
    print(json.dumps({"state": state.current_state, "run_status": state.run_status}, ensure_ascii=False))
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="workflow-agent-development")
    subparsers = parser.add_subparsers(dest="command", required=True)

    init_parser = subparsers.add_parser("init", help="initialize a requirement workspace")
    init_parser.add_argument("requirement_name", help="human-readable requirement name; used as requirement/<需求名>/")
    init_parser.add_argument("--root", default="requirement")
    init_parser.add_argument(
        "--terminal-state",
        default="AUTO",
        choices=list(TERMINAL_STATES),
        help="optional requested outcome; AUTO completes the current MVP through Tech Design",
    )
    init_parser.set_defaults(func=command_init)

    status_parser = subparsers.add_parser("status", help="show current state")
    status_parser.add_argument("workspace")
    status_parser.set_defaults(func=command_status)

    compact_parser = subparsers.add_parser("compact", help="rewrite state.json using the compact gates schema")
    compact_parser.add_argument("workspace")
    compact_parser.set_defaults(func=command_compact)

    plan_parser = subparsers.add_parser("plan", help="replace the dynamic workflow plan")
    plan_parser.add_argument("workspace")
    plan_parser.add_argument("--summary", required=True)
    plan_parser.add_argument("--actor", required=True)
    plan_parser.add_argument("--steps-json", help="JSON array of dynamic plan step objects")
    plan_parser.add_argument("--step", action="append", help="JSON object for one dynamic plan step; may be repeated")
    plan_parser.set_defaults(func=command_plan)

    plan_step_parser = subparsers.add_parser("plan-step", help="update one dynamic workflow plan step")
    plan_step_parser.add_argument("workspace")
    plan_step_parser.add_argument("--id", required=True, help="plan step id, e.g. P04")
    plan_step_parser.add_argument("--status", required=True, choices=list(PLAN_STEP_STATUSES))
    plan_step_parser.add_argument("--actor", required=True)
    plan_step_parser.add_argument("--artifact")
    plan_step_parser.add_argument("--summary")
    plan_step_parser.add_argument("--next-action")
    plan_step_parser.add_argument("--state-effect", choices=["PREFLIGHT_READY", "DEMAND_ANALYSIS_READY", "TECH_DESIGN_READY", "DEVELOPED", "TESTED", "CR_READY", "BACKFILL_READY"])
    plan_step_parser.add_argument(
        "--allow-waiting-prereqs",
        action="store_true",
        help="record a user-requested node update while upstream NEEDS_HUMAN dependencies remain unresolved",
    )
    plan_step_parser.set_defaults(func=command_plan_step)

    node_next_parser = subparsers.add_parser("node-next", help="show the next runnable plan node")
    node_next_parser.add_argument("workspace")
    node_next_parser.set_defaults(func=command_node_next)

    node_dispatch_parser = subparsers.add_parser("node-dispatch", help="prepare a plan node for main-agent or Codex-thread execution")
    node_dispatch_parser.add_argument("workspace")
    node_dispatch_parser.add_argument("--id", help="plan step id; defaults to plan.next_step_id")
    node_dispatch_parser.add_argument("--actor", required=True)
    node_dispatch_parser.add_argument("--mode", default="codex_thread", choices=["main", "codex_thread"])
    node_dispatch_parser.add_argument("--title")
    node_dispatch_parser.add_argument("--project-root", default=REPO_ROOT)
    node_dispatch_parser.add_argument("--handoff-artifact")
    node_dispatch_parser.add_argument("--context", action="append", help="extra context line to include in the child prompt")
    node_dispatch_parser.add_argument(
        "--allow-waiting-prereqs",
        action="store_true",
        help="explicitly run this node from existing materials while upstream NEEDS_HUMAN dependencies remain unresolved",
    )
    node_dispatch_parser.set_defaults(func=command_node_dispatch)

    node_bind_parser = subparsers.add_parser("node-bind", help="bind a dispatched node to a Codex thread")
    node_bind_parser.add_argument("workspace")
    node_bind_parser.add_argument("--id", required=True)
    node_bind_parser.add_argument("--actor", required=True)
    node_bind_parser.add_argument("--thread-id")
    node_bind_parser.add_argument("--host-id")
    node_bind_parser.add_argument("--client-thread-id")
    node_bind_parser.set_defaults(func=command_node_bind)

    node_result_parser = subparsers.add_parser("node-result", help="record a dispatched node result")
    node_result_parser.add_argument("workspace")
    node_result_parser.add_argument("--id", required=True)
    node_result_parser.add_argument("--status", required=True, choices=["PASS", "WARN", "NEEDS_MAIN", "NEEDS_HUMAN", "WAITING_HUMAN", "BLOCK", "SKIPPED"])
    node_result_parser.add_argument("--actor", required=True)
    node_result_parser.add_argument("--artifact")
    node_result_parser.add_argument("--handoff-artifact")
    node_result_parser.add_argument("--summary")
    node_result_parser.add_argument("--next-action")
    node_result_parser.add_argument("--state-effect", choices=["PREFLIGHT_READY", "DEMAND_ANALYSIS_READY", "TECH_DESIGN_READY", "DEVELOPED", "TESTED", "CR_READY", "BACKFILL_READY"])
    node_result_parser.add_argument(
        "--allow-waiting-prereqs",
        action="store_true",
        help="record a user-requested out-of-order node result without advancing current_state through unresolved dependencies",
    )
    node_result_parser.set_defaults(func=command_node_result)

    gate_parser = subparsers.add_parser("gate", help="record a Gate result")
    gate_parser.add_argument("workspace")
    gate_parser.add_argument("--gate", required=True, choices=list(GATE_TARGET_STATES))
    gate_parser.add_argument("--status", required=True, choices=["PASS", "WARN", "NEEDS_HUMAN", "BLOCK"])
    gate_parser.add_argument("--reviewer", required=True)
    gate_parser.add_argument("--artifact")
    gate_parser.add_argument("--warning", action="append")
    gate_parser.add_argument("--blocking-finding", action="append")
    gate_parser.add_argument("--next-action")
    gate_parser.add_argument("--decision")
    gate_parser.add_argument("--decider")
    gate_parser.set_defaults(func=command_gate)

    validate_parser = subparsers.add_parser("validate", help="validate state and required artifacts")
    validate_parser.add_argument("workspace")
    validate_parser.set_defaults(func=command_validate)

    skill_parser = subparsers.add_parser("skill", help="record an atomic skill invocation status")
    skill_parser.add_argument("workspace")
    skill_parser.add_argument(
        "--skill",
        required=True,
        choices=registered_atomic_skills(),
    )
    skill_parser.add_argument("--status", required=True, choices=["STARTED", "COMPLETED", "NEEDS_HUMAN", "BLOCKED"])
    skill_parser.add_argument("--actor", required=True)
    skill_parser.add_argument("--artifact")
    skill_parser.add_argument("--note")
    skill_parser.set_defaults(func=command_skill)

    register_parser = subparsers.add_parser("register-skill", help="legacy: write optional registry metadata; workflow scans skills/atomic/*/SKILL.md for callable skills")
    register_parser.add_argument("--name", required=True, help="atomic skill directory/name, e.g. g3-implementation-plan")
    register_parser.add_argument("--stage", required=True, help="workflow stage label, e.g. G3 or conditional")
    register_parser.add_argument("--description", required=True)
    register_parser.add_argument("--after", help="insert after an existing registered skill")
    register_parser.add_argument("--required", action=argparse.BooleanOptionalAction, default=True)
    register_parser.add_argument("--replace", action="store_true", help="replace an existing legacy registry entry")
    register_parser.set_defaults(func=command_register_skill)

    target_parser = subparsers.add_parser("target", help="update the requested terminal state after explicit user intent")
    target_parser.add_argument("workspace")
    target_parser.add_argument("--terminal-state", required=True, choices=[state for state in TERMINAL_STATES if state != "AUTO"])
    target_parser.add_argument("--reason", required=True)
    target_parser.add_argument("--actor", required=True)
    target_parser.set_defaults(func=command_target)

    reopen_parser = subparsers.add_parser("reopen", help="reopen workflow from a Gate boundary")
    reopen_parser.add_argument("workspace")
    reopen_parser.add_argument("--gate", required=True, choices=list(GATE_TARGET_STATES))
    reopen_parser.add_argument("--reason", required=True)
    reopen_parser.add_argument("--actor", required=True)
    reopen_parser.set_defaults(func=command_reopen)
    return parser


def main() -> int:
    args = build_parser().parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
