import sys
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from workflow_development.model import GateResult, HarnessState  # noqa: E402
from workflow_development.state_machine import (  # noqa: E402
    StateTransitionError,
    record_gate,
    record_plan_step,
    reopen_from_gate,
    set_dynamic_plan,
    set_terminal_state,
)


class StateMachineTest(unittest.TestCase):
    def state(self, terminal_state="AUTO"):
        return HarnessState(
            requirement_id="REQ-1",
            execution_mode="STANDARD",
            mode_reason="test",
            desired_terminal_state=terminal_state,
        )

    def approved_g1(self):
        return GateResult(
            gate="G1",
            status="PASS",
            reviewer="test",
            human_decision={"decision": "current checklist approved", "decider": "user"},
        )

    def test_gate_order_is_enforced(self):
        state = self.state()
        with self.assertRaises(StateTransitionError):
            record_gate(state, GateResult(gate="G1", status="PASS", reviewer="test"))

    def test_g0_to_g2_completes_current_default(self):
        state = self.state()
        record_gate(state, GateResult(gate="G0", status="PASS", reviewer="test"))
        record_gate(state, self.approved_g1())
        record_gate(state, GateResult(gate="G2", status="PASS", reviewer="test"))
        self.assertEqual(state.current_state, "TECH_DESIGN_READY")
        self.assertEqual(state.run_status, "COMPLETE")

    def test_g1_pass_requires_explicit_human_decision(self):
        state = self.state()
        record_gate(state, GateResult(gate="G0", status="PASS", reviewer="test"))
        with self.assertRaisesRegex(StateTransitionError, "explicit human decision"):
            record_gate(state, GateResult(gate="G1", status="PASS", reviewer="test"))

    def test_g2_is_blocked_while_g1_needs_human(self):
        state = self.state()
        record_gate(state, GateResult(gate="G0", status="PASS", reviewer="test"))
        record_gate(
            state,
            GateResult(
                gate="G1",
                status="NEEDS_HUMAN",
                reviewer="test",
                next_action="wait for the user to approve the current checklist",
            ),
        )
        with self.assertRaisesRegex(StateTransitionError, "previous required Gates are incomplete: G1"):
            record_gate(state, GateResult(gate="G2", status="PASS", reviewer="test"))

    def test_warn_requires_warning(self):
        state = self.state()
        with self.assertRaises(StateTransitionError):
            record_gate(state, GateResult(gate="G0", status="WARN", reviewer="test"))
        self.assertEqual(state.gates["G0"]["status"], "PENDING")

    def test_block_requires_finding(self):
        state = self.state()
        with self.assertRaises(StateTransitionError):
            record_gate(state, GateResult(gate="G0", status="BLOCK", reviewer="test"))

    def test_needs_human_requires_next_action(self):
        state = self.state()
        with self.assertRaises(StateTransitionError):
            record_gate(state, GateResult(gate="G0", status="NEEDS_HUMAN", reviewer="test"))

    def test_demand_analysis_terminal_blocks_g2(self):
        state = self.state("DEMAND_ANALYSIS_READY")
        record_gate(state, GateResult(gate="G0", status="PASS", reviewer="test"))
        record_gate(state, self.approved_g1())
        self.assertEqual(state.run_status, "COMPLETE")
        with self.assertRaises(StateTransitionError):
            record_gate(state, GateResult(gate="G2", status="PASS", reviewer="test"))

    def test_terminal_state_can_be_extended_forward(self):
        state = self.state("TECH_DESIGN_READY")
        record_gate(state, GateResult(gate="G0", status="PASS", reviewer="test"))
        record_gate(state, self.approved_g1())
        record_gate(state, GateResult(gate="G2", status="PASS", reviewer="test"))
        set_terminal_state(state, "DEVELOPED", "user requested development", "test")
        record_gate(state, GateResult(gate="G3", status="PASS", reviewer="test"))
        self.assertEqual(state.current_state, "DEVELOPED")

    def test_g6_can_run_after_g4_before_g5(self):
        state = self.state("CR_READY")
        record_gate(state, GateResult(gate="G0", status="PASS", reviewer="test"))
        record_gate(state, self.approved_g1())
        record_gate(state, GateResult(gate="G2", status="PASS", reviewer="test"))
        record_gate(state, GateResult(gate="G3", status="PASS", reviewer="test"))
        record_gate(state, GateResult(gate="G4", status="PASS", reviewer="test"))
        record_gate(state, GateResult(gate="G6", status="PASS", reviewer="test"))
        self.assertEqual(state.current_state, "CR_READY")
        self.assertEqual(state.run_status, "COMPLETE")

        set_terminal_state(state, "BACKFILL_READY", "post-release backfill audit needed", "test")
        record_gate(state, GateResult(gate="G5", status="PASS", reviewer="test"))
        self.assertEqual(state.current_state, "BACKFILL_READY")

    def test_dynamic_plan_allows_g4_before_g3_and_repeated_g6(self):
        state = self.state()
        set_dynamic_plan(
            state,
            steps=[
                {
                    "id": "P01",
                    "stage": "G4",
                    "skill": "g4-test-report",
                    "phase": "baseline_before_dev",
                    "name": "开发前基线测试",
                    "status": "PENDING",
                    "artifact": "test-report.md",
                    "summary": "先确认现状数据",
                    "state_effect": None,
                },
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
                {
                    "id": "P03",
                    "stage": "G6",
                    "skill": "g6-release-readiness",
                    "phase": "after_g3_scope_check",
                    "name": "开发后范围 Check",
                    "status": "PENDING",
                    "depends_on": ["P02"],
                    "artifact": "release-readiness.md",
                    "summary": "确认实现范围",
                    "state_effect": None,
                },
                {
                    "id": "P04",
                    "stage": "G4",
                    "skill": "g4-test-report",
                    "phase": "pre_release_tests",
                    "name": "发布前测试",
                    "status": "PENDING",
                    "depends_on": ["P03"],
                    "artifact": "test-report.md",
                    "summary": "发布前测试",
                    "state_effect": "TESTED",
                },
                {
                    "id": "P05",
                    "stage": "G6",
                    "skill": "g6-release-readiness",
                    "phase": "release_check",
                    "name": "发布 Check",
                    "status": "PENDING",
                    "depends_on": ["P04"],
                    "artifact": "release-readiness.md",
                    "summary": "发布确认",
                    "state_effect": "CR_READY",
                },
            ],
            summary="dynamic test",
            actor="test",
        )
        self.assertEqual(state.plan["next_step_id"], "P01")

        record_plan_step(state, "P01", "PASS", "test", summary="基线测试通过")
        self.assertEqual(state.current_state, "RECEIVED")
        self.assertEqual(state.plan["next_step_id"], "P02")

        record_plan_step(state, "P02", "PASS", "test", summary="开发完成")
        self.assertEqual(state.current_state, "DEVELOPED")
        record_plan_step(state, "P03", "PASS", "test", summary="范围 check 通过")
        self.assertEqual(state.current_state, "DEVELOPED")
        record_plan_step(state, "P04", "PASS", "test", summary="发布前测试通过")
        self.assertEqual(state.current_state, "TESTED")
        record_plan_step(state, "P05", "PASS", "test", summary="发布 check 通过")
        self.assertEqual(state.current_state, "CR_READY")
        self.assertEqual(state.plan["status"], "COMPLETE")

    def test_dynamic_plan_enforces_dependencies(self):
        state = self.state()
        set_dynamic_plan(
            state,
            steps=[
                {"id": "P01", "stage": "G4", "status": "PENDING"},
                {"id": "P02", "stage": "G3", "status": "PENDING", "depends_on": ["P01"]},
            ],
            summary="dynamic test",
            actor="test",
        )
        with self.assertRaisesRegex(StateTransitionError, "incomplete dependencies"):
            record_plan_step(state, "P02", "PASS", "test")

    def test_reopen_from_g1_removes_g1_and_later_gates(self):
        state = self.state("DEVELOPED")
        record_gate(state, GateResult(gate="G0", status="PASS", reviewer="test"))
        record_gate(state, self.approved_g1())
        record_gate(state, GateResult(gate="G2", status="PASS", reviewer="test"))
        record_gate(state, GateResult(gate="G3", status="PASS", reviewer="test"))
        reopen_from_gate(state, "G1", "missing grilling", "test")
        self.assertEqual(state.current_state, "PREFLIGHT_READY")
        self.assertEqual(state.run_status, "ACTIVE")
        self.assertEqual(state.gates["G0"]["status"], "PASS")
        self.assertEqual(state.gates["G1"]["status"], "PENDING")
        self.assertEqual(state.gates["G2"]["status"], "PENDING")
        self.assertEqual(state.gates["G3"]["status"], "PENDING")


if __name__ == "__main__":
    unittest.main()
