#!/usr/bin/env python3
"""
Drift Detector (Obsidian SSOT <-> Dart code).
Verifies bidirectional integrity:
1. Collects changed Dart files (working tree + index vs HEAD, plus untracked;
   or `--base <ref>` to compare a whole branch).
2. For domain code (core/), checks that a note in docs/ anchors the file and
   that at least one anchoring note changed alongside it.
3. Reports changed docs whose code anchors point at files that no longer exist.
"""

import argparse
import json
import subprocess
import sys
from typing import Dict, Any, List, Optional

from governance_config import REPO_ROOT, VAULT_DIRNAME
from semantic_graph import SemanticGraph
from ast_graph import ASTGraph


def _git(*args: str) -> List[str]:
    res = subprocess.run(["git", *args], cwd=REPO_ROOT, capture_output=True, text=True, check=True)
    return [line for line in res.stdout.splitlines() if line.strip()]


class DriftDetector:
    def __init__(self, engine: str = "regex"):
        self.semantic_graph = SemanticGraph()
        self.ast_graph = ASTGraph(engine=engine)

    def get_changed_files(self, base: Optional[str] = None) -> List[str]:
        """Repo-relative paths of changed .dart/.md files (renames report the new path)."""
        try:
            if base:
                changed = _git("diff", "--name-only", "--diff-filter=ACMR", f"{base}...HEAD")
            else:
                changed = _git("diff", "--name-only", "--diff-filter=ACMR", "HEAD")
            changed += _git("ls-files", "--others", "--exclude-standard")
        except subprocess.CalledProcessError:
            return []
        return sorted({f for f in changed if f.endswith((".dart", ".md"))})

    def _is_domain_code(self, rel: str) -> bool:
        node = self.ast_graph.files.get(rel)
        return bool(node and node.package.name == "core" and node.layer in {"domain", "shared"})

    def check_synchronization(self, files_to_check: Optional[List[str]] = None,
                              base: Optional[str] = None) -> Dict[str, Any]:
        changed = files_to_check if files_to_check is not None else self.get_changed_files(base)
        changed_dart = [f for f in changed if f.endswith(".dart")]
        changed_docs = [f for f in changed if f.startswith(f"{VAULT_DIRNAME}/") and f.endswith(".md")]
        issues = []

        for rel in changed_dart:
            if not self._is_domain_code(rel):
                continue
            linked_notes = self.semantic_graph.get_nodes_for_code(rel)
            if not linked_notes:
                issues.append({
                    "type": "MISSING_VAULT_ANCHOR",
                    "severity": "MEDIUM",
                    "file": rel,
                    "message": f"Domain file has no anchoring note in {VAULT_DIRNAME}/ (reference it as `{rel.split('/lib/', 1)[-1]}`).",
                })
                continue
            note_paths = {f"{VAULT_DIRNAME}/{self.semantic_graph.nodes[n].path}" for n in linked_notes}
            if not note_paths.intersection(changed_docs):
                issues.append({
                    "type": "DRIFT_DETECTED",
                    "severity": "HIGH",
                    "file": rel,
                    "linked_notes": sorted(note_paths),
                    "message": f"Domain code changed but its note(s) {sorted(note_paths)} were not updated.",
                })

        # Broken anchors in changed docs: path-like anchors that resolve to no file.
        for doc in changed_docs:
            key = doc[len(VAULT_DIRNAME) + 1:-3]
            node = self.semantic_graph.nodes.get(key)
            if not node:
                continue
            for anchor in node.code_anchors:
                f = anchor["file"]
                if f.startswith("modules/") or "/lib/" in f:
                    if not self.ast_graph.find_file(f):
                        issues.append({
                            "type": "BROKEN_ANCHOR",
                            "severity": "MEDIUM",
                            "file": doc,
                            "message": f"Anchor `{f}` does not match any Dart file.",
                        })

        return {
            "synchronized": not any(i["severity"] == "HIGH" for i in issues),
            "total_changed_files": len(changed),
            "changed_dart_files": changed_dart,
            "changed_docs_files": changed_docs,
            "issues": issues,
        }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Detect drift between docs/ and domain code")
    parser.add_argument("--base", help="Compare HEAD against this ref (e.g. main) instead of the working tree")
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--strict", action="store_true", help="Exit 1 on any issue, not just HIGH")
    parser.add_argument("files", nargs="*", help="Explicit repo-relative files to check")
    args = parser.parse_args()

    report = DriftDetector().check_synchronization(args.files or None, base=args.base)

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print("--- 🛡️ DRIFT DETECTOR REPORT ---")
        print(f"In Sync: {report['synchronized']}")
        print(f"Changed Dart Files: {len(report['changed_dart_files'])}")
        print(f"Changed Docs Files: {len(report['changed_docs_files'])}")
        if report["issues"]:
            print(f"\n⚠️ Issues Detected ({len(report['issues'])}):")
            for iss in report["issues"]:
                print(f" - [{iss['severity']}] {iss['file']}: {iss['message']}")
        else:
            print("\n✅ All domain modifications are anchored in the vault.")

    failed = report["issues"] if args.strict else not report["synchronized"]
    sys.exit(1 if failed else 0)
