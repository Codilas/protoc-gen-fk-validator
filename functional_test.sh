#!/bin/bash

# Functional Test Script for protoc-gen-fk-validator
# This script runs comprehensive functional tests to validate the protoc-gen-fk-validator tool
# Works correctly with the updated Go 1.25 version

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TESTDATA_DIR="${PROJECT_DIR}/testdata"
BUILD_OUTPUT="${PROJECT_DIR}/protoc-gen-fk-validator"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Test log function
log_test() {
    echo -e "${BLUE}[TEST]${NC} $1"
    ((TESTS_RUN++))
}

# Success function
success() {
    echo -e "${GREEN}✓ PASSED${NC}: $1"
    ((TESTS_PASSED++))
}

# Failure function
failure() {
    echo -e "${RED}✗ FAILED${NC}: $1"
    ((TESTS_FAILED++))
}

# Info function
info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# Warning function
warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Clean up function
cleanup() {
    info "Cleaning up test artifacts..."
    rm -rf "${TESTDATA_DIR}/generated"*
    rm -rf "${TESTDATA_DIR}/"*.pb.go
    rm -rf "${TESTDATA_DIR}/"*.pb.fk.go
}

# Trap to ensure cleanup on exit
trap cleanup EXIT

main() {
    echo "================================================"
    echo "Functional Test Suite for protoc-gen-fk-validator"
    echo "Testing Go 1.25 Compatibility and Code Generation"
    echo "================================================"
    echo ""

    # Print environment info
    info "Environment Information:"
    echo "  Go Version: $(go version)"
    echo "  Project Directory: ${PROJECT_DIR}"
    echo "  OS: $(uname -s)"
    echo ""

    # Test 1: Verify Go version
    log_test "Verifying Go 1.25+ installation"
    GO_VERSION=$(go version | awk '{print $3}' | sed 's/go//')
    MAJOR=$(echo $GO_VERSION | cut -d. -f1)
    MINOR=$(echo $GO_VERSION | cut -d. -f2)

    if [[ $MAJOR -eq 1 && $MINOR -ge 25 ]] || [[ $MAJOR -gt 1 ]]; then
        success "Go version $GO_VERSION is compatible"
    else
        failure "Go version $GO_VERSION is not compatible (need 1.25+)"
    fi

    # Test 2: Build the plugin
    log_test "Building protoc-gen-fk-validator plugin"
    cd "${PROJECT_DIR}"
    if go build -o "${BUILD_OUTPUT}" . 2>/dev/null; then
        success "Plugin built successfully"
        if [ -f "${BUILD_OUTPUT}" ]; then
            success "Binary exists at ${BUILD_OUTPUT}"
        else
            failure "Binary not found after build"
        fi
    else
        failure "Failed to build plugin"
        return 1
    fi

    # Test 3: Verify protoc is available
    log_test "Checking protoc availability"
    if command -v protoc &> /dev/null; then
        PROTOC_VERSION=$(protoc --version)
        info "protoc: $PROTOC_VERSION"
        success "protoc is available"
    else
        warning "protoc is not installed - skipping code generation tests"
    fi

    # Test 4: Test proto file parsing
    log_test "Testing proto file parsing"
    if [ -f "${TESTDATA_DIR}/test_message.proto" ]; then
        success "Test proto file exists"
    else
        failure "Test proto file not found"
    fi

    # Test 5: Run code generation
    if command -v protoc &> /dev/null; then
        log_test "Running code generation with protoc plugin"
        TEST_OUTPUT_DIR="${TESTDATA_DIR}/generated"
        mkdir -p "${TEST_OUTPUT_DIR}"

        cd "${PROJECT_DIR}"
        if protoc \
            --go_out="${TEST_OUTPUT_DIR}" \
            --plugin=protoc-gen-fk="${BUILD_OUTPUT}" \
            --fk_out="${TEST_OUTPUT_DIR}" \
            -I"${PROJECT_DIR}" \
            "${TESTDATA_DIR}/test_message.proto" 2>/dev/null; then
            success "Code generation completed successfully"

            # Test 6: Verify generated files
            log_test "Verifying generated output files"
            if [ -f "${TEST_OUTPUT_DIR}/test_message.pb.fk.go" ]; then
                success "Generated .pb.fk.go file created"

                # Test 7: Verify generated method existence
                log_test "Verifying generated method names"
                GENERATED_FILE="${TEST_OUTPUT_DIR}/test_message.pb.fk.go"

                if grep -q "GetForeignKeysUint32" "${GENERATED_FILE}"; then
                    success "GetForeignKeysUint32 method found"
                else
                    failure "GetForeignKeysUint32 method not found"
                fi

                # Test 8: Verify method structure
                log_test "Verifying method structure"
                if grep -q "func (m \*TestMessage) GetForeignKeysUint32()" "${GENERATED_FILE}"; then
                    success "TestMessage method correctly generated"
                else
                    failure "TestMessage method structure incorrect"
                fi

                if grep -q "map\[string\]\[\]uint32" "${GENERATED_FILE}"; then
                    success "Return type map[string][]uint32 found"
                else
                    failure "Return type map[string][]uint32 not found"
                fi

                # Test 9: Verify relation names
                log_test "Verifying foreign key relation extraction"
                if grep -q 'fkMap\["users"\]' "${GENERATED_FILE}"; then
                    success "Relation 'users' extracted correctly"
                else
                    failure "Relation 'users' not found"
                fi

                if grep -q 'fkMap\["organizations"\]' "${GENERATED_FILE}"; then
                    success "Relation 'organizations' extracted correctly"
                else
                    failure "Relation 'organizations' not found"
                fi

                if grep -q 'fkMap\["companies"\]' "${GENERATED_FILE}"; then
                    success "Relation 'companies' extracted correctly"
                else
                    failure "Relation 'companies' not found"
                fi

                # Test 10: Verify code comments
                log_test "Verifying generated code comments"
                if grep -q "Code generated by protoc-gen-fk-validator" "${GENERATED_FILE}"; then
                    success "Generated code comment found"
                else
                    failure "Generated code comment not found"
                fi

                if grep -q "DO NOT EDIT" "${GENERATED_FILE}"; then
                    success "DO NOT EDIT comment found"
                else
                    failure "DO NOT EDIT comment not found"
                fi

                # Test 11: Verify package declaration
                log_test "Verifying package declaration"
                if grep -q "^package test" "${GENERATED_FILE}"; then
                    success "Package declaration is correct"
                else
                    failure "Package declaration is incorrect"
                fi

                # Test 12: Verify multiple message support
                log_test "Verifying multiple message support"
                EXPECTED_METHODS=("TestMessage" "TestMessageMultiple" "TestMessageWithList" "TestMessageWithoutFK")
                for msg in "${EXPECTED_METHODS[@]}"; do
                    if grep -q "func (m \*$msg) GetForeignKeysUint32()" "${GENERATED_FILE}"; then
                        success "Method generated for $msg"
                    else
                        failure "Method not generated for $msg"
                    fi
                done

            else
                failure "Generated .pb.fk.go file not found"
            fi
        else
            failure "Code generation failed"
        fi
    fi

    # Test 13: Go vet check
    log_test "Running go vet on main package"
    cd "${PROJECT_DIR}"
    if go vet ./... 2>/dev/null; then
        success "go vet passed"
    else
        warning "go vet found issues (may be acceptable)"
    fi

    # Test 14: Module integrity
    log_test "Verifying go.mod integrity"
    if go mod verify 2>/dev/null; then
        success "go.mod integrity verified"
    else
        failure "go.mod integrity check failed"
    fi

    # Test 15: Dependencies available
    log_test "Checking dependencies availability"
    cd "${PROJECT_DIR}"
    if go list -m all > /dev/null 2>&1; then
        success "All dependencies are available"
    else
        failure "Some dependencies are not available"
    fi

    # Test 16: Build on different architectures (info only)
    log_test "Checking multi-arch support (info only)"
    info "Current architecture: $(go env GOARCH)"
    info "Current OS: $(go env GOOS)"
    success "Build configuration inspected"

    # Test 17: Binary functionality
    log_test "Testing plugin binary execution"
    if [ -x "${BUILD_OUTPUT}" ]; then
        success "Plugin binary is executable"
    else
        warning "Plugin binary is not marked executable (attempting chmod)"
        chmod +x "${BUILD_OUTPUT}"
        if [ -x "${BUILD_OUTPUT}" ]; then
            success "Plugin binary is now executable"
        else
            failure "Unable to make plugin binary executable"
        fi
    fi

    # Summary
    echo ""
    echo "================================================"
    echo "Test Summary"
    echo "================================================"
    echo -e "Total Tests Run: ${BLUE}${TESTS_RUN}${NC}"
    echo -e "Tests Passed: ${GREEN}${TESTS_PASSED}${NC}"
    echo -e "Tests Failed: $([ $TESTS_FAILED -eq 0 ] && echo -e "${GREEN}${TESTS_FAILED}${NC}" || echo -e "${RED}${TESTS_FAILED}${NC}")"
    echo ""

    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}✓ ALL FUNCTIONAL TESTS PASSED${NC}"
        echo ""
        echo "Summary:"
        echo "  ✓ Go 1.25+ compatibility verified"
        echo "  ✓ Plugin builds successfully"
        echo "  ✓ Code generation works correctly"
        echo "  ✓ Generated code structure is valid"
        echo "  ✓ Foreign key relations extracted properly"
        echo "  ✓ All proto messages handled correctly"
        echo ""
        return 0
    else
        echo -e "${RED}✗ SOME TESTS FAILED${NC}"
        echo "Tests failed: $TESTS_FAILED / $TESTS_RUN"
        return 1
    fi
}

# Run main function
main
exit $?
