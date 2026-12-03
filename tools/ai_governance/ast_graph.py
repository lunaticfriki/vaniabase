#!/usr/bin/env python3
"""
AST & Code Dependency Graph for the vaniabase Dart monorepo (core + frontend).
Extracts:
- Imports & layer boundaries (Hexagonal: domain, application, infrastructure, presentation, shared)
- Classes, methods and symbols
- Caller/callee relationships and impact matrices

File keys are repo-relative posix paths (e.g. `core/lib/modules/catalog/domain/entities/item.dart`).

Two engines:
- "regex" (default): pure Python, instantaneous.
- "dart": runs dart_ast_engine.dart (official package:analyzer) and loads its index.
"""

import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Dict, Set, List, Any, Optional

from governance_config import REPO_ROOT, DART_PACKAGES, PACKAGES_BY_NAME, DartPackage

IMPORT_PATTERN = re.compile(r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]""", re.MULTILINE)
CLASS_PATTERN = re.compile(
    r"^\s*(?:(?:abstract|sealed|final|base|interface|mixin)\s+)*class\s+([A-Za-z0-9_]+)",
    re.MULTILINE,
)
METHOD_PATTERN = re.compile(r"(?:static\s+)?(?:[A-Za-z0-9_<>,?]+\s+)?([a-zA-Z0-9_]+)\s*\(([^)]*)\)\s*(?:async\s*)?[{;]")
NON_METHODS = {"if", "for", "while", "switch", "catch", "return", "super", "assert"}

LAYERS = ("domain", "application", "infrastructure", "presentation")

# Flutter UI libraries the application layer must never import (docs/03-application-layer-cqrs.md).
FLUTTER_UI_LIBS = ("material.dart", "widgets.dart", "cupertino.dart", "painting.dart", "rendering.dart")
# Infra-ish packages the pure-Dart core must never depend on (docs/core-domain.md).
CORE_FORBIDDEN_PACKAGES = ("flutter", "flutter_bloc", "http", "dio", "firebase_core", "firebase_auth",
                           "cloud_firestore", "firebase_storage", "shared_preferences", "go_router")
# Mirrors frontend/tool/arch_test.dart.
FORBIDDEN_LAYER_EDGES = {
    "domain": ["application", "infrastructure", "presentation"],
    "application": ["infrastructure", "presentation"],
    "infrastructure": ["presentation"],
    "presentation": ["infrastructure"],
}


class DartFileNode:
    def __init__(self, rel_path: str, package: DartPackage):
        self.rel_path = rel_path
        self.package = package
        self.layer = detect_layer(rel_path)
        self.module = detect_module(rel_path)
        self.imports: Set[str] = set()
        self.imported_by: Set[str] = set()
        self.classes: List[str] = []
        self.methods: List[str] = []


def detect_layer(rel_path: str) -> str:
    parts = rel_path.lower().split("/")
    for layer in LAYERS:
        if layer in parts:
            return layer
    if "shared" in parts:
        return "shared"
    return "general"  # composition_root.dart, main.dart, ...


def detect_module(rel_path: str) -> Optional[str]:
    parts = rel_path.split("/")
    if "modules" in parts:
        i = parts.index("modules")
        if i + 1 < len(parts):
            return parts[i + 1]
    return None


def _package_of_import(imp: str) -> Optional[str]:
    if imp.startswith("package:"):
        return imp[len("package:"):].split("/", 1)[0]
    return None


class ASTGraph:
    def __init__(self, engine: str = "regex"):
        self.repo_root = REPO_ROOT
        self.files: Dict[str, DartFileNode] = {}
        if engine == "dart":
            self._build_from_dart_engine()
        else:
            self._build_with_regex()
        self._resolve_reverse_edges()

    # ---------- indexing ----------

    def _build_with_regex(self):
        for pkg in DART_PACKAGES:
            if not pkg.lib.exists():
                continue
            for dart_file in pkg.lib.rglob("*.dart"):
                rel_path = dart_file.relative_to(self.repo_root).as_posix()
                node = DartFileNode(rel_path, pkg)
                try:
                    content = dart_file.read_text(encoding="utf-8", errors="replace")
                except OSError:
                    continue
                node.imports.update(m.group(1) for m in IMPORT_PATTERN.finditer(content))
                node.classes.extend(m.group(1) for m in CLASS_PATTERN.finditer(content))
                node.methods.extend(
                    m.group(1) for m in METHOD_PATTERN.finditer(content) if m.group(1) not in NON_METHODS
                )
                self.files[rel_path] = node

    def _build_from_dart_engine(self):
        engine_dir = Path(__file__).resolve().parent
        res = subprocess.run(
            ["dart", "run", "dart_ast_engine.dart", "--index", "--root", str(self.repo_root),
             *[f"--package={p.rel_dir}" for p in DART_PACKAGES]],
            cwd=engine_dir, capture_output=True, text=True,
        )
        if res.returncode != 0:
            raise RuntimeError(f"dart_ast_engine failed:\n{res.stderr}")
        index = json.loads(res.stdout.strip().splitlines()[-1])
        pkg_by_dir = {p.rel_dir: p for p in DART_PACKAGES}
        for entry in index["files"]:
            pkg = pkg_by_dir[entry["path"].split("/lib/", 1)[0]]
            node = DartFileNode(entry["path"], pkg)
            node.imports.update(entry["imports"])
            node.classes.extend(entry["classes"])
            node.methods.extend(entry["methods"])
            self.files[entry["path"]] = node

    def _resolve_reverse_edges(self):
        for src_path, node in self.files.items():
            for imp in node.imports:
                resolved = self._resolve_import(src_path, imp)
                if resolved:
                    self.files[resolved].imported_by.add(src_path)

    def _resolve_import(self, current_file: str, import_str: str) -> Optional[str]:
        if import_str.startswith("dart:"):
            return None
        pkg_name = _package_of_import(import_str)
        if pkg_name is not None:
            pkg = PACKAGES_BY_NAME.get(pkg_name)
            if not pkg:
                return None  # third-party package
            rel = f"{pkg.rel_dir}/lib/{import_str.split('/', 1)[1]}"
        else:
            target = (self.repo_root / current_file).parent / import_str
            try:
                rel = Path(os.path.normpath(target)).relative_to(self.repo_root).as_posix()
            except ValueError:
                return None
        return rel if rel in self.files else None

    def find_file(self, target: str) -> Optional[str]:
        """Accepts a repo-relative path, a lib-relative path or a bare filename."""
        target = target.replace("\\", "/").lstrip("./")
        if target in self.files:
            return target
        suffix_matches = sorted(k for k in self.files if k.endswith("/" + target))
        return suffix_matches[0] if suffix_matches else None

    # ---------- governance ----------

    def validate_hexagonal_boundaries(self, file_path: str) -> List[str]:
        violations: List[str] = []
        node = self.files.get(file_path)
        if not node:
            return violations

        for imp in sorted(node.imports):
            pkg = _package_of_import(imp)
            resolved = self._resolve_import(file_path, imp)

            # core is a pure Dart package: no Flutter, no infra, no dependency on frontend.
            if node.package.name == "core":
                if pkg in CORE_FORBIDDEN_PACKAGES or (pkg and pkg.startswith("firebase")):
                    violations.append(f"Core purity leak: {file_path} imports {imp}")
                if pkg in PACKAGES_BY_NAME and pkg != "core":
                    violations.append(f"Core depends on app package: {file_path} imports {imp}")

            # Application layer: no Flutter UI; flutter_bloc only inside *_state_service.dart.
            if node.layer == "application":
                if pkg == "flutter" and imp.split("/")[-1] in FLUTTER_UI_LIBS:
                    violations.append(f"Application imports Flutter UI: {file_path} imports {imp}")
                if pkg in ("flutter_bloc", "bloc") and not file_path.endswith("_state_service.dart"):
                    violations.append(
                        f"Only *_state_service.dart may import bloc: {file_path} imports {imp}")

            # Layer edges (same rules as frontend/tool/arch_test.dart, plus domain).
            target_layer = detect_layer(resolved) if resolved else None
            if target_layer is None and pkg is None:
                target_layer = next((l for l in LAYERS if f"/{l}/" in f"/{imp}"), None)
            if target_layer in FORBIDDEN_LAYER_EDGES.get(node.layer, []):
                violations.append(
                    f"Layer edge {node.layer} -> {target_layer}: {file_path} imports {imp}")

        return violations

    def extract_impact_matrix(self, target_file: str, depth: int = 1) -> Dict[str, Any]:
        matched_key = self.find_file(target_file)
        if not matched_key:
            return {"error": f"File {target_file} not found in AST index"}

        visited: Set[str] = set()
        current = {matched_key}
        for _ in range(depth + 1):
            next_layer = set()
            for f in current:
                if f in visited or f not in self.files:
                    continue
                visited.add(f)
                node = self.files[f]
                for imp in node.imports:
                    res = self._resolve_import(f, imp)
                    if res and res not in visited:
                        next_layer.add(res)
                next_layer.update(c for c in node.imported_by if c not in visited)
            current = next_layer

        impacted_files = {
            f: {
                "layer": self.files[f].layer,
                "package": self.files[f].package.name,
                "classes": self.files[f].classes,
                "methods": self.files[f].methods[:8],
                "imported_by_count": len(self.files[f].imported_by),
            }
            for f in sorted(visited)
        }

        target_node = self.files[matched_key]
        return {
            "target_file": matched_key,
            "package": target_node.package.name,
            "module": target_node.module,
            "layer": target_node.layer,
            "classes": target_node.classes,
            "methods": target_node.methods,
            "direct_callers": sorted(target_node.imported_by),
            "hexagonal_violations": self.validate_hexagonal_boundaries(matched_key),
            "subgraph_files": impacted_files,
        }

    def validate_all(self) -> List[str]:
        out: List[str] = []
        for f in sorted(self.files):
            out.extend(self.validate_hexagonal_boundaries(f))
        return out


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Dart AST impact graph for vaniabase")
    parser.add_argument("target", nargs="?", default="modules/catalog/domain/entities/item.dart")
    parser.add_argument("--engine", choices=["regex", "dart"], default="regex")
    parser.add_argument("--check-all", action="store_true", help="Validate boundaries for every file")
    args = parser.parse_args()

    graph = ASTGraph(engine=args.engine)
    print(f"Loaded {len(graph.files)} Dart files ({args.engine} engine)")

    if args.check_all:
        violations = graph.validate_all()
        for v in violations:
            print(f"  ✗ {v}")
        print(f"{len(violations)} boundary violation(s)")
        sys.exit(1 if violations else 0)

    matrix = graph.extract_impact_matrix(args.target, depth=1)
    if "error" in matrix:
        print(matrix["error"])
        sys.exit(1)
    print(f"\nImpact matrix for {matrix['target_file']}:")
    print(f"Package/module/layer: {matrix['package']}/{matrix['module']}/{matrix['layer']}")
    print(f"Classes: {matrix['classes']}")
    print(f"Direct callers: {len(matrix['direct_callers'])}")
    for c in matrix["direct_callers"][:5]:
        print(f"  <- {c}")
    for v in matrix["hexagonal_violations"]:
        print(f"  ✗ {v}")
