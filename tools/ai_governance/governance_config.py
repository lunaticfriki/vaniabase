#!/usr/bin/env python3
"""
Project wiring for the vaniabase monorepo.

Everything the harness needs to know about the repository lives here so the
graph engines stay generic:
- REPO_ROOT: located by walking up to the directory holding `.git`, so the
  tools work from any cwd.
- DART_PACKAGES: every directory listed in PACKAGE_DIRS that has a
  pubspec.yaml; the package name is read from it so `package:<name>/...`
  imports resolve to `<dir>/lib/...`.
- VAULT_DIR: the Obsidian vault (docs/).
"""

import re
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List

PACKAGE_DIRS = ["core", "frontend"]
VAULT_DIRNAME = "docs"
VAULT_EXCLUDED_DIRS = {".obsidian", "templates"}


def find_repo_root(start: Path = Path(__file__).resolve()) -> Path:
    for candidate in [start, *start.parents]:
        if (candidate / ".git").exists():
            return candidate
    raise RuntimeError(f"Could not locate repository root from {start}")


REPO_ROOT = find_repo_root()
VAULT_DIR = REPO_ROOT / VAULT_DIRNAME


@dataclass(frozen=True)
class DartPackage:
    name: str
    dir: Path  # absolute

    @property
    def lib(self) -> Path:
        return self.dir / "lib"

    @property
    def rel_dir(self) -> str:
        return self.dir.relative_to(REPO_ROOT).as_posix()


def _read_package_name(pubspec: Path) -> str:
    match = re.search(r"^name:\s*([A-Za-z0-9_]+)", pubspec.read_text(encoding="utf-8"), re.MULTILINE)
    if not match:
        raise RuntimeError(f"No package name in {pubspec}")
    return match.group(1)


def discover_packages() -> List[DartPackage]:
    packages = []
    for d in PACKAGE_DIRS:
        pubspec = REPO_ROOT / d / "pubspec.yaml"
        if pubspec.exists():
            packages.append(DartPackage(name=_read_package_name(pubspec), dir=REPO_ROOT / d))
    return packages


DART_PACKAGES: List[DartPackage] = discover_packages()
PACKAGES_BY_NAME: Dict[str, DartPackage] = {p.name: p for p in DART_PACKAGES}
