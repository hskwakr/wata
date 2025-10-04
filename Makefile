# Makefile for wata
# Version: 1.0.0

# 変数の定義
PROJECT_NAME := wata
VERSION := 1.0.0
SRC_DIR := src
BIN_DIR := $(SRC_DIR)/bin
LIB_DIR := $(SRC_DIR)/lib
TEST_DIR := $(SRC_DIR)/tests
INSTALL_DIR := /usr/local/bin
CONFIG_DIR := $(HOME)/.config/$(PROJECT_NAME)

# デフォルトターゲット
.PHONY: all
all: build

# ビルド
.PHONY: build
build: check-deps
	@echo "Building $(PROJECT_NAME) v$(VERSION)..."
	@chmod +x $(BIN_DIR)/$(PROJECT_NAME)
	@echo "Build complete"

# 依存関係の確認
.PHONY: check-deps
check-deps:
	@echo "Checking dependencies..."
	@command -v git >/dev/null 2>&1 || (echo "Error: git not found" && exit 1)
	@command -v tmux >/dev/null 2>&1 || (echo "Error: tmux not found" && exit 1)
	@command -v yq >/dev/null 2>&1 || (echo "Error: yq not found" && exit 1)
	@command -v bash >/dev/null 2>&1 || (echo "Error: bash not found" && exit 1)
	@echo "All dependencies found"

# インストール
.PHONY: install
install: build
	@echo "Installing $(PROJECT_NAME) to $(INSTALL_DIR)..."
	@sudo cp $(BIN_DIR)/$(PROJECT_NAME) $(INSTALL_DIR)/
	@sudo chmod +x $(INSTALL_DIR)/$(PROJECT_NAME)
	@echo "Installation complete"

# アンインストール
.PHONY: uninstall
uninstall:
	@echo "Uninstalling $(PROJECT_NAME)..."
	@sudo rm -f $(INSTALL_DIR)/$(PROJECT_NAME)
	@echo "Uninstallation complete"

# テスト
.PHONY: test
test: test-unit test-integration test-contract

# ユニットテスト
.PHONY: test-unit
test-unit:
	@echo "Running unit tests..."
	@if command -v bats >/dev/null 2>&1; then \
		bats $(TEST_DIR)/unit/; \
	else \
		echo "Warning: bats not found, skipping unit tests"; \
	fi

# 統合テスト
.PHONY: test-integration
test-integration:
	@echo "Running integration tests..."
	@if command -v bats >/dev/null 2>&1; then \
		bats $(TEST_DIR)/integration/; \
	else \
		echo "Warning: bats not found, skipping integration tests"; \
	fi

# 契約テスト
.PHONY: test-contract
test-contract:
	@echo "Running contract tests..."
	@if command -v bats >/dev/null 2>&1; then \
		bats $(TEST_DIR)/contract/; \
	else \
		echo "Warning: bats not found, skipping contract tests"; \
	fi

# 静的解析
.PHONY: lint
lint:
	@echo "Running static analysis..."
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck $(BIN_DIR)/$(PROJECT_NAME) $(LIB_DIR)/*.sh; \
	else \
		echo "Warning: shellcheck not found, skipping static analysis"; \
	fi

# コードフォーマット
.PHONY: format
format:
	@echo "Formatting code..."
	@if command -v shfmt >/dev/null 2>&1; then \
		shfmt -w $(BIN_DIR)/$(PROJECT_NAME) $(LIB_DIR)/*.sh; \
	else \
		echo "Warning: shfmt not found, skipping code formatting"; \
	fi

# クリーンアップ
.PHONY: clean
clean:
	@echo "Cleaning up..."
	@find . -name "*.tmp" -delete
	@find . -name "*.log" -delete
	@echo "Cleanup complete"

# 開発環境のセットアップ
.PHONY: setup-dev
setup-dev: check-deps
	@echo "Setting up development environment..."
	@if ! command -v bats >/dev/null 2>&1; then \
		echo "Installing bats..."; \
		if command -v brew >/dev/null 2>&1; then \
			brew install bats-core; \
		elif command -v apt-get >/dev/null 2>&1; then \
			sudo apt-get install -y bats; \
		elif command -v yum >/dev/null 2>&1; then \
			sudo yum install -y bats; \
		else \
			echo "Please install bats manually"; \
		fi; \
	fi
	@if ! command -v shellcheck >/dev/null 2>&1; then \
		echo "Installing shellcheck..."; \
		if command -v brew >/dev/null 2>&1; then \
			brew install shellcheck; \
		elif command -v apt-get >/dev/null 2>&1; then \
			sudo apt-get install -y shellcheck; \
		elif command -v yum >/dev/null 2>&1; then \
			sudo yum install -y shellcheck; \
		else \
			echo "Please install shellcheck manually"; \
		fi; \
	fi
	@if ! command -v shfmt >/dev/null 2>&1; then \
		echo "Installing shfmt..."; \
		if command -v brew >/dev/null 2>&1; then \
			brew install shfmt; \
		elif command -v apt-get >/dev/null 2>&1; then \
			sudo apt-get install -y shfmt; \
		elif command -v yum >/dev/null 2>&1; then \
			sudo yum install -y shfmt; \
		else \
			echo "Please install shfmt manually"; \
		fi; \
	fi
	@echo "Development environment setup complete"

# ヘルプ
.PHONY: help
help:
	@echo "Available targets:"
	@echo "  all          - Build the project (default)"
	@echo "  build        - Build the project"
	@echo "  check-deps   - Check for required dependencies"
	@echo "  install      - Install to system"
	@echo "  uninstall    - Remove from system"
	@echo "  test         - Run all tests"
	@echo "  test-unit    - Run unit tests"
	@echo "  test-integration - Run integration tests"
	@echo "  test-contract - Run contract tests"
	@echo "  lint         - Run static analysis"
	@echo "  format       - Format code"
	@echo "  clean        - Clean up temporary files"
	@echo "  setup-dev    - Setup development environment"
	@echo "  help         - Show this help"
