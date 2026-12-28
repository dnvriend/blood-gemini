# blood-gemini — Native Blood 0.0.25 SDK & 11-CLI Suite for Google Gemini REST APIs
export PATH := $(HOME)/.blood/bin:$(HOME)/.local/bin:$(PATH)

BLOOD_VER  := 0.0.25
PREFIX_BIN ?= $(HOME)/.local/bin

TOOLS := \
	gemini-decision-tool \
	gemini-tts-tool \
	gemini-ocr-tool \
	gemini-url-context-tool \
	gemini-google-search-tool \
	gemini-google-maps-tool \
	gemini-music-tool \
	gemini-transcribe-tool \
	gemini-omni-tool \
	gemini-nano-banana-tool \
	gemini-file-search-tool

.DEFAULT_GOAL := help

.PHONY: help pipeline doctor lock check lint quality test build dist dist-verify install uninstall security clean

pipeline: doctor lock check lint quality test build dist dist-verify security ## Full fail-fast gate across SDK + all 11 CLIs

.NOTPARALLEL: pipeline

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

doctor: ## Verify Blood 0.0.25 toolchain and macOS build tools
	@command -v blood >/dev/null || { echo "ERROR: blood not found on PATH"; exit 1; }
	@blood --version | grep -q "$(BLOOD_VER)" || { echo "ERROR: expected blood $(BLOOD_VER), got: $$(blood --version)"; exit 1; }
	@command -v clang >/dev/null || { echo "ERROR: clang not found"; exit 1; }
	@command -v codesign >/dev/null || { echo "ERROR: codesign not found"; exit 1; }
	@command -v bandage >/dev/null || { echo "ERROR: bandage not found on PATH"; exit 1; }
	@blood --version
	@bandage --version

lock: ## Lock workspace package dependencies
	@if [ ! -f package.lock ]; then blood pkg lock; fi

check: ## Typecheck, ownership check, and capability audit across all 24 members
	blood check --all-errors --format=compact

lint: ## Soundness, style, and dead-code lints across workspace
	blood lint --dead

quality: ## Static architecture, duplication, and complexity audit (bandage)
	bandage

test: ## Run all SDK + CLI guarded tests
	blood test --guard

build: ## Compile release arm64 binaries for all 11 CLIs into dist/
	@mkdir -p dist
	@for t in $(TOOLS); do \
		pkg=$$(echo "$$t" | tr '-' '_')_cli; \
		echo "==> build $$t ($$pkg.main)"; \
		blood build "$$pkg.main" --release --opt 2 --lto thin -o "dist/$$t" || exit 1; \
	done

dist: build ## Strip and ad-hoc codesign all 11 CLI binaries
	@for t in $(TOOLS); do \
		./scripts/dist.sh "$$t" "$$t" "no" || exit 1; \
	done

dist-verify: ## Verify codesign, size budget, zero Homebrew dylibs, and env -i smoke for all 11 CLIs
	@for t in $(TOOLS); do \
		./scripts/dist-verify.sh "$$t" "$$t" "no" || exit 1; \
	done

install: dist dist-verify ## Install all 11 signed binaries into $(PREFIX_BIN)
	@mkdir -p "$(PREFIX_BIN)"
	@for t in $(TOOLS); do \
		install -m 0755 "dist/$$t" "$(PREFIX_BIN)/$$t"; \
		codesign --verify --strict "$(PREFIX_BIN)/$$t"; \
		echo "Installed: $(PREFIX_BIN)/$$t ($$($(PREFIX_BIN)/$$t --version))"; \
	done

uninstall: ## Remove all 11 installed binaries from $(PREFIX_BIN)
	@for t in $(TOOLS); do \
		rm -f "$(PREFIX_BIN)/$$t"; \
	done

security: ## Verify zero unsafe outside ffi/ and gitleaks clean
	./scripts/security-check.sh

clean: ## Remove build artifacts and local Blood store cache
	rm -rf dist build target .blood
