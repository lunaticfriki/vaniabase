#!/usr/bin/env python3
"""
Claude Code hook entry point for the governance harness.

Wired in .claude/settings.json:
  pre-edit   PreToolUse  Edit|Write  inject the pruned context (N0-N4) for a Dart file, once per file per session
  post-edit  PostToolUse Edit|Write  boundary check on the edited file; violations are fed back to Claude
  stop       Stop                    drift check on the domain files Claude edited this session

Reads the hook payload from stdin. Never fails the tool call because of its own
errors: anything unexpected exits 0 silently.
"""

import json
import os
import sys
import tempfile
from pathlib import Path
from typing import Any, Dict, Optional

sys.path.insert(0, str(Path(__file__).resolve().parent))

from governance_config import REPO_ROOT, DART_PACKAGES  # noqa: E402


def _state_path(session_id: str) -> Path:
    safe = "".join(c for c in session_id if c.isalnum() or c in "-_") or "default"
    return Path(tempfile.gettempdir()) / f"vaniabase-ai-governance-{safe}.json"


def _load_state(session_id: str) -> Dict[str, Any]:
    try:
        return json.loads(_state_path(session_id).read_text())
    except (OSError, ValueError):
        return {"context_sent": [], "edited": []}


def _save_state(session_id: str, state: Dict[str, Any]) -> None:
    try:
        _state_path(session_id).write_text(json.dumps(state))
    except OSError:
        pass


def _governed_dart_file(payload: Dict[str, Any]) -> Optional[str]:
    """Repo-relative path if the tool targets a .dart file under a package's lib/."""
    raw = (payload.get("tool_input") or {}).get("file_path")
    if not raw or not raw.endswith(".dart"):
        return None
    try:
        rel = Path(raw).resolve().relative_to(REPO_ROOT).as_posix()
    except ValueError:
        return None
    if any(rel.startswith(f"{p.rel_dir}/lib/") for p in DART_PACKAGES):
        return rel
    return None


def pre_edit(payload: Dict[str, Any]) -> None:
    rel = _governed_dart_file(payload)
    if not rel or not (REPO_ROOT / rel).exists():
        return
    session = payload.get("session_id", "default")
    state = _load_state(session)
    if rel in state["context_sent"]:
        return

    from action_harness import ActionHarness
    result = ActionHarness().run_pre_action_governance(rel, "edit requested by Claude Code")
    if result["status"] == "AUTHORIZED":
        context = result["context"]
    else:
        context = (f"⚠️ Governance gate for `{rel}`: {result['status']} "
                   f"({result.get('reason') or result.get('violations')}). "
                   f"{result.get('recommendation', '')}")

    state["context_sent"].append(rel)
    _save_state(session, state)
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "additionalContext": context}}))


def post_edit(payload: Dict[str, Any]) -> None:
    rel = _governed_dart_file(payload)
    if not rel:
        return
    session = payload.get("session_id", "default")
    state = _load_state(session)
    if rel not in state["edited"]:
        state["edited"].append(rel)
        _save_state(session, state)

    from ast_graph import ASTGraph
    violations = ASTGraph().validate_hexagonal_boundaries(rel)
    if violations:
        print(json.dumps({
            "decision": "block",
            "reason": "Hexagonal boundary violation(s) introduced (see docs/02-hexagonal-architecture.md):\n- "
                      + "\n- ".join(violations) + "\nFix the imports before continuing.",
        }))


def stop(payload: Dict[str, Any]) -> None:
    if payload.get("stop_hook_active"):
        return
    session = payload.get("session_id", "default")
    edited = set(_load_state(session)["edited"])
    if not edited:
        return

    from drift_detector import DriftDetector
    detector = DriftDetector()
    changed = detector.get_changed_files()
    # Only files Claude touched that still differ from HEAD (reverted edits don't count).
    edited = [f for f in changed if f in edited]
    if not edited:
        return
    changed_docs = [f for f in changed if f.endswith(".md")]
    report = detector.check_synchronization(edited + changed_docs)
    high = [i for i in report["issues"] if i["severity"] == "HIGH"]
    if high:
        print(json.dumps({
            "decision": "block",
            "reason": "Docs drift: domain code you edited is documented in docs/ but the notes weren't updated.\n- "
                      + "\n- ".join(f"{i['file']}: update {', '.join(i['linked_notes'])}" for i in high)
                      + "\nUpdate those notes (or explain to the user why no doc change is needed).",
        }))


if __name__ == "__main__":
    handlers = {"pre-edit": pre_edit, "post-edit": post_edit, "stop": stop}
    if len(sys.argv) != 2 or sys.argv[1] not in handlers:
        print(f"usage: claude_hook.py {{{'|'.join(handlers)}}}", file=sys.stderr)
        sys.exit(0)
    try:
        payload = json.load(sys.stdin)
        os.chdir(REPO_ROOT)
        handlers[sys.argv[1]](payload)
    except Exception as exc:  # never break the agent loop because of the harness itself
        print(f"ai_governance hook error: {exc}", file=sys.stderr)
    sys.exit(0)
