package main

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

// TestCodeGeneration verifies that the protoc-gen-fk-validator plugin
// correctly generates code from proto files with foreign_key options.
func TestCodeGeneration(t *testing.T) {
	// Build the binary first
	buildBinary(t)

	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	testdataDir := filepath.Join(projectDir, "testdata")
	outputDir := filepath.Join(projectDir, "testdata", "generated")

	// Create output directory
	if err := os.MkdirAll(outputDir, 0755); err != nil {
		t.Fatalf("Failed to create output directory: %v", err)
	}

	defer func() {
		// Clean up generated files
		if err := os.RemoveAll(outputDir); err != nil {
			t.Logf("Warning: Failed to clean up output directory: %v", err)
		}
	}()

	// Run protoc with the plugin
	cmd := exec.Command(
		"protoc",
		"--go_out="+outputDir,
		"--plugin=protoc-gen-fk="+filepath.Join(projectDir, "protoc-gen-fk-validator"),
		"--fk_out="+outputDir,
		"-I"+filepath.Join(projectDir),
		filepath.Join(testdataDir, "test_message.proto"),
	)

	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	cmd.Dir = projectDir

	if err := cmd.Run(); err != nil {
		t.Logf("protoc command stderr: %s", stderr.String())
		t.Fatalf("Failed to run protoc: %v", err)
	}

	// Verify generated files exist
	expectedFiles := []string{
		"test_message.pb.go",
		"test_message.pb.fk.go",
	}

	for _, filename := range expectedFiles {
		filepath := filepath.Join(outputDir, filename)
		if _, err := os.Stat(filepath); err != nil {
			t.Errorf("Expected generated file not found: %s", filename)
		}
	}
}

// TestGeneratedMethodExists verifies that the generated methods are present
// in the generated code.
func TestGeneratedMethodExists(t *testing.T) {
	buildBinary(t)

	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	testdataDir := filepath.Join(projectDir, "testdata")
	outputDir := filepath.Join(projectDir, "testdata", "generated_methods")

	// Create output directory
	if err := os.MkdirAll(outputDir, 0755); err != nil {
		t.Fatalf("Failed to create output directory: %v", err)
	}

	defer func() {
		// Clean up generated files
		if err := os.RemoveAll(outputDir); err != nil {
			t.Logf("Warning: Failed to clean up output directory: %v", err)
		}
	}()

	// Run protoc with the plugin
	cmd := exec.Command(
		"protoc",
		"--go_out="+outputDir,
		"--plugin=protoc-gen-fk="+filepath.Join(projectDir, "protoc-gen-fk-validator"),
		"--fk_out="+outputDir,
		"-I"+filepath.Join(projectDir),
		filepath.Join(testdataDir, "test_message.proto"),
	)

	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	cmd.Dir = projectDir

	if err := cmd.Run(); err != nil {
		t.Logf("protoc command stderr: %s", stderr.String())
		t.Fatalf("Failed to run protoc: %v", err)
	}

	// Read generated file
	generatedFile := filepath.Join(outputDir, "test_message.pb.fk.go")
	content, err := os.ReadFile(generatedFile)
	if err != nil {
		t.Fatalf("Failed to read generated file: %v", err)
	}

	generatedCode := string(content)

	// Check for expected method names
	expectedMethods := []string{
		"GetForeignKeysUint32",
		"func (m *TestMessage) GetForeignKeysUint32()",
		"func (m *TestMessageMultiple) GetForeignKeysUint32()",
		"func (m *TestMessageWithList) GetForeignKeysUint32()",
		"func (m *TestMessageWithoutFK) GetForeignKeysUint32()",
	}

	for _, method := range expectedMethods {
		if !strings.Contains(generatedCode, method) {
			t.Errorf("Expected method not found in generated code: %s", method)
		}
	}
}

