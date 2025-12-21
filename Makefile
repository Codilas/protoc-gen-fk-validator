.PHONY: help build verify clean test vet fmt install download verify-deps docker-test docker-build-test docker-integration-test

# Variables
BINARY_NAME=protoc-gen-fk-validator
GO=go
GOBUILD=$(GO) build
GOCLEAN=$(GO) clean
GOTEST=$(GO) test
GOVET=$(GO) vet
GOFMT=gofmt
GOMOD=$(GO) mod

# Default target
help:
	@echo "$(BINARY_NAME) - Makefile targets:"
	@echo ""
	@echo "  make build              - Build the binary"
	@echo "  make verify             - Verify the build (download deps, check code, build)"
	@echo "  make verify-deps        - Verify module dependencies"
	@echo "  make download           - Download all dependencies"
	@echo "  make test               - Run tests (if available)"
	@echo "  make vet                - Run code quality checks (go vet)"
	@echo "  make fmt                - Check code formatting"
	@echo "  make fmt-fix            - Fix code formatting"
	@echo "  make clean              - Clean build artifacts"
	@echo "  make install            - Install the binary"
	@echo "  make docker-build-test  - Test Docker image build with Go 1.25 (shell)"
	@echo "  make docker-test        - Test Docker build with Go 1.25 (Go version)"
	@echo "  make docker-integration-test - Full Docker integration test pipeline"
	@echo "  make help               - Show this help message"
	@echo ""

# Build the binary
build:
	@echo "Building $(BINARY_NAME)..."
	@$(GOBUILD) -o $(BINARY_NAME)
	@echo "✓ Build complete: $(BINARY_NAME)"

# Verify the build
verify: download verify-deps vet build
	@echo ""
	@echo "✓ Build verification complete!"
	@echo "  Binary: $(BINARY_NAME)"
	@echo "  Location: $(PWD)/$(BINARY_NAME)"
	@ls -lh $(BINARY_NAME)

# Download dependencies
download:
	@echo "Downloading dependencies..."
	@$(GOMOD) download
	@echo "✓ Dependencies downloaded"

# Verify dependencies
verify-deps:
	@echo "Verifying dependencies..."
	@$(GOMOD) verify
	@echo "✓ Dependencies verified"

# Run tests
test:
	@echo "Running tests..."
	@$(GOTEST) -v ./...

# Code quality checks
vet:
	@echo "Running go vet..."
	@$(GOVET) ./...
	@echo "✓ Code quality checks passed"

# Check formatting
fmt:
	@echo "Checking code formatting..."
	@$(GOFMT) -l .
	@echo "✓ Formatting check complete"

# Fix formatting
fmt-fix:
	@echo "Fixing code formatting..."
	@$(GOFMT) -w .
	@echo "✓ Code formatted"

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@$(GOCLEAN)
	@rm -f $(BINARY_NAME)
	@echo "✓ Clean complete"

# Install the binary
install: build
	@echo "Installing $(BINARY_NAME)..."
	@$(GO) install
	@echo "✓ Installation complete"

# Development mode - verbose build
dev-build:
	@echo "Building in development mode..."
	@$(GOBUILD) -v -o $(BINARY_NAME)
	@echo "✓ Development build complete"

# List dependencies
deps:
	@echo "Project dependencies:"
	@$(GOMOD) graph

# Tidy dependencies
tidy:
	@echo "Tidying dependencies..."
	@$(GOMOD) tidy
	@echo "✓ Dependencies tidied"

# Docker build test (shell script)
docker-build-test:
	@echo "Running Docker build test..."
	@bash test_docker_build.sh

# Docker test (Go version)
docker-test:
	@echo "Running Docker build verification tests..."
	@$(GO) run docker_build_test.go test_build.go

# Docker integration test (comprehensive pipeline)
docker-integration-test:
	@echo "Running Docker integration test..."
	@bash test_docker_integration.sh
