# Makefile for protoc-gen-fk-validator
# A protobuf plugin for generating foreign key validation code

# Variables
BINARY_NAME := protoc-gen-fk-validator
PROTO_DIR := fk
TEST_DIRS := ./tests/unit/... ./tests/integration/...

# Go build flags
LDFLAGS := -ldflags="-s -w"
BUILD_FLAGS := -trimpath

# Colors for output
GREEN := \033[0;32m
RED := \033[0;31m
YELLOW := \033[0;33m
NC := \033[0m # No Color

# Default target
.PHONY: all
all: build

# Build the protoc plugin binary
.PHONY: build
build:
	@echo "Building $(BINARY_NAME)..."
	go build $(BUILD_FLAGS) $(LDFLAGS) -o $(BINARY_NAME) .

# Install the plugin locally
.PHONY: install
install: build
	@echo "Installing $(BINARY_NAME)..."
	@if [ -n "$(GOPATH)" ]; then \
		cp $(BINARY_NAME) $(GOPATH)/bin/ && echo "Installed to $(GOPATH)/bin/"; \
	elif [ -d "$(HOME)/go/bin" ]; then \
		cp $(BINARY_NAME) $(HOME)/go/bin/ && echo "Installed to $(HOME)/go/bin/"; \
	else \
		echo "Error: Neither GOPATH/bin nor ~/go/bin found. Please ensure one is in your PATH"; \
		exit 1; \
	fi

# Run tests
.PHONY: test
test:
	@echo "$(GREEN)Running tests...$(NC)"
	go test -v $(TEST_DIRS)

# Run tests with coverage
.PHONY: test-coverage
test-coverage:
	@echo "$(GREEN)Running tests with coverage...$(NC)"
	go test -v -coverprofile=coverage.out $(TEST_DIRS)
	go tool cover -html=coverage.out -o coverage.html
	@echo "$(GREEN)Coverage report generated: coverage.html$(NC)"

# Generate protobuf files
.PHONY: proto
proto:
	@echo "Generating protobuf files..."
	protoc --go_out=. --go_opt=paths=source_relative \
		$(PROTO_DIR)/*.proto

# Clean build artifacts
.PHONY: clean
clean:
	@echo "Cleaning build artifacts..."
	rm -f $(BINARY_NAME)
	rm -f coverage.out coverage.html
	go clean -cache -testcache

# Format code
.PHONY: fmt
fmt:
	@echo "Formatting code..."
	go fmt ./...

# Run linter
.PHONY: lint
lint:
	@echo "Running linter..."
	@if command -v golangci-lint >/dev/null 2>&1; then \
		golangci-lint run ./...; \
	else \
		echo "golangci-lint not found. Installing..." && \
		go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest && \
		golangci-lint run ./...; \
	fi

# Update dependencies
.PHONY: deps
deps:
	@echo "Updating dependencies..."
	go mod tidy
	go mod download

# Development helpers
.PHONY: dev-setup
dev-setup: deps proto fmt
	@echo "Development environment setup complete"

# Build and test in one command
.PHONY: ci
ci: deps fmt lint test build
	@echo "CI pipeline completed successfully"

# Quick development cycle
.PHONY: dev
dev: fmt lint test build
	@echo "Development cycle completed"

# Verify the plugin works
.PHONY: verify
verify: build
	@echo "Verifying plugin functionality..."
	@echo 'syntax = "proto3"; package test; message Test { uint32 id = 1; }' > /tmp/test.proto
	@protoc --plugin=protoc-gen-fk-validator=./$(BINARY_NAME) --fk-validator_out=/tmp /tmp/test.proto || echo "Plugin verification failed"
	@rm -f /tmp/test.proto /tmp/test.pb.fk.go

# Show help
.PHONY: help
help:
	@echo "Available targets:"
	@echo "  build          - Build the protoc plugin binary"
	@echo "  install        - Install the plugin locally"
	@echo "  test           - Run all tests"
	@echo "  test-coverage  - Run tests with coverage report"
	@echo "  proto          - Generate protobuf files"
	@echo "  clean          - Clean build artifacts"
	@echo "  fmt            - Format code"
	@echo "  lint           - Run linter"
	@echo "  deps           - Update dependencies"
	@echo "  dev-setup      - Setup development environment"
	@echo "  dev            - Quick development cycle (fmt, lint, test, build)"
	@echo "  verify         - Verify plugin functionality"
	@echo "  ci             - Run full CI pipeline"
	@echo "  help           - Show this help message" 