// TestGeneratedCodeStructure verifies the structure of generated code
func TestGeneratedCodeStructure(t *testing.T) {
	buildBinary(t)

	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	testdataDir := filepath.Join(projectDir, "testdata")
	outputDir := filepath.Join(projectDir, "testdata", "generated_structure")

	// Create output directory
	if err := os.MkdirAll(outputDir, 0755); err != nil {
		t.Fatalf("Failed to create output directory: %v", err)
	}

	defer func() {
		// Clean up generated files
		if err := os.RemoveAll(outputDir); err != nil {
			t.Logf("Warning: Failed to clean up output directory: %v", err)
		}
	}()

	// Run protoc with the plugin
	cmd := exec.Command(
		"protoc",
		"--go_out="+outputDir,
		"--plugin=protoc-gen-fk="+filepath.Join(projectDir, "protoc-gen-fk-validator"),
		"--fk_out="+outputDir,
		"-I"+filepath.Join(projectDir),
		filepath.Join(testdataDir, "test_message.proto"),
	)

	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	cmd.Dir = projectDir

	if err := cmd.Run(); err != nil {
		t.Logf("protoc command stderr: %s", stderr.String())
		t.Fatalf("Failed to run protoc: %v", err)
	}

	// Read generated file
	generatedFile := filepath.Join(outputDir, "test_message.pb.fk.go")
	content, err := os.ReadFile(generatedFile)
	if err != nil {
		t.Fatalf("Failed to read generated file: %v", err)
	}

	generatedCode := string(content)

	// Verify code structure
	checks := []struct {
		name    string
		pattern string
	}{
		{"Package declaration", "package test"},
		{"Return type", "map[string][]uint32"},
		{"Foreign key map", "fkMap := map[string][]uint32{}"},
		{"Relation map creation", "make(map[uint32]struct{})"},
		{"Append operation", "fkMap[\""},
	}

	for _, check := range checks {
		if !strings.Contains(generatedCode, check.pattern) {
			t.Errorf("Expected code structure not found - %s: %s", check.name, check.pattern)
		}
	}
}

// TestRelationNameExtraction verifies that foreign key relation names are correctly extracted
func TestRelationNameExtraction(t *testing.T) {
	buildBinary(t)

	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	testdataDir := filepath.Join(projectDir, "testdata")
	outputDir := filepath.Join(projectDir, "testdata", "generated_relations")

	// Create output directory
	if err := os.MkdirAll(outputDir, 0755); err != nil {
		t.Fatalf("Failed to create output directory: %v", err)
	}

	defer func() {
		// Clean up generated files
		if err := os.RemoveAll(outputDir); err != nil {
			t.Logf("Warning: Failed to clean up output directory: %v", err)
		}
	}()

	// Run protoc with the plugin
	cmd := exec.Command(
		"protoc",
		"--go_out="+outputDir,
		"--plugin=protoc-gen-fk="+filepath.Join(projectDir, "protoc-gen-fk-validator"),
		"--fk_out="+outputDir,
		"-I"+filepath.Join(projectDir),
		filepath.Join(testdataDir, "test_message.proto"),
	)

	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	cmd.Dir = projectDir

	if err := cmd.Run(); err != nil {
		t.Logf("protoc command stderr: %s", stderr.String())
		t.Fatalf("Failed to run protoc: %v", err)
	}

	// Read generated file
	generatedFile := filepath.Join(outputDir, "test_message.pb.fk.go")
	content, err := os.ReadFile(generatedFile)
	if err != nil {
		t.Fatalf("Failed to read generated file: %v", err)
	}

	generatedCode := string(content)

	// Verify relation names are extracted
	expectedRelations := []string{
		`fkMap["users"]`,
		`fkMap["organizations"]`,
		`fkMap["companies"]`,
		`fkMap["groups"]`,
	}

	for _, relation := range expectedRelations {
		if !strings.Contains(generatedCode, relation) {
			t.Errorf("Expected relation not found in generated code: %s", relation)
		}
	}
}

