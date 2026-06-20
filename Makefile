SHELL := /bin/bash
SCRIPTS := $(wildcard scripts/*.sh)

.DEFAULT_GOAL := help

.PHONY: help lint test check

help: ## Show this help
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "} {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

lint: ## Lint shell scripts (shellcheck + bash syntax check)
	@echo "==> bash syntax check"
	@for f in $(SCRIPTS); do bash -n "$$f" && echo "  ok: $$f"; done
	@echo "==> shellcheck"
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck $(SCRIPTS) && echo "  shellcheck: clean"; \
	else \
		echo "  shellcheck not installed; skipping (install: brew install shellcheck)"; \
	fi

test: ## Run the smoke test for the worktree scripts
	@bash scripts/smoke-test.sh

check: lint test ## Run lint and test
