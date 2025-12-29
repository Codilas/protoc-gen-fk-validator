
# protoc-gen-fk-validator

A Protocol Buffer compiler plugin that automatically generates foreign key extraction methods for Go message types. This plugin simplifies working with relational data in gRPC services by providing convenient methods to retrieve all foreign key references from messages.

## Table of Contents

- [Overview](#overview)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Usage](#usage)
  - [Basic Example](#basic-example)
  - [Working with Lists](#working-with-lists)
  - [Multiple Relations](#multiple-relations)
- [Features](#features)
- [Configuration](#configuration)
- [Contributing](#contributing)
- [License](#license)
- [Troubleshooting](#troubleshooting)

## Overview

`protoc-gen-fk-validator` is a `protoc` plugin that automatically generates helper methods on Protocol Buffer messages to extract and collect foreign key references. Instead of manually iterating through message fields to gather foreign key IDs, the generated methods provide a clean API:

```go
// Generated method signature
func (m *User) GetForeignKeysUint32() map[string][]uint32 {
    // Returns map like: {"roles": [1, 2, 3], "departments": [5]}
}
```

This is particularly useful for:
- **Data validation**: Verify referenced relations exist before persisting
- **Batch loading**: Efficiently load related data from databases
- **API responses**: Populate response objects with relation metadata
- **Database migrations**: Check referential integrity across messages

## Installation

### From Source

**Prerequisites:**
- Go 1.18 or later
- Protocol Buffer compiler (protoc)

**Build and install:**

```bash
go install github.com/codilas/protoc-gen-fk-validator@latest
```

This command compiles the plugin and installs it to your `$GOPATH/bin` directory (typically `~/go/bin`). Ensure this directory is in your `$PATH`:

```bash
export PATH="$PATH:$(go env GOPATH)/bin"
```

### Using Docker

A Docker image is available for containerized environments:

```bash
# Pull the image
docker pull github.com/codilas/protoc-gen-fk-validator:latest

# Use with protoc
protoc --plugin=protoc-gen-fk-validator=/path/to/plugin \
       --fk-validator_out=. \
       your_proto_file.proto
```

Or mount the plugin directly:

```bash
docker run --rm \
  -v $(pwd):/workspace \
  protoc-gen-fk-validator \
  --fk-validator_out=/workspace \
  /workspace/your_proto_file.proto
```

## Quick Start

### 1. Define Your Proto Message

Create a proto file with foreign key annotations:

```protobuf
// user.proto
syntax = "proto3";

package user;

import "google/protobuf/descriptor.proto";
import "foreign_key.proto";

message User {
  uint32 id = 1;
  string name = 2;
  uint32 role_id = 3 [(fk.foreign_key) = "roles"];
  uint32 department_id = 4 [(fk.foreign_key) = "departments"];
}
```

### 2. Compile with protoc

```bash
protoc --go_out=. \
       --fk-validator_out=. \
       user.proto
```

This generates:
- `user.pb.go` - Standard Protocol Buffer message
- `user.pb.fk.go` - Foreign key extraction methods

### 3. Use the Generated Code

```go
package main

import (
    "fmt"
    "your_module/user"
)

func main() {
    // Create a user message
    u := &user.User{
        Id:           1,
        Name:         "Alice",
        RoleId:       5,
        DepartmentId: 10,
    }

    // Get all foreign keys grouped by relation
    fks := u.GetForeignKeysUint32()

    fmt.Println(fks)
    // Output: map[departments:[10] roles:[5]]

    // Use in database queries
    roleIds := fks["roles"]
    departmentIds := fks["departments"]
    // Load related data...
}
```

## Usage

### Basic Example

For simple cases with individual foreign key fields:

```protobuf
message Post {
  uint32 id = 1;
  string title = 2;
  uint32 author_id = 3 [(fk.foreign_key) = "users"];
}
```

Generated method:

```go
post := &Post{
    Id:       1,
    Title:    "Getting Started",
    AuthorId: 42,
}

fks := post.GetForeignKeysUint32()
// Result: map[string][]uint32{"users": {42}}
```

### Working with Lists

The plugin handles repeated fields (lists) automatically:

```protobuf
message OrderBatch {
  uint32 id = 1;
  repeated uint32 order_ids = 2 [(fk.foreign_key) = "orders"];
  repeated uint32 customer_ids = 3 [(fk.foreign_key) = "customers"];
}
```

Generated method automatically collects all items from repeated fields:

```go
batch := &OrderBatch{
    Id:          1,
    OrderIds:    []uint32{100, 101, 102},
    CustomerIds: []uint32{5, 7},
}

fks := batch.GetForeignKeysUint32()
// Result: map[string][]uint32{
//   "orders":    {100, 101, 102},
//   "customers": {5, 7},
// }
```

Note: Zero values (0 for uint32) are automatically filtered out and not included in results.

### Multiple Relations

Use multiple `foreign_key` annotations to reference different relations:

```protobuf
message Transaction {
  uint32 id = 1;
  uint32 from_account_id = 2 [(fk.foreign_key) = "accounts"];
  uint32 to_account_id = 3 [(fk.foreign_key) = "accounts"];
  uint32 processed_by_user = 4 [(fk.foreign_key) = "users"];
}
```

Generated method groups by relation name:

```go
tx := &Transaction{
    FromAccountId:   100,
    ToAccountId:     200,
    ProcessedByUser: 5,
}

fks := tx.GetForeignKeysUint32()
// Result: map[string][]uint32{
//   "accounts": {100, 200},  // Deduplicated
//   "users":    {5},
// }
```

## Features

- **Automatic Code Generation**: Methods are generated automatically at compile time
- **Zero Value Filtering**: Automatically excludes zero values (null/unset foreign keys)
- **Deduplication**: Combines multiple fields referencing the same relation with automatic deduplication
- **List Support**: Works with both scalar and repeated fields
- **Type Safe**: Full Go type safety with specific return types
- **No Runtime Overhead**: Pure compile-time generation, zero runtime cost
- **Docker Ready**: Includes Dockerfile for containerized compilation
- **Minimal Dependencies**: Uses only standard Protocol Buffer libraries

## Configuration

### Proto File Setup

Ensure your proto files properly import the foreign key descriptor:

```protobuf
syntax = "proto3";

package myapp;

import "google/protobuf/descriptor.proto";  // Required for custom options
import "foreign_key.proto";                  // Provides the fk.foreign_key option
```

The `foreign_key.proto` file is included in the plugin source and defines the custom field option.

### Protoc Invocation

Basic compilation:

```bash
protoc --go_out=. --fk-validator_out=. your_file.proto
```

With module imports:

```bash
protoc -I/path/to/proto/imports \
       --go_out=. \
       --fk-validator_out=. \
       your_file.proto
```

Using buf for proto management:

```bash
buf generate
```

Add to your `buf.yaml`:

```yaml
version: v1
build:
  roots:
    - proto
generate:
  - plugin: go
    out: .
  - plugin: fk-validator
    out: .
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. **Fork the repository** on GitHub
2. **Create a feature branch**: `git checkout -b feature/your-feature`
3. **Make your changes** and ensure code quality:
   - Follow Go code style guidelines
   - Add tests for new features
   - Update documentation as needed
4. **Commit with clear messages**: `git commit -am "Add feature: description"`
5. **Push to your branch**: `git push origin feature/your-feature`
6. **Open a Pull Request** with a clear description of changes

### Development Setup

```bash
# Clone the repository
git clone https://github.com/codilas/protoc-gen-fk-validator.git
cd protoc-gen-fk-validator

# Install dependencies
go mod download

# Build the plugin
go install .

# Test the plugin (if tests exist)
go test ./...
```

### Supported Types

Currently, the following Protocol Buffer types are supported:

- `uint32` - unsigned 32-bit integers

Support for additional types (int32, int64, uint64, etc.) can be added by extending the type generation logic in `main.go`.

## License

This project is licensed under the MIT License. See the LICENSE file for details.

## Troubleshooting

### "protoc-gen-fk-validator: program not found"

**Cause:** The plugin binary is not in your PATH or not properly installed.

**Solution:**
```bash
# Verify installation
which protoc-gen-fk-validator

# If not found, reinstall
go install github.com/codilas/protoc-gen-fk-validator@latest

# Ensure GOPATH/bin is in PATH
export PATH="$PATH:$(go env GOPATH)/bin"
```

### "unknown custom option 'fk.foreign_key'"

**Cause:** The `foreign_key.proto` definition is not imported in your proto files.

**Solution:** Add this import to your proto file:
```protobuf
import "foreign_key.proto";
```

Ensure the proto file is available in your protoc include paths:
```bash
protoc -I. -I/path/to/fk-validator/fk \
       --go_out=. \
       --fk-validator_out=. \
       your_file.proto
```

### Generated file not created

**Cause:** The plugin ran but generated no output file, or the message has no foreign key fields.

**Solution:**
1. Verify your proto message has at least one field with `[(fk.foreign_key) = "..."]`
2. Check that the field type is `uint32`
3. Ensure protoc ran without errors
4. Check the command output for warning messages

### Build fails with version mismatch

**Cause:** Incompatible versions of protobuf libraries.

**Solution:** Update dependencies:
```bash
go get -u google.golang.org/protobuf
go mod tidy
```

### Using with gRPC services

The plugin works alongside gRPC code generation:

```bash
protoc --go_out=. \
       --go-grpc_out=. \
       --fk-validator_out=. \
       service.proto
```

All three outputs can coexist in the same build command.

## Examples

See the repository examples directory for complete working examples including:
- Simple message with single foreign key
- Complex messages with multiple relations
- List handling
- Integration with gRPC services

## Support

For issues, questions, or feature requests, please open an issue on the GitHub repository at https://github.com/codilas/protoc-gen-fk-validator/issues