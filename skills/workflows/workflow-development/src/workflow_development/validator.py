"""Validate workspace artifacts and state consistency."""

from __future__ import annotations

from pathlib import Path
from typing import List

from .model import (
    GATE_ARTIFACTS,
    GATE_TARGET_STATES,
    MODES,
    REQUIRED_GATES,
    STATE_ORDER,
    TERMINAL_STATES,
    HarnessState,
)


def validate_workspace(workspace: Path, state: HarnessState) -> List[str]:
    errors: List[str] = []
    terminal_state = "TECH_DESIGN_READY"
    if state.execution_mode not in MODES:
        errors.append(f"invalid execution_mode: {state.execution_mode}")
        return errors
    if state.desired_terminal_state not in TERMINAL_STATES:
        errors.append(f"invalid desired_terminal_state: {state.desired_terminal_state}")
    else:
        terminal_state = "TECH_DESIGN_READY" if state.desired_terminal_state == "AUTO" else state.desired_terminal_state
        if STATE_ORDER[state.current_state] > STATE_ORDER[terminal_state]:
            errors.append(
                f"current state {state.current_state} exceeds requested outcome {state.desired_terminal_state}"
            )

    for gate, result in state.gates.items():
        if gate not in GATE_TARGET_STATES:
            errors.append(f"unknown Gate in state: {gate}")
        if result.get("status") not in ("PASS", "WARN", "NEEDS_HUMAN", "BLOCK"):
            errors.append(f"invalid status for {gate}: {result.get('status')}")
        artifact = result.get("artifact")
        if result.get("status") in ("PASS", "WARN") and artifact:
            artifact_path = workspace / artifact
            if not artifact_path.is_file():
                errors.append(f"{gate} artifact is missing: {artifact}")
            elif "artifact_status: READY" not in artifact_path.read_text(encoding="utf-8"):
                errors.append(f"{gate} artifact is not READY: {artifact}")

    required = REQUIRED_GATES[state.execution_mode]
    passed_gap = False
    for gate in required:
        result = state.gates.get(gate)
        if result is None:
            passed_gap = True
        elif result.get("status") in ("PASS", "WARN") and passed_gap:
            errors.append(f"{gate} passed while a previous required Gate is missing")

    if state.current_state == terminal_state:
        required_until_terminal = [
            gate for gate in required if STATE_ORDER[GATE_TARGET_STATES[gate]] <= STATE_ORDER[terminal_state]
        ]
        incomplete = [
            gate for gate in required_until_terminal if state.gates.get(gate, {}).get("status") not in ("PASS", "WARN")
        ]
        if incomplete:
            errors.append(f"{state.current_state} with incomplete Gates: " + ", ".join(incomplete))
        fixed_artifacts = sorted(
            {
                artifact
                for gate, artifact in GATE_ARTIFACTS[state.execution_mode].items()
                if gate in required_until_terminal
            }
        )
        missing = [name for name in fixed_artifacts if not (workspace / name).is_file()]
        if missing:
            errors.append(f"{state.current_state} with missing artifacts: " + ", ".join(missing))
        draft = [
            name
            for name in fixed_artifacts
            if (workspace / name).is_file()
            and "artifact_status: READY" not in (workspace / name).read_text(encoding="utf-8")
        ]
        if draft:
            errors.append(f"{state.current_state} with artifacts not READY: " + ", ".join(draft))
        passed_without_artifact = [
            gate
            for gate, result in state.gates.items()
            if gate == "G2" and result.get("status") in ("PASS", "WARN") and not result.get("artifact")
        ]
        if passed_without_artifact:
            errors.append("TECH_DESIGN_READY requires G2 artifact: " + ", ".join(passed_without_artifact))

    return errors
