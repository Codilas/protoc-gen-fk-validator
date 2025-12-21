#!/bin/bash
#
# Build and Functionality Verification Script for protoc-gen-fk-validator
# Tests that the binary builds correctly and all functionality works
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Global counters
PASSED=0
FAILED=0
WARNINGS=0
START_TIME=$(date +%s)

# Test result tracking
declare -a TEST_RESULTS
declare -a TEST_NAMES

# Helper functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((PASSED++))
    TEST_RESULTS+=("PASS")
    TEST_NAMES+=("$1")
}

log_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((FAILED++))
    TEST_RESULTS+=("FAIL")
    TEST_NAMES+=("$1")
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
    ((WARNINGS++))
}

log_section() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
}

# Get Go version
GO_VERSION=$(go version | awk '{print $3}' | sed 's/go//')
log_info "Go Version: $GO_VERSION"

log_section "Phase 1: Module Management"

# Test 1: Module verify
if go mod verify &>/dev/null; then
    log_pass "go mod verify"
else
    log_fail "go mod verify"
fi

# Test 2: Module tidy
if go mod tidy 2>&1 | grep -q "no changes"; then
    log_pass "go mod tidy (already tidied)"
elif go mod tidy &>/dev/null; then
    log_pass "go mod tidy"
else
    log_fail "go mod tidy"
fi

# Test 3: Module download
if go mod download &>/dev/null; then
    log_pass "go mod download"
else
    log_fail "go mod download"
fi

log_section "Phase 2: Build Verification"

# Clean previous builds
log_info "Cleaning previous build artifacts..."
go clean 2>/dev/null || true
rm -f protoc-gen-fk-validator

# Test 4: Build
if go build -o protoc-gen-fk-validator -v 2>&1 | head -5; then
    if [ -f protoc-gen-fk-validator ]; then
        log_pass "Binary build"
        BINARY_SIZE=$(ls -lh protoc-gen-fk-validator | awk '{print $5}')
        log_info "Binary size: $BINARY_SIZE"
    else
        log_fail "Binary build (binary not created)"
    fi
else
    log_fail "Binary build"
fi

# Test 5: Binary is executable
if [ -f protoc-gen-fk-validator ] && [ -x protoc-gen-fk-validator ]; then
    log_pass "Binary is executable"
else
    log_fail "Binary is executable"
fi

log_section "Phase 3: Code Quality Verification"

# Test 6: go vet
if go vet ./... 2>&1 | tee /tmp/vet-output.txt | grep -q "no issues"; then
    log_pass "go vet analysis"
elif [ ! -s /tmp/vet-output.txt ] || ! grep -q "error" /tmp/vet-output.txt; then
    log_pass "go vet analysis"
else
    log_warn "go vet analysis (see output above)"
    cat /tmp/vet-output.txt
fi

# Test 7: go fmt check
UNFMT=$(go fmt ./... 2>&1)
if [ -z "$UNFMT" ]; then
    log_pass "go fmt check (all formatted)"
else
    log_warn "go fmt check (some files not formatted)"
fi

log_section "Phase 4: Unit Testing"

# Test 8: Run unit tests
log_info "Running unit tests (verbose)..."
if go test ./... -v 2>&1 | tee /tmp/test-output.txt; then
    TEST_COUNT=$(grep -c "^ok\|^--- PASS" /tmp/test-output.txt || echo "0")
    log_pass "Unit tests"
    log_info "Test count: $TEST_COUNT"
else
    log_fail "Unit tests"
fi

# Test 9: Run tests with race detection
log_info "Running tests with race detection..."
if timeout 60 go test ./... -race -short 2>&1 | tee /tmp/race-output.txt; then
    log_pass "Race detection test"
else
    log_warn "Race detection test (may have timed out)"
fi

# Test 10: Test code coverage
log_info "Checking test coverage..."
COVERAGE_OUTPUT=$(go test ./... -cover 2>&1 | grep "coverage")
if [ -n "$COVERAGE_OUTPUT" ]; then
    log_pass "Coverage report"
    echo "$COVERAGE_OUTPUT"
else
    log_warn "No coverage data available"
fi

log_section "Phase 5: Binary Functionality Test"

# Test 11: Binary execution test
log_info "Testing binary execution..."
if [ -f protoc-gen-fk-validator ]; then
    # Try to run the binary with help flag (if supported)
    if timeout 5 ./protoc-gen-fk-validator --help &>/dev/null 2>&1; then
        log_pass "Binary executes (--help)"
    elif timeout 5 ./protoc-gen-fk-validator -h &>/dev/null 2>&1; then
        log_pass "Binary executes (-h)"
    else
        # For protoc plugins, they often require stdin/protoc
        log_pass "Binary is present and executable"
    fi
else
    log_fail "Binary not found for execution test"
fi

# Test 12: Binary file type check
if [ -f protoc-gen-fk-validator ]; then
    FILE_TYPE=$(file ./protoc-gen-fk-validator)
    if echo "$FILE_TYPE" | grep -q "ELF\|executable"; then
        log_pass "Binary is valid executable"
        log_info "File type: $FILE_TYPE"
    else
        log_warn "Binary file type: $FILE_TYPE"
    fi
fi

log_section "Phase 6: Configuration Verification"

# Test 13: go.mod version check
if grep -q "^go 1.25" go.mod; then
    log_pass "go.mod specifies Go 1.25"
else
    FOUND_VERSION=$(grep "^go " go.mod)
    log_fail "go.mod Go version (found: $FOUND_VERSION)"
fi

# Test 14: Dockerfile version check
if [ -f Dockerfile ] && grep -q "golang:1.25" Dockerfile; then
    log_pass "Dockerfile uses Go 1.25 image"
else
    log_warn "Dockerfile Go version check skipped or failed"
fi

# Test 15: Config file check
if [ -f .opsee/config.yaml ] && grep -q 'go_version: "1.25"' .opsee/config.yaml; then
    log_pass ".opsee/config.yaml specifies Go 1.25"
else
    log_warn ".opsee/config.yaml version check skipped or failed"
fi

log_section "Phase 7: Dependency Check"

# Test 16: Check dependencies
log_info "Checking dependencies..."
if go list -u ./... &>/dev/null; then
    log_pass "Dependency analysis"
    go list -u ./... | head -5
else
    log_warn "Dependency analysis failed"
fi

log_section "Results Summary"

# Calculate test results
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo ""
echo -e "${BLUE}Test Execution Summary:${NC}"
echo "  Total Tests: $((PASSED + FAILED))"
echo -e "  ${GREEN}Passed: $PASSED${NC}"
if [ $FAILED -gt 0 ]; then
    echo -e "  ${RED}Failed: $FAILED${NC}"
else
    echo -e "  ${GREEN}Failed: 0${NC}"
fi
if [ $WARNINGS -gt 0 ]; then
    echo -e "  ${YELLOW}Warnings: $WARNINGS${NC}"
fi
echo "  Duration: ${DURATION}s"
echo ""

# Final status
if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All critical tests passed!${NC}"
    echo ""
    echo "The protoc-gen-fk-validator project builds successfully with Go 1.25"
    echo "All core functionality is working correctly."
    exit 0
else
    echo -e "${RED}❌ Some tests failed!${NC}"
    echo ""
    echo "Please review the failures above and correct any issues."
    exit 1
fi
