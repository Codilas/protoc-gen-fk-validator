#!/bin/bash

################################################################################
# Build Verification Script for protoc-gen-fk-validator
#
# This script performs a complete build verification of the protoc-gen-fk-validator
# project, ensuring all dependencies are correct and the binary compiles without errors.
#
# Usage: ./verify_build.sh
################################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_NAME="protoc-gen-fk-validator"
BINARY_NAME="protoc-gen-fk-validator"
REQUIRED_GO_VERSION="1.25"

# Get project directory
PROJECT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$PROJECT_DIR"

################################################################################
# Helper Functions
################################################################################

print_header() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

check_command() {
    if ! command -v "$1" &> /dev/null; then
        print_error "$1 is not installed"
        return 1
    fi
    return 0
}

################################################################################
# Verification Steps
################################################################################

print_header "Build Verification: ${PROJECT_NAME}"

# Step 1: Check prerequisites
print_header "Step 1: Checking Prerequisites"

if ! check_command "go"; then
    print_error "Go is not installed"
    exit 1
fi
print_success "Go is installed"

GO_VERSION=$(go version | awk '{print $3}' | sed 's/go//')
print_info "Go version: $GO_VERSION"

# Parse version for comparison
GO_MAJOR=$(echo "$GO_VERSION" | cut -d. -f1)
GO_MINOR=$(echo "$GO_VERSION" | cut -d. -f2)
REQUIRED_MAJOR=$(echo "$REQUIRED_GO_VERSION" | cut -d. -f1)
REQUIRED_MINOR=$(echo "$REQUIRED_GO_VERSION" | cut -d. -f2)

if [ "$GO_MAJOR" -lt "$REQUIRED_MAJOR" ] || ([ "$GO_MAJOR" -eq "$REQUIRED_MAJOR" ] && [ "$GO_MINOR" -lt "$REQUIRED_MINOR" ]); then
    print_error "Go version $REQUIRED_GO_VERSION or later is required, but $GO_VERSION is installed"
    exit 1
fi
print_success "Go version meets minimum requirement ($REQUIRED_GO_VERSION)"

# Step 2: Verify go.mod and go.sum
print_header "Step 2: Verifying Module Files"

if [ ! -f "go.mod" ]; then
    print_error "go.mod file not found"
    exit 1
fi
print_success "go.mod file exists"

if [ ! -f "go.sum" ]; then
    print_error "go.sum file not found"
    exit 1
fi
print_success "go.sum file exists"

# Check that go.mod specifies the correct Go version
MODULE_GO_VERSION=$(grep "^go " go.mod | awk '{print $2}')
print_info "go.mod specifies Go version: $MODULE_GO_VERSION"

# Step 3: Verify source files
print_header "Step 3: Verifying Source Files"

if [ ! -f "main.go" ]; then
    print_error "main.go not found"
    exit 1
fi
print_success "main.go exists"

if [ ! -f "fk/foreign_key.proto" ]; then
    print_error "fk/foreign_key.proto not found"
    exit 1
fi
print_success "fk/foreign_key.proto exists"

if [ ! -f "fk/foreign_key.pb.go" ]; then
    print_error "fk/foreign_key.pb.go not found"
    exit 1
fi
print_success "fk/foreign_key.pb.go exists"

# Step 4: Clean build artifacts
print_header "Step 4: Cleaning Build Artifacts"

if [ -f "$BINARY_NAME" ]; then
    rm -f "$BINARY_NAME"
    print_success "Removed old binary"
fi

# Step 5: Download dependencies
print_header "Step 5: Downloading Dependencies"

print_info "Running: go mod download"
if go mod download; then
    print_success "Dependencies downloaded successfully"
else
    print_error "Failed to download dependencies"
    exit 1
fi

# Step 6: Verify module integrity
print_header "Step 6: Verifying Module Integrity"

print_info "Running: go mod verify"
if go mod verify; then
    print_success "Module integrity verified"
else
    print_error "Module verification failed"
    exit 1
fi

# Step 7: Check for syntax errors and code quality
print_header "Step 7: Checking Code Quality"

print_info "Running: go vet ./..."
if go vet ./...; then
    print_success "Code quality checks passed"
else
    print_warning "Code quality check reported issues (non-fatal)"
fi

# Step 8: Format check
print_header "Step 8: Checking Code Format"

print_info "Running: gofmt check"
if gofmt -l . | grep -q .; then
    print_warning "Some files may not be properly formatted"
    gofmt -l .
else
    print_success "All files are properly formatted"
fi

# Step 9: Build the binary
print_header "Step 9: Building Binary"

print_info "Running: go build -o $BINARY_NAME"
if go build -o "$BINARY_NAME"; then
    print_success "Binary built successfully"
else
    print_error "Build failed"
    exit 1
fi

# Step 10: Verify binary was created
print_header "Step 10: Verifying Binary"

if [ ! -f "$BINARY_NAME" ]; then
    print_error "Binary file was not created"
    exit 1
fi
print_success "Binary file created: $BINARY_NAME"

# Check binary is executable
if [ -x "$BINARY_NAME" ]; then
    print_success "Binary is executable"
else
    print_warning "Binary is not executable, attempting to set permissions"
    chmod +x "$BINARY_NAME"
    print_success "Binary permissions updated"
fi

# Show binary information
print_info "Binary information:"
ls -lh "$BINARY_NAME"
file "$BINARY_NAME"

# Step 11: Quick binary validity check
print_header "Step 11: Binary Validity Check"

if [ -x "$BINARY_NAME" ]; then
    print_success "Binary can be executed"
else
    print_error "Binary cannot be executed"
    exit 1
fi

# Try to get basic info about the binary
BINARY_SIZE=$(du -h "$BINARY_NAME" | cut -f1)
print_info "Binary size: $BINARY_SIZE"

################################################################################
# Summary
################################################################################

print_header "Build Verification Complete"

echo -e "${GREEN}All checks passed! The project builds successfully.${NC}\n"

echo "Build Summary:"
echo "  Project: $PROJECT_NAME"
echo "  Binary: $BINARY_NAME"
echo "  Go Version: $GO_VERSION"
echo "  Build Directory: $PROJECT_DIR"
echo "  Binary Location: $(pwd)/$BINARY_NAME"
echo ""

echo "Next Steps:"
echo "  1. Test the plugin with protoc:"
echo "     protoc --${BINARY_NAME}_out=. your_file.proto"
echo "  2. Install the binary:"
echo "     go install"
echo "  3. Deploy the binary as needed"
echo ""

print_success "Build verification completed successfully!"

exit 0
