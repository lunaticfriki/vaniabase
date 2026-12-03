#!/usr/bin/env python3
"""
Semantic Graph Engine for the Obsidian vault (docs/).
Parses wikilinks, markdown links between notes, tags, frontmatter and code
anchors, and projects precise sub-graphs for deterministic context pruning.

Code anchors recognised (paths may be lib-relative, repo-relative or bare names):
  `modules/catalog/domain/entities/item.dart`        (inline code, as used in docs/)
  📍 `core/lib/.../item.dart` → `Item.create()`        (explicit anchor + symbol)
"""

import re
import yaml
from pathlib import Path
from typing import Dict, Set, List, Any, Optional

from governance_config import VAULT_DIR, VAULT_EXCLUDED_DIRS

WIKILINK_PATTERN = re.compile(r'\[\[([^\]|#]+)(?:#[^\]|]+)?(?:\|[^\]]+)?\]\]')
MD_LINK_PATTERN = re.compile(r'\]\(((?!https?:)[^)#\s]+\.md)(?:#[^)]*)?\)')
CODE_ANCHOR_PATTERN = re.compile(
    r'(?:📍\s*)?`([A-Za-z0-9_./\-]+\.dart)`(?:\s*(?:→|->)\s*`?([A-Za-z0-9_().+]+)`?)?')

class SemanticNode:
    def __init__(self, path: str, title: str):
        self.path = path
        self.title = title
        self.tags: List[str] = []
        self.related_links: Set[str] = set()
        self.outgoing_links: Set[str] = set()
        self.incoming_links: Set[str] = set()
        self.code_anchors: List[Dict[str, str]] = []
        self.content: str = ""

    def to_dict(self) -> Dict[str, Any]:
        return {
            "path": self.path,
            "title": self.title,
            "tags": self.tags,
            "outgoing_links": sorted(list(self.outgoing_links)),
            "incoming_links": sorted(list(self.incoming_links)),
            "code_anchors": self.code_anchors,
        }

