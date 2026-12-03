# AI governance harness

Deterministic guard-rails for AI agents working on vaniabase. It combines two graphs:

- **Semantic graph**: the Obsidian vault in `docs/` (markdown links, wikilinks, tags, and
  code anchors written as backticked paths like `modules/catalog/domain/entities/item.dart`).
- **AST graph**: every Dart file under `core/lib` and `frontend/lib`, with imports resolved for
  `package:core/`, `package:frontend/` and relative paths.

## Setup

```bash
make ai-install   # .venv with PyYAML + `dart pub get` for the analyzer engine
```

## Commands (from the repo root)

| Command | State machine | What it does |
|---|---|---|
| `make ai-gate TARGET=entities/item.dart ACTION="..."` | N0–N4 | Blocks if no doc anchors the target, if it breaks a boundary, or if it can't be resolved; otherwise prints the pruned context. Exit 0 = authorized, 2 = blocked |
| `make ai-context TARGET="bulk import"` | — | Prompt-ready context for a file or a concept |
| `make ai-boundaries` | — | Boundary check across both packages |
| `make ai-drift [BASE=main]` | — | Changed `core` domain files whose anchoring note in `docs/` wasn't updated, plus broken anchors |
| `make ai-verify` | N5–N6 | `make analyze`, `arch-test`, boundaries, `test-core`, `test-frontend` |

`TARGET` accepts a repo-relative path, a lib-relative path, a bare filename or a free-text concept.
Add `--engine dart` to the Python scripts to index with the official `package:analyzer`
(`dart_ast_engine.dart`) instead of the regex parser.

## Boundary rules (`ast_graph.py`)

- `core`: no Flutter, Firebase, HTTP, `shared_preferences`, `go_router`, and no dependency on `frontend`.
- Layer edges (same as `frontend/tool/arch_test.dart`, plus domain): domain ↛ application/infrastructure/presentation,
  application ↛ infrastructure/presentation, infrastructure ↛ presentation, presentation ↛ infrastructure.
- Application: no Flutter UI libraries (`material`, `widgets`, …); `flutter_bloc` only in `*_state_service.dart`.

Project wiring (package dirs, vault location) lives in `governance_config.py`.

## Automatic hooks

**Claude Code** (`.claude/settings.json`, via `claude_hook.py`), no-ops if the venv is missing:

- *Before editing* a Dart file in `core/lib` or `frontend/lib`: injects the pruned context (N0–N4), once per file per session. Advisory, never blocks.
- *After editing*: boundary check on that file; violations are fed back to Claude to fix.
- *On stop*: drift check on domain files Claude edited this session (and that still differ from HEAD); HIGH drift asks Claude to update the linked notes in `docs/` (once per stop).

**Husky pre-push** (`.husky/pre-push`): `ast_graph.py --check-all` plus drift on the pushed `.dart`/`.md` files, before the tests. Skipped with a warning if the venv is missing.
