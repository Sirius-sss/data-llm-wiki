import sys
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from workflow_development.model import GateResult, HarnessState  # noqa: E402
from workflow_development.state_machine import StateTransitionError, record_gate, set_terminal_state  # noqa: E402


class StateMachineTest(unittest.TestCase):
    def state(self, terminal_state="TECH_DESIGN_READY"):
        return HarnessState(
            requirement_id="REQ-1",
            execution_mode="TECH_DESIGN",
            mode_reason="test",
            desired_terminal_state=terminal_state,
        )

    def test_gate_order_is_enforced(self):
        state = self.state()
        with self.assertRaises(StateTransitionError):
            record_gate(state, GateResult(gate="G1", status="PASS", reviewer="test"))

    def test_g0_to_g2_completes_current_mvp(self):
        state = self.state()
        for gate in ("G0", "G1", "G2"):
            record_gate(state, GateResult(gate=gate, status="PASS", reviewer="test"))
        self.assertEqual(state.current_state, "TECH_DESIGN_READY")
        self.assertEqual(state.run_status, "COMPLETE")

    def test_warn_requires_warning(self):
        state = self.state()
        with self.assertRaises(StateTransitionError):
            record_gate(state, GateResult(gate="G0", status="WARN", reviewer="test"))
        self.assertEqual(state.gates, {})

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
        for gate in ("G0", "G1"):
            record_gate(state, GateResult(gate=gate, status="PASS", reviewer="test"))
        self.assertEqual(state.run_status, "COMPLETE")
        with self.assertRaises(StateTransitionError):
            record_gate(state, GateResult(gate="G2", status="PASS", reviewer="test"))

    def test_terminal_state_can_be_extended_forward(self):
        state = self.state("DEMAND_ANALYSIS_READY")
        for gate in ("G0", "G1"):
            record_gate(state, GateResult(gate=gate, status="PASS", reviewer="test"))
        set_terminal_state(state, "TECH_DESIGN_READY", "user requested tech design", "test")
        record_gate(state, GateResult(gate="G2", status="PASS", reviewer="test"))
        self.assertEqual(state.current_state, "TECH_DESIGN_READY")


if __name__ == "__main__":
    unittest.main()
