# Go Version Upgrade Guide

**From:** Go 1.18
**To:** Go 1.25
**Estimated Time:** 10-30 minutes
**Difficulty:** Easy
**Risk Level:** Very Low

---

## Quick Start

### Step 1: Update Files (5 minutes)

#### 1a. Update go.mod
```bash
# Edit go.mod and change:
# FROM:   go 1.18
# TO:     go 1.25
```

**File location:** `./go.mod`
**Changes needed:** 1 line

#### 1b. Update Dockerfile
```bash
# Edit Dockerfile and change:
# FROM: golang:1.19-bullseye AS builder
# TO:   golang:1.25-bullseye AS builder
```

**File location:** `./Dockerfile`
**Changes needed:** 1 line

#### 1c. Update Configuration
```bash
# Edit .opsee/config.yaml and change:
# FROM: go_version: "1.18"
# TO:   go_version: "1.25"
```

**File location:** `./.opsee/config.yaml`
**Changes needed:** 1 line

### Step 2: Verify and Test (5-25 minutes)

```bash
# Navigate to project directory
cd protoc-gen-fk-validator

# Update module dependencies
go mod tidy

# Build the project
go build -o protoc-gen-fk-validator

# Run tests
go test ./... -v

# Verify code quality
go vet ./...

# Run linter (if configured)
golangci-lint run ./...
```

### Step 3: Build Docker Image (5-10 minutes)

```bash
# Build the Docker image
docker build -t protoc-gen-fk-validator:latest .

# Test the image (optional but recommended)
docker run --rm protoc-gen-fk-validator --version
```

### Step 4: Commit Changes (2 minutes)

```bash
git add go.mod go.sum Dockerfile .opsee/config.yaml
git commit -m "chore: upgrade Go from 1.18 to 1.25

- Update go.mod to specify Go 1.25 minimum version
- Update Dockerfile builder image to golang:1.25-bullseye
- Update configuration to reflect Go 1.25 requirement

This upgrade provides security updates, performance improvements,
and better container integration with cgroup awareness."

git push
```

---

## Detailed Upgrade Instructions

### Prerequisites

- Git repository with uncommitted changes saved or stashed
- Go 1.25 installed locally (or ability to download it)
- Docker installed (if using Docker build)

### Complete Step-by-Step Process

#### Phase 1: Preparation

```bash
# 1. Verify current Go version
go version
# Expected output: go version go1.18.x ...

# 2. Check current go.mod
cat go.mod | grep "^go "
# Expected output: go 1.18

# 3. Ensure working directory is clean
git status
# All changes should be committed or stashed

# 4. Create a feature branch (recommended)
git checkout -b upgrade/go-1.25-upgrade
```

#### Phase 2: File Updates

**Update 1: go.mod**
```bash
# Edit go.mod
# Find line: go 1.18
# Replace with: go 1.25
# Save file

# Verify change
grep "^go " go.mod
```

**Update 2: Dockerfile**
```bash
# Edit Dockerfile
# Find line: FROM golang:1.19-bullseye AS builder
# Replace with: FROM golang:1.25-bullseye AS builder
# Save file

# Verify change
grep "FROM golang" Dockerfile
```

**Update 3: .opsee/config.yaml**
```bash
# Edit .opsee/config.yaml
# Find line: go_version: "1.18"
# Replace with: go_version: "1.25"
# Save file

# Verify change
grep "go_version:" .opsee/config.yaml
```

#### Phase 3: Module Update

```bash
# Update module dependencies
go mod tidy

# Verify the command succeeded
echo "Exit code: $?"  # Should be 0

# Check for any issues
cat go.mod | head -20
```

#### Phase 4: Build Verification

```bash
# Build the binary
go build -o protoc-gen-fk-validator

# Verify the build succeeded
if [ -f protoc-gen-fk-validator ]; then
    echo "✅ Build successful"
    ./protoc-gen-fk-validator --version
else
    echo "❌ Build failed"
    exit 1
fi
```

#### Phase 5: Test Execution

```bash
# Run unit tests with verbose output
go test ./... -v

# Check test results
if [ $? -eq 0 ]; then
    echo "✅ All tests passed"
else
    echo "❌ Tests failed"
    exit 1
fi
```

#### Phase 6: Code Quality Checks

```bash
# Run go vet (static analysis)
go vet ./...
echo "vet exit code: $?"

# Run linter if available
if command -v golangci-lint &> /dev/null; then
    golangci-lint run ./...
    echo "linter exit code: $?"
fi
```

#### Phase 7: Docker Build (if using Docker)

```bash
# Build Docker image
docker build -t protoc-gen-fk-validator:v1.25 .

# Verify image was built
docker images | grep protoc-gen-fk-validator

# Test the image
docker run --rm protoc-gen-fk-validator:v1.25 --version
```

#### Phase 8: Commit and Push

```bash
# Check what files changed
git status

# Stage the changes
git add go.mod go.sum Dockerfile .opsee/config.yaml

# Review staged changes
git diff --cached

# Commit with descriptive message
git commit -m "chore: upgrade Go from 1.18 to 1.25

- Update go.mod directive to Go 1.25
- Update Dockerfile builder image to golang:1.25-bullseye
- Update .opsee/config.yaml to reflect new Go version

Benefits:
- Security updates and maintenance until August 2026
- Improved containerization with cgroup awareness
- Performance improvements in compiler and runtime
- Better debugging with DWARF 5 support

Risk: Very Low - full backward compatibility, all dependencies
tested and compatible."

# Push to remote (using upstream or your branch)
git push origin upgrade/go-1.25-upgrade
```

---

