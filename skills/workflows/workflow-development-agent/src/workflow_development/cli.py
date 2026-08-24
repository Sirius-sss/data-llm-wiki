"""Command-line interface for the deterministic workflow-development-agent core."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from .model import GATE_ARTIFACTS, GATE_TARGET_STATES, TERMINAL_STATES, GateResult, HarnessState, utc_now
from .state_machine import StateTransitionError, record_gate, record_plan_step, reopen_from_gate, set_dynamic_plan, set_terminal_state
from .validator import has_online_tech_design_link, validate_workspace
from .workspace import initialize_workspace, load_state, save_state


REGISTRY_PATH = Path(__file__).resolve().parents[2] / "registry" / "atomic-skills.json"
REPO_ROOT = Path(__file__).resolve().parents[5]


def registered_atomic_skills() -> list[str]:
    registry = json.loads(REGISTRY_PATH.read_text(encoding="utf-8"))
    return [item["name"] for item in registry.get("atomic_skills", [])]


def registered_atomic_skill(name: str) -> dict:
    return next((item for item in load_registry().get("atomic_skills", []) if item.get("name") == name), {})


def load_registry() -> dict:
    return json.loads(REGISTRY_PATH.read_text(encoding="utf-8"))


def save_registry(registry: dict) -> None:
    REGISTRY_PATH.write_text(json.dumps(registry, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def command_init(args: argparse.Namespace) -> int:
    mode = "STANDARD"
    reason = "workflow-development-agent default: G0/G1/G2 foundation, then dynamic plan.steps schedule G3 development, G4 tests, G6 user checks, and G5 backfill audit as needed"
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
    parser = argparse.ArgumentParser(prog="workflow-development-agent")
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
    plan_step_parser.add_argument("--status", required=True, choices=["PENDING", "ACTIVE", "PASS", "WARN", "NEEDS_HUMAN", "BLOCK", "SKIPPED"])
    plan_step_parser.add_argument("--actor", required=True)
    plan_step_parser.add_argument("--artifact")
    plan_step_parser.add_argument("--summary")
    plan_step_parser.add_argument("--next-action")
    plan_step_parser.add_argument("--state-effect", choices=["PREFLIGHT_READY", "DEMAND_ANALYSIS_READY", "TECH_DESIGN_READY", "DEVELOPED", "TESTED", "CR_READY", "BACKFILL_READY"])
    plan_step_parser.set_defaults(func=command_plan_step)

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

    register_parser = subparsers.add_parser("register-skill", help="register an atomic skill in workflow-development-agent")
    register_parser.add_argument("--name", required=True, help="atomic skill directory/name, e.g. g3-implementation-plan")
    register_parser.add_argument("--stage", required=True, help="workflow stage label, e.g. G3 or conditional")
    register_parser.add_argument("--description", required=True)
    register_parser.add_argument("--after", help="insert after an existing registered skill")
    register_parser.add_argument("--required", action=argparse.BooleanOptionalAction, default=True)
    register_parser.add_argument("--replace", action="store_true", help="replace an existing registry entry")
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
