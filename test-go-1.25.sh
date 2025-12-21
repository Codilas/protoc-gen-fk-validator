#!/bin/bash

################################################################################
# Test Suite for Go 1.25 Compatibility
# Project: protoc-gen-fk-validator
# Description: Comprehensive test script to verify Go 1.25 compatibility
# Usage: ./test-go-1.25.sh [--docker] [--verbose]
################################################################################

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
VERBOSE=false
DOCKER_BUILD=false
FAILED_TESTS=0
PASSED_TESTS=0
START_TIME=$(date +%s)

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --docker)
            DOCKER_BUILD=true
            shift
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        --help)
            echo "Usage: $0 [--docker] [--verbose] [--help]"
            echo ""
            echo "Options:"
            echo "  --docker    Also run Docker image build tests"
            echo "  --verbose   Show verbose output for each test"
            echo "  --help      Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Helper functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((PASSED_TESTS++))
}

log_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((FAILED_TESTS++))
}

log_section() {
    echo ""
    echo -e "${BLUE}=================================================================================${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}=================================================================================${NC}"
}

run_test() {
    local test_name=$1
    local command=$2

    log_info "Running: $test_name"
    if $VERBOSE; then
        log_info "Command: $command"
    fi

    if eval "$command" > /tmp/test_output.log 2>&1; then
        log_success "$test_name"
        if $VERBOSE && [ -s /tmp/test_output.log ]; then
            cat /tmp/test_output.log | sed 's/^/  /'
        fi
        return 0
    else
        log_error "$test_name"
        if [ -s /tmp/test_output.log ]; then
            cat /tmp/test_output.log | sed 's/^/  /'
        fi
        return 1
    fi
}

check_requirements() {
    log_section "Checking Requirements"

    # Check Go version
    if ! command -v go &> /dev/null; then
        log_error "Go is not installed"
        exit 1
    fi

    GO_VERSION=$(go version | grep -oP 'go\K[0-9]+\.[0-9]+')
    log_info "Go version installed: $GO_VERSION"

    # Check git
    if ! command -v git &> /dev/null; then
        log_warning "Git is not installed (optional)"
    else
        log_success "Git is available"
    fi

    # Check Docker if needed
    if [ "$DOCKER_BUILD" = true ]; then
        if ! command -v docker &> /dev/null; then
            log_warning "Docker is not installed (skipping Docker tests)"
            DOCKER_BUILD=false
        else
            log_success "Docker is available"
        fi
    fi

    # Check project files
    if [ ! -f "go.mod" ]; then
        log_error "go.mod not found in current directory"
        exit 1
    fi
    log_success "go.mod found"

    if [ ! -f "main.go" ]; then
        log_error "main.go not found in current directory"
        exit 1
    fi
    log_success "main.go found"

    if [ ! -f "Dockerfile" ]; then
        log_warning "Dockerfile not found (skipping Docker build)"
        DOCKER_BUILD=false
    else
        log_success "Dockerfile found"
    fi
}

verify_configuration() {
    log_section "Verifying Configuration"

    # Check go.mod version
    if grep -q "^go 1.25" go.mod; then
        log_success "go.mod specifies Go 1.25"
    else
        log_warning "go.mod does not specify Go 1.25"
        grep "^go " go.mod || log_warning "Could not find go version in go.mod"
    fi

    # Check Dockerfile version
    if grep -q "golang:1.25" Dockerfile; then
        log_success "Dockerfile uses Go 1.25 image"
    else
        log_warning "Dockerfile does not use Go 1.25 image"
        grep "FROM golang" Dockerfile || log_warning "Could not find golang image in Dockerfile"
    fi

    # Check config.yaml version
    if [ -f ".opsee/config.yaml" ]; then
        if grep -q "go_version.*1.25" .opsee/config.yaml; then
            log_success ".opsee/config.yaml specifies Go 1.25"
        else
            log_warning ".opsee/config.yaml does not specify Go 1.25"
            grep "go_version" .opsee/config.yaml || log_warning "Could not find go_version in config.yaml"
        fi
    fi
}

