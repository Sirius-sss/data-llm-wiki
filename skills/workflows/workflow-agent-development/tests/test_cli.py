import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
CLI = ROOT / "scripts" / "workflow_development.py"


READY_G2_DOC = """---
artifact_status: READY
artifact_type: tech_design_working_doc
---

# demo

## 7. Final Tech Design Link / Write Verification

Online Tech Design: https://bytedance.larkoffice.com/docx/example
"""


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

    def approve_g1(self, workspace):
        return self.run_cli(
            "gate",
            str(workspace),
            "--gate",
            "G1",
            "--status",
            "PASS",
            "--reviewer",
            "test",
            "--decision",
            "current checklist approved",
            "--decider",
            "user",
        )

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
            self.approve_g1(workspace)
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["current_state"], "DEMAND_ANALYSIS_READY")

    def test_g1_pass_requires_explicit_user_approval(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-G1-APPROVAL", "--root", directory)
            workspace = Path(directory) / "REQ-G1-APPROVAL"
            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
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
            self.assertIn("G1 approval requires --decision and --decider", rejected.stderr)

            self.approve_g1(workspace)
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(
                state["gates"]["G1"]["summary"],
                "current checklist approved",
            )

    def test_init_creates_tech_design_workspace(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-DEV", "--root", directory)
            workspace = Path(directory) / "REQ-DEV"
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertNotIn("schema_version", state)
            self.assertEqual(state["execution_mode"], "STANDARD")
            self.assertEqual(state["desired_terminal_state"], "AUTO")
            self.assertIn("gates", state)
            self.assertIn("events", state)
            self.assertNotIn("nodes", state)
            self.assertEqual(state["gates"]["G2"]["name"], "G2 Tech Design")
            self.assertEqual(state["gates"]["G3"]["name"], "G3 开发实现")
            self.assertEqual(state["gates"]["G4"]["name"], "G4 测试报告")
            self.assertEqual(state["gates"]["G5"]["name"], "G5 Dorado 回溯审计")
            self.assertTrue((workspace / "demand-analysis-checklist.md").is_file())
            self.assertFalse((workspace / "code-diff.md").exists())
            self.assertFalse((workspace / "test-report.md").exists())
            self.assertFalse((workspace / "release-readiness.md").exists())
            self.assertFalse((workspace / "tech-design-result.md").exists())

    def test_compact_migrates_legacy_state(self):
        with tempfile.TemporaryDirectory() as directory:
            workspace = Path(directory) / "REQ-LEGACY"
            workspace.mkdir()
            (workspace / "state.json").write_text(
                json.dumps(
                    {
                        "requirement_id": "REQ-LEGACY",
                        "execution_mode": "TECH_DESIGN",
                        "mode_reason": "legacy",
                        "desired_terminal_state": "AUTO",
                        "current_state": "DEMAND_ANALYSIS_READY",
                        "run_status": "ACTIVE",
                        "created_at": "2026-01-01T00:00:00+00:00",
                        "updated_at": "2026-01-01T00:00:00+00:00",
                        "full_triggers": [],
                        "quick_conditions": {},
                        "nodes": {
                            "G0": {
                                "name": "预检",
                                "status": "PASS",
                                "owner": "test",
                                "updated_at": "2026-01-01T00:00:00+00:00",
                                "artifact": None,
                                "summary": "legacy pass",
                                "next_action": None,
                            }
                        },
                        "mode_history": [],
                        "events": [{"type": "GATE_RECORDED"}],
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            self.run_cli("compact", str(workspace))
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertNotIn("schema_version", state)
            self.assertEqual(state["execution_mode"], "STANDARD")
            self.assertEqual(state["current_state"], "DEMAND_ANALYSIS_READY")
            self.assertEqual(state["gates"]["G0"]["status"], "PASS")
            self.assertEqual(state["gates"]["G1"]["status"], "PENDING")
            self.assertIn("events", state)
            self.assertLessEqual(len(state["events"]), 1)
            self.assertNotIn("nodes", state)

    def test_init_default_root_is_visible_requirement_dir(self):
        with tempfile.TemporaryDirectory() as directory:
            result = subprocess.run(
                [sys.executable, str(CLI), "init", "中文需求名"],
                cwd=directory,
                text=True,
                capture_output=True,
                check=False,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            workspace = Path(directory) / "requirement" / "中文需求名"
            self.assertTrue((workspace / "state.json").is_file())
            self.assertTrue((workspace / "demand-analysis-checklist.md").is_file())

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
            self.approve_g1(workspace)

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
            tech_design.write_text(READY_G2_DOC, encoding="utf-8")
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

    def test_g2_pass_requires_online_tech_design_link(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-G2-LINK", "--root", directory)
            workspace = Path(directory) / "REQ-G2-LINK"
            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
            self.run_cli("gate", str(workspace), "--gate", "G0", "--status", "PASS", "--reviewer", "test")
            self.approve_g1(workspace)
            tech_design = workspace / "开发文档-demo-codex.md"
            tech_design.write_text(
                "---\nartifact_status: READY\nartifact_type: tech_design_working_doc\n---\n\n# demo\n"
                "\n## 7. Final Tech Design Link / Write Verification\n\nNo online link yet.\n",
                encoding="utf-8",
            )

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
            self.assertIn("online Tech Design link", rejected.stderr)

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
            self.assertEqual(state["gates"]["G1"]["status"], "ACTIVE")
            self.assertEqual(state["gates"]["G1"]["summary"], "g1-demand-analysis-and-clarification 已开始")

    def test_skill_command_records_g3_merge_check_status(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-G3-SKILL", "--root", directory)
            workspace = Path(directory) / "REQ-G3-SKILL"
            self.run_cli(
                "skill",
                str(workspace),
                "--skill",
                "g3-simple-development",
                "--status",
                "NEEDS_HUMAN",
                "--actor",
                "test",
                "--artifact",
                "code-diff.md",
                "--note",
                "等待用户 check MR diff 并确认 merge",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["gates"]["G3"]["status"], "NEEDS_HUMAN")
            self.assertEqual(state["gates"]["G3"]["artifact"], "code-diff.md")

    def test_dynamic_plan_commands_support_g4_before_g3(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-PLAN", "--root", directory)
            workspace = Path(directory) / "REQ-PLAN"
            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "先做开发前基线测试，再开发",
                "--step",
                json.dumps(
                    {
                        "id": "P01",
                        "stage": "G4",
                        "skill": "g4-test-report",
                        "phase": "baseline_before_dev",
                        "name": "开发前基线测试",
                        "status": "PENDING",
                        "artifact": "test-report.md",
                        "summary": "验证现状数据",
                        "state_effect": None,
                    },
                    ensure_ascii=False,
                ),
                "--step",
                json.dumps(
                    {
                        "id": "P02",
                        "stage": "G3",
                        "skill": "g3-simple-development",
                        "phase": "implementation",
                        "name": "开发实现",
                        "status": "PENDING",
                        "depends_on": ["P01"],
                        "artifact": "code-diff.md",
                        "summary": "开发实现",
                        "state_effect": "DEVELOPED",
                    },
                    ensure_ascii=False,
                ),
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["plan"]["next_step_id"], "P01")
            self.assertEqual(state["plan"]["steps"][0]["stage"], "G4")

            self.run_cli(
                "plan-step",
                str(workspace),
                "--id",
                "P01",
                "--status",
                "PASS",
                "--actor",
                "test",
                "--summary",
                "开发前基线测试已通过",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["current_state"], "RECEIVED")
            self.assertEqual(state["plan"]["next_step_id"], "P02")
            self.assertEqual(state["gates"]["G4"]["status"], "PASS")

    def test_g3_dynamic_merge_check_can_reach_cr_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-G3-MERGE", "--root", directory, "--terminal-state", "CR_READY")
            workspace = Path(directory) / "REQ-G3-MERGE"
            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
            tech_design = workspace / "开发文档-demo-codex.md"
            tech_design.write_text(READY_G2_DOC, encoding="utf-8")
            for artifact_name in ("code-diff.md", "test-report.md"):
                path = workspace / artifact_name
                path.write_text("---\nartifact_status: READY\n---\n", encoding="utf-8")

            self.run_cli("gate", str(workspace), "--gate", "G0", "--status", "PASS", "--reviewer", "test")
            self.approve_g1(workspace)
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
            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "G3 开发、G4 测试、G3 merge check",
                "--step",
                json.dumps(
                    {
                        "id": "P01",
                        "stage": "G3",
                        "skill": "g3-simple-development",
                        "phase": "implementation",
                        "status": "PENDING",
                        "artifact": "code-diff.md",
                        "state_effect": "DEVELOPED",
                    },
                    ensure_ascii=False,
                ),
                "--step",
                json.dumps(
                    {
                        "id": "P02",
                        "stage": "G4",
                        "skill": "g4-test-report",
                        "phase": "pre_release_tests",
                        "status": "PENDING",
                        "depends_on": ["P01"],
                        "artifact": "test-report.md",
                        "state_effect": "TESTED",
                    },
                    ensure_ascii=False,
                ),
                "--step",
                json.dumps(
                    {
                        "id": "P03",
                        "stage": "G3",
                        "skill": "g3-simple-development",
                        "phase": "merge_execution",
                        "status": "PENDING",
                        "depends_on": ["P02"],
                        "artifact": "code-diff.md",
                        "state_effect": "CR_READY",
                    },
                    ensure_ascii=False,
                ),
            )
            self.run_cli("plan-step", str(workspace), "--id", "P01", "--status", "PASS", "--actor", "test")
            self.run_cli("plan-step", str(workspace), "--id", "P02", "--status", "PASS", "--actor", "test")
            self.run_cli("plan-step", str(workspace), "--id", "P03", "--status", "PASS", "--actor", "test")
            self.run_cli("validate", str(workspace))
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["current_state"], "CR_READY")
            self.assertEqual(state["run_status"], "COMPLETE")

    def test_node_dispatch_outputs_thread_request_and_bind_records_thread(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-NODE", "--root", directory)
            workspace = Path(directory) / "REQ-NODE"
            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "G1 runs in a Codex child task",
                "--step",
                json.dumps(
                    {
                        "id": "P01",
                        "stage": "G1",
                        "skill": "g1-demand-analysis-and-clarification",
                        "phase": "demand_analysis",
                        "status": "PENDING",
                        "artifact": "demand-analysis-checklist.md",
                        "state_effect": "DEMAND_ANALYSIS_READY",
                    },
                    ensure_ascii=False,
                ),
            )

            result = self.run_cli(
                "node-dispatch",
                str(workspace),
                "--id",
                "P01",
                "--actor",
                "test",
                "--title",
                "REQ-NODE - G1",
                "--context",
                "Do not read raw/",
            )
            payload = json.loads(result.stdout)
            self.assertEqual(payload["node_id"], "P01")
            self.assertIn("thread_request", payload)
            self.assertTrue((workspace / "node-runs" / "P01-prompt.md").is_file())

            self.run_cli(
                "node-bind",
                str(workspace),
                "--id",
                "P01",
                "--actor",
                "test",
                "--thread-id",
                "thread_123",
                "--host-id",
                "host_123",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            dispatch = state["plan"]["steps"][0]["dispatch"]
            self.assertEqual(dispatch["status"], "RUNNING")
            self.assertEqual(dispatch["thread_id"], "thread_123")

    def test_node_dispatch_reuses_bound_thread_for_same_stage_and_skill(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-NODE-REUSE", "--root", directory)
            workspace = Path(directory) / "REQ-NODE-REUSE"
            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "Initial G1 run",
                "--step",
                json.dumps(
                    {
                        "id": "P01",
                        "stage": "G1",
                        "skill": "g1-demand-analysis-and-clarification",
                        "phase": "initial",
                        "status": "PENDING",
                        "artifact": "demand-analysis-checklist.md",
                    },
                    ensure_ascii=False,
                ),
            )
            self.run_cli("node-dispatch", str(workspace), "--id", "P01", "--actor", "test")
            self.run_cli(
                "node-bind",
                str(workspace),
                "--id",
                "P01",
                "--actor",
                "test",
                "--thread-id",
                "thread_g1",
                "--host-id",
                "host_g1",
            )

            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "G1 revision after user feedback",
                "--step",
                json.dumps(
                    {
                        "id": "P09",
                        "stage": "G1",
                        "skill": "g1-demand-analysis-and-clarification",
                        "phase": "revision",
                        "status": "PENDING",
                        "artifact": "demand-analysis-checklist.md",
                    },
                    ensure_ascii=False,
                ),
            )
            result = self.run_cli("node-dispatch", str(workspace), "--id", "P09", "--actor", "test")
            payload = json.loads(result.stdout)
            self.assertIn("thread_reuse", payload)
            self.assertNotIn("thread_request", payload)
            self.assertEqual(payload["thread_reuse"]["thread_id"], "thread_g1")
            self.assertEqual(payload["thread_reuse"]["host_id"], "host_g1")
            self.assertTrue((workspace / "node-runs" / "P09-prompt.md").is_file())

            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            dispatch = state["plan"]["steps"][0]["dispatch"]
            self.assertEqual(dispatch["status"], "RUNNING")
            self.assertEqual(dispatch["thread_id"], "thread_g1")

    def test_node_result_can_request_main_agent_input(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-NODE-INPUT", "--root", directory)
            workspace = Path(directory) / "REQ-NODE-INPUT"
            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "G1 needs main-agent help",
                "--step",
                json.dumps(
                    {
                        "id": "P01",
                        "stage": "G1",
                        "skill": "g1-demand-analysis-and-clarification",
                        "status": "PENDING",
                        "artifact": "demand-analysis-checklist.md",
                    },
                    ensure_ascii=False,
                ),
            )
            self.run_cli("node-dispatch", str(workspace), "--id", "P01", "--actor", "test")
            (workspace / "node-runs" / "P01-handoff.md").write_text("workflow_input_request\n", encoding="utf-8")
            self.run_cli(
                "node-result",
                str(workspace),
                "--id",
                "P01",
                "--status",
                "NEEDS_MAIN",
                "--actor",
                "test",
                "--handoff-artifact",
                "node-runs/P01-handoff.md",
                "--summary",
                "需要主 agent 补证据",
                "--next-action",
                "主 agent 读取 handoff 后补齐输入",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            step = state["plan"]["steps"][0]
            self.assertEqual(step["status"], "ACTIVE")
            self.assertEqual(step["dispatch"]["status"], "NEEDS_MAIN")
            self.assertEqual(state["run_status"], "ACTIVE")

    def test_node_dispatch_can_pre_run_requested_node_with_waiting_prereqs(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-PRE-RUN", "--root", directory)
            workspace = Path(directory) / "REQ-PRE-RUN"
            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "G2 is explicitly requested while G1 waits for approval",
                "--step",
                json.dumps(
                    {
                        "id": "P01",
                        "stage": "G1",
                        "skill": "g1-demand-analysis-and-clarification",
                        "status": "NEEDS_HUMAN",
                        "next_action": "wait for G1 approval",
                    },
                    ensure_ascii=False,
                ),
                "--step",
                json.dumps(
                    {
                        "id": "P02",
                        "stage": "G2",
                        "skill": "g2-tech-design",
                        "status": "PENDING",
                        "depends_on": ["P01"],
                        "state_effect": "TECH_DESIGN_READY",
                    },
                    ensure_ascii=False,
                ),
            )

            rejected = self.run_cli("node-dispatch", str(workspace), "--id", "P02", "--actor", "test", expected_code=2)
            self.assertIn("next runnable node is P01", rejected.stderr)

            result = self.run_cli(
                "node-dispatch",
                str(workspace),
                "--id",
                "P02",
                "--actor",
                "test",
                "--mode",
                "main",
                "--allow-waiting-prereqs",
            )
            payload = json.loads(result.stdout)
            self.assertEqual(payload["node_id"], "P02")
            self.assertIn("main_execution", payload)
            self.assertIn('"allow_waiting_prereqs": true', payload["main_execution"]["prompt"])

            self.run_cli(
                "plan-step",
                str(workspace),
                "--id",
                "P02",
                "--status",
                "PASS",
                "--actor",
                "test",
                "--state-effect",
                "TECH_DESIGN_READY",
                "--allow-waiting-prereqs",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["plan"]["status"], "WAITING_HUMAN")
            self.assertEqual(state["run_status"], "WAITING_HUMAN")
            self.assertEqual(state["current_state"], "RECEIVED")
            self.assertEqual(state["plan"]["steps"][0]["status"], "NEEDS_HUMAN")
            self.assertEqual(state["plan"]["steps"][1]["status"], "PASS")

    def test_node_dispatch_preserves_waiting_human_prereq_and_records_reruns(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-PRE-RUN-WAITING", "--root", directory)
            workspace = Path(directory) / "REQ-PRE-RUN-WAITING"
            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "G2 is explicitly requested while G1 waits for approval",
                "--step",
                json.dumps(
                    {
                        "id": "P01",
                        "stage": "G1",
                        "skill": "g1-demand-analysis-and-clarification",
                        "status": "WAITING_HUMAN",
                        "next_action": "wait for G1 approval",
                    },
                    ensure_ascii=False,
                ),
                "--step",
                json.dumps(
                    {
                        "id": "P02",
                        "stage": "G2",
                        "skill": "g2-tech-design",
                        "status": "PENDING",
                        "depends_on": ["P01"],
                        "state_effect": "TECH_DESIGN_READY",
                    },
                    ensure_ascii=False,
                ),
            )
            self.run_cli(
                "node-dispatch",
                str(workspace),
                "--id",
                "P02",
                "--actor",
                "test",
                "--mode",
                "main",
                "--allow-waiting-prereqs",
            )
            self.run_cli(
                "node-result",
                str(workspace),
                "--id",
                "P02",
                "--status",
                "PASS",
                "--actor",
                "test",
                "--state-effect",
                "TECH_DESIGN_READY",
                "--allow-waiting-prereqs",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["plan"]["status"], "WAITING_HUMAN")
            self.assertEqual(state["run_status"], "WAITING_HUMAN")
            self.assertEqual(state["current_state"], "RECEIVED")
            self.assertEqual(state["plan"]["steps"][0]["status"], "WAITING_HUMAN")
            self.assertEqual(state["plan"]["steps"][1]["run_count"], 1)
            self.assertEqual(state["plan"]["steps"][1]["rerun_count"], 0)

            self.run_cli(
                "plan",
                str(workspace),
                "--actor",
                "test",
                "--summary",
                "G2 rerun is explicitly requested again",
                "--step",
                json.dumps(
                    {
                        "id": "P01",
                        "stage": "G1",
                        "skill": "g1-demand-analysis-and-clarification",
                        "status": "WAITING_HUMAN",
                        "next_action": "wait for G1 approval",
                    },
                    ensure_ascii=False,
                ),
                "--step",
                json.dumps(
                    {
                        "id": "P02",
                        "stage": "G2",
                        "skill": "g2-tech-design",
                        "status": "PENDING",
                        "depends_on": ["P01"],
                        "state_effect": "TECH_DESIGN_READY",
                    },
                    ensure_ascii=False,
                ),
            )
            self.run_cli(
                "node-dispatch",
                str(workspace),
                "--id",
                "P02",
                "--actor",
                "test",
                "--mode",
                "main",
                "--allow-waiting-prereqs",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["plan"]["steps"][1]["run_count"], 2)
            self.assertEqual(state["plan"]["steps"][1]["rerun_count"], 1)

    def test_target_can_stop_after_evidence_collection(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-ONLY", "--root", directory, "--terminal-state", "DEMAND_ANALYSIS_READY")
            workspace = Path(directory) / "REQ-ONLY"
            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
            tech_design = workspace / "开发文档-demo-codex.md"
            tech_design.write_text(READY_G2_DOC, encoding="utf-8")
            self.run_cli("gate", str(workspace), "--gate", "G0", "--status", "PASS", "--reviewer", "test")
            self.approve_g1(workspace)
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

    def test_reopen_from_g1_after_g3(self):
        with tempfile.TemporaryDirectory() as directory:
            self.run_cli("init", "REQ-REOPEN", "--root", directory, "--terminal-state", "DEVELOPED")
            workspace = Path(directory) / "REQ-REOPEN"
            checklist = workspace / "demand-analysis-checklist.md"
            checklist.write_text(
                checklist.read_text(encoding="utf-8").replace("artifact_status: DRAFT", "artifact_status: READY"),
                encoding="utf-8",
            )
            tech_design = workspace / "开发文档-demo-codex.md"
            tech_design.write_text(READY_G2_DOC, encoding="utf-8")
            self.run_cli("gate", str(workspace), "--gate", "G0", "--status", "PASS", "--reviewer", "test")
            self.approve_g1(workspace)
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
            code_diff = workspace / "code-diff.md"
            code_diff.write_text("---\nartifact_status: READY\n---\n", encoding="utf-8")
            self.run_cli(
                "gate",
                str(workspace),
                "--gate",
                "G3",
                "--status",
                "PASS",
                "--reviewer",
                "test",
            )
            self.run_cli(
                "reopen",
                str(workspace),
                "--gate",
                "G1",
                "--reason",
                "missing grilling",
                "--actor",
                "test",
            )
            state = json.loads((workspace / "state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["current_state"], "PREFLIGHT_READY")
            self.assertEqual(state["run_status"], "ACTIVE")
            self.assertEqual(state["gates"]["G0"]["status"], "PASS")
            self.assertEqual(state["gates"]["G1"]["status"], "PENDING")
            self.assertEqual(state["gates"]["G2"]["status"], "PENDING")
            self.assertEqual(state["gates"]["G3"]["status"], "PENDING")


if __name__ == "__main__":
    unittest.main()
