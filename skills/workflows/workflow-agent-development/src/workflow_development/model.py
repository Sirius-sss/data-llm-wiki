"""Shared models and constants for workflow-agent-development state."""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime, timezone
from typing import Any, Dict, List, Optional


MODES = ("UNCLASSIFIED", "QUICK", "STANDARD", "FULL")
GATE_STATUSES = ("PENDING", "ACTIVE", "PASS", "WARN", "NEEDS_HUMAN", "BLOCK", "SKIPPED")
PLAN_STATUSES = ("DRAFT", "ACTIVE", "WAITING_HUMAN", "BLOCKED", "COMPLETE")
PLAN_STEP_STATUSES = (*GATE_STATUSES, "WAITING_HUMAN")
DISPATCH_MODES = ("main", "codex_thread")
DISPATCH_STATUSES = (
    "PENDING",
    "REQUESTED",
    "RUNNING",
    "NEEDS_MAIN",
    "NEEDS_HUMAN",
    "COMPLETED",
    "FAILED",
    "SKIPPED",
)

GATE_TARGET_STATES = {
    "G0": "PREFLIGHT_READY",
    "G1": "DEMAND_ANALYSIS_READY",
    "G2": "TECH_DESIGN_READY",
    "G3": "DEVELOPED",
    "G4": "TESTED",
    "G5": "BACKFILL_READY",
}

TERMINAL_STATES = ("AUTO", "DEMAND_ANALYSIS_READY", "TECH_DESIGN_READY", "DEVELOPED", "TESTED", "CR_READY", "BACKFILL_READY")

STATE_ORDER = {
    "RECEIVED": 0,
    "PREFLIGHT_READY": 1,
    "DEMAND_ANALYSIS_READY": 2,
    "TECH_DESIGN_READY": 3,
    "DEVELOPED": 4,
    "TESTED": 5,
    "CR_READY": 6,
    "BACKFILL_READY": 7,
}

REQUIRED_GATES = {
    "UNCLASSIFIED": ["G0", "G1"],
    "QUICK": ["G0", "G1", "G2", "G3", "G4"],
    "STANDARD": ["G0", "G1", "G2", "G3", "G4", "G5"],
    "FULL": ["G0", "G1", "G2", "G3", "G4", "G5"],
}

DEFAULT_TERMINAL_STATE = {
    "UNCLASSIFIED": "DEMAND_ANALYSIS_READY",
    "QUICK": "TESTED",
    "STANDARD": "TECH_DESIGN_READY",
    "FULL": "BACKFILL_READY",
}

GATE_DEFINITIONS = {
    "G0": {
        "name": "预检",
        "purpose": "需求材料、平台权限与工作目录明确",
    },
    "G1": {
        "name": "G1 需求分析与澄清",
        "purpose": "关键口径、目标资产和验收标准无关键歧义",
    },
    "G2": {
        "name": "G2 Tech Design",
        "purpose": "线上 Tech Design 已写入 / 更新且可评审",
    },
    "G3": {
        "name": "G3 开发实现",
        "purpose": "开发改动按 Tech Design 完成，且没有阻塞下一步测试的问题",
    },
    "G4": {
        "name": "G4 测试报告",
        "purpose": "测试结论可支持进入回溯审计或交付前检查",
    },
    "G5": {
        "name": "G5 Dorado 回溯审计",
        "purpose": "Dorado 回溯条件、实例覆盖、依赖顺序和分区可读性已审计",
    },
}

REQUIRED_ARTIFACTS = {
    "UNCLASSIFIED": [
        "demand-analysis-checklist.md",
    ],
    "QUICK": [
        "demand-analysis-checklist.md",
    ],
    "STANDARD": [
        "demand-analysis-checklist.md",
    ],
    "FULL": [
        "demand-analysis-checklist.md",
    ],
}

GATE_ARTIFACTS = {
    "UNCLASSIFIED": {
        "G1": "demand-analysis-checklist.md",
    },
    "QUICK": {
        "G1": "demand-analysis-checklist.md",
        "G3": "code-diff.md",
        "G4": "test-report.md",
    },
    "STANDARD": {
        "G1": "demand-analysis-checklist.md",
        "G3": "code-diff.md",
        "G4": "test-report.md",
    },
    "FULL": {
        "G1": "demand-analysis-checklist.md",
        "G3": "code-diff.md",
        "G4": "test-report.md",
    },
}


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


@dataclass
class GateResult:
    gate: str
    status: str
    reviewer: str
    checked_at: str = field(default_factory=utc_now)
    artifact: Optional[str] = None
    checks: List[Dict[str, Any]] = field(default_factory=list)
    evidence: List[str] = field(default_factory=list)
    blocking_findings: List[str] = field(default_factory=list)
    warnings: List[str] = field(default_factory=list)
    next_action: Optional[str] = None
    human_decision: Optional[Dict[str, Any]] = None

    def to_dict(self) -> Dict[str, Any]:
        return compact_gate_result(self)


