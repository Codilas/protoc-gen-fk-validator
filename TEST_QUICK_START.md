# Test Quick Start Guide

Quick reference for running the protoc-gen-fk-validator functional tests.

## TL;DR - Run Tests Now

```bash
# Option 1: Run all Go tests
go test -v ./...

# Option 2: Run shell script with all functional tests
chmod +x functional_test.sh
./functional_test.sh

# Option 3: Run specific test category
go test -v ./... -run "TestCode"          # Code generation tests
go test -v ./... -run "TestOutput"        # Output validation tests
go test -v ./... -run "TestGenerated"     # Generated code tests
```

## Prerequisites Check

```bash
# Check Go version (need 1.25+)
go version

# Check protoc installed
protoc --version

# Check dependencies
go mod download
```

## Test Categories

### 1. Code Generation Tests (`protoc_gen_test.go`)

```bash
# Run all code generation tests
go test -v ./... -run "protoc_gen"

# Run specific generation test
go test -v ./... -run "TestCodeGeneration"
go test -v ./... -run "TestGeneratedMethodExists"
go test -v ./... -run "TestPluginIntegration"
```

### 2. Output Validation Tests (`output_validation_test.go`)

```bash
# Run all output validation tests
go test -v ./... -run "output_validation"

# Run specific validation test
go test -v ./... -run "TestOutputValidation"
go test -v ./... -run "TestMapInitialization"
go test -v ./... -run "TestFieldHandling"
```

### 3. Shell Script Tests (`functional_test.sh`)

```bash
# Make executable
chmod +x functional_test.sh

# Run all tests
./functional_test.sh

# Run with verbose output
bash -x functional_test.sh
```

## Common Commands

### Run Everything
```bash
# All Go tests with coverage
go test -v -cover ./...

# All Go tests with race detector
go test -v -race ./...

# All Go tests + shell script
go test -v ./... && ./functional_test.sh
```

### Run Specific Tests
```bash
# Only test method generation
go test -v ./... -run "Method"

# Only test relation extraction
go test -v ./... -run "Relation"

# Only test Go version compatibility
go test -v ./... -run "Version"
```

### Debug Tests
```bash
# Run single test with max verbosity
go test -v -run "TestCodeGeneration" -v ./... -count=1

# Keep generated files for inspection
# (Comment out defer cleanup in test files)

# View test execution details
go test -v ./... -timeout=5m
```

## Test Structure

```
Tests validate:
✓ Plugin builds successfully
✓ Code generation produces output
✓ Generated methods exist and have correct names
✓ Foreign key relations are extracted
✓ Code structure is valid
✓ All proto messages are handled
✓ Repeated/list fields work correctly
✓ Generated code follows Go conventions
```

## Expected Results

### Passing Tests
```
ok      github.com/codilas/protoc-gen-fk-validator  1.234s
PASS
```

### Test Count
- **Code Generation Tests**: 9 tests
- **Output Validation Tests**: 8 tests
- **Total Go Tests**: 17 tests
- **Shell Script Tests**: 17 checks

## Troubleshooting

### Test fails: "protoc not found"
```bash
# Install protoc
brew install protobuf        # macOS
apt-get install protobuf-compiler  # Ubuntu
yum install protobuf-compiler      # CentOS
```

### Test fails: "Go version 1.24"
```bash
# Update Go to 1.25+
go install golang.org/dl/go1.25@latest
~/go/bin/go1.25 download
```

### Test fails: "Failed to run protoc"
```bash
# Ensure protoc can find imports
export PROTOBUF_PATH=$(go list -m -json google.golang.org/protobuf | jq -r '.Dir')
```

### Test files not cleaning up
```bash
# Manual cleanup
rm -rf testdata/generated*
```

## Test Files Location

```
protoc-gen-fk-validator/
├── protoc_gen_test.go            # Code generation tests
├── output_validation_test.go     # Output validation tests
├── functional_test.sh            # Shell script tests
├── testdata/
│   ├── test_message.proto        # Test proto file
│   └── generated*/               # Generated test outputs
├── FUNCTIONAL_TEST_GUIDE.md      # Detailed guide
└── TEST_QUICK_START.md           # This file
```

## CI/CD Integration

### GitHub Actions Example
```yaml
name: Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        go-version: ['1.25']
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-go@v4
        with:
          go-version: ${{ matrix.go-version }}
      - run: sudo apt-get install -y protobuf-compiler
      - run: go test -v ./...
```

### Local Pre-commit
```bash
#!/bin/bash
go test -v ./... && go vet ./... && go fmt ./...
```

## Performance Notes

- **Full test suite**: ~20-30 seconds
- **Individual tests**: <5 seconds
- **Shell script**: ~2 minutes (if Docker available)
- **Parallel execution**: Supported with `go test -parallel`

## Next Steps

1. **For detailed documentation**: See [FUNCTIONAL_TEST_GUIDE.md](./FUNCTIONAL_TEST_GUIDE.md)
2. **For project info**: See [README.md](./README.md)
3. **For build instructions**: See [BUILD_INSTRUCTIONS.md](./BUILD_INSTRUCTIONS.md)
4. **For configuration**: See [.opsee/config.yaml](./.opsee/config.yaml)

## Key Test Files Reference

| File | Purpose | Run With |
|------|---------|----------|
| protoc_gen_test.go | Code generation | `go test -run protoc_gen` |
| output_validation_test.go | Output validation | `go test -run output_validation` |
| functional_test.sh | End-to-end tests | `./functional_test.sh` |
| testdata/test_message.proto | Test data | Generated by tests |

## Test Validation Checklist

Before considering tests complete:

- [ ] `go test -v ./...` passes
- [ ] `go test -v -race ./...` passes (no race conditions)
- [ ] `go test -v -cover ./...` shows reasonable coverage
- [ ] `./functional_test.sh` completes successfully
- [ ] Generated files are valid Go code
- [ ] All temporary files are cleaned up
- [ ] No warnings in test output

---

**Happy testing!** 🚀

For issues or questions, refer to [FUNCTIONAL_TEST_GUIDE.md](./FUNCTIONAL_TEST_GUIDE.md) or check test output details.
