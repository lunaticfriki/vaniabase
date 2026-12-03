#!/usr/bin/env python3
"""
Deterministic Context Pruner.
Combines Obsidian Semantic Sub-Graph + Dart AST Structural Sub-Graph.
Generates a token-efficient, noise-free payload for AI agents containing:
1. Exact mathematical rules & invariants (Domain SSOT).
2. Impacted code signatures & boundaries (Hexagonal AST).
3. Associated test suites and acceptance criteria.
"""

import re
import json
import argparse
from pathlib import Path
from typing import Dict, Any, Optional, Set

from semantic_graph import SemanticGraph
from ast_graph import ASTGraph

class ContextPruner:
    def __init__(self, engine: str = "regex"):
        self.semantic_graph = SemanticGraph()
        self.ast_graph = ASTGraph(engine=engine)

    def _resolve_concept_to_file(self, query: str, semantic_seeds: Set[str]) -> Optional[str]:
        """
        Picks the Dart file that best matches a concept: query tokens in the
        filename weigh most, then in the path; files anchored by the matched
        notes get a tie-breaking bonus.
        """
        tokens = [t for t in re.split(r"[\s_\-/,.]+", query.lower()) if len(t) > 2]
        if not tokens:
            return None
        anchored = {
            self.ast_graph.find_file(f)
            for f in self.semantic_graph.get_anchored_files_for_nodes(semantic_seeds)
        } - {None}

        def score(path: str) -> float:
            name = Path(path).name.lower()
            return 2 * sum(t in name for t in tokens) + sum(t in path.lower() for t in tokens) \
                + (0.5 if path in anchored else 0)

        best = max(sorted(self.ast_graph.files), key=score, default=None)
        if best and score(best) >= 1:
            return best
        return sorted(anchored)[0] if anchored else None

    def prune(self, target_identifier: str, semantic_depth: int = 1, ast_depth: int = 1) -> Dict[str, Any]:
        """
        Executes dual graph pruning to produce the minimal deterministic context.
        Supports file paths (`item.dart`, `modules/catalog/domain/entities/item.dart`) and
        business concepts ('bulk import', 'item ownership').
        """
        is_code_file = target_identifier.endswith(".dart")
        resolved_file = target_identifier if is_code_file else None
        semantic_seeds: Set[str] = set()

        if is_code_file:
            semantic_seeds = self.semantic_graph.get_nodes_for_code(target_identifier)
        else:
            # Concept search: resolve to semantic nodes first
            semantic_seeds = self.semantic_graph.search_nodes_by_query(target_identifier)
            # Find any code files anchored to these nodes
            resolved_file = self._resolve_concept_to_file(target_identifier, semantic_seeds)

        if resolved_file:
            resolved_file = self.ast_graph.find_file(resolved_file) or resolved_file
        else:
            resolved_file = target_identifier

        # 1. Resolve AST impact
        ast_result = self.ast_graph.extract_impact_matrix(resolved_file, depth=ast_depth)
        target_file = ast_result.get("target_file", resolved_file)

        # If semantic seeds were empty, look for notes referencing the resolved target_file
        if not semantic_seeds:
            semantic_seeds = self.semantic_graph.get_nodes_for_code(target_file)
            if not semantic_seeds:
                stem = Path(target_file).stem
                semantic_seeds = self.semantic_graph.search_nodes_by_query(stem)

        semantic_result = self.semantic_graph.extract_subgraph(semantic_seeds, depth=semantic_depth)

        # 3. Calculate Token Efficiency Metrics
        total_vault_chars = sum(len(n.content) for n in self.semantic_graph.nodes.values())
        pruned_chars = sum(len(n["full_content"]) for n in semantic_result["nodes"].values())
        
        reduction_percentage = 0.0
        if total_vault_chars > 0:
            reduction_percentage = round((1.0 - (pruned_chars / total_vault_chars)) * 100, 2)

        return {
            "target": target_identifier,
            "resolved_file": target_file,
            "metrics": {
                "total_vault_nodes": len(self.semantic_graph.nodes),
                "pruned_semantic_nodes": len(semantic_result["nodes"]),
                "total_vault_chars": total_vault_chars,
                "pruned_chars": pruned_chars,
                "token_reduction_pct": f"{reduction_percentage}%",
                "ast_impacted_files": len(ast_result.get("subgraph_files", {}))
            },
            "architectural_guard": {
                "package": ast_result.get("package"),
                "module": ast_result.get("module"),
                "layer": ast_result.get("layer"),
                "hexagonal_violations": ast_result.get("hexagonal_violations", [])
            },
            "semantic_subgraph": semantic_result["nodes"],
            "ast_subgraph": ast_result
        }

    def format_agent_prompt_context(self, pruned_data: Dict[str, Any]) -> str:
        """
        Renders the pruned sub-graph into an ultra-dense, markdown format ready for prompt injection.
        """
        out = []
        out.append(f"# 🧠 CONTEXT PROTOCOL (DETERMINISTIC SUB-GRAPH)")
        out.append(f"**Target:** `{pruned_data['target']}` | **Resolved:** `{pruned_data['resolved_file']}`")
        out.append(f"**Token Optimization:** {pruned_data['metrics']['token_reduction_pct']} pruned away ({pruned_data['metrics']['pruned_semantic_nodes']} semantic nodes vs {pruned_data['metrics']['total_vault_nodes']} total)\n")

        # Architectural Guard
        out.append("## 🛡️ Architectural Boundaries (Hexagonal Guard)")
        guard = pruned_data['architectural_guard']
        out.append(f"- **Package / module / layer:** `{guard.get('package')}` / `{guard.get('module')}` / `{guard['layer']}`")
        violations = pruned_data['architectural_guard']['hexagonal_violations']
        if violations:
            out.append(f"- ⚠️ **Boundary Violations Detected:**")
            for v in violations:
                out.append(f"  - {v}")
        else:
            out.append("- ✅ No boundary violations detected")
        out.append("")

        # Semantic Invariants (Stripping noisy MOCs, Mermaid diagrams & bloating text)
        out.append("## 📜 Mathematical Rules & Semantic Invariants (Obsidian SSOT)")
        invariants_found = 0
        for node_key, node in pruned_data["semantic_subgraph"].items():
            tags = node.get("tags", [])
            # Filter out top-level MOCs or indexing maps that drown LLM context in diagrams
            if "type/moc" in tags or "index" in node_key.lower() or "architecture_overview" in node_key.lower():
                continue

            content = node["full_content"].strip()
            # Strip large mermaid diagrams that explode token counts
            content = re.sub(r"```mermaid[\s\S]*?```", "*(Mermaid architecture diagram omitted for token efficiency)*", content)
            
            # Truncate overly long documentation to max 1200 characters
            if len(content) > 1200:
                content = content[:1200] + "\n...(truncated for context efficiency)..."

            out.append(f"### 📍 Note: [[{node_key}]] ({node['title']})")
            if tags:
                out.append(f"*Tags:* `{', '.join(tags)}`")
            out.append(content)
            out.append("\n---\n")
            invariants_found += 1
            if invariants_found >= 3:
                # Cap at top 3 most relevant domain notes
                break

        if invariants_found == 0:
            out.append("- *No heavy domain invariants required for this target.*")
            out.append("")

        # AST Structural Impact
        out.append("## 🏗️ AST Impact Matrix")
        ast_data = pruned_data["ast_subgraph"]
        classes = ast_data.get('classes', [])
        if classes:
            out.append(f"- **Classes:** `{', '.join(classes)}`")
        callers = ast_data.get('direct_callers', [])
        if callers:
            out.append(f"- **Direct Callers ({len(callers)}):**")
            for c in callers[:4]:
                out.append(f"  - `{c}`")
        out.append("")

        return "\n".join(out)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Deterministic Context Pruner for AI Agents")
    parser.add_argument("--target", required=True, help="Target file or concept (e.g. entities/item.dart, 'bulk import')")
    parser.add_argument("--engine", choices=["regex", "dart"], default="regex", help="AST engine")
    parser.add_argument("--format", choices=["json", "prompt"], default="prompt", help="Output format")
    parser.add_argument("--depth", type=int, default=1, help="Graph traversal depth")
    args = parser.parse_args()

    pruner = ContextPruner(engine=args.engine)
    result = pruner.prune(args.target, semantic_depth=args.depth, ast_depth=args.depth)

    if args.format == "json":
        print(json.dumps(result, indent=2))
    else:
        print(pruner.format_agent_prompt_context(result))