def _truncate(value: str, limit: int = 120) -> str:
    text = " ".join(str(value).split())
    return text if len(text) <= limit else text[: limit - 1] + "…"


def default_gate(gate: str) -> Dict[str, Any]:
    definition = GATE_DEFINITIONS[gate]
    return {
        "gate": gate,
        "name": definition["name"],
        "status": "PENDING",
        "reviewer": None,
        "checked_at": None,
        "artifact": None,
        "summary": definition["purpose"],
        "next_action": None,
    }


def default_gates() -> Dict[str, Dict[str, Any]]:
    return {gate: default_gate(gate) for gate in GATE_DEFINITIONS}


def default_plan() -> Dict[str, Any]:
    return {
        "status": "DRAFT",
        "summary": "等待 workflow agent 基于当前证据生成动态计划",
        "updated_at": None,
        "next_step_id": None,
        "steps": [],
    }


def _default_step_name(stage: str) -> str:
    if stage in GATE_DEFINITIONS:
        return GATE_DEFINITIONS[stage]["name"]
    return stage


def default_dispatch() -> Dict[str, Any]:
    return {
        "mode": "main",
        "status": "PENDING",
        "thread_id": None,
        "host_id": None,
        "client_thread_id": None,
        "title": None,
        "prompt_artifact": None,
        "handoff_artifact": None,
        "updated_at": None,
    }