## Verification Checklist

Use this checklist to verify the upgrade was successful:

```
Pre-Upgrade
☐ Current version is Go 1.18 (verified above)
☐ All local changes committed or stashed
☐ Feature branch created (optional but recommended)

File Updates
☐ go.mod updated to go 1.25
☐ Dockerfile updated to golang:1.25-bullseye
☐ .opsee/config.yaml updated to go_version: "1.25"

Module Updates
☐ go mod tidy completed successfully
☐ go.sum was updated (if needed)
☐ No module resolution errors

Build Verification
☐ go build succeeds
☐ Binary created: ./protoc-gen-fk-validator
☐ Binary runs: ./protoc-gen-fk-validator --version

Testing
☐ go test ./... -v passes all tests
☐ go vet ./... finds no issues
☐ golangci-lint run ./... (if applicable) has no errors

Docker (if applicable)
☐ Docker image builds successfully
☐ Image tag includes version: protoc-gen-fk-validator:v1.25
☐ Container runs: docker run --rm [image] --version

Version Confirmation
☐ go version reports 1.25.x
☐ go env GO111MODULE returns on or empty
☐ go env GOVERSION reports go1.25.x

Git
☐ Changes staged: git status shows all changes
☐ Commit message is descriptive
☐ Branch pushed: git push successful
☐ Ready for pull request or merge
```

---

## Troubleshooting

### Issue: "go: download https://proxy.golang.org/...: 410 Gone"

**Cause:** Module not available in Go 1.25

**Solution:**
```bash
# Run go mod tidy again
go mod tidy

# If problem persists, check for deprecated imports
grep -r "deprecated" go.mod
```

### Issue: Build fails with "undefined reference"

**Cause:** Dependency not updated correctly

**Solution:**
```bash
# Clean module cache
go clean -modcache

# Update dependencies
go mod tidy

# Rebuild
go build -o protoc-gen-fk-validator
```

### Issue: Tests fail after upgrade

**Cause:** Test environment issue

**Solution:**
```bash
# Clear Go cache
go clean -testcache

# Run tests with verbose output
go test -v ./...

# Check for race conditions
go test -race ./...
```

### Issue: Docker build fails

**Cause:** Missing golang:1.25-bullseye image locally

**Solution:**
```bash
# Pull the image
docker pull golang:1.25-bullseye

# Rebuild
docker build --no-cache -t protoc-gen-fk-validator:v1.25 .
```

---

## Rollback Instructions (If Needed)

If something goes wrong, rollback is simple:

```bash
# Option 1: Revert commits (recommended for clean history)
git revert HEAD
# or
git reset --hard HEAD~1

# Option 2: Undo file changes
git checkout HEAD -- go.mod go.sum Dockerfile .opsee/config.yaml

# Verify rollback
grep "^go " go.mod
grep "FROM golang" Dockerfile

# Clean and rebuild
go clean -modcache
go mod tidy
go build -o protoc-gen-fk-validator

# Test
go test ./...

# Push changes if needed
git push origin feature-branch
```

**Rollback Success Criteria:**
- ✅ go.mod shows `go 1.18`
- ✅ Dockerfile shows `golang:1.19-bullseye`
- ✅ .opsee/config.yaml shows `go_version: "1.18"`
- ✅ Build succeeds
- ✅ Tests pass

---

## Commands Quick Reference

```bash
# Single-command verification (run this after all changes)
cd protoc-gen-fk-validator && \
  go mod tidy && \
  go build -o protoc-gen-fk-validator && \
  go test ./... && \
  go vet ./... && \
  echo "✅ All checks passed!"
```

---

## Success Indicators

After completing the upgrade, you should see:

```bash
$ go version
go version go1.25.x linux/amd64  # (or your OS)

$ grep "^go " go.mod
go 1.25

$ grep "FROM golang" Dockerfile
FROM golang:1.25-bullseye AS builder

$ go build -o protoc-gen-fk-validator
# (completes without errors)

$ go test ./... -v
# (all tests pass with OK status)

$ docker build -t protoc-gen-fk-validator:v1.25 .
# (image builds successfully)
```

---

## Post-Upgrade

### Recommended Follow-up Tasks

1. **Update Documentation**
   - [ ] Update README.md to mention Go 1.25 requirement
   - [ ] Update installation instructions
   - [ ] Update development setup documentation

2. **Update CI/CD**
   - [ ] Update GitHub Actions workflows to use Go 1.25
   - [ ] Update any automation scripts
   - [ ] Update container registry image tags

3. **Communicate Changes**
   - [ ] Notify team of the upgrade
   - [ ] Document the migration in release notes
   - [ ] Update contribution guidelines

4. **Monitor**
   - [ ] Monitor for any unexpected issues
   - [ ] Check production deployments
   - [ ] Gather feedback from team

---

## Timeline and Effort

| Phase | Time | Effort |
|-------|------|--------|
| File Updates | 5 min | Trivial |
| Module Update | 2 min | Trivial |
| Build Verification | 3 min | Trivial |
| Testing | 5-10 min | Light |
| Docker Build | 5-10 min | Light |
| Git Commit/Push | 2 min | Trivial |
| **Total** | **10-30 min** | **Very Easy** |

---

## Summary

This upgrade is:
- ✅ **Safe**: Very low risk, full backward compatibility
- ✅ **Easy**: Only 3 files need updating, straightforward changes
- ✅ **Quick**: 10-30 minutes total time
- ✅ **Beneficial**: Security updates, performance improvements
- ✅ **Reversible**: Easy to rollback if needed

**Recommendation**: Proceed with upgrade at earliest convenience.
