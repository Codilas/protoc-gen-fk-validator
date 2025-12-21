#!/bin/bash

# Build verification script for protoc-gen-fk-validator
# This script verifies that the project builds successfully with Go 1.25

set -e

PROJECT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$PROJECT_DIR"

echo "=========================================="
echo "Build Verification for protoc-gen-fk-validator"
echo "=========================================="
echo ""

# Check Go version
echo "Checking Go version..."
GO_VERSION=$(go version | awk '{print $3}')
echo "  Current Go version: $GO_VERSION"
echo ""

# Clean build artifacts
echo "Cleaning build artifacts..."
if [ -f "protoc-gen-fk-validator" ]; then
  rm -f protoc-gen-fk-validator
  echo "  Removed old binary"
fi
echo ""

# Download dependencies
echo "Downloading dependencies..."
go mod download
echo "  Dependencies downloaded"
echo ""

# Verify dependencies
echo "Verifying dependencies..."
go mod verify
echo "  Dependencies verified"
echo ""

# Run go vet for code quality
echo "Running go vet for code quality checks..."
go vet ./...
echo "  Code quality checks passed"
echo ""

# Build the binary
echo "Building protoc-gen-fk-validator binary..."
go build -o protoc-gen-fk-validator
echo "  Binary built successfully"
echo ""

# Verify binary exists and is executable
if [ -f "protoc-gen-fk-validator" ]; then
  echo "✓ Binary created successfully: protoc-gen-fk-validator"
  ls -lh protoc-gen-fk-validator
else
  echo "✗ ERROR: Binary was not created"
  exit 1
fi
echo ""

# Try to get binary info
echo "Binary information:"
file protoc-gen-fk-validator
echo ""

echo "=========================================="
echo "Build Verification PASSED"
echo "=========================================="
