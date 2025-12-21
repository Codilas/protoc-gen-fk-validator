# Docker Build Test Index

## Quick Start

To test the Docker image build with Go 1.25:

```bash
# Quickest test
make docker-build-test

# Alternative: Go-based test
make docker-test

# Comprehensive integration test
make docker-integration-test
```

## Test Files Overview

### 1. Test Scripts

| Script | Type | Purpose | Command |
|--------|------|---------|---------|
| `test_docker_build.sh` | Bash | Shell-based Docker build verification | `bash test_docker_build.sh` or `make docker-build-test` |
| `docker_build_test.go` | Go | Go-based Docker build testing | `go run docker_build_test.go test_build.go` or `make docker-test` |
| `test_docker_integration.sh` | Bash | Full integration test pipeline | `bash test_docker_integration.sh` or `make docker-integration-test` |

### 2. Documentation

| Document | Purpose |
|----------|---------|
| `DOCKER_BUILD_TEST.md` | Comprehensive guide to all Docker build tests |
| `DOCKER_BUILD_TEST_IMPLEMENTATION.md` | Implementation summary and technical details |
| `DOCKER_BUILD_TEST_INDEX.md` | This file - quick reference and navigation |

## What Gets Tested

### Core Verifications

✓ **Docker Installation**
- Docker is installed
- Docker daemon is running
- Docker version detection

✓ **Project Configuration**
- Dockerfile exists and is correct
- go.mod specifies Go 1.25
- All source files present

✓ **Docker Image Build**
- Image builds without errors
- Image is created successfully
- Binary is present in image

✓ **Go 1.25 Verification**
- Dockerfile uses `golang:1.25-bullseye`
- go.mod declares `go 1.25`
- Both configurations are consistent

✓ **Binary & Container**
- Binary exists at `/protoc-gen-fk-validator`
- Binary is executable
- Container can be created and run

## Choosing Which Test to Run

### For Manual Testing
```bash
make docker-build-test
```
- Colored output, easy to read
- Good for debugging
- Shows detailed step-by-step progress

### For Automated/CI-CD
```bash
make docker-test
```
- Go-based, no external dependencies
- Easy exit codes for scripting
- Structured test results
- Can be compiled to binary

### For Complete Verification
```bash
make docker-integration-test
```
- End-to-end pipeline test
- Tests entire build-to-execution flow
- Most comprehensive option
- Best for pre-release testing

### Run All Tests
```bash
make docker-build-test && \
make docker-test && \
make docker-integration-test
```

## Test Results Interpretation

### ✓ Success
All tests passed - Docker image builds correctly with Go 1.25

### ✗ Failure
Check the error output and:
1. Verify Docker is running: `docker ps`
2. Check Dockerfile: Verify `golang:1.25` is specified
3. Check go.mod: Verify `go 1.25` is declared
4. Check logs: Tests save detailed logs to `/tmp/`

## CI/CD Integration Examples

### GitHub Actions
```yaml
- name: Test Docker Build
  run: make docker-build-test
```

### GitLab CI
```yaml
docker-test:
  image: docker:latest
  services:
    - docker:dind
  script:
    - apk add --no-cache bash make
    - make docker-build-test
```

### Jenkins
```groovy
stage('Docker Test') {
    steps {
        sh 'make docker-build-test'
    }
}
```

## Requirements

### Docker Installation
- Docker engine 20.10+ recommended
- Docker daemon must be running
- User must have Docker permissions (or use sudo)

### For Shell Scripts
- Bash 4.0+
- Standard Unix tools (grep, sed, awk, etc.)

### For Go Tests
- Go 1.25+ installed (same as project)
- Docker CLI accessible

## Troubleshooting

| Problem | Solution |
|---------|----------|
| `docker: command not found` | Install Docker |
| `Cannot connect to Docker daemon` | Start Docker daemon |
| `Dockerfile not found` | Run from project root |
| `Docker build failed` | Check internet (downloading Go 1.25) |
| `Permission denied` | Run script with `bash` or make executable |

**See `DOCKER_BUILD_TEST.md` for detailed troubleshooting.**

## File Locations

```
protoc-gen-fk-validator/
├── test_docker_build.sh                (main shell test)
├── docker_build_test.go                (main Go test)
├── test_docker_integration.sh          (integration test)
├── test_build.go                       (existing build tests)
├── DOCKER_BUILD_TEST.md                (detailed guide)
├── DOCKER_BUILD_TEST_IMPLEMENTATION.md (technical details)
└── DOCKER_BUILD_TEST_INDEX.md          (this file)
```

## Configuration Status

### Dockerfile ✓
```dockerfile
FROM golang:1.25-bullseye AS builder
```
**Status**: Correctly configured for Go 1.25

### go.mod ✓
```
go 1.25
```
**Status**: Correctly specifies Go 1.25

## Related Documentation

- [GO_VERSION_UPGRADE.md](./GO_VERSION_UPGRADE.md) - Go 1.25 upgrade details
- [Dockerfile](./Dockerfile) - Docker configuration
- [Makefile](./Makefile) - Build system
- [README.md](./README.md) - Project overview

## Makefile Targets

```makefile
make docker-build-test              # Run shell Docker test
make docker-test                    # Run Go Docker test
make docker-integration-test        # Run full integration test
make help                          # Show all targets (includes Docker tests)
```

## Performance Notes

- **First run**: 3-5 minutes (downloading Go 1.25, building)
- **Cached runs**: < 30 seconds (Docker layer caching)
- **Test cleanup**: Automatic removal of test images
- **Disk space**: ~500MB temporary (cleaned up)

## Test Matrix

| Test | Shell | Go | Checks Docker | Checks Go 1.25 | Builds Image | Tests Binary |
|------|-------|----|----|----|----|-----|
| `test_docker_build.sh` | ✓ | | ✓ | ✓ | ✓ | ✓ |
| `docker_build_test.go` | | ✓ | ✓ | ✓ | ✓ | ✓ |
| `test_docker_integration.sh` | ✓ | | ✓ | ✓ | ✓ | ✓ |

## Next Steps

1. **Read detailed guide**: See `DOCKER_BUILD_TEST.md`
2. **Check implementation**: See `DOCKER_BUILD_TEST_IMPLEMENTATION.md`
3. **Run a test**: Use `make docker-build-test`
4. **Review output**: Check for ✓ marks indicating success

## Support

For questions or issues:
1. Check test output - usually contains the answer
2. Run `make docker-build-test` for detailed output
3. See troubleshooting section in `DOCKER_BUILD_TEST.md`
4. Verify Dockerfile and go.mod have Go 1.25

---

**Quick Command Reference**
```bash
make docker-build-test              # Run test
make docker-test                    # Alternative Go test
make docker-integration-test        # Full test
make help                          # List all targets
```

**Verification Success = Green checkmarks on all tests**

For more information, see the detailed documentation files listed above.
