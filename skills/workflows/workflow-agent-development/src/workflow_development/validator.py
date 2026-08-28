"""Validate workspace artifacts and state consistency."""

from __future__ import annotations

from pathlib import Path
import re
from typing import List

from .model import (
    DEFAULT_TERMINAL_STATE,
    DISPATCH_MODES,
    DISPATCH_STATUSES,
    GATE_ARTIFACTS,
    GATE_TARGET_STATES,
    GATE_STATUSES,
    MODES,
    PLAN_STEP_STATUSES,
    REQUIRED_GATES,
    STATE_ORDER,
    TERMINAL_STATES,
    HarnessState,
)


HEADING_RE = re.compile(r"^(#{1,6})\s+(.+?)\s*$", re.MULTILINE)


def _section_body(text: str, title: str) -> str:
    matches = list(HEADING_RE.finditer(text))
    for idx, match in enumerate(matches):
        if match.group(2).strip() != title:
            continue
        start = match.end()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(text)
        return text[start:end]
    return ""


def has_online_tech_design_link(text: str) -> bool:
    final_section = _section_body(text, "7. Final Tech Design Link / Write Verification")
    return bool(re.search(r"https?://", final_section))


def validate_workspace(workspace: Path, state: HarnessState) -> List[str]:
    errors: List[str] = []
    terminal_state = DEFAULT_TERMINAL_STATE.get(state.execution_mode, "TECH_DESIGN_READY")
    dynamic_steps = state.plan.get("steps", []) if isinstance(state.plan, dict) else []
    if state.execution_mode not in MODES:
        errors.append(f"invalid execution_mode: {state.execution_mode}")
        return errors
    if state.desired_terminal_state not in TERMINAL_STATES:
        errors.append(f"invalid desired_terminal_state: {state.desired_terminal_state}")
    else:
        terminal_state = DEFAULT_TERMINAL_STATE[state.execution_mode] if state.desired_terminal_state == "AUTO" else state.desired_terminal_state
        if not dynamic_steps and STATE_ORDER[state.current_state] > STATE_ORDER[terminal_state]:
            errors.append(
                f"current state {state.current_state} exceeds requested outcome {state.desired_terminal_state}"
            )

    for gate, result in state.gates.items():
        if gate not in GATE_TARGET_STATES:
            errors.append(f"unknown Gate in state: {gate}")
            continue
        if result.get("status") not in GATE_STATUSES:
            errors.append(f"invalid status for {gate}: {result.get('status')}")
        artifact = result.get("artifact")
        if result.get("status") in ("PASS", "WARN") and artifact:
            artifact_path = workspace / artifact
            if not artifact_path.is_file():
                errors.append(f"{gate} artifact is missing: {artifact}")
            else:
                artifact_text = artifact_path.read_text(encoding="utf-8")
                if "artifact_status: READY" not in artifact_text:
                    errors.append(f"{gate} artifact is not READY: {artifact}")
                if gate == "G2" and not has_online_tech_design_link(artifact_text):
                    errors.append(f"G2 artifact missing online Tech Design link: {artifact}")

    if dynamic_steps:
        step_ids = set()
        for step in dynamic_steps:
            step_id = step.get("id")
            if not step_id:
                errors.append("plan step missing id")
                continue
            if step_id in step_ids:
                errors.append(f"duplicate plan step id: {step_id}")
            step_ids.add(step_id)
            if step.get("stage") not in GATE_TARGET_STATES:
                errors.append(f"{step_id} has invalid stage: {step.get('stage')}")
            if step.get("status") not in PLAN_STEP_STATUSES:
                errors.append(f"{step_id} has invalid status: {step.get('status')}")
            dispatch = step.get("dispatch") or {}
            if dispatch.get("mode") not in DISPATCH_MODES:
                errors.append(f"{step_id} has invalid dispatch mode: {dispatch.get('mode')}")
            if dispatch.get("status") not in DISPATCH_STATUSES:
                errors.append(f"{step_id} has invalid dispatch status: {dispatch.get('status')}")
            if dispatch.get("status") == "RUNNING" and not (dispatch.get("thread_id") or dispatch.get("client_thread_id")):
                errors.append(f"{step_id} dispatch RUNNING without thread_id or client_thread_id")
            prompt_artifact = dispatch.get("prompt_artifact")
            if prompt_artifact and not (workspace / prompt_artifact).is_file():
                errors.append(f"{step_id} dispatch prompt artifact is missing: {prompt_artifact}")
            handoff_artifact = dispatch.get("handoff_artifact")
            if dispatch.get("status") in ("COMPLETED", "NEEDS_MAIN", "NEEDS_HUMAN", "FAILED") and handoff_artifact:
                if not (workspace / handoff_artifact).is_file():
                    errors.append(f"{step_id} dispatch handoff artifact is missing: {handoff_artifact}")
            for dependency in step.get("depends_on") or []:
                if dependency not in {candidate.get("id") for candidate in dynamic_steps}:
                    errors.append(f"{step_id} depends on unknown step: {dependency}")
            artifact = step.get("artifact")
            if step.get("status") in ("PASS", "WARN") and artifact:
                artifact_path = workspace / artifact
                if not artifact_path.is_file():
                    errors.append(f"{step_id} artifact is missing: {artifact}")
                elif "artifact_status: READY" not in artifact_path.read_text(encoding="utf-8"):
                    errors.append(f"{step_id} artifact is not READY: {artifact}")
        next_step_id = state.plan.get("next_step_id")
        if next_step_id and next_step_id not in step_ids:
            errors.append(f"plan next_step_id is unknown: {next_step_id}")
        if state.plan.get("status") == "COMPLETE":
            incomplete = [
                step.get("id", "?")
                for step in dynamic_steps
                if step.get("status") not in ("PASS", "WARN", "SKIPPED")
            ]
            if incomplete:
                errors.append("plan COMPLETE with incomplete steps: " + ", ".join(incomplete))
    else:
        required = REQUIRED_GATES[state.execution_mode]
        passed_gap = False
        for gate in required:
            result = state.gate_result(gate)
            if result.get("status") == "PENDING":
                passed_gap = True
            elif result.get("status") in ("PASS", "WARN") and passed_gap:
                errors.append(f"{gate} passed while a previous required Gate is missing")

        if state.current_state == terminal_state:
            required_until_terminal = [
                gate for gate in required if STATE_ORDER[GATE_TARGET_STATES[gate]] <= STATE_ORDER[terminal_state]
            ]
            incomplete = [
                gate for gate in required_until_terminal if state.gate_result(gate).get("status") not in ("PASS", "WARN")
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
