package main

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
)

// BuildTest represents a build verification test
type BuildTest struct {
	Name        string
	Description string
	Command     string
	Args        []string
	ExpectError bool
}

// TestResult represents the result of a build test
type TestResult struct {
	Test    string
	Passed  bool
	Error   string
	Output  string
	Duration string
}

// RunTests executes all build verification tests
func main() {
	fmt.Println("================================================")
	fmt.Println("Build Verification Tests for protoc-gen-fk-validator")
	fmt.Println("================================================")
	fmt.Println()

	// Get project directory
	projectDir, err := os.Getwd()
	if err != nil {
		fmt.Fprintf(os.Stderr, "Error getting project directory: %v\n", err)
		os.Exit(1)
	}

	// Print environment info
	printEnvironmentInfo()

	// Define tests
	tests := []BuildTest{
		{
			Name:        "go-version",
			Description: "Check Go version",
			Command:     "go",
			Args:        []string{"version"},
			ExpectError: false,
		},
		{
			Name:        "go-env",
			Description: "Check Go environment",
			Command:     "go",
			Args:        []string{"env", "GO111MODULE"},
			ExpectError: false,
		},
		{
			Name:        "mod-download",
			Description: "Download dependencies",
			Command:     "go",
			Args:        []string{"mod", "download"},
			ExpectError: false,
		},
		{
			Name:        "mod-verify",
			Description: "Verify module integrity",
			Command:     "go",
			Args:        []string{"mod", "verify"},
			ExpectError: false,
		},
		{
			Name:        "go-vet",
			Description: "Run code quality checks",
			Command:     "go",
			Args:        []string{"vet", "./..."},
			ExpectError: false,
		},
		{
			Name:        "go-build",
			Description: "Build binary",
			Command:     "go",
			Args:        []string{"build", "-o", "protoc-gen-fk-validator"},
			ExpectError: false,
		},
		{
			Name:        "binary-exists",
			Description: "Verify binary exists",
			Command:     "test",
			Args:        []string{"-f", "protoc-gen-fk-validator"},
			ExpectError: false,
		},
	}

	// Run tests
	results := []TestResult{}
	passCount := 0
	failCount := 0

	for _, test := range tests {
		fmt.Printf("Running: %s... ", test.Name)
		result := runTest(test, projectDir)
		results = append(results, result)

		if result.Passed {
			fmt.Println("✓ PASSED")
			passCount++
		} else {
			fmt.Println("✗ FAILED")
			failCount++
			if result.Error != "" {
				fmt.Printf("  Error: %s\n", result.Error)
			}
		}
	}

	// Print summary
	fmt.Println()
	fmt.Println("================================================")
	fmt.Printf("Test Results: %d passed, %d failed\n", passCount, failCount)
	fmt.Println("================================================")
	fmt.Println()

	// Print detailed results
	if failCount > 0 {
		fmt.Println("Failed Tests Details:")
		for _, result := range results {
			if !result.Passed {
				fmt.Printf("\n%s:\n", result.Test)
				if result.Error != "" {
					fmt.Printf("  Error: %s\n", result.Error)
				}
				if result.Output != "" {
					fmt.Printf("  Output: %s\n", result.Output)
				}
			}
		}
		os.Exit(1)
	}

	fmt.Println("✓ All build verification tests passed!")
	fmt.Println()

	// Print build info
	if fileExists("protoc-gen-fk-validator") {
		fmt.Println("Binary Information:")
		info, err := os.Stat("protoc-gen-fk-validator")
		if err == nil {
			fmt.Printf("  Name: protoc-gen-fk-validator\n")
			fmt.Printf("  Size: %d bytes\n", info.Size())
			fmt.Printf("  Mode: %o\n", info.Mode())
		}
	}

	os.Exit(0)
}

// runTest executes a single build test
func runTest(test BuildTest, projectDir string) TestResult {
	result := TestResult{
		Test: test.Name,
	}

	// Special handling for test command
	if test.Command == "test" {
		// Check if binary exists
		if len(test.Args) > 1 && test.Args[0] == "-f" {
			binPath := filepath.Join(projectDir, test.Args[1])
			if fileExists(binPath) {
				result.Passed = true
			} else {
				result.Passed = false
				result.Error = fmt.Sprintf("Binary not found: %s", binPath)
			}
		}
		return result
	}

	// Create command
	cmd := exec.Command(test.Command, test.Args...)
	cmd.Dir = projectDir

	// Capture output
	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr

	// Run command
	err := cmd.Run()

	// Check result
	if err != nil {
		if !test.ExpectError {
			result.Passed = false
			result.Error = err.Error()
			result.Output = stderr.String()
		} else {
			result.Passed = true
		}
	} else {
		if test.ExpectError {
			result.Passed = false
			result.Error = "Expected error but command succeeded"
		} else {
			result.Passed = true
			result.Output = stdout.String()
		}
	}

	return result
}

// printEnvironmentInfo prints environment information
func printEnvironmentInfo() {
	fmt.Println("Environment Information:")
	fmt.Printf("  OS: %s\n", runtime.GOOS)
	fmt.Printf("  Architecture: %s\n", runtime.GOARCH)
	fmt.Printf("  Go Version: %s\n", runtime.Version())

	// Try to get detailed Go version
	cmd := exec.Command("go", "version")
	output, err := cmd.Output()
	if err == nil {
		fmt.Printf("  Detailed: %s", strings.TrimSpace(string(output)))
	}

	fmt.Println()
	fmt.Println()
}

// fileExists checks if a file exists
func fileExists(path string) bool {
	_, err := os.Stat(path)
	return err == nil
}
