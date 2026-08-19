"""State transition and Gate enforcement."""

from __future__ import annotations

from typing import Iterable

from .model import GATE_STATUSES, GATE_TARGET_STATES, REQUIRED_GATES, STATE_ORDER, TERMINAL_STATES, GateResult, HarnessState, utc_now


class StateTransitionError(ValueError):
    pass


def required_gates(state: HarnessState) -> Iterable[str]:
    return REQUIRED_GATES[state.execution_mode]


def record_gate(state: HarnessState, result: GateResult) -> HarnessState:
    if result.gate not in GATE_TARGET_STATES:
        raise StateTransitionError(f"unknown Gate: {result.gate}")
    if result.status not in GATE_STATUSES:
        raise StateTransitionError(f"unknown Gate status: {result.status}")
    if result.gate not in required_gates(state):
        raise StateTransitionError(f"{result.gate} is not required in {state.execution_mode} mode")
    terminal_state = "TECH_DESIGN_READY" if state.desired_terminal_state == "AUTO" else state.desired_terminal_state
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

    gates = list(required_gates(state))
    gate_index = gates.index(result.gate)
    incomplete = [gate for gate in gates[:gate_index] if state.gates.get(gate, {}).get("status") not in ("PASS", "WARN")]
    if incomplete:
        raise StateTransitionError(f"previous required Gates are incomplete: {', '.join(incomplete)}")

    state.gates[result.gate] = result.to_dict()
    state.updated_at = utc_now()
    state.events.append(
        {
            "type": "GATE_RECORDED",
            "gate": result.gate,
            "status": result.status,
            "at": state.updated_at,
            "reviewer": result.reviewer,
        }
    )

    if result.status in ("PASS", "WARN"):
        state.current_state = GATE_TARGET_STATES[result.gate]
        state.run_status = "COMPLETE" if state.current_state == terminal_state else "ACTIVE"
    elif result.status == "NEEDS_HUMAN":
        state.run_status = "WAITING_HUMAN"
    else:
        state.run_status = "BLOCKED"
    return state


def set_terminal_state(state: HarnessState, target_state: str, reason: str, actor: str) -> HarnessState:
    if target_state not in TERMINAL_STATES or target_state == "AUTO":
        raise StateTransitionError("target state must be DEMAND_ANALYSIS_READY or TECH_DESIGN_READY")
    if STATE_ORDER[target_state] < STATE_ORDER[state.current_state]:
        raise StateTransitionError(f"target state {target_state} is behind current state {state.current_state}")
    previous = state.desired_terminal_state
    state.desired_terminal_state = target_state
    state.updated_at = utc_now()
    state.events.append(
        {
            "type": "TERMINAL_STATE_UPDATED",
            "from": previous,
            "to": target_state,
            "reason": reason,
            "actor": actor,
            "at": state.updated_at,
        }
    )
    return state