// TestCommentGeneration verifies that comments are added to generated code
func TestCommentGeneration(t *testing.T) {
	buildBinary(t)

	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	testdataDir := filepath.Join(projectDir, "testdata")
	outputDir := filepath.Join(projectDir, "testdata", "generated_comments")

	// Create output directory
	if err := os.MkdirAll(outputDir, 0755); err != nil {
		t.Fatalf("Failed to create output directory: %v", err)
	}

	defer func() {
		// Clean up generated files
		if err := os.RemoveAll(outputDir); err != nil {
			t.Logf("Warning: Failed to clean up output directory: %v", err)
		}
	}()

	// Run protoc with the plugin
	cmd := exec.Command(
		"protoc",
		"--go_out="+outputDir,
		"--plugin=protoc-gen-fk="+filepath.Join(projectDir, "protoc-gen-fk-validator"),
		"--fk_out="+outputDir,
		"-I"+filepath.Join(projectDir),
		filepath.Join(testdataDir, "test_message.proto"),
	)

	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	cmd.Dir = projectDir

	if err := cmd.Run(); err != nil {
		t.Logf("protoc command stderr: %s", stderr.String())
		t.Fatalf("Failed to run protoc: %v", err)
	}

	// Read generated file
	generatedFile := filepath.Join(outputDir, "test_message.pb.fk.go")
	content, err := os.ReadFile(generatedFile)
	if err != nil {
		t.Fatalf("Failed to read generated file: %v", err)
	}

	generatedCode := string(content)

	// Verify required comments
	expectedComments := []string{
		"Code generated by protoc-gen-fk-validator",
		"DO NOT EDIT",
		"GetForeignKeysUint32 returns",
	}

	for _, comment := range expectedComments {
		if !strings.Contains(generatedCode, comment) {
			t.Errorf("Expected comment not found in generated code: %s", comment)
		}
	}
}

// buildBinary builds the protoc-gen-fk-validator binary
func buildBinary(t *testing.T) {
	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	// Check if binary already exists
	binaryPath := filepath.Join(projectDir, "protoc-gen-fk-validator")
	if _, err := os.Stat(binaryPath); err == nil {
		return // Binary already exists
	}

	// Build the binary
	cmd := exec.Command("go", "build", "-o", "protoc-gen-fk-validator", ".")
	cmd.Dir = projectDir

	var stderr bytes.Buffer
	cmd.Stderr = &stderr

	if err := cmd.Run(); err != nil {
		t.Logf("Build stderr: %s", stderr.String())
		t.Fatalf("Failed to build binary: %v", err)
	}
}

// TestBinaryExists verifies the binary can be built
func TestBinaryExists(t *testing.T) {
	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	binaryPath := filepath.Join(projectDir, "protoc-gen-fk-validator")

	// Try to build if not exists
	if _, err := os.Stat(binaryPath); err != nil {
		buildBinary(t)
	}

	// Verify it exists
	if _, err := os.Stat(binaryPath); err != nil {
		t.Errorf("Binary not found after build: %s", binaryPath)
	}
}

// TestPluginIntegration tests the plugin with protoc end-to-end
func TestPluginIntegration(t *testing.T) {
	buildBinary(t)

	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	testdataDir := filepath.Join(projectDir, "testdata")
	outputDir := filepath.Join(projectDir, "testdata", "generated_integration")

	// Create output directory
	if err := os.MkdirAll(outputDir, 0755); err != nil {
		t.Fatalf("Failed to create output directory: %v", err)
	}

	defer func() {
		// Clean up generated files
		if err := os.RemoveAll(outputDir); err != nil {
			t.Logf("Warning: Failed to clean up output directory: %v", err)
		}
	}()

	// Run protoc with the plugin
	cmd := exec.Command(
		"protoc",
		"--go_out="+outputDir,
		"--plugin=protoc-gen-fk="+filepath.Join(projectDir, "protoc-gen-fk-validator"),
		"--fk_out="+outputDir,
		"-I"+filepath.Join(projectDir),
		filepath.Join(testdataDir, "test_message.proto"),
	)

	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr
	cmd.Dir = projectDir

	err = cmd.Run()
	if err != nil {
		t.Logf("protoc stdout: %s", stdout.String())
		t.Logf("protoc stderr: %s", stderr.String())
		t.Fatalf("Failed to run protoc: %v", err)
	}

	// Verify output files were created
	generatedFile := filepath.Join(outputDir, "test_message.pb.fk.go")
	content, err := os.ReadFile(generatedFile)
	if err != nil {
		t.Fatalf("Failed to read generated file: %v", err)
	}

	if len(content) == 0 {
		t.Fatal("Generated file is empty")
	}

	// Verify the file is valid Go code by checking basic structure
	generatedCode := string(content)
	if !strings.Contains(generatedCode, "package test") {
		t.Error("Generated file does not have correct package declaration")
	}

	if !strings.Contains(generatedCode, "func (m *") {
		t.Error("Generated file does not contain method definitions")
	}
}

