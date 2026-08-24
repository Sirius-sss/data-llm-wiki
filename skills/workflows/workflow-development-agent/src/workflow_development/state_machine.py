"""State transition and Gate enforcement."""

from __future__ import annotations

from typing import Iterable

from .model import (
    DEFAULT_TERMINAL_STATE,
    GATE_STATUSES,
    GATE_TARGET_STATES,
    REQUIRED_GATES,
    STATE_ORDER,
    TERMINAL_STATES,
    GateResult,
    HarnessState,
    compact_gate_result,
    default_gates,
    normalize_plan,
    normalize_plan_step,
    normalized_gates,
    utc_now,
)


class StateTransitionError(ValueError):
    pass


def _is_done(status: str) -> bool:
    return status in ("PASS", "WARN", "SKIPPED")


def _refresh_plan_status(state: HarnessState) -> None:
    state.plan = normalize_plan(state.plan)
    steps = state.plan["steps"]
    if not steps:
        state.plan["status"] = "DRAFT"
        state.plan["next_step_id"] = None
        return
    blocking = next((step for step in steps if step["status"] == "BLOCK"), None)
    waiting = next((step for step in steps if step["status"] == "NEEDS_HUMAN"), None)
    active = next((step for step in steps if step["status"] == "ACTIVE"), None)
    pending = next((step for step in steps if step["status"] == "PENDING"), None)
    if blocking:
        state.plan["status"] = "BLOCKED"
        state.plan["next_step_id"] = blocking["id"]
    elif waiting:
        state.plan["status"] = "WAITING_HUMAN"
        state.plan["next_step_id"] = waiting["id"]
    elif active:
        state.plan["status"] = "ACTIVE"
        state.plan["next_step_id"] = active["id"]
    elif pending:
        state.plan["status"] = "ACTIVE"
        state.plan["next_step_id"] = pending["id"]
    else:
        state.plan["status"] = "COMPLETE"
        state.plan["next_step_id"] = None


def _sync_run_status_from_plan(state: HarnessState) -> None:
    if state.plan["status"] == "COMPLETE":
        state.run_status = "COMPLETE"
    elif state.plan["status"] == "WAITING_HUMAN":
        state.run_status = "WAITING_HUMAN"
    elif state.plan["status"] == "BLOCKED":
        state.run_status = "BLOCKED"
    else:
        state.run_status = "ACTIVE"


def set_dynamic_plan(state: HarnessState, steps: list[dict], summary: str, actor: str) -> HarnessState:
    if not steps:
        raise StateTransitionError("plan requires at least one step")
    normalized_steps = [normalize_plan_step(step, index) for index, step in enumerate(steps)]
    seen = set()
    for step in normalized_steps:
        if step["id"] in seen:
            raise StateTransitionError(f"duplicate plan step id: {step['id']}")
        seen.add(step["id"])
        if step["stage"] not in GATE_TARGET_STATES:
            raise StateTransitionError(f"unknown stage in plan step {step['id']}: {step['stage']}")
        if step["status"] not in GATE_STATUSES:
            raise StateTransitionError(f"unknown status in plan step {step['id']}: {step['status']}")
        for dependency in step["depends_on"]:
            if dependency not in seen and dependency not in {candidate["id"] for candidate in normalized_steps}:
                raise StateTransitionError(f"unknown dependency for plan step {step['id']}: {dependency}")
    state.set_plan(
        {
            "status": "ACTIVE",
            "summary": summary,
            "updated_at": utc_now(),
            "next_step_id": None,
            "steps": normalized_steps,
        }
    )
    if "G3 development, G4 test report, G6 release check, G5 backfill" in state.mode_reason:
        state.mode_reason = (
            "workflow-development-agent dynamic plan: G0/G1/G2 foundation, then plan.steps schedule "
            "G3 development, G4 tests, G6 user checks, and G5 backfill audit as needed"
        )
    _refresh_plan_status(state)
    _sync_run_status_from_plan(state)
    state.updated_at = utc_now()
    return state


def record_plan_step(
    state: HarnessState,
    step_id: str,
    status: str,
    actor: str,
    artifact: str | None = None,
    summary: str | None = None,
    next_action: str | None = None,
    state_effect: str | None = None,
) -> HarnessState:
    if status not in GATE_STATUSES:
        raise StateTransitionError(f"unknown plan step status: {status}")
    if status == "NEEDS_HUMAN" and not next_action:
        raise StateTransitionError("NEEDS_HUMAN requires a concrete next_action")
    if state_effect and state_effect not in STATE_ORDER:
        raise StateTransitionError(f"unknown state_effect: {state_effect}")
    state.plan = normalize_plan(state.plan)
    step = state.plan_step(step_id)
    if not step:
        raise StateTransitionError(f"unknown plan step: {step_id}")
    dependencies = [
        dependency
        for dependency in step["depends_on"]
        if not _is_done((state.plan_step(dependency) or {}).get("status", "PENDING"))
    ]
    if status in ("PASS", "WARN", "ACTIVE") and dependencies:
        raise StateTransitionError(f"plan step {step_id} has incomplete dependencies: {', '.join(dependencies)}")

    step["status"] = status
    step["updated_at"] = utc_now()
    if artifact is not None:
        step["artifact"] = artifact
    if summary is not None:
        step["summary"] = summary
    if next_action is not None:
        step["next_action"] = next_action
    if state_effect is not None:
        step["state_effect"] = state_effect or None
    state.set_plan_step(step_id, step)

    stage = step.get("stage")
    if stage in state.gates:
        gate = state.gate_result(stage)
        gate["status"] = status
        gate["reviewer"] = actor
        gate["checked_at"] = step["updated_at"]
        gate["artifact"] = step.get("artifact")
        gate["summary"] = step.get("summary") or step.get("name") or gate["summary"]
        gate["next_action"] = step.get("next_action")
        state.set_gate(stage, gate)

    if status in ("PASS", "WARN") and step.get("state_effect"):
        effect = step["state_effect"]
        if STATE_ORDER[effect] > STATE_ORDER[state.current_state]:
            state.current_state = effect
    _refresh_plan_status(state)
    _sync_run_status_from_plan(state)
    state.updated_at = utc_now()
    return state


