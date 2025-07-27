package helpers

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
)

// TestGenerator helps generate test protobuf files and compile them
type TestGenerator struct {
	tempDir string
}

// NewTestGenerator creates a new test generator
func NewTestGenerator() (*TestGenerator, error) {
	tempDir, err := os.MkdirTemp("", "protoc-gen-fk-test")
	if err != nil {
		return nil, err
	}
	return &TestGenerator{tempDir: tempDir}, nil
}

// Cleanup removes the temporary directory
func (tg *TestGenerator) Cleanup() {
	if err := os.RemoveAll(tg.tempDir); err != nil {
		// Log error but don't fail - this is cleanup code
		fmt.Printf("Warning: failed to remove temp directory %s: %v\n", tg.tempDir, err)
	}
}

// GenerateTestCode generates protobuf code and compiles it
func (tg *TestGenerator) GenerateTestCode(protoContent string) (string, error) {
	// Write the test proto file
	testProto := filepath.Join(tg.tempDir, "test.proto")
	if err := os.WriteFile(testProto, []byte(protoContent), 0644); err != nil {
		return "", err
	}

	// Copy the foreign key proto file
	fkProtoSrc := "../../fk/foreign_key.proto"
	fkProtoDest := filepath.Join(tg.tempDir, "fk", "foreign_key.proto")

	if err := os.MkdirAll(filepath.Dir(fkProtoDest), 0755); err != nil {
		return "", err
	}

	fkContent, err := os.ReadFile(fkProtoSrc)
	if err != nil {
		return "", err
	}

	if err := os.WriteFile(fkProtoDest, fkContent, 0644); err != nil {
		return "", err
	}

	// Build the plugin
	buildCmd := exec.Command("go", "build", "-o", filepath.Join(tg.tempDir, "protoc-gen-fk-validator"))
	buildCmd.Dir = "../.."
	if _, err := buildCmd.CombinedOutput(); err != nil {
		return "", err
	}

	// Run protoc
	protocCmd := exec.Command("protoc",
		"--plugin=protoc-gen-fk-validator="+filepath.Join(tg.tempDir, "protoc-gen-fk-validator"),
		"--fk-validator_out="+tg.tempDir,
		"--proto_path="+tg.tempDir,
		testProto)

	if _, err := protocCmd.CombinedOutput(); err != nil {
		return "", err
	}

	// Find the generated file
	possiblePaths := []string{
		filepath.Join(tg.tempDir, "test.pb.fk.go"),
		filepath.Join(tg.tempDir, "github.com", "test", "proto", "test.pb.fk.go"),
	}

	var generatedFile string
	for _, path := range possiblePaths {
		if _, err := os.Stat(path); err == nil {
			generatedFile = path
			break
		}
	}

	if generatedFile == "" {
		return "", err
	}

	// Read the generated content
	content, err := os.ReadFile(generatedFile)
	if err != nil {
		return "", err
	}

	return string(content), nil
}

// GetStandardTestProto returns the standard test proto content
func GetStandardTestProto() string {
	return `syntax = "proto3";

package test;

option go_package = "github.com/test/proto";

import "fk/foreign_key.proto";

message User {
  uint32 id = 1;
  string name = 2;
}

message Post {
  uint32 id = 1;
  uint32 user_id = 2 [(fk.foreign_key) = "users"];
  repeated uint32 tag_ids = 3 [(fk.foreign_key) = "tags"];
  string title = 4;
  string content = 5;
}

message Comment {
  uint32 id = 1;
  uint32 post_id = 2 [(fk.foreign_key) = "posts"];
  uint32 user_id = 3 [(fk.foreign_key) = "users"];
  string content = 4;
}`
}
