#!/usr/bin/env python3
"""
Non-Linear Action & Governance State Machine (Action Harness).
Controls the agent lifecycle deterministically:
  N0: Trigger / Task Initialization
  N1: Semantic Invariants Extraction (Obsidian Vault Sub-graph)
  N2: Decision Gate (DDD Contracts & Boundaries) -> Early Recalibration if broken
  N3: AST Impact Matrix (Signatures, Callers, Types) -> Structural Replan if broken
  N4: Atomic Multi-App Staging
  N5: Verification Gate (Arch-Tests, Boundaries & Unit Tests) -> Rollback if failed
  N6: Committed Zero-Regression State
"""

import sys
import json
import argparse
import subprocess
from enum import Enum
from typing import Dict, Any, List, Optional

from governance_config import REPO_ROOT
from context_pruner import ContextPruner

# N5 verification commands (Makefile targets at the repo root).
VERIFY_STEPS = [
    ("analyze", ["make", "analyze"]),
    ("arch-test", ["make", "arch-test"]),
    ("boundaries", [sys.executable, "tools/ai_governance/ast_graph.py", "--check-all"]),
    ("test-core", ["make", "test-core"]),
    ("test-frontend", ["make", "test-frontend"]),
]

class State(str, Enum):
    N0_TRIGGER = "N0_TRIGGER"
    N1_SEMANTIC_GRAPH = "N1_SEMANTIC_GRAPH"
    N2_DECISION_GATE = "N2_DECISION_GATE"
    N3_AST_MATRIX = "N3_AST_MATRIX"
    N4_ATOMIC_STAGING = "N4_ATOMIC_STAGING"
    N5_VERIFICATION_GATE = "N5_VERIFICATION_GATE"
    N6_COMMITTED_STATE = "N6_COMMITTED_STATE"
    RECALIBRATE = "EDGE_RECALIBRATE_NO_CODE"
    REPLAN = "EDGE_REPLAN_STRUCTURAL"
    ROLLBACK = "EDGE_ROLLBACK_BOUNDARY_FAIL"