def required_gates(state: HarnessState) -> Iterable[str]:
    return REQUIRED_GATES[state.execution_mode]


def record_gate(state: HarnessState, result: GateResult) -> HarnessState:
    if result.gate not in GATE_TARGET_STATES:
        raise StateTransitionError(f"unknown Gate: {result.gate}")
    if result.status not in GATE_STATUSES:
        raise StateTransitionError(f"unknown Gate status: {result.status}")
    if result.gate not in required_gates(state):
        raise StateTransitionError(f"{result.gate} is not required in {state.execution_mode} mode")
    terminal_state = DEFAULT_TERMINAL_STATE[state.execution_mode] if state.desired_terminal_state == "AUTO" else state.desired_terminal_state
    if STATE_ORDER[GATE_TARGET_STATES[result.gate]] > STATE_ORDER[terminal_state]:
        raise StateTransitionError(
            f"{result.gate} exceeds requested outcome {state.desired_terminal_state}; update the terminal state first"
        )
    if result.status == "WARN" and not result.warnings:
        raise StateTransitionError("WARN requires at least one warning")
    if result.status == "BLOCK" and not result.blocking_findings:
        raise StateTransitionError("BLOCK requires at least one blocking finding")
    if result.status == "NEEDS_HUMAN" and not result.next_action:
        raise StateTransitionError("NEEDS_HUMAN requires a concrete next_action")
    if result.gate == "G1" and result.status in ("PASS", "WARN") and not result.human_decision:
        raise StateTransitionError("G1 PASS/WARN requires an explicit human decision")

    gates = list(required_gates(state))
    gate_index = gates.index(result.gate)
    incomplete = [gate for gate in gates[:gate_index] if state.gate_result(gate).get("status") not in ("PASS", "WARN")]
    if incomplete:
        raise StateTransitionError(f"previous required Gates are incomplete: {', '.join(incomplete)}")

    state.set_gate(result.gate, compact_gate_result(result))
    state.updated_at = utc_now()

    if result.status in ("PASS", "WARN"):
        state.current_state = GATE_TARGET_STATES[result.gate]
        state.run_status = "COMPLETE" if state.current_state == terminal_state else "ACTIVE"
    elif result.status == "NEEDS_HUMAN":
        state.run_status = "WAITING_HUMAN"
    else:
        state.run_status = "BLOCKED"
    return state


def reopen_from_gate(state: HarnessState, gate: str, reason: str, actor: str) -> HarnessState:
    """Reopen a workflow from a Gate boundary without hand-editing state.json."""

    if gate not in GATE_TARGET_STATES:
        raise StateTransitionError(f"unknown Gate: {gate}")
    gates = list(required_gates(state))
    if gate not in gates:
        raise StateTransitionError(f"{gate} is not required in {state.execution_mode} mode")

    gate_index = gates.index(gate)
    prior_gates = gates[:gate_index]
    missing_prior = [name for name in prior_gates if state.gate_result(name).get("status") not in ("PASS", "WARN")]
    if missing_prior:
        raise StateTransitionError(f"cannot reopen {gate}; previous required Gates are incomplete: {', '.join(missing_prior)}")

    state.gates = normalized_gates(state.gates)
    removed = [name for name in gates[gate_index:] if state.gates.get(name, {}).get("status") != "PENDING"]
    defaults = default_gates()
    for name in gates[gate_index:]:
        state.gates[name] = defaults[name]

    if prior_gates:
        state.current_state = GATE_TARGET_STATES[prior_gates[-1]]
    else:
        state.current_state = "RECEIVED"
    state.run_status = "ACTIVE"
    state.updated_at = utc_now()
    return state


def set_terminal_state(state: HarnessState, target_state: str, reason: str, actor: str) -> HarnessState:
    if target_state not in TERMINAL_STATES or target_state == "AUTO":
        raise StateTransitionError("target state must be DEMAND_ANALYSIS_READY, TECH_DESIGN_READY, DEVELOPED, TESTED, CR_READY, or BACKFILL_READY")
    if STATE_ORDER[target_state] < STATE_ORDER[state.current_state]:
        raise StateTransitionError(f"target state {target_state} is behind current state {state.current_state}")
    previous = state.desired_terminal_state
    state.desired_terminal_state = target_state
    state.updated_at = utc_now()
    return state
