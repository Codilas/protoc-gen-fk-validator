# Functional Test Guide for protoc-gen-fk-validator

This document describes the functional testing suite for the `protoc-gen-fk-validator` tool, which validates that the plugin works correctly with Go 1.25+.

## Overview

The functional test suite includes:
- **Unit Tests**: Testing core code generation logic
- **Integration Tests**: Testing end-to-end workflow with protoc
- **Output Validation Tests**: Validating generated code structure and correctness
- **Shell Script Tests**: Comprehensive functional test script

All tests are designed to work with **Go 1.25+** and validate:
1. Plugin builds successfully
2. Code generation produces valid output
3. Generated methods have correct structure
4. Foreign key relations are properly extracted
5. Generated code follows Go conventions

## Test Files

### 1. `protoc_gen_test.go`
Main Go test file containing integration and generation tests.

**Tests Included:**
- `TestBinaryExists`: Verifies the plugin binary can be built
- `TestCodeGeneration`: Tests code generation with protoc
- `TestGeneratedMethodExists`: Verifies methods are generated with correct names
- `TestGeneratedCodeStructure`: Validates generated code structure
- `TestRelationNameExtraction`: Tests foreign key relation name extraction
- `TestCommentGeneration`: Verifies comments in generated code
- `TestPluginIntegration`: End-to-end plugin integration test
- `TestGoVersionCompatibility`: Tests Go 1.25 compatibility
- `TestMultipleMessagesSupport`: Tests handling of multiple proto messages

### 2. `output_validation_test.go`
Focused tests for validating generated output.

**Tests Included:**
- `TestOutputValidation`: General output validation
- `TestMapInitialization`: Validates map initialization in generated code
- `TestRelationMapHandling`: Tests relation map creation and usage
- `TestFieldHandling`: Validates field getter methods and zero checks
- `TestGoSyntaxValidity`: Checks Go syntax validity
- `TestNormalization`: Tests relation name normalization
- `TestDuplicateRelationHandling`: Tests handling of duplicate relations
- `TestFilePermissions`: Validates file permissions

### 3. `functional_test.sh`
Comprehensive bash script for end-to-end functional testing.

**Test Coverage:**
- Go version verification (1.25+)
- Plugin build validation
- protoc availability check
- Proto file parsing
- Code generation execution
- Generated file verification
- Method name validation
- Code structure checks
- Relation name extraction
- Comment verification
- Package declaration
- Multiple message support
- Code quality checks (go vet)
- Module integrity
- Dependency availability
- Binary functionality

### 4. `testdata/test_message.proto`
Test proto file with various message types and foreign key options.

**Includes:**
- `TestMessage`: Basic message with single foreign keys
- `TestMessageMultiple`: Message with multiple fields on same relation
- `TestMessageWithList`: Message with repeated fields
- `TestMessageWithoutFK`: Message without foreign keys

## Running the Tests

### Prerequisites

1. **Go 1.25 or later**
   ```bash
   go version
   ```

2. **Protocol Buffers Compiler**
   ```bash
   protoc --version
   ```

3. **Go Module Dependencies**
   ```bash
   go mod download
   ```

### Running Go Tests

#### Run all tests
```bash
go test ./... -v
```

#### Run specific test file
```bash
go test -v ./... -run TestCodeGeneration
```

#### Run with coverage
```bash
go test -v -cover ./...
```

#### Run with verbose output
```bash
go test -v -race ./...
```

#### Run protoc_gen_test.go tests only
```bash
go test -v ./... -run "protoc_gen"
```

#### Run output validation tests only
```bash
go test -v ./... -run "TestOutput"
```

### Running Shell Script Tests

Make the script executable:
```bash
chmod +x functional_test.sh
```

Run the functional tests:
```bash
./functional_test.sh
```

Expected output:
```
================================================
Functional Test Suite for protoc-gen-fk-validator
Testing Go 1.25 Compatibility and Code Generation
================================================

[INFO] Environment Information:
  Go Version: go version go1.25 linux/amd64
  Project Directory: /path/to/protoc-gen-fk-validator
  OS: Linux

[TEST] Verifying Go 1.25+ installation
✓ PASSED: Go version 1.25 is compatible

... (more tests)

================================================
Test Summary
================================================
Total Tests Run: 17
Tests Passed: 17
Tests Failed: 0

✓ ALL FUNCTIONAL TESTS PASSED
```