class ActionHarness:
    def __init__(self, engine: str = "regex"):
        self.engine = engine
        self._pruner: Optional[ContextPruner] = None
        self.current_state = State.N0_TRIGGER
        self.history: List[Dict[str, Any]] = []
        self.context: Dict[str, Any] = {}

    @property
    def pruner(self) -> ContextPruner:
        if self._pruner is None:
            self._pruner = ContextPruner(engine=self.engine)
        return self._pruner

    def log_transition(self, state: State, details: str, payload: Optional[Dict[str, Any]] = None):
        self.current_state = state
        record = {
            "state": state.value,
            "details": details,
            "payload": payload or {}
        }
        self.history.append(record)

    def run_pre_action_governance(self, target: str, intended_action: str) -> Dict[str, Any]:
        """
        Executes N0 -> N1 -> N2 -> N3 deterministically before any code modification is allowed.
        """
        # N0: Trigger
        self.log_transition(State.N0_TRIGGER, f"Task requested: {intended_action} on target: {target}")

        # N1: Extract Semantic Graph
        pruned = self.pruner.prune(target)
        self.context["pruned"] = pruned
        semantic_nodes = list(pruned["semantic_subgraph"].keys())
        
        if not semantic_nodes:
            # Recalibrate: task has no anchor in SSOT
            self.log_transition(State.RECALIBRATE, f"No semantic invariants found in Obsidian for {target}. Early recalibration required.")
            return {
                "status": "BLOCKED",
                "current_state": self.current_state.value,
                "reason": "Missing SSOT context in vault",
                "recommendation": "Document the rule in docs/ (reference the file as `modules/.../file.dart`) before implementing.",
                "history": self.history
            }

        self.log_transition(State.N1_SEMANTIC_GRAPH, f"Extracted {len(semantic_nodes)} semantic invariants (Token reduction: {pruned['metrics']['token_reduction_pct']})", {
            "invariants": semantic_nodes
        })

        # N2: Decision Gate (DDD Contracts & Layer Rules)
        violations = pruned["architectural_guard"]["hexagonal_violations"]
        if violations:
            self.log_transition(State.RECALIBRATE, f"DDD Contract violation detected: {violations}")
            return {
                "status": "BLOCKED",
                "current_state": self.current_state.value,
                "violations": violations,
                "history": self.history
            }

        self.log_transition(State.N2_DECISION_GATE, "Decision Gate PASSED: Intent conforms to DDD invariants and layer boundaries.")

        # N3: AST Impact Matrix
        ast_data = pruned["ast_subgraph"]
        if "error" in ast_data:
            self.log_transition(State.REPLAN, ast_data["error"])
            return {
                "status": "BLOCKED",
                "current_state": self.current_state.value,
                "reason": ast_data["error"],
                "recommendation": "Target a concrete Dart file (path or filename) or a concept anchored to one in docs/.",
                "history": self.history
            }
        callers = ast_data.get("direct_callers", [])
        self.log_transition(State.N3_AST_MATRIX, f"AST Impact evaluated: {len(callers)} direct callers and {len(ast_data.get('subgraph_files', {}))} downstream files.", {
            "direct_callers": callers,
            "classes": ast_data.get("classes", [])
        })

        # Proceed to N4: Ready for atomic edits
        self.log_transition(State.N4_ATOMIC_STAGING, "System primed. Agent is authorized to produce coordinated code changes.")
        
        prompt_context = self.pruner.format_agent_prompt_context(pruned)

        return {
            "status": "AUTHORIZED",
            "current_state": self.current_state.value,
            "target": target,
            "package": pruned["architectural_guard"]["package"],
            "module": pruned["architectural_guard"]["module"],
            "layer": pruned["architectural_guard"]["layer"],
            "resolved_file": pruned["resolved_file"],
            "classes": ast_data.get("classes", []),
            "direct_callers": callers[:4],
            "context": prompt_context
        }

    def run_verification(self, steps: Optional[List[str]] = None) -> Dict[str, Any]:
        """
        Runs the N5 gate commands and feeds the outcome to verify_post_action.
        Stops at the first failing step.
        """
        failures: Dict[str, str] = {}
        ran: List[str] = []
        for name, cmd in VERIFY_STEPS:
            if steps and name not in steps:
                continue
            ran.append(name)
            res = subprocess.run(cmd, cwd=REPO_ROOT, capture_output=True, text=True)
            if res.returncode != 0:
                failures[name] = (res.stdout + res.stderr)[-2000:]
                break
        return self.verify_post_action(ran, failures)

    def verify_post_action(self, ran: List[str], failures: Dict[str, str]) -> Dict[str, Any]:
        """
        Executes N5 -> N6 verification after modifications.
        The harness never reverts files itself: ROLLBACK means the agent must undo its own edits.
        """
        self.log_transition(State.N5_VERIFICATION_GATE, f"Verification steps run: {ran}")

        if failures:
            self.log_transition(State.ROLLBACK, f"Verification failed at: {list(failures)}. Revert or fix the change.", failures)
            return {
                "status": "ROLLBACK_REQUIRED",
                "current_state": self.current_state.value,
                "failures": failures,
                "history": self.history
            }

        self.log_transition(State.N6_COMMITTED_STATE, "All verification steps passed.")
        return {
            "status": "SUCCESS",
            "current_state": self.current_state.value,
            "history": self.history
        }

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Action & Governance Non-Linear State Harness")
    sub = parser.add_subparsers(dest="command", required=True)

    gate = sub.add_parser("gate", help="N0-N4: pre-action governance for a target")
    gate.add_argument("--target", required=True, help="Dart file or concept (e.g. entities/item.dart, 'bulk import')")
    gate.add_argument("--action", required=True, help="Intended change description")
    gate.add_argument("--engine", choices=["regex", "dart"], default="regex")
    gate.add_argument("--format", choices=["json", "prompt"], default="json")

    verify = sub.add_parser("verify", help="N5-N6: run analyze, arch tests, boundaries and unit tests")
    verify.add_argument("--steps", nargs="*", choices=[n for n, _ in VERIFY_STEPS], help="Subset of steps")

    args = parser.parse_args()

    if args.command == "gate":
        result = ActionHarness(engine=args.engine).run_pre_action_governance(args.target, args.action)
        if args.format == "prompt" and result["status"] == "AUTHORIZED":
            print(result["context"])
        else:
            print(json.dumps(result, indent=2))
        sys.exit(0 if result["status"] == "AUTHORIZED" else 2)
    else:
        outcome = ActionHarness().run_verification(args.steps)
        print(json.dumps(outcome, indent=2))
        sys.exit(0 if outcome["status"] == "SUCCESS" else 1)
