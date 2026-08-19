import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
CLI = ROOT / "scripts" / "workflow_development.py"


class CliTest(unittest.TestCase):
    def run_cli(self, *args, expected_code=0):
        result = subprocess.run(
            [sys.executable, str(CLI), *args],
            cwd=ROOT,
            text=True,
            capture_output=True,
            check=False,
        )
        self.assertEqual(result.returncode, expected_code, result.stdout + result.stderr)
        return result

    def test_draft_artifact_cannot_pass_gate(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-CLI", "--root", directory)
            workspace = Path(directory) / "REQ-CLI"
            self.run_cli("gate", str(workspace), "--gate", "G0", "--status", "PASS", "--reviewer", "test")
            rejected = self.run_cli(
                "gate",
                str(workspace),
                "--gate",
                "G1",
                "--status",
                "PASS",
                "--reviewer",
                "test",
                expected_code=2,
            )
            self.assertIn("artifact_status: READY", rejected.stderr)

            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
            self.run_cli("gate", str(workspace), "--gate", "G1", "--status", "PASS", "--reviewer", "test")
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["current_state"], "DEMAND_ANALYSIS_READY")

    def test_init_creates_tech_design_workspace(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-DEV", "--root", directory)
            workspace = Path(directory) / "REQ-DEV"
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["execution_mode"], "TECH_DESIGN")
            self.assertEqual(state["desired_terminal_state"], "AUTO")
            self.assertTrue((workspace / "demand-analysis-checklist.md").is_file())
            self.assertFalse((workspace / "tech-design-result.md").exists())

    def test_g2_requires_dynamic_tech_design_artifact(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-G2", "--root", directory)
            workspace = Path(directory) / "REQ-G2"
            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
            self.run_cli("gate", str(workspace), "--gate", "G0", "--status", "PASS", "--reviewer", "test")
            self.run_cli("gate", str(workspace), "--gate", "G1", "--status", "PASS", "--reviewer", "test")

            rejected = self.run_cli(
                "gate",
                str(workspace),
                "--gate",
                "G2",
                "--status",
                "PASS",
                "--reviewer",
                "test",
                expected_code=2,
            )
            self.assertIn("G2 requires --artifact", rejected.stderr)

            tech_design = workspace / "开发文档-demo-codex.md"
            tech_design.write_text(
                "---\nartifact_status: READY\nartifact_type: tech_design_working_doc\n---\n\n# demo\n",
                encoding="utf-8",
            )
            self.run_cli(
                "gate",
                str(workspace),
                "--gate",
                "G2",
                "--status",
                "PASS",
                "--reviewer",
                "test",
                "--artifact",
                "开发文档-demo-codex.md",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["current_state"], "TECH_DESIGN_READY")
            self.assertEqual(state["gates"]["G2"]["artifact"], "开发文档-demo-codex.md")

    def test_skill_command_records_atomic_status(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-SKILL", "--root", directory)
            workspace = Path(directory) / "REQ-SKILL"
            self.run_cli(
                "skill",
                str(workspace),
                "--skill",
                "g1-demand-analysis-and-clarification",
                "--status",
                "STARTED",
                "--actor",
                "test",
                "--artifact",
                "demand-analysis-checklist.md",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["events"][-1]["type"], "SKILL_RECORDED")
            self.assertEqual(state["events"][-1]["skill"], "g1-demand-analysis-and-clarification")
            self.assertEqual(state["events"][-1]["status"], "STARTED")

    def test_target_can_stop_after_demand_analysis(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-ONLY", "--root", directory, "--terminal-state", "DEMAND_ANALYSIS_READY")
            workspace = Path(directory) / "REQ-ONLY"
            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
            tech_design = workspace / "开发文档-demo-codex.md"
            tech_design.write_text(
                "---\nartifact_status: READY\nartifact_type: tech_design_working_doc\n---\n\n# demo\n",
                encoding="utf-8",
            )
            self.run_cli("gate", str(workspace), "--gate", "G0", "--status", "PASS", "--reviewer", "test")
            self.run_cli("gate", str(workspace), "--gate", "G1", "--status", "PASS", "--reviewer", "test")
            rejected = self.run_cli(
                "gate",
                str(workspace),
                "--gate",
                "G2",
                "--status",
                "PASS",
                "--reviewer",
                "test",
                "--artifact",
                "开发文档-demo-codex.md",
                expected_code=2,
            )
            self.assertIn("exceeds requested outcome", rejected.stderr)


if __name__ == "__main__":
    unittest.main()
