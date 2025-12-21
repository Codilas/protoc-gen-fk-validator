# Go Version Upgrade Documentation

## Current Status

### Current Version in Use
- **Version**: Go 1.18
- **Location**: `go.mod` (specified in module declaration)
- **Docker Base Image**: `golang:1.19-bullseye` (Dockerfile)

### Target Version
- **Recommended**: Go 1.25.5 (Latest stable as of December 2025)
- **Alternative**: Go 1.24.11 (Previous stable version)

## Version Analysis

### Current Version (Go 1.18)
- Released: March 2022
- Status: **Obsolete** - No longer supported
- Support ended: August 2023
- Reason for upgrade: Critical security vulnerabilities, performance improvements, and deprecated features

### Intermediate Versions
- **Go 1.19**: Released September 2022 (currently in Dockerfile)
- **Go 1.20**: Released February 2023
- **Go 1.21**: Released August 2023
- **Go 1.22**: Released February 2024
- **Go 1.23**: Released September 2024
- **Go 1.24**: Released February 2025
  - Latest patch: Go 1.24.11

### Target Version (Go 1.25.5)
- Released: August 12, 2025
- Latest patch: 1.25.5 (December 2, 2025)
- Status: **Latest stable version**
- Support: Active maintenance

## Breaking Changes and Considerations

### Go 1.18 → 1.25.5 Migration

#### Known Breaking Changes
1. **Generics Introduction** (Go 1.18+): Code generation and template logic may need adjustments
2. **Module Tidy Behavior**: Stricter module dependency management
3. **Standard Library Changes**: Several standard library functions and behaviors modified

#### Compatibility Notes
- **google.golang.org/protobuf**: Current version v1.31.0 is compatible with Go 1.25.5
- **github.com/golang/protobuf**: Legacy support maintained, but migration to google.golang.org/protobuf recommended
- **golang.org/x/text**: Current version v0.3.7 is compatible

#### Code Generation Impact
- Minimum compatibility maintained for code generation patterns
- Proto file parsing should work without modification
- Template-based code output compatible with Go 1.25.5

## Upgrade Recommendation

### Recommended Path
1. **Phase 1**: Update to Go 1.24.11 (previous stable)
   - Lower risk, good stability
   - Addresses most security issues
   - Better fallback option

2. **Phase 2**: Upgrade to Go 1.25.5 (latest stable)
   - Final target version
   - Better performance
   - Latest security patches

### Files Requiring Updates

#### Primary Changes
- `go.mod`: Update Go version from `1.18` to `1.25` (or specific patch version)
- `Dockerfile`: Update base image from `golang:1.19-bullseye` to `golang:1.25-bullseye`

#### Verification Steps
1. Run `go mod tidy` to update dependencies
2. Run `go build -o protoc-gen-fk-validator` to verify build
3. Run `go test ./... -v` to verify all tests pass
4. Run `go vet ./...` to check for type safety issues

## Implementation Checklist

- [ ] Update `go.mod` to Go 1.25
- [ ] Update `Dockerfile` base image to `golang:1.25-bullseye`
- [ ] Run `go mod download` to fetch all dependencies
- [ ] Run `go build` to verify compilation
- [ ] Run `go test ./...` to verify tests pass
- [ ] Run `go vet ./...` for type checking
- [ ] Test Docker image build: `docker build .`
- [ ] Verify binary functionality
- [ ] Update `.opsee/config.yaml` with new Go version (optional but recommended)

## Additional Resources

### Official Go Documentation
- [Go Release History](https://go.dev/doc/devel/release)
- [Go Downloads](https://go.dev/dl/)
- [Go Installation Guide](https://go.dev/doc/install)

### Security and Maintenance
- [Go Security and Best Practices](https://go.dev/doc/security)
- [Golang End of Life](https://endoflife.date/go)

## Notes

- Go follows semantic versioning with two major releases per year (February and August)
- Security fixes are typically backported to the current and previous major versions
- It is strongly recommended to stay within 1-2 major versions of the latest stable release
- The project's code generation patterns should be compatible with Go 1.25.5 without significant changes

## Summary

The project is currently running on Go 1.18, which is no longer maintained. Upgrading to Go 1.25.5 (latest stable) is highly recommended to:
- **Security**: Address all known vulnerabilities
- **Performance**: Benefit from 3+ years of optimizations
- **Maintainability**: Access to latest language features and tooling
- **Compatibility**: Ensure future dependency updates work properly

The upgrade is low-risk given the project's straightforward structure (protoc plugin with code generation).