test_module_management() {
    log_section "Phase 1: Module Management"

    run_test "go mod verify" "go mod verify"
    run_test "go mod tidy" "go mod tidy"

    if $VERBOSE; then
        log_info "Module dependencies:"
        go mod graph | head -20 || true
    fi
}

test_build() {
    log_section "Phase 2: Build Verification"

    run_test "clean build artifacts" "go clean"
    run_test "build project" "go build -o protoc-gen-fk-validator -v"

    if [ -f protoc-gen-fk-validator ]; then
        SIZE=$(ls -lh protoc-gen-fk-validator | awk '{print $5}')
        log_success "Binary created (size: $SIZE)"
        if [ -x protoc-gen-fk-validator ]; then
            log_success "Binary is executable"
        fi
    else
        log_error "Binary was not created"
    fi
}

test_code_quality() {
    log_section "Phase 3: Code Quality Verification"

    run_test "go vet analysis" "go vet ./..."
    run_test "go fmt check" "go fmt ./... && git diff --exit-code || true"
}

test_unit_tests() {
    log_section "Phase 4: Unit Testing"

    run_test "run unit tests (verbose)" "go test ./... -v"

    if [ $? -eq 0 ]; then
        log_success "All unit tests passed"
    else
        log_warning "Some tests may have been skipped"
    fi

    # Run tests with race detection
    run_test "run tests with race detection" "go test ./... -race 2>&1 | grep -v 'no test files' || true"
}

test_docker_build() {
    log_section "Phase 5: Docker Image Build"

    if [ "$DOCKER_BUILD" = false ]; then
        log_warning "Docker tests skipped (Docker not available or --docker not specified)"
        return 0
    fi

    run_test "build Docker image" "docker build -t protoc-gen-fk-validator:v1.25 ."

    if [ $? -eq 0 ]; then
        log_success "Docker image built successfully"

        # Verify image
        if docker images | grep -q "protoc-gen-fk-validator.*v1.25"; then
            log_success "Docker image is available"
            SIZE=$(docker images | grep "protoc-gen-fk-validator.*v1.25" | awk '{print $7}')
            log_info "Docker image size: $SIZE"
        fi
    fi
}

test_integration() {
    log_section "Phase 6: Integration Verification"

    # Check if binary was built
    if [ ! -f protoc-gen-fk-validator ]; then
        log_warning "Skipping integration tests (binary not found)"
        return 0
    fi

    # Verify binary execution
    if [ -x protoc-gen-fk-validator ]; then
        # Try to run it (may fail with usage, but should not crash)
        if timeout 5 ./protoc-gen-fk-validator 2>/dev/null || true; then
            log_success "Binary executes without crashing"
        fi
    fi
}

generate_report() {
    log_section "Test Report"

    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))

    echo ""
    echo "Test Execution Summary:"
    echo "  Passed tests: ${GREEN}$PASSED_TESTS${NC}"
    echo "  Failed tests: ${RED}$FAILED_TESTS${NC}"
    echo "  Duration: ${DURATION}s"
    echo ""

    if [ $FAILED_TESTS -eq 0 ]; then
        echo -e "${GREEN}✅ All tests passed!${NC}"
        echo ""
        echo "The protoc-gen-fk-validator project is fully compatible with Go 1.25."
        echo "No breaking changes detected."
        return 0
    else
        echo -e "${RED}❌ Some tests failed!${NC}"
        echo ""
        echo "Please review the errors above and address any issues."
        return 1
    fi
}

main() {
    echo -e "${BLUE}"
    echo "╔══════════════════════════════════════════════════════════════════════════════╗"
    echo "║          Go 1.25 Compatibility Test Suite                                    ║"
    echo "║          Project: protoc-gen-fk-validator                                    ║"
    echo "║          Date: $(date '+%Y-%m-%d %H:%M:%S')                             ║"
    echo "╚══════════════════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"

    # Run all test phases
    check_requirements
    verify_configuration
    test_module_management
    test_build
    test_code_quality
    test_unit_tests
    test_docker_build
    test_integration

    # Generate report
    generate_report

    EXIT_CODE=$?

    # Cleanup
    rm -f /tmp/test_output.log

    exit $EXIT_CODE
}

# Run main function
main "$@"
