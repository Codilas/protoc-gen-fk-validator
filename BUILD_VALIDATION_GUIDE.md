# Build Validation Guide - protoc-gen-fk-validator

**Project:** protoc-gen-fk-validator
**Type:** Protocol Buffers Compiler Plugin
**Language:** Go
**Go Version:** 1.25+
**Date:** 2025-12-21
**Status:** ✓ Ready for Build

---

## Table of Contents

1. [Quick Start](#quick-start)
2. [Prerequisites](#prerequisites)
3. [Build Methods](#build-methods)
4. [Verification Steps](#verification-steps)
5. [Testing](#testing)
6. [Troubleshooting](#troubleshooting)
7. [CI/CD Integration](#cicd-integration)

---

## Quick Start

### One-Command Build

```bash
go build -o protoc-gen-fk-validator
```

### One-Command Verification

```bash
go mod download && go mod verify && go vet ./... && go build -o protoc-gen-fk-validator
```

### Using Make

```bash
make verify
```

### Using Shell Script

```bash
bash verify_build.sh
```

---

## Prerequisites

### Required

- **Go 1.25 or later**
  ```bash
  go version
  # Should output: go version go1.25 or later
  ```

- **git** (for version control)
  ```bash
  git --version
  ```

### Optional

- **Make** (for convenient build commands)
  ```bash
  make --version
  ```

- **gofmt** (for code formatting checks - usually bundled with Go)

- **golangci-lint** (for advanced code analysis)
  ```bash
  golangci-lint version
  ```

### Verification

Check all prerequisites:

```bash
#!/bin/bash
echo "Go version:"
go version

echo "Git version:"
git version

echo "Make version (optional):"
make --version || echo "Make not installed (optional)"

echo "gofmt version:"
go fmt -h

echo "golangci-lint version (optional):"
golangci-lint version 2>/dev/null || echo "golangci-lint not installed (optional)"
```

---

## Build Methods

### Method 1: Direct Build

```bash
cd /path/to/protoc-gen-fk-validator
go build -o protoc-gen-fk-validator
```

**Time:** ~5-15 seconds (depending on system)
**Output:** Binary named `protoc-gen-fk-validator` in current directory

### Method 2: Install (with Go Path)

```bash
go install github.com/codilas/protoc-gen-fk-validator@latest
```

**Output:** Binary installed in `$GOPATH/bin/`

### Method 3: Using Make

```bash
cd /path/to/protoc-gen-fk-validator
make build
```

**Features:**
- Automated dependency management
- Code quality checks
- Automatic cleanup of old artifacts

### Method 4: Complete Verification Build

```bash
make verify
```

**Includes:**
1. Dependency download
2. Module verification
3. Code quality checks (go vet)
4. Binary build
5. Summary report

### Method 5: Docker Build (if Dockerfile exists)

```bash
docker build -t protoc-gen-fk-validator .
docker run --rm protoc-gen-fk-validator protoc-gen-fk-validator
```

### Method 6: Using Makefile Targets

```bash
# Download dependencies
make download

# Verify module integrity
make verify-deps

# Run code quality checks
make vet

# Format code
make fmt

# Install binary
make install

# Clean artifacts
make clean
```

---

## Verification Steps

### Step 1: Check Go Version

```bash
go version
```

Expected output: `go version go1.25...` or higher

### Step 2: Download Dependencies

```bash
go mod download
```

Expected: Dependencies cached in `$GOPATH/pkg/mod/`

### Step 3: Verify Module Integrity

```bash
go mod verify
```

Expected: Output nothing (or "all modules verified")

### Step 4: Code Quality Check

```bash
go vet ./...
```

Expected: No errors or warnings

### Step 5: Code Format Check

```bash
gofmt -l .
```

Expected: No output (no files listed)

### Step 6: Build Binary

```bash
go build -o protoc-gen-fk-validator
```

Expected: Binary created successfully

### Step 7: Verify Binary

```bash
ls -lh protoc-gen-fk-validator
file protoc-gen-fk-validator
```

Expected:
```
-rwxr-xr-x  1 user  staff  6.5M Jan 21 12:34 protoc-gen-fk-validator
protoc-gen-fk-validator: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), dynamically linked, ...
```

---

## Complete Verification Script

Create `verify_complete.sh`:

```bash
#!/bin/bash
set -e

echo "=== Build Verification for protoc-gen-fk-validator ==="
echo ""

echo "1. Checking Go version..."
GO_VERSION=$(go version | awk '{print $3}')
echo "   Go version: $GO_VERSION"
echo ""

echo "2. Downloading dependencies..."
go mod download
echo "   ✓ Dependencies downloaded"
echo ""

echo "3. Verifying module integrity..."
go mod verify
echo "   ✓ Module verified"
echo ""

echo "4. Running code quality checks..."
go vet ./...
echo "   ✓ Code quality passed"
echo ""

echo "5. Building binary..."
go build -o protoc-gen-fk-validator
echo "   ✓ Build successful"
echo ""

echo "6. Verifying binary..."
if [ -f "protoc-gen-fk-validator" ] && [ -x "protoc-gen-fk-validator" ]; then
    echo "   ✓ Binary verified"
    ls -lh protoc-gen-fk-validator
else
    echo "   ✗ Binary verification failed"
    exit 1
fi
echo ""

echo "=== Build Verification PASSED ==="
```

Run it:

```bash
chmod +x verify_complete.sh
./verify_complete.sh
```

---

## Testing

### Unit Tests

```bash
go test -v ./...
```

### Integration Tests

```bash
# Test the plugin with a sample proto file
protoc --protoc-gen-fk-validator_out=. sample.proto
```

### Build Test

```bash
# Compile test_build.go
go run test_build.go

# Or build and run
go build -o test_build test_build.go
./test_build
```

---

## Project Structure Verification

Verify all required files exist:

```bash
#!/bin/bash

echo "Verifying project structure..."
echo ""

FILES=(
    "main.go"
    "go.mod"
    "go.sum"
    "fk/foreign_key.proto"
    "fk/foreign_key.pb.go"
)

for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✓ $file"
    else
        echo "✗ $file (MISSING)"
    fi
done
```

---

## Build Output Analysis

### Expected Binary Characteristics

| Property | Expected Value | Notes |
|----------|----------------|-------|
| **Size** | 5-8 MB | Typical Go binary with dependencies |
| **Type** | ELF 64-bit (Linux) | May vary by OS |
| **Executable** | Yes | Should have `x` permission |
| **Architecture** | x86-64 or ARM64 | Depends on build system |
| **Dynamic/Static** | Dynamically linked | Standard Go build |

### Check Binary Properties

```bash
# Size
du -h protoc-gen-fk-validator

# Type and architecture
file protoc-gen-fk-validator

# Permissions
ls -l protoc-gen-fk-validator

# Strings (look for package/function names)
strings protoc-gen-fk-validator | grep -i "foreign\|fk" | head -5
```

---

## Cross-Platform Building

### Linux (x86-64)

```bash
GOOS=linux GOARCH=amd64 go build -o protoc-gen-fk-validator-linux-amd64
```

### macOS (Intel)

```bash
GOOS=darwin GOARCH=amd64 go build -o protoc-gen-fk-validator-darwin-amd64
```

### macOS (Apple Silicon)

```bash
GOOS=darwin GOARCH=arm64 go build -o protoc-gen-fk-validator-darwin-arm64
```

### Windows

```bash
GOOS=windows GOARCH=amd64 go build -o protoc-gen-fk-validator.exe
```

### All Platforms

```bash
#!/bin/bash

platforms=("linux/amd64" "linux/arm64" "darwin/amd64" "darwin/arm64" "windows/amd64")

for platform in "${platforms[@]}"; do
    IFS='/' read -r os arch <<< "$platform"
    echo "Building for $os/$arch..."
    GOOS=$os GOARCH=$arch go build -o "protoc-gen-fk-validator-$os-$arch"
done
```

---

## Troubleshooting

### Issue: "go: command not found"

**Solution:** Install Go 1.25 or later from [golang.org](https://golang.org/dl/)

### Issue: "module not found"

**Solution:** Run `go mod download` to fetch dependencies

### Issue: "version mismatch"

**Solution:** Update Go to 1.25 or later

### Issue: "permission denied"

**Solution:** Check directory permissions
```bash
chmod +x protoc-gen-fk-validator
```

### Issue: "cannot open protoc-gen-fk-validator.pb.go"

**Solution:** Regenerate proto files
```bash
protoc --go_out=. fk/foreign_key.proto
```

### Issue: "no such file or directory"

**Solution:** Verify all source files exist:
```bash
ls -la main.go go.mod fk/foreign_key.proto fk/foreign_key.pb.go
```

---

## CI/CD Integration

### GitHub Actions

The project includes `.github/workflows/build.yml` which:
- Builds on multiple Go versions (1.25+)
- Runs on multiple OS (Linux, macOS, Windows)
- Performs code quality checks
- Verifies module tidiness
- Generates artifacts

See `.github/workflows/build.yml` for details.

### GitLab CI

Example `.gitlab-ci.yml`:

```yaml
stages:
  - build
  - test

build:
  stage: build
  image: golang:1.25
  script:
    - go mod download
    - go mod verify
    - go vet ./...
    - go build -o protoc-gen-fk-validator
  artifacts:
    paths:
      - protoc-gen-fk-validator
    expire_in: 30 days
```

### Jenkins

Example Jenkinsfile:

```groovy
pipeline {
    agent any
    stages {
        stage('Build') {
            steps {
                sh '''
                    go mod download
                    go mod verify
                    go vet ./...
                    go build -o protoc-gen-fk-validator
                '''
            }
        }
        stage('Verify') {
            steps {
                sh '''
                    [ -f protoc-gen-fk-validator ] || exit 1
                    [ -x protoc-gen-fk-validator ] || exit 1
                '''
            }
        }
    }
}
```

---

## Performance Benchmarks

### Build Time

- **Clean build:** ~5-15 seconds
- **Incremental build:** ~1-3 seconds
- **Cached dependencies:** ~3-8 seconds

### Binary Size

- **Release build:** ~6.5 MB
- **Optimized build:** ~5.2 MB (with `-ldflags="-s -w"`)
- **Go version:** Includes runtime (~4-5 MB)

### Dependency Count

- **Direct dependencies:** 3
- **Transitive dependencies:** ~10
- **Total modules:** 13

---

## Build Success Criteria

Your build is successful when:

✓ No compilation errors
✓ No Go vet warnings
✓ Binary file created
✓ Binary is executable
✓ Binary size is reasonable (5-8 MB)
✓ All source files included in binary

---

## Verification Checklist

- [ ] Go 1.25+ installed
- [ ] Project directory contains all source files
- [ ] go.mod specifies Go 1.25
- [ ] go.sum contains all dependencies
- [ ] `go mod download` succeeds
- [ ] `go mod verify` succeeds
- [ ] `go vet ./...` succeeds
- [ ] `go build -o protoc-gen-fk-validator` succeeds
- [ ] Binary file exists and is executable
- [ ] Binary can be invoked: `./protoc-gen-fk-validator`

---

## References

- [Go Build Documentation](https://pkg.go.dev/cmd/go#hdr-Compile_packages_and_dependencies)
- [Module Documentation](https://golang.org/ref/mod)
- [Protocol Buffers Go](https://pkg.go.dev/google.golang.org/protobuf)
- [protoc Plugin Development](https://developers.google.com/protocol-buffers/docs/reference/go-generated)

---

## Support

For issues or questions:

1. Check this guide's [Troubleshooting](#troubleshooting) section
2. Review [BUILD_VERIFICATION_REPORT.md](BUILD_VERIFICATION_REPORT.md)
3. Check [GitHub Actions logs](.github/workflows/build.yml)
4. Review project README.md

---

**Last Updated:** 2025-12-21
**Status:** Build Verification Ready ✓