class SemanticGraph:
    def __init__(self, vault_root: Optional[str] = None):
        self.vault_root = Path(vault_root).resolve() if vault_root else VAULT_DIR
        self.nodes: Dict[str, SemanticNode] = {}
        self.code_to_nodes: Dict[str, Set[str]] = {}
        self._build_graph()

    def _normalize_key(self, raw_link: str) -> str:
        clean = raw_link.strip().replace('\\', '/')
        if clean.endswith('.md'):
            clean = clean[:-3]
        return clean

    def _build_graph(self):
        for md_file in sorted(self.vault_root.rglob("*.md")):
            rel_path = md_file.relative_to(self.vault_root).as_posix()
            if VAULT_EXCLUDED_DIRS.intersection(rel_path.split("/")[:-1]):
                continue
            node_key = self._normalize_key(rel_path)
            
            try:
                content = md_file.read_text(encoding="utf-8", errors="replace")
            except Exception:
                continue

            node = SemanticNode(path=rel_path, title=md_file.stem)
            node.content = content

            # Parse frontmatter
            if content.startswith("---"):
                parts = content.split("---", 2)
                if len(parts) >= 3:
                    try:
                        fm = yaml.safe_load(parts[1])
                        if isinstance(fm, dict):
                            node.tags = fm.get("tags", []) or []
                            for r in fm.get("related", []) or []:
                                if isinstance(r, str):
                                    match = WIKILINK_PATTERN.search(r)
                                    if match:
                                        node.related_links.add(self._normalize_key(match.group(1)))
                    except Exception:
                        pass

            # Parse inline wikilinks
            for match in WIKILINK_PATTERN.finditer(content):
                target = self._normalize_key(match.group(1))
                if target and target != node_key:
                    node.outgoing_links.add(target)

            # Parse markdown links to other notes: [text](other-note.md)
            for match in MD_LINK_PATTERN.finditer(content):
                linked = (md_file.parent / match.group(1)).resolve()
                try:
                    target = self._normalize_key(linked.relative_to(self.vault_root).as_posix())
                except ValueError:
                    continue
                if target != node_key:
                    node.outgoing_links.add(target)

            # Combine frontmatter related into outgoing
            node.outgoing_links.update(node.related_links)

            # Parse code anchors (`path/file.dart` or 📍 `file.dart` → `method()`)
            for match in CODE_ANCHOR_PATTERN.finditer(content):
                f_name = match.group(1)
                m_name = match.group(2) or ""
                node.code_anchors.append({"file": f_name, "symbol": m_name})
                self.code_to_nodes.setdefault(f_name, set()).add(node_key)

            self.nodes[node_key] = node

        # Build reverse links (bidirectional graph topology)
        for src_key, node in self.nodes.items():
            for tgt_key in node.outgoing_links:
                # Find matching target key (could be simple name or path)
                matched_key = self._resolve_node_key(tgt_key)
                if matched_key and matched_key in self.nodes:
                    self.nodes[matched_key].incoming_links.add(src_key)

    def _resolve_node_key(self, link: str) -> Optional[str]:
        if link in self.nodes:
            return link
        # Try matching by filename without directory
        link_stem = Path(link).name
        for k in self.nodes:
            if Path(k).name == link_stem:
                return k
        return None

    def search_nodes_by_query(self, query: str) -> Set[str]:
        """
        Fuzzy search for nodes matching query terms across titles, tags, and content.
        Allows resolving business concepts (e.g. 'ARE-100', 'bootstrap', 'fiscal year') to nodes.
        """
        q_tokens = [t.lower() for t in re.split(r'[\s_\-/,.]+', query) if len(t) > 2]
        if not q_tokens:
            q_tokens = [query.lower()]

        scored_matches: List[tuple] = []
        for key, node in self.nodes.items():
            score = 0
            key_lower = key.lower()
            title_lower = node.title.lower()
            content_lower = node.content.lower()

            for tok in q_tokens:
                if tok in key_lower:
                    score += 5
                if tok in title_lower:
                    score += 4
                if any(tok in tag.lower() for tag in node.tags):
                    score += 3
                if tok in content_lower:
                    score += 1

            if score > 0:
                scored_matches.append((score, key))

        scored_matches.sort(key=lambda x: x[0], reverse=True)
        return {k for _, k in scored_matches[:6]}

    def get_anchored_files_for_nodes(self, node_keys: Set[str]) -> Set[str]:
        """
        Extracts all Dart code files explicitly anchored to the given semantic nodes.
        """
        anchored = set()
        for k in node_keys:
            resolved = self._resolve_node_key(k)
            if resolved and resolved in self.nodes:
                for anchor in self.nodes[resolved].code_anchors:
                    anchored.add(anchor["file"])
        return anchored

    def get_nodes_for_code(self, code_filename: str) -> Set[str]:
        """Notes anchoring this file. Anchors match on whole path segments, so
        `entities/item.dart` matches `core/lib/modules/catalog/domain/entities/item.dart`
        but `item.dart` never matches `bulk_item.dart`."""
        code_filename = code_filename.replace("\\", "/")
        matches = set()
        for c_file, n_keys in self.code_to_nodes.items():
            if code_filename == c_file or code_filename.endswith("/" + c_file) or c_file.endswith("/" + code_filename):
                matches.update(n_keys)
        return matches

    def extract_subgraph(self, seed_keys: Set[str], depth: int = 1) -> Dict[str, Any]:
        """
        Projects an isolated sub-graph starting from seed keys up to `depth` edges.
        Deterministic context pruning: only returns immediate semantics & invariants.
        """
        visited: Set[str] = set()
        current_layer = set()

        for k in seed_keys:
            resolved = self._resolve_node_key(k)
            if resolved:
                current_layer.add(resolved)

        for _ in range(depth + 1):
            next_layer = set()
            for k in current_layer:
                if k not in visited and k in self.nodes:
                    visited.add(k)
                    node = self.nodes[k]
                    # Traverse both outgoing and incoming
                    for out_k in node.outgoing_links:
                        res = self._resolve_node_key(out_k)
                        if res and res not in visited:
                            next_layer.add(res)
                    for in_k in node.incoming_links:
                        res = self._resolve_node_key(in_k)
                        if res and res not in visited:
                            next_layer.add(res)
            current_layer = next_layer

        subgraph_nodes = {}
        for k in visited:
            node = self.nodes[k]
            subgraph_nodes[k] = {
                "title": node.title,
                "path": node.path,
                "tags": node.tags,
                "code_anchors": node.code_anchors,
                "content_preview": node.content[:400] + ("..." if len(node.content) > 400 else ""),
                "full_content": node.content,
                "outgoing": sorted(list(node.outgoing_links)),
                "incoming": sorted(list(node.incoming_links))
            }

        return {
            "seed_keys": sorted(list(seed_keys)),
            "depth": depth,
            "total_nodes": len(subgraph_nodes),
            "nodes": subgraph_nodes
        }

if __name__ == "__main__":
    import sys
    graph = SemanticGraph()
    print(f"Loaded {len(graph.nodes)} semantic nodes from {graph.vault_root}")
    print(f"Code anchors: {len(graph.code_to_nodes)} distinct files")

    sample_file = sys.argv[1] if len(sys.argv) > 1 else "modules/catalog/domain/entities/item.dart"
    found = graph.get_nodes_for_code(sample_file)
    print(f"Nodes referencing {sample_file}: {found}")
    
    subgraph = graph.extract_subgraph(found, depth=1)
    print(f"Extracted sub-graph with {subgraph['total_nodes']} nodes:")
    for n_key in subgraph["nodes"]:
        print(f" - {n_key}")
