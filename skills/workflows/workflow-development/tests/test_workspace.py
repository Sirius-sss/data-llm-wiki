import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from workflow_development.model import HarnessState  # noqa: E402
from workflow_development.validator import validate_workspace  # noqa: E402
from workflow_development.workspace import ensure_mode_templates, initialize_workspace  # noqa: E402


class WorkspaceTest(unittest.TestCase):
    def test_workspace_contains_workflow_templates(self):
        with tempfile.TemporaryDirectory() as directory:
            workspace = Path(directory) / "REQ-1"
            state = HarnessState(requirement_id="REQ-1", execution_mode="TECH_DESIGN", mode_reason="test")
            initialize_workspace(workspace, state)
            self.assertTrue((workspace / "state.json").is_file())
            self.assertTrue((workspace / "demand-analysis-checklist.md").is_file())
            self.assertFalse((workspace / "tech-design-result.md").exists())

    def test_ensure_templates_preserves_existing_files(self):
        with tempfile.TemporaryDirectory() as directory:
            workspace = Path(directory)
            custom = workspace / "开发文档-custom-codex.md"
            custom.write_text("custom\n", encoding="utf-8")
            ensure_mode_templates(workspace, "TECH_DESIGN")
            self.assertEqual(custom.read_text(encoding="utf-8"), "custom\n")
            self.assertTrue((workspace / "demand-analysis-checklist.md").is_file())

    def test_demand_analysis_terminal_does_not_require_tech_design(self):
        with tempfile.TemporaryDirectory() as directory:
            workspace = Path(directory) / "REQ-1"
            state = HarnessState(
                requirement_id="REQ-1",
                execution_mode="TECH_DESIGN",
                mode_reason="test",
                desired_terminal_state="DEMAND_ANALYSIS_READY",
                current_state="DEMAND_ANALYSIS_READY",
                gates={
                    "G0": {"gate": "G0", "status": "PASS", "reviewer": "test", "checked_at": "2026-01-01T00:00:00+00:00"},
                    "G1": {
                        "gate": "G1",
                        "status": "PASS",
                        "reviewer": "test",
                        "checked_at": "2026-01-01T00:00:00+00:00",
                        "artifact": "demand-analysis-checklist.md",
                    },
                },
            )
            initialize_workspace(workspace, state)
            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
            self.assertEqual(validate_workspace(workspace, state), [])

    def test_terminal_state_requires_ready_artifacts(self):
        with tempfile.TemporaryDirectory() as directory:
            workspace = Path(directory) / "REQ-1"
            state = HarnessState(
                requirement_id="REQ-1",
                execution_mode="TECH_DESIGN",
                mode_reason="test",
                current_state="TECH_DESIGN_READY",
            )
            initialize_workspace(workspace, state)
            errors = validate_workspace(workspace, state)
            self.assertTrue(any("incomplete Gates" in error for error in errors))
            self.assertTrue(any("not READY" in error for error in errors))


if __name__ == "__main__":
    unittest.main()
