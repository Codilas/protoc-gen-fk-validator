# Docker Build Test for protoc-gen-fk-validator

## Overview

This document describes the Docker build testing framework for the `protoc-gen-fk-validator` project. The test suite verifies that the Docker image builds successfully with Go 1.25 and that the resulting binary functions correctly.

## Purpose

The Docker build test ensures that:

1. **Go Version Compatibility**: The Dockerfile correctly uses Go 1.25 base image
2. **Build Process**: The Docker build process completes without errors
3. **Binary Creation**: The binary is created correctly in the Docker image
4. **Image Configuration**: The image is properly configured with correct entrypoint and user

## Test Files

### 1. `test_docker_build.sh`

A comprehensive shell script that performs Docker build testing with detailed output and verification steps.

**Location**: `/root/protoc-gen-fk-validator/test_docker_build.sh`

**Features**:
- Colored output for easy readability
- Detailed step-by-step testing
- Docker daemon verification
- Dockerfile content validation
- Image build verification
- Binary verification in container
- Cleanup of test artifacts

**Requirements**:
- Docker must be installed and running
- Bash shell

**Usage**:
```bash
# Make script executable (if needed)
chmod +x test_docker_build.sh

# Run the test
./test_docker_build.sh
```

**Output Example**:
```
========================================
Docker Build Test: protoc-gen-fk-validator
========================================

Step 1: Checking Prerequisites
✓ Docker is installed
ℹ Docker version: Docker version 24.0.0, build abcdef1
✓ Docker daemon is running

Step 2: Verifying Dockerfile
✓ Dockerfile found
✓ Dockerfile uses Go 1.25 base image

...

Docker Build Test Complete
✓ All Docker build tests passed!
```

### 2. `docker_build_test.go`

A Go-based Docker build test that can be compiled or run with `go run`.

**Location**: `/root/protoc-gen-fk-validator/docker_build_test.go`

**Features**:
- Pure Go implementation
- Easy integration with CI/CD pipelines
- Multiple test cases for comprehensive coverage
- Detailed error reporting
- Automatic test image cleanup

**Tests Performed**:
1. Docker installation check
2. Docker daemon status verification
3. Dockerfile existence check
4. Go 1.25 version verification in Dockerfile
5. go.mod existence and version verification
6. main.go existence check
7. Docker image build test
8. Binary verification in image
9. Image configuration validation (entrypoint)
10. Test image cleanup

**Usage**:
```bash
# Run directly with go
go run docker_build_test.go test_build.go

# Or compile and run
go build -o docker_build_test docker_build_test.go test_build.go
./docker_build_test
```

**Output Example**:
```
================================================
Docker Build Test for protoc-gen-fk-validator
Testing Go 1.25 Docker image build
================================================

Docker Environment Information:
  Docker: Docker version 24.0.0, build abcdef1
  Daemon: Running
  Platform: linux/amd64

Running: docker-installed... ✓ PASSED
  Docker version: Docker version 24.0.0, build abcdef1
Running: docker-daemon... ✓ PASSED
...
================================================
Docker Build Test Results: 11 passed, 0 failed
================================================

✓ All Docker build tests passed!
```

## Using Makefile Targets

The Makefile includes convenient targets for running Docker build tests:

### `make docker-build-test`

Runs the shell-based Docker build test.

```bash
make docker-build-test
```

**Advantages**:
- Excellent for manual testing
- Colored output for easy reading
- Detailed step-by-step execution
- Good for debugging Docker issues

### `make docker-test`

Runs the Go-based Docker build test.

```bash
make docker-test
```

**Advantages**:
- Easy to integrate into CI/CD pipelines
- No external dependencies beyond Docker
- Can be compiled into a single binary
- Structured test results

## Test Verification Checklist

When running the Docker build tests, the following items should be verified:

- [ ] Docker is installed and running
- [ ] Dockerfile exists in the project root
- [ ] Dockerfile specifies `golang:1.25-bullseye` as base image
- [ ] go.mod file exists and specifies Go 1.25
- [ ] go.sum file exists
- [ ] main.go exists
- [ ] Docker image builds without errors
- [ ] Binary exists in the container at `/protoc-gen-fk-validator`
- [ ] Binary is executable
- [ ] Image entrypoint is correctly set to `/protoc-gen-fk-validator`
- [ ] Image runs as `nobody` user (non-root)
- [ ] Test artifacts are cleaned up

## Go Version Verification

The tests specifically verify Go 1.25 compatibility:

### In Dockerfile
```dockerfile
FROM golang:1.25-bullseye AS builder
```

### In go.mod
```go
go 1.25
```

Both configurations must match for the tests to pass.

## Troubleshooting

### Docker Daemon Not Running

**Error**: `Docker daemon is not running`

**Solution**:
```bash
# Start Docker daemon
# On Linux with systemd:
sudo systemctl start docker

# On macOS:
open /Applications/Docker.app

# On Windows:
# Open Docker Desktop application
```

### Dockerfile Not Found

**Error**: `Dockerfile not found`

**Solution**: Ensure you are running the test from the project root directory:
```bash
cd /path/to/protoc-gen-fk-validator
./test_docker_build.sh
```

### Docker Build Fails

**Error**: `Docker build failed`

**Solution**:
1. Check Docker disk space: `docker system df`
2. Clean up Docker resources: `docker system prune`
3. Verify Dockerfile syntax: `docker build --help`
4. Check internet connectivity (for downloading Go 1.25)

### Permission Denied

**Error**: `Permission denied` when running script

**Solution**:
```bash
chmod +x test_docker_build.sh
./test_docker_build.sh
```

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Docker Build Test

on: [push, pull_request]

jobs:
  docker-build-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Set up Docker
        run: docker --version
      - name: Run Docker Build Test
        run: make docker-build-test
```

### GitLab CI Example

```yaml
docker_build_test:
  image: docker:latest
  services:
    - docker:dind
  script:
    - apk add --no-cache bash
    - bash test_docker_build.sh
```

## Performance Notes

- First Docker build may take 3-5 minutes (downloading Go 1.25)
- Subsequent builds use Docker cache (usually < 30 seconds)
- Test cleanup removes the test image to save disk space

## Related Documentation

- [Dockerfile](./Dockerfile) - Docker configuration
- [GO_VERSION_UPGRADE.md](./GO_VERSION_UPGRADE.md) - Go version upgrade details
- [Makefile](./Makefile) - Build system configuration
- [README.md](./README.md) - Project overview

## Summary

The Docker build tests provide comprehensive verification that:

1. The Dockerfile correctly specifies Go 1.25
2. The build process works correctly with the new Go version
3. The resulting Docker image functions as expected
4. The binary is properly configured in the image

Running these tests regularly ensures the Docker image remains compatible with Go 1.25 and provides a reliable, containerized build environment for the protoc-gen-fk-validator project.

## Test Maintenance

### When to Update Tests

- When Go version is upgraded (update Go 1.25 references)
- When Dockerfile is modified
- When new source files are added
- When Docker configuration changes

### Regular Test Execution

It is recommended to run Docker build tests:
- Before each release
- In CI/CD pipelines on every commit
- When upgrading dependencies
- When deploying to production

## Contact

For issues with Docker build tests, please refer to:
- [Dockerfile](./Dockerfile)
- [GO_VERSION_UPGRADE.md](./GO_VERSION_UPGRADE.md)
- Project issue tracker
