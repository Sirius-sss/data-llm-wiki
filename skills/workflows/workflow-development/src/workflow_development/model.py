"""Shared models and constants for workflow-development state."""

from __future__ import annotations

from dataclasses import asdict, dataclass, field
from datetime import datetime, timezone
from typing import Any, Dict, List, Optional


MODES = ("TECH_DESIGN",)
GATE_STATUSES = ("PASS", "WARN", "NEEDS_HUMAN", "BLOCK")

GATE_TARGET_STATES = {
    "G0": "PREFLIGHT_READY",
    "G1": "DEMAND_ANALYSIS_READY",
    "G2": "TECH_DESIGN_READY",
}

TERMINAL_STATES = ("AUTO", "DEMAND_ANALYSIS_READY", "TECH_DESIGN_READY")

STATE_ORDER = {
    "RECEIVED": 0,
    "PREFLIGHT_READY": 1,
    "DEMAND_ANALYSIS_READY": 2,
    "TECH_DESIGN_READY": 3,
}

REQUIRED_GATES = {
    "TECH_DESIGN": ["G0", "G1", "G2"],
}

REQUIRED_ARTIFACTS = {
    "TECH_DESIGN": [
        "demand-analysis-checklist.md",
    ],
}

GATE_ARTIFACTS = {
    "TECH_DESIGN": {
        "G1": "demand-analysis-checklist.md",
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
        return asdict(self)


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
    gates: Dict[str, Dict[str, Any]] = field(default_factory=dict)
    mode_history: List[Dict[str, str]] = field(default_factory=list)
    events: List[Dict[str, Any]] = field(default_factory=list)

    def to_dict(self) -> Dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, value: Dict[str, Any]) -> "HarnessState":
        return cls(**value)