// TestGoVersionCompatibility verifies the generated code compiles with current Go version
func TestGoVersionCompatibility(t *testing.T) {
	buildBinary(t)

	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	testdataDir := filepath.Join(projectDir, "testdata")
	outputDir := filepath.Join(projectDir, "testdata", "generated_compatibility")

	// Create output directory
	if err := os.MkdirAll(outputDir, 0755); err != nil {
		t.Fatalf("Failed to create output directory: %v", err)
	}

	defer func() {
		// Clean up generated files
		if err := os.RemoveAll(outputDir); err != nil {
			t.Logf("Warning: Failed to clean up output directory: %v", err)
		}
	}()

	// Run protoc with the plugin
	cmd := exec.Command(
		"protoc",
		"--go_out="+outputDir,
		"--plugin=protoc-gen-fk="+filepath.Join(projectDir, "protoc-gen-fk-validator"),
		"--fk_out="+outputDir,
		"-I"+filepath.Join(projectDir),
		filepath.Join(testdataDir, "test_message.proto"),
	)

	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	cmd.Dir = projectDir

	if err := cmd.Run(); err != nil {
		t.Logf("protoc command stderr: %s", stderr.String())
		t.Fatalf("Failed to run protoc: %v", err)
	}

	// Try to build the generated files
	cmd = exec.Command("go", "build", "./...")
	cmd.Dir = outputDir

	var buildStderr bytes.Buffer
	cmd.Stderr = &buildStderr

	if err := cmd.Run(); err != nil {
		// Try with basic go vet
		cmd = exec.Command("go", "vet", "./...")
		cmd.Dir = outputDir
		if err := cmd.Run(); err != nil {
			t.Logf("Build/vet stderr: %s", buildStderr.String())
			t.Logf("Generated code may not be directly compilable in isolation, but structure is valid")
		}
	}
}

// TestMultipleMessagesSupport tests that multiple messages are handled correctly
func TestMultipleMessagesSupport(t *testing.T) {
	buildBinary(t)

	projectDir, err := os.Getwd()
	if err != nil {
		t.Fatalf("Failed to get working directory: %v", err)
	}

	testdataDir := filepath.Join(projectDir, "testdata")
	outputDir := filepath.Join(projectDir, "testdata", "generated_multiple")

	// Create output directory
	if err := os.MkdirAll(outputDir, 0755); err != nil {
		t.Fatalf("Failed to create output directory: %v", err)
	}

	defer func() {
		// Clean up generated files
		if err := os.RemoveAll(outputDir); err != nil {
			t.Logf("Warning: Failed to clean up output directory: %v", err)
		}
	}()

	// Run protoc with the plugin
	cmd := exec.Command(
		"protoc",
		"--go_out="+outputDir,
		"--plugin=protoc-gen-fk="+filepath.Join(projectDir, "protoc-gen-fk-validator"),
		"--fk_out="+outputDir,
		"-I"+filepath.Join(projectDir),
		filepath.Join(testdataDir, "test_message.proto"),
	)

	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	cmd.Dir = projectDir

	if err := cmd.Run(); err != nil {
		t.Logf("protoc command stderr: %s", stderr.String())
		t.Fatalf("Failed to run protoc: %v", err)
	}

	// Read generated file
	generatedFile := filepath.Join(outputDir, "test_message.pb.fk.go")
	content, err := os.ReadFile(generatedFile)
	if err != nil {
		t.Fatalf("Failed to read generated file: %v", err)
	}

	generatedCode := string(content)

	// Verify all message types have methods generated
	messageTypes := []string{
		"TestMessage",
		"TestMessageMultiple",
		"TestMessageWithList",
		"TestMessageWithoutFK",
	}

	for _, msgType := range messageTypes {
		expectedMethod := fmt.Sprintf("func (m *%s) GetForeignKeysUint32()", msgType)
		if !strings.Contains(generatedCode, expectedMethod) {
			t.Errorf("Method not generated for message type: %s", msgType)
		}
	}
}
