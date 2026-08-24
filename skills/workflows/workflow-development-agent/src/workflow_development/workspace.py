"""Requirement workspace creation and persistence."""

from __future__ import annotations

import json
import shutil
from pathlib import Path
from typing import Iterable

from .model import HarnessState, REQUIRED_ARTIFACTS


PROJECT_ROOT = Path(__file__).resolve().parents[2]
REPO_ROOT = PROJECT_ROOT.parents[2]
TEMPLATE_ROOT = PROJECT_ROOT / "templates"
G1_CHECKLIST_TEMPLATE = (
    REPO_ROOT
    / "skills"
    / "atomic"
    / "g1-demand-analysis-and-clarification"
    / "references"
    / "demand-analysis-checklist.md"
)


def template_source(filename: str) -> Path:
    if filename == "demand-analysis-checklist.md":
        return G1_CHECKLIST_TEMPLATE
    return TEMPLATE_ROOT / filename


def state_path(workspace: Path) -> Path:
    return workspace / "state.json"


def save_state(workspace: Path, state: HarnessState) -> None:
    workspace.mkdir(parents=True, exist_ok=True)
    state_path(workspace).write_text(json.dumps(state.to_dict(), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def load_state(workspace: Path) -> HarnessState:
    return HarnessState.from_dict(json.loads(state_path(workspace).read_text(encoding="utf-8")))


def template_files(mode: str) -> Iterable[str]:
    return REQUIRED_ARTIFACTS[mode]


def initialize_workspace(workspace: Path, state: HarnessState) -> None:
    if state_path(workspace).exists():
        raise FileExistsError(f"workspace already initialized: {workspace}")
    workspace.mkdir(parents=True, exist_ok=True)
    save_state(workspace, state)
    for filename in template_files(state.execution_mode):
        source = template_source(filename)
        if source.exists():
            shutil.copyfile(source, workspace / filename)


def ensure_mode_templates(workspace: Path, mode: str) -> None:
    for filename in template_files(mode):
        destination = workspace / filename
        source = template_source(filename)
        if not destination.exists() and source.exists():
            shutil.copyfile(source, destination)
