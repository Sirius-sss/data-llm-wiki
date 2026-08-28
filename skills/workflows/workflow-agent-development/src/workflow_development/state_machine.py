"""State transition and Gate enforcement."""

from __future__ import annotations

from typing import Iterable

from .model import (
    DEFAULT_TERMINAL_STATE,
    DISPATCH_MODES,
    DISPATCH_STATUSES,
    GATE_STATUSES,
    GATE_TARGET_STATES,
    PLAN_STEP_STATUSES,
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


def _is_waiting_human(status: str) -> bool:
    return status in ("NEEDS_HUMAN", "WAITING_HUMAN")


def _sync_step_run_counts(step: dict) -> None:
    run_count = step.get("run_count", 0)
    if not isinstance(run_count, int) or run_count < 0:
        run_count = 0
    step["run_count"] = run_count
    step["rerun_count"] = max(run_count - 1, 0)


def _gate_status_from_step_status(status: str) -> str:
    return "NEEDS_HUMAN" if status == "WAITING_HUMAN" else status


def _incomplete_dependencies(state: HarnessState, step: dict) -> list[str]:
    return [
        dependency
        for dependency in step["depends_on"]
        if not _is_done((state.plan_step(dependency) or {}).get("status", "PENDING"))
    ]


def _refresh_plan_status(state: HarnessState) -> None:
    state.plan = normalize_plan(state.plan)
    steps = state.plan["steps"]
    if not steps:
        state.plan["status"] = "DRAFT"
        state.plan["next_step_id"] = None
        return
    blocking = next((step for step in steps if step["status"] == "BLOCK"), None)
    waiting = next((step for step in steps if _is_waiting_human(step["status"])), None)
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


def _dispatch_has_bound_thread(dispatch: dict) -> bool:
    return bool(dispatch.get("thread_id") or dispatch.get("client_thread_id"))


def _dispatch_can_be_reused(dispatch: dict) -> bool:
    if dispatch.get("mode") != "codex_thread":
        return False
    if not _dispatch_has_bound_thread(dispatch):
        return False
    return dispatch.get("status") not in ("FAILED", "SKIPPED")


def _same_logical_node(left: dict, right: dict, include_phase: bool) -> bool:
    if left.get("stage") != right.get("stage"):
        return False
    if left.get("skill") != right.get("skill"):
        return False
    if include_phase and left.get("phase") != right.get("phase"):
        return False
    return True


def _reusable_dispatch_from_steps(previous_steps: list[dict], step: dict) -> dict | None:
    """Find a previously bound Codex thread for the same logical workflow node."""

    if _dispatch_can_be_reused(step.get("dispatch") or {}):
        return step["dispatch"]

    reusable_steps = [candidate for candidate in previous_steps if _dispatch_can_be_reused(candidate.get("dispatch") or {})]
    lookup_groups = (
        [candidate for candidate in reusable_steps if candidate.get("id") == step.get("id")],
        [candidate for candidate in reusable_steps if _same_logical_node(candidate, step, include_phase=True)],
        [candidate for candidate in reusable_steps if _same_logical_node(candidate, step, include_phase=False)],
    )
    for candidates in lookup_groups:
        if candidates:
            return candidates[-1]["dispatch"]
    return None


def _run_count_from_steps(previous_steps: list[dict], step: dict) -> int:
    """Carry forward execution count when a dynamic plan is regenerated."""

    lookup_groups = (
        [candidate for candidate in previous_steps if candidate.get("id") == step.get("id")],
        [candidate for candidate in previous_steps if _same_logical_node(candidate, step, include_phase=True)],
        [candidate for candidate in previous_steps if _same_logical_node(candidate, step, include_phase=False)],
    )
    for candidates in lookup_groups:
        if candidates:
            run_count = candidates[-1].get("run_count", 0)
            return run_count if isinstance(run_count, int) and run_count > 0 else 0
    return 0


def dispatch_reuses_bound_thread(step: dict) -> bool:
    return _dispatch_can_be_reused(step.get("dispatch") or {})


def set_dynamic_plan(state: HarnessState, steps: list[dict], summary: str, actor: str) -> HarnessState:
    if not steps:
        raise StateTransitionError("plan requires at least one step")
    state.plan = normalize_plan(state.plan)
    previous_steps = state.plan["steps"]
    normalized_steps = [normalize_plan_step(step, index) for index, step in enumerate(steps)]
    for step in normalized_steps:
        step["run_count"] = max(step.get("run_count", 0), _run_count_from_steps(previous_steps, step))
        _sync_step_run_counts(step)
        reusable_dispatch = _reusable_dispatch_from_steps(previous_steps, step)
        if reusable_dispatch:
            current_dispatch = step["dispatch"]
            step["dispatch"] = {
                **current_dispatch,
                "mode": "codex_thread",
                "thread_id": reusable_dispatch.get("thread_id"),
                "host_id": reusable_dispatch.get("host_id"),
                "client_thread_id": reusable_dispatch.get("client_thread_id"),
                "title": current_dispatch.get("title") or reusable_dispatch.get("title"),
                "handoff_artifact": current_dispatch.get("handoff_artifact") or reusable_dispatch.get("handoff_artifact"),
                "updated_at": current_dispatch.get("updated_at") or reusable_dispatch.get("updated_at"),
            }
    seen = set()
    for step in normalized_steps:
        if step["id"] in seen:
            raise StateTransitionError(f"duplicate plan step id: {step['id']}")
        seen.add(step["id"])
        if step["stage"] not in GATE_TARGET_STATES:
            raise StateTransitionError(f"unknown stage in plan step {step['id']}: {step['stage']}")
        if step["status"] not in PLAN_STEP_STATUSES:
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
    legacy_release_gate = "G" + "6 release check"
    if "G3 development, G4 test report" in state.mode_reason and legacy_release_gate in state.mode_reason:
        state.mode_reason = (
            "workflow-agent-development dynamic plan: G0/G1/G2 foundation, then plan.steps schedule "
            "G3 development/check/merge, G4 tests, and G5 backfill audit as needed"
        )
    _refresh_plan_status(state)
    _sync_run_status_from_plan(state)
    state.updated_at = utc_now()
    return state


def next_plan_node(state: HarnessState) -> dict | None:
    state.plan = normalize_plan(state.plan)
    for step in state.plan["steps"]:
        if step["status"] in ("BLOCK", "NEEDS_HUMAN", "WAITING_HUMAN", "ACTIVE"):
            return step
    for step in state.plan["steps"]:
        if step["status"] == "PENDING" and not _incomplete_dependencies(state, step):
            return step
    return next((step for step in state.plan["steps"] if step["status"] == "PENDING"), None)


def request_node_dispatch(
    state: HarnessState,
    step_id: str,
    actor: str,
    mode: str,
    title: str,
    prompt_artifact: str,
    allow_waiting_prereqs: bool = False,
) -> HarnessState:
    if mode not in DISPATCH_MODES:
        raise StateTransitionError(f"unknown dispatch mode: {mode}")
    state.plan = normalize_plan(state.plan)
    step = state.plan_step(step_id)
    if not step:
        raise StateTransitionError(f"unknown plan step: {step_id}")
    next_step = next_plan_node(state)
    if next_step and next_step["id"] != step_id and not allow_waiting_prereqs:
        raise StateTransitionError(f"next runnable node is {next_step['id']}, not {step_id}")
    dependencies = _incomplete_dependencies(state, step)
    if dependencies and not allow_waiting_prereqs:
        raise StateTransitionError(f"plan step {step_id} has incomplete dependencies: {', '.join(dependencies)}")
    if step["status"] not in ("PENDING", "ACTIVE"):
        raise StateTransitionError(f"plan step {step_id} is not dispatchable from status {step['status']}")

    now = utc_now()
    reusing_thread = mode == "codex_thread" and _dispatch_has_bound_thread(step["dispatch"])
    step["status"] = "ACTIVE"
    step["run_count"] = step.get("run_count", 0) + 1
    _sync_step_run_counts(step)
    step["updated_at"] = now
    step["dispatch"] = {
        **step["dispatch"],
        "mode": mode,
        "status": "RUNNING" if reusing_thread else "REQUESTED",
        "title": title,
        "prompt_artifact": prompt_artifact,
        "updated_at": now,
    }
    state.set_plan_step(step_id, step)
    stage = step.get("stage")
    if stage in state.gates:
        gate = state.gate_result(stage)
        gate["status"] = "ACTIVE"
        gate["reviewer"] = actor
        gate["checked_at"] = now
        gate["artifact"] = step.get("artifact")
        if reusing_thread:
            gate["summary"] = f"{step['name']} 已复用既有子 agent"
            gate["next_action"] = f"在既有子 agent 中继续执行节点 {step_id}"
        elif dependencies:
            gate["summary"] = f"{step['name']} 已按现有材料预跑，前置节点仍待人工确认"
            gate["next_action"] = f"执行节点 {step_id}；前置依赖仍需确认：{', '.join(dependencies)}"
        else:
            gate["summary"] = f"{step['name']} 已请求调度"
            gate["next_action"] = f"执行节点 {step_id}"
        state.set_gate(stage, gate)
    _refresh_plan_status(state)
    _sync_run_status_from_plan(state)
    state.updated_at = now
    return state


def bind_node_thread(
    state: HarnessState,
    step_id: str,
    actor: str,
    thread_id: str | None = None,
    host_id: str | None = None,
    client_thread_id: str | None = None,
) -> HarnessState:
    state.plan = normalize_plan(state.plan)
    step = state.plan_step(step_id)
    if not step:
        raise StateTransitionError(f"unknown plan step: {step_id}")
    if not thread_id and not client_thread_id:
        raise StateTransitionError("node-bind requires --thread-id or --client-thread-id")
    now = utc_now()
    step["status"] = "ACTIVE"
    step["updated_at"] = now
    step["dispatch"] = {
        **step["dispatch"],
        "status": "RUNNING",
        "thread_id": thread_id,
        "host_id": host_id,
        "client_thread_id": client_thread_id,
        "updated_at": now,
    }
    state.set_plan_step(step_id, step)
    stage = step.get("stage")
    if stage in state.gates:
        gate = state.gate_result(stage)
        gate["status"] = "ACTIVE"
        gate["reviewer"] = actor
        gate["checked_at"] = now
        gate["artifact"] = step.get("artifact")
        gate["summary"] = f"{step['name']} 已在副 agent 中运行"
        gate["next_action"] = f"等待节点 {step_id} 返回"
        state.set_gate(stage, gate)
    _refresh_plan_status(state)
    _sync_run_status_from_plan(state)
    state.updated_at = now
    return state


def record_node_result(
    state: HarnessState,
    step_id: str,
    status: str,
    actor: str,
    handoff_artifact: str | None = None,
    artifact: str | None = None,
    summary: str | None = None,
    next_action: str | None = None,
    state_effect: str | None = None,
    allow_waiting_prereqs: bool = False,
) -> HarnessState:
    if status == "NEEDS_MAIN":
        state.plan = normalize_plan(state.plan)
        step = state.plan_step(step_id)
        if not step:
            raise StateTransitionError(f"unknown plan step: {step_id}")
        if not next_action:
            raise StateTransitionError("NEEDS_MAIN requires a concrete next_action")
        now = utc_now()
        step["status"] = "ACTIVE"
        step["updated_at"] = now
        if artifact is not None:
            step["artifact"] = artifact
        if summary is not None:
            step["summary"] = summary
        step["next_action"] = next_action
        if state_effect is not None:
            step["state_effect"] = state_effect or None
        step["dispatch"] = {
            **step["dispatch"],
            "status": "NEEDS_MAIN",
            "handoff_artifact": handoff_artifact or step["dispatch"].get("handoff_artifact"),
            "updated_at": now,
        }
        state.set_plan_step(step_id, step)
        stage = step.get("stage")
        if stage in state.gates:
            gate = state.gate_result(stage)
            gate["status"] = "ACTIVE"
            gate["reviewer"] = actor
            gate["checked_at"] = now
            gate["artifact"] = step.get("artifact")
            gate["summary"] = step.get("summary") or f"{step['name']} 等待主 agent 补充输入"
            gate["next_action"] = next_action
            state.set_gate(stage, gate)
        _refresh_plan_status(state)
        _sync_run_status_from_plan(state)
        state.updated_at = now
        return state

    dispatch_status = {
        "PASS": "COMPLETED",
        "WARN": "COMPLETED",
        "NEEDS_HUMAN": "NEEDS_HUMAN",
        "WAITING_HUMAN": "NEEDS_HUMAN",
        "BLOCK": "FAILED",
        "SKIPPED": "SKIPPED",
    }.get(status)
    if dispatch_status not in DISPATCH_STATUSES:
        raise StateTransitionError(f"node-result does not support status {status}")
    record_plan_step(
        state,
        step_id=step_id,
        status=status,
        actor=actor,
        artifact=artifact,
        summary=summary,
        next_action=next_action,
        state_effect=state_effect,
        allow_waiting_prereqs=allow_waiting_prereqs,
    )
    step = state.plan_step(step_id)
    if not step:
        raise StateTransitionError(f"unknown plan step: {step_id}")
    step["dispatch"] = {
        **step["dispatch"],
        "status": dispatch_status,
        "handoff_artifact": handoff_artifact or step["dispatch"].get("handoff_artifact"),
        "updated_at": step["updated_at"],
    }
    state.set_plan_step(step_id, step)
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
    allow_waiting_prereqs: bool = False,
) -> HarnessState:
    if status not in PLAN_STEP_STATUSES:
        raise StateTransitionError(f"unknown plan step status: {status}")
    if _is_waiting_human(status) and not next_action:
        raise StateTransitionError(f"{status} requires a concrete next_action")
    if state_effect and state_effect not in STATE_ORDER:
        raise StateTransitionError(f"unknown state_effect: {state_effect}")
    state.plan = normalize_plan(state.plan)
    step = state.plan_step(step_id)
    if not step:
        raise StateTransitionError(f"unknown plan step: {step_id}")
    dependencies = _incomplete_dependencies(state, step)
    if status in ("PASS", "WARN", "ACTIVE") and dependencies and not allow_waiting_prereqs:
        raise StateTransitionError(f"plan step {step_id} has incomplete dependencies: {', '.join(dependencies)}")

    step["status"] = status
    if status == "ACTIVE":
        step["run_count"] = step.get("run_count", 0) + 1
    _sync_step_run_counts(step)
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
        gate["status"] = _gate_status_from_step_status(status)
        gate["reviewer"] = actor
        gate["checked_at"] = step["updated_at"]
        gate["artifact"] = step.get("artifact")
        gate["summary"] = step.get("summary") or step.get("name") or gate["summary"]
        gate["next_action"] = step.get("next_action")
        state.set_gate(stage, gate)

    if status in ("PASS", "WARN") and step.get("state_effect") and not dependencies:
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