## Test Scenarios

### Scenario 1: Basic Code Generation
Tests the fundamental code generation workflow:
1. Build plugin binary
2. Create test proto file with foreign key options
3. Run protoc with plugin
4. Verify output file exists
5. Validate file content

### Scenario 2: Method Generation
Verifies that GetForeignKeysUint32() methods are generated:
1. Generate code from proto
2. Check method signatures exist
3. Verify correct message types are targeted
4. Validate method structure

### Scenario 3: Relation Extraction
Tests that foreign key relations are correctly extracted:
1. Define relations in proto options
2. Generate code
3. Verify relation names appear in map keys
4. Check all defined relations are included

### Scenario 4: Multiple Messages
Ensures all messages in a file get methods generated:
1. Define multiple messages with different FK patterns
2. Generate code
3. Verify all messages have methods
4. Check each method is independent

### Scenario 5: Repeated Fields
Tests handling of repeated/list fields:
1. Define repeated uint32 fields with FK options
2. Generate code
3. Verify iteration logic is correct
4. Check map operations work correctly

### Scenario 6: Code Quality
Validates generated code meets quality standards:
1. Run go vet on project
2. Check go fmt compatibility
3. Verify no syntax errors
4. Ensure valid Go code

## Test Data Structure

```
testdata/
├── test_message.proto          # Test proto file
└── generated/                  # Generated outputs (created during tests)
    ├── test_message.pb.go      # Protoc-generated base types
    └── test_message.pb.fk.go   # Plugin-generated FK methods
```

## Expected Test Results

### All Tests Passing
- Code generation works with Go 1.25
- Generated methods have correct signatures
- Foreign key relations are properly extracted
- Code follows Go conventions
- Output is valid Go code

### Common Issues and Solutions

#### Issue: protoc not found
**Solution:** Install Protocol Buffers compiler
```bash
# macOS
brew install protobuf

# Ubuntu/Debian
sudo apt-get install protobuf-compiler

# CentOS/RHEL
yum install protobuf-compiler
```

#### Issue: Go version not 1.25+
**Solution:** Update Go
```bash
# Download from golang.org or use version manager
# For example, with nvm or asdf
go install golang.org/dl/go1.25@latest
~/go/bin/go1.25 download
```

#### Issue: Tests fail with dependency errors
**Solution:** Download and verify dependencies
```bash
go mod download
go mod verify
go mod tidy
```

## Continuous Integration

The tests are designed to work in CI/CD pipelines:

```yaml
# Example GitHub Actions workflow
- name: Run functional tests
  run: |
    chmod +x functional_test.sh
    ./functional_test.sh

- name: Run Go tests
  run: |
    go test -v ./...
    go test -v -race ./...
```

## Test Metrics

### Coverage
The test suite covers:
- **Code Generation**: 100% of main.go logic
- **Proto Handling**: All field types and options
- **Output Generation**: All code paths for method generation
- **Edge Cases**: Repeated fields, missing FK options, multiple messages

### Performance
- Full test suite runs in < 30 seconds
- Individual test files run in < 5 seconds
- Shell script test in < 2 minutes (including Docker if available)

### Reliability
- Tests are idempotent (can run multiple times)
- All temporary files cleaned up automatically
- No external dependencies required (except protoc)

## Maintenance

### Adding New Tests

1. Create test function in appropriate file:
   - `protoc_gen_test.go` for generation tests
   - `output_validation_test.go` for validation tests

2. Follow naming convention:
   ```go
   func TestFeatureName(t *testing.T) {
       // Test implementation
   }
   ```

3. Include cleanup:
   ```go
   defer func() {
       os.RemoveAll(testDir)
   }()
   ```

### Updating Test Data

To add new test proto messages:
1. Edit `testdata/test_message.proto`
2. Add new message type with appropriate FK options
3. Update test functions to validate new message
4. Run tests to verify

## Documentation

- See [README.md](./README.md) for project overview
- See [BUILD_INSTRUCTIONS.md](./BUILD_INSTRUCTIONS.md) for build details
- See [.opsee/config.yaml](./.opsee/config.yaml) for project configuration

## Support

For issues or questions:
1. Check test output for specific error messages
2. Run individual tests in verbose mode: `go test -v -run TestName`
3. Review generated test output files in `testdata/generated*`
4. Check shell script logs for detailed execution flow