def normalize_dispatch(value: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    dispatch = default_dispatch()
    if not isinstance(value, dict):
        return dispatch
    mode = value.get("mode")
    status = value.get("status")
    dispatch.update(
        {
            "mode": mode if mode in DISPATCH_MODES else dispatch["mode"],
            "status": status if status in DISPATCH_STATUSES else dispatch["status"],
            "thread_id": value.get("thread_id"),
            "host_id": value.get("host_id"),
            "client_thread_id": value.get("client_thread_id"),
            "title": value.get("title"),
            "prompt_artifact": value.get("prompt_artifact"),
            "handoff_artifact": value.get("handoff_artifact"),
            "updated_at": value.get("updated_at"),
        }
    )
    return dispatch


def normalize_plan_step(step: Dict[str, Any], index: int = 0) -> Dict[str, Any]:
    stage = step.get("stage")
    run_count = step.get("run_count", 0)
    if not isinstance(run_count, int) or run_count < 0:
        run_count = 0
    return {
        "id": step.get("id") or f"P{index + 1:02d}",
        "stage": stage,
        "skill": step.get("skill"),
        "phase": step.get("phase") or "default",
        "name": step.get("name") or _default_step_name(stage),
        "status": step.get("status") if step.get("status") in PLAN_STEP_STATUSES else "PENDING",
        "run_count": run_count,
        "rerun_count": max(run_count - 1, 0),
        "depends_on": step.get("depends_on") or [],
        "artifact": step.get("artifact"),
        "summary": _truncate(step.get("summary") or ""),
        "next_action": step.get("next_action"),
        "state_effect": step.get("state_effect"),
        "dispatch": normalize_dispatch(step.get("dispatch")),
        "updated_at": step.get("updated_at"),
    }


def normalize_plan(plan: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    base = default_plan()
    if not isinstance(plan, dict):
        return base
    base.update(
        {
            "status": plan.get("status") if plan.get("status") in PLAN_STATUSES else base["status"],
            "summary": _truncate(plan.get("summary") or base["summary"]),
            "updated_at": plan.get("updated_at"),
            "next_step_id": plan.get("next_step_id"),
            "steps": [
                normalize_plan_step(step, index)
                for index, step in enumerate(plan.get("steps") or [])
                if isinstance(step, dict)
            ],
        }
    )
    valid_step_ids = {step["id"] for step in base["steps"]}
    if base["next_step_id"] not in valid_step_ids:
        base["next_step_id"] = next(
            (
                step["id"]
                for step in base["steps"]
                if step["status"] not in ("PASS", "WARN", "SKIPPED")
            ),
            None,
        )
    return base


def compact_gate_result(result: GateResult) -> Dict[str, Any]:
    gate = default_gate(result.gate)
    warning = _truncate(result.warnings[0]) if result.warnings else None
    blocking = _truncate(result.blocking_findings[0]) if result.blocking_findings else None
    decision = _truncate(result.human_decision.get("decision", "")) if result.human_decision else None
    gate.update(
        {
            "status": result.status,
            "reviewer": result.reviewer,
            "checked_at": result.checked_at,
            "artifact": result.artifact,
            "next_action": result.next_action,
        }
    )
    if result.gate == "G0" and result.status == "PASS":
        summary = "预检通过：工作区和来源可读"
    elif result.gate == "G2" and result.status == "PASS":
        summary = "线上 Tech Design 已完成"
    elif result.gate == "G3" and result.status == "PASS":
        summary = "开发阶段已完成"
    elif result.status == "PASS":
        summary = decision or f"{gate['name']}已完成"
    elif result.status == "WARN":
        summary = warning or decision or f"{gate['name']}存在非阻塞风险"
    elif result.status == "NEEDS_HUMAN":
        summary = result.next_action or "等待用户确认"
    elif result.status == "BLOCK":
        summary = blocking or "存在阻塞问题"
    elif result.status == "ACTIVE":
        summary = f"{gate['name']}进行中"
    else:
        summary = GATE_DEFINITIONS[result.gate]["purpose"]
    gate["summary"] = _truncate(summary)
    return gate


def _compact_legacy_gate(gate: str, value: Dict[str, Any]) -> Dict[str, Any]:
    status = value.get("status", "PENDING")
    result = GateResult(
        gate=gate,
        status=status,
        reviewer=value.get("reviewer") or value.get("owner") or ("unknown" if status != "PENDING" else None),
        checked_at=value.get("checked_at") or value.get("updated_at") or (utc_now() if status != "PENDING" else None),
        artifact=value.get("artifact"),
        blocking_findings=value.get("blocking_findings") or ([] if not value.get("blocking") else [value["blocking"]]),
        warnings=value.get("warnings") or ([] if not value.get("warning") else [value["warning"]]),
        next_action=value.get("next_action"),
        human_decision=value.get("human_decision"),
    )
    compact = compact_gate_result(result)
    if value.get("summary"):
        compact["summary"] = _truncate(value["summary"])
    return compact


def normalized_gates(gates: Optional[Dict[str, Dict[str, Any]]] = None) -> Dict[str, Dict[str, Any]]:
    result = default_gates()
    for gate, value in (gates or {}).items():
        if gate not in result or not isinstance(value, dict):
            continue
        merged = result[gate]
        for key in merged:
            if key in value:
                merged[key] = value[key]
        if merged.get("summary"):
            merged["summary"] = _truncate(merged["summary"])
        if merged.get("status") == "PENDING":
            merged["reviewer"] = None
            merged["checked_at"] = None
            merged["artifact"] = None
            merged["summary"] = GATE_DEFINITIONS[gate]["purpose"]
            merged["next_action"] = None
    return result


def _gates_from_nodes(nodes: Dict[str, Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    gates = default_gates()
    for gate in ("G0", "G1", "G2"):
        if gate in nodes:
            gates[gate] = _compact_legacy_gate(gate, nodes[gate])
    legacy_future_map = {
        "G3": "G3",
        "G4": "G4",
        "G5": "G5",
    }
    for old_gate, new_gate in legacy_future_map.items():
        if old_gate in nodes and gates[new_gate]["status"] == "PENDING":
            gates[new_gate] = _compact_legacy_gate(new_gate, nodes[old_gate])
    return gates


def _looks_like_reference_gates(gates: Dict[str, Dict[str, Any]]) -> bool:
    g2_name = (gates.get("G2") or {}).get("name")
    g3_name = (gates.get("G3") or {}).get("name")
    return g2_name == "证据收集" or g3_name == "方案评审"


def _gates_from_reference_gates(reference_gates: Dict[str, Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    gates = default_gates()
    for gate in ("G0", "G1"):
        if gate in reference_gates:
            gates[gate] = _compact_legacy_gate(gate, reference_gates[gate])
    if "G3" in reference_gates and (reference_gates["G3"].get("status") != "PENDING" or reference_gates["G3"].get("artifact")):
        gates["G2"] = _compact_legacy_gate("G2", reference_gates["G3"])
    elif "G2" in reference_gates:
        gates["G2"] = _compact_legacy_gate("G2", reference_gates["G2"])
    if "G4" in reference_gates and reference_gates["G4"].get("status") != "PENDING":
        gates["G3"] = _compact_legacy_gate("G3", reference_gates["G4"])
    if "G5" in reference_gates and reference_gates["G5"].get("status") != "PENDING":
        gates["G4"] = _compact_legacy_gate("G4", reference_gates["G5"])
    return gates


def _normalize_execution_mode(value: str) -> str:
    return "STANDARD" if value == "TECH_DESIGN" else value


def _normalize_current_state(value: str) -> str:
    mapping = {
        "REQUIREMENT_READY": "DEMAND_ANALYSIS_READY",
        "EVIDENCE_READY": "TECH_DESIGN_READY",
        "DESIGN_APPROVED": "TECH_DESIGN_READY",
        "IMPLEMENTED": "DEVELOPED",
        "VERIFIED": "TESTED",
        "RELEASE_READY": "CR_READY",
    }
    return mapping.get(value, value)


def _normalize_terminal_state(value: str) -> str:
    mapping = {
        "REQUIREMENT_READY": "DEMAND_ANALYSIS_READY",
        "EVIDENCE_READY": "TECH_DESIGN_READY",
        "DESIGN_APPROVED": "TECH_DESIGN_READY",
        "IMPLEMENTED": "DEVELOPED",
        "VERIFIED": "TESTED",
        "RELEASE_READY": "CR_READY",
    }
    return mapping.get(value, value)


@dataclass
class HarnessState:
    requirement_id: str
    execution_mode: str
    mode_reason: str
    desired_terminal_state: str = "AUTO"
    current_state: str = "RECEIVED"
    run_status: str = "ACTIVE"
    created_at: str = field(default_factory=utc_now)
    updated_at: str = field(default_factory=utc_now)
    full_triggers: List[str] = field(default_factory=list)
    quick_conditions: Dict[str, bool] = field(default_factory=dict)
    gates: Dict[str, Dict[str, Any]] = field(default_factory=default_gates)
    plan: Dict[str, Any] = field(default_factory=default_plan)
    mode_history: List[Dict[str, str]] = field(default_factory=list)
    events: List[Dict[str, Any]] = field(default_factory=list)

    def to_dict(self) -> Dict[str, Any]:
        self.execution_mode = _normalize_execution_mode(self.execution_mode)
        self.desired_terminal_state = _normalize_terminal_state(self.desired_terminal_state)
        self.current_state = _normalize_current_state(self.current_state)
        self.gates = normalized_gates(self.gates)
        self.plan = normalize_plan(self.plan)
        return {
            "requirement_id": self.requirement_id,
            "execution_mode": self.execution_mode,
            "mode_reason": self.mode_reason,
            "desired_terminal_state": self.desired_terminal_state,
            "current_state": self.current_state,
            "run_status": self.run_status,
            "created_at": self.created_at,
            "updated_at": self.updated_at,
            "full_triggers": self.full_triggers,
            "quick_conditions": self.quick_conditions,
            "gates": self.gates,
            "plan": self.plan,
            "mode_history": self.mode_history,
            "events": self.events[-1:],
        }

    @classmethod
    def from_dict(cls, value: Dict[str, Any]) -> "HarnessState":
        raw_mode = value.get("execution_mode", "STANDARD")
        execution_mode = _normalize_execution_mode(raw_mode)
        desired_terminal_state = _normalize_terminal_state(value.get("desired_terminal_state", "AUTO"))
        current_state = _normalize_current_state(value.get("current_state", "RECEIVED"))
        if "nodes" in value:
            gates = _gates_from_nodes(value.get("nodes") or {})
        else:
            gates = default_gates()
            for gate, result in value.get("gates", {}).items():
                if gate in gates:
                    gates[gate] = _compact_legacy_gate(gate, result)
            if _looks_like_reference_gates(value.get("gates", {})):
                gates = _gates_from_reference_gates(value.get("gates", {}))
            gates = normalized_gates(gates)
        return cls(
            requirement_id=value["requirement_id"],
            execution_mode=execution_mode,
            mode_reason=value.get("mode_reason", ""),
            desired_terminal_state=desired_terminal_state,
            current_state=current_state,
            run_status=value.get("run_status", "ACTIVE"),
            created_at=value.get("created_at", utc_now()),
            updated_at=value.get("updated_at", utc_now()),
            full_triggers=value.get("full_triggers", []),
            quick_conditions=value.get("quick_conditions", {}),
            gates=gates,
            plan=normalize_plan(value.get("plan")),
            mode_history=value.get("mode_history", []),
            events=value.get("events", [])[-1:],
        )

    def gate_result(self, gate: str) -> Dict[str, Any]:
        self.gates = normalized_gates(self.gates)
        return self.gates.get(gate, default_gate(gate))

    def set_gate(self, gate: str, value: Dict[str, Any]) -> None:
        self.gates = normalized_gates(self.gates)
        self.gates[gate] = value

    def plan_step(self, step_id: str) -> Optional[Dict[str, Any]]:
        self.plan = normalize_plan(self.plan)
        return next((step for step in self.plan["steps"] if step.get("id") == step_id), None)

    def set_plan(self, plan: Dict[str, Any]) -> None:
        self.plan = normalize_plan(plan)

    def set_plan_step(self, step_id: str, value: Dict[str, Any]) -> None:
        self.plan = normalize_plan(self.plan)
        for index, step in enumerate(self.plan["steps"]):
            if step.get("id") == step_id:
                self.plan["steps"][index] = normalize_plan_step(value, index)
                return
        raise KeyError(step_id)
