"""Command-line interface for the deterministic workflow-development core."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from .model import GATE_ARTIFACTS, GateResult, HarnessState, utc_now
from .state_machine import StateTransitionError, record_gate, set_terminal_state
from .validator import validate_workspace
from .workspace import initialize_workspace, load_state, save_state


REGISTRY_PATH = Path(__file__).resolve().parents[2] / "registry" / "atomic-skills.json"
REPO_ROOT = Path(__file__).resolve().parents[5]


def registered_atomic_skills() -> list[str]:
    registry = json.loads(REGISTRY_PATH.read_text(encoding="utf-8"))
    return [item["name"] for item in registry.get("atomic_skills", [])]


def load_registry() -> dict:
    return json.loads(REGISTRY_PATH.read_text(encoding="utf-8"))


def save_registry(registry: dict) -> None:
    REGISTRY_PATH.write_text(json.dumps(registry, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def command_init(args: argparse.Namespace) -> int:
    mode = "TECH_DESIGN"
    reason = "workflow-development MVP: g1-demand-analysis-and-clarification, conditional grilling, then g2-tech-design"
    state = HarnessState(
        requirement_id=args.requirement_id,
        execution_mode=mode,
        mode_reason=reason,
        desired_terminal_state=args.terminal_state,
    )
    workspace = Path(args.root) / args.requirement_id
    initialize_workspace(workspace, state)
    print(json.dumps({"workspace": str(workspace), "mode": mode, "reason": reason}, ensure_ascii=False, indent=2))
    return 0


def command_status(args: argparse.Namespace) -> int:
    state = load_state(Path(args.workspace))
    print(json.dumps(state.to_dict(), ensure_ascii=False, indent=2))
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
    previous_result = state.gates.get(args.gate, {})
    if previous_result.get("status") == "NEEDS_HUMAN" and args.status in ("PASS", "WARN"):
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
    event = {
        "type": "SKILL_RECORDED",
        "skill": args.skill,
        "status": args.status,
        "at": utc_now(),
        "actor": args.actor,
    }
    if args.artifact:
        event["artifact"] = args.artifact
    if args.note:
        event["note"] = args.note
    state.events.append(event)
    state.updated_at = event["at"]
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


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="workflow-development")
    subparsers = parser.add_subparsers(dest="command", required=True)

    init_parser = subparsers.add_parser("init", help="initialize a requirement workspace")
    init_parser.add_argument("requirement_id")
    init_parser.add_argument("--root", default=".scratch/requirements")
    init_parser.add_argument(
        "--terminal-state",
        default="AUTO",
        choices=["AUTO", "DEMAND_ANALYSIS_READY", "TECH_DESIGN_READY"],
        help="optional requested outcome; AUTO completes the current MVP through Tech Design",
    )
    init_parser.set_defaults(func=command_init)

    status_parser = subparsers.add_parser("status", help="show current state")
    status_parser.add_argument("workspace")
    status_parser.set_defaults(func=command_status)

    gate_parser = subparsers.add_parser("gate", help="record a Gate result")
    gate_parser.add_argument("workspace")
    gate_parser.add_argument("--gate", required=True, choices=["G0", "G1", "G2"])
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

    register_parser = subparsers.add_parser("register-skill", help="register an atomic skill in workflow-development")
    register_parser.add_argument("--name", required=True, help="atomic skill directory/name, e.g. g3-implementation-plan")
    register_parser.add_argument("--stage", required=True, help="workflow stage label, e.g. G3 or conditional")
    register_parser.add_argument("--description", required=True)
    register_parser.add_argument("--after", help="insert after an existing registered skill")
    register_parser.add_argument("--required", action=argparse.BooleanOptionalAction, default=True)
    register_parser.add_argument("--replace", action="store_true", help="replace an existing registry entry")
    register_parser.set_defaults(func=command_register_skill)

    target_parser = subparsers.add_parser("target", help="update the requested terminal state after explicit user intent")
    target_parser.add_argument("workspace")
    target_parser.add_argument("--terminal-state", required=True, choices=["DEMAND_ANALYSIS_READY", "TECH_DESIGN_READY"])
    target_parser.add_argument("--reason", required=True)
    target_parser.add_argument("--actor", required=True)
    target_parser.set_defaults(func=command_target)
    return parser


def main() -> int:
    args = build_parser().parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
