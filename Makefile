SHELL := /bin/bash

CHROME_EXECUTABLE ?= /Applications/Brave Browser.app/Contents/MacOS/Brave Browser

.PHONY: help install install-core install-frontend \
	frontend frontend-web dev \
	test test-core test-frontend \
	analyze arch-test clean \
	ai-install ai-gate ai-context ai-drift ai-boundaries ai-verify

help:
	@echo "Available targets:"
	@echo "  make install          Install dependencies for core and frontend"
	@echo "  make frontend         Run the Flutter app on macOS desktop"
	@echo "  make frontend-web     Run the Flutter web app in Chrome"
	@echo "  make dev              Run the frontend web build in Docker (docker compose up)"
	@echo "  make test             Run tests for core and frontend"
	@echo "  make analyze          Run static analysis on all packages"
	@echo "  make arch-test        Enforce frontend's hexagonal layer boundaries"
	@echo "  make clean            Clean build artifacts for all packages"
	@echo ""
	@echo "AI governance harness (tools/ai_governance):"
	@echo "  make ai-install                      Create the Python venv and fetch the Dart AST engine deps"
	@echo "  make ai-gate TARGET=x ACTION=\"...\"   Pre-action gate (N0-N4) for a file or concept"
	@echo "  make ai-context TARGET=x             Print the pruned agent context for a file or concept"
	@echo "  make ai-drift [BASE=main]            Check domain code vs docs/ drift"
	@echo "  make ai-boundaries                   Check hexagonal boundaries across core + frontend"
	@echo "  make ai-verify                       Verification gate (N5-N6): analyze, arch, boundaries, tests"

install: install-core install-frontend

install-core:
	cd core && dart pub get

install-frontend:
	cd frontend && flutter pub get

frontend:
	cd frontend && flutter run -d macos

frontend-web:
	cd frontend && CHROME_EXECUTABLE='$(CHROME_EXECUTABLE)' flutter run -d chrome --web-port=8081

dev:
	docker compose up --build

test: test-core test-frontend

test-core:
	cd core && dart test

test-frontend: arch-test
	cd frontend && flutter test

analyze:
	cd core && dart analyze
	cd frontend && flutter analyze

arch-test:
	cd frontend && dart run tool/arch_test.dart

clean:
	rm -rf core/.dart_tool
	cd frontend && flutter clean

AI_DIR := tools/ai_governance
AI_PY := $(AI_DIR)/.venv/bin/python

ai-install:
	python3 -m venv $(AI_DIR)/.venv
	$(AI_PY) -m pip install -q -r $(AI_DIR)/requirements.txt
	cd $(AI_DIR) && dart pub get

ai-gate:
	@test -n "$(TARGET)" || (echo 'usage: make ai-gate TARGET=entities/item.dart ACTION="..."' && exit 2)
	$(AI_PY) $(AI_DIR)/action_harness.py gate --target "$(TARGET)" --action "$(or $(ACTION),unspecified)"

ai-context:
	@test -n "$(TARGET)" || (echo 'usage: make ai-context TARGET=entities/item.dart' && exit 2)
	$(AI_PY) $(AI_DIR)/context_pruner.py --target "$(TARGET)"

ai-drift:
	$(AI_PY) $(AI_DIR)/drift_detector.py $(if $(BASE),--base $(BASE))

ai-boundaries:
	$(AI_PY) $(AI_DIR)/ast_graph.py --check-all

ai-verify:
	$(AI_PY) $(AI_DIR)/action_harness.py verify
