package main

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

// DockerBuildTest represents a Docker build test
type DockerBuildTest struct {
	Name        string
	Description string
	TestFunc    func() error
}

// DockerBuildResult represents the result of a Docker build test
type DockerBuildResult struct {
	Test    string
	Passed  bool
	Error   string
	Message string
}

// TestDocker runs all Docker build tests
func TestDocker() {
	fmt.Println("================================================")
	fmt.Println("Docker Build Test for protoc-gen-fk-validator")
	fmt.Println("Testing Go 1.25 Docker image build")
	fmt.Println("================================================")
	fmt.Println()

	projectDir, err := os.Getwd()
	if err != nil {
		fmt.Fprintf(os.Stderr, "Error getting project directory: %v\n", err)
		os.Exit(1)
	}

	// Print environment info
	printDockerEnvironmentInfo()

	// Define Docker build tests
	tests := []DockerBuildTest{
		{
			Name:        "docker-installed",
			Description: "Check if Docker is installed",
			TestFunc: func() error {
				cmd := exec.Command("docker", "--version")
				output, err := cmd.Output()
				if err != nil {
					return fmt.Errorf("Docker is not installed or not in PATH")
				}
				fmt.Printf("  Docker version: %s", strings.TrimSpace(string(output)))
				return nil
			},
		},
		{
			Name:        "docker-daemon",
			Description: "Check if Docker daemon is running",
			TestFunc: func() error {
				cmd := exec.Command("docker", "ps")
				_, err := cmd.Output()
				if err != nil {
					return fmt.Errorf("Docker daemon is not running")
				}
				return nil
			},
		},
		{
			Name:        "dockerfile-exists",
			Description: "Check if Dockerfile exists",
			TestFunc: func() error {
				dockerfilePath := filepath.Join(projectDir, "Dockerfile")
				if fileExists(dockerfilePath) {
					fmt.Printf("  Dockerfile: %s\n", dockerfilePath)
					return nil
				}
				return fmt.Errorf("Dockerfile not found at %s", dockerfilePath)
			},
		},
		{
			Name:        "dockerfile-go-version",
			Description: "Verify Dockerfile uses Go 1.25",
			TestFunc: func() error {
				dockerfilePath := filepath.Join(projectDir, "Dockerfile")
				content, err := os.ReadFile(dockerfilePath)
				if err != nil {
					return fmt.Errorf("failed to read Dockerfile: %v", err)
				}
				dockerfileContent := string(content)
				if strings.Contains(dockerfileContent, "golang:1.25") {
					fmt.Println("  ✓ Dockerfile correctly specifies golang:1.25")
					return nil
				}
				return fmt.Errorf("Dockerfile does not specify golang:1.25")
			},
		},
		{
			Name:        "go-mod-exists",
			Description: "Check if go.mod exists",
			TestFunc: func() error {
				goModPath := filepath.Join(projectDir, "go.mod")
				if fileExists(goModPath) {
					fmt.Printf("  go.mod: %s\n", goModPath)
					return nil
				}
				return fmt.Errorf("go.mod not found")
			},
		},
		{
			Name:        "go-mod-version",
			Description: "Verify go.mod specifies Go 1.25",
			TestFunc: func() error {
				goModPath := filepath.Join(projectDir, "go.mod")
				content, err := os.ReadFile(goModPath)
				if err != nil {
					return fmt.Errorf("failed to read go.mod: %v", err)
				}
				goModContent := string(content)
				if strings.Contains(goModContent, "go 1.25") {
					fmt.Println("  ✓ go.mod correctly specifies Go 1.25")
					return nil
				}
				return fmt.Errorf("go.mod does not specify Go 1.25")
			},
		},
		{
			Name:        "main-go-exists",
			Description: "Check if main.go exists",
			TestFunc: func() error {
				mainPath := filepath.Join(projectDir, "main.go")
				if fileExists(mainPath) {
					fmt.Printf("  main.go: %s\n", mainPath)
					return nil
				}
				return fmt.Errorf("main.go not found")
			},
		},
		{
			Name:        "docker-build",
			Description: "Build Docker image with Go 1.25",
			TestFunc: func() error {
				cmd := exec.Command("docker", "build", "-t", "protoc-gen-fk-validator:test", ".")
				cmd.Dir = projectDir
				var stdout, stderr bytes.Buffer
				cmd.Stdout = &stdout
				cmd.Stderr = &stderr

				err := cmd.Run()
				if err != nil {
					return fmt.Errorf("Docker build failed: %v\n%s", err, stderr.String())
				}
				fmt.Println("  ✓ Docker image built successfully")
				return nil
			},
		},
		{
			Name:        "docker-image-exists",
			Description: "Verify Docker image was created",
			TestFunc: func() error {
				cmd := exec.Command("docker", "image", "inspect", "protoc-gen-fk-validator:test")
				err := cmd.Run()
				if err != nil {
					return fmt.Errorf("Docker image not found")
				}
				fmt.Println("  ✓ Docker image exists")
				return nil
			},
		},
		{
			Name:        "docker-binary-exists",
			Description: "Verify binary exists in Docker image",
			TestFunc: func() error {
				cmd := exec.Command("docker", "run", "--rm", "protoc-gen-fk-validator:test",
					"test", "-f", "/protoc-gen-fk-validator")
				var stdout, stderr bytes.Buffer
				cmd.Stdout = &stdout
				cmd.Stderr = &stderr

				err := cmd.Run()
				if err != nil {
					return fmt.Errorf("Binary not found in Docker image: %v", err)
				}
				fmt.Println("  ✓ Binary exists in Docker image")
				return nil
			},
		},
		{
			Name:        "docker-image-config",
			Description: "Verify Docker image configuration (entrypoint)",
			TestFunc: func() error {
				cmd := exec.Command("docker", "image", "inspect",
					"--format={{json .Config.Entrypoint}}",
					"protoc-gen-fk-validator:test")
				output, err := cmd.Output()
				if err != nil {
					return fmt.Errorf("failed to inspect image: %v", err)
				}
				outputStr := string(output)
				if strings.Contains(outputStr, "protoc-gen-fk-validator") {
					fmt.Printf("  Entrypoint: %s\n", strings.TrimSpace(outputStr))
					fmt.Println("  ✓ Correct entrypoint is set")
					return nil
				}
				return fmt.Errorf("entrypoint not correctly set in image")
			},
		},
		{
			Name:        "docker-cleanup",
			Description: "Clean up test Docker image",
			TestFunc: func() error {
				cmd := exec.Command("docker", "image", "rm", "protoc-gen-fk-validator:test")
				_ = cmd.Run() // Ignore errors in cleanup
				fmt.Println("  ✓ Test image cleaned up")
				return nil
			},
		},
	}

	// Run tests
	results := []DockerBuildResult{}
	passCount := 0
	failCount := 0

	for _, test := range tests {
		fmt.Printf("Running: %s... ", test.Name)
		err := test.TestFunc()

		result := DockerBuildResult{
			Test:   test.Name,
			Passed: err == nil,
			Error:  "",
		}

		if err != nil {
			result.Error = err.Error()
			fmt.Println("✗ FAILED")
			fmt.Printf("  Error: %s\n", err.Error())
			failCount++
		} else {
			fmt.Println("✓ PASSED")
			passCount++
		}

		results = append(results, result)
	}

	// Print summary
	fmt.Println()
	fmt.Println("================================================")
	fmt.Printf("Docker Build Test Results: %d passed, %d failed\n", passCount, failCount)
	fmt.Println("================================================")
	fmt.Println()

	// Print detailed results if any failed
	if failCount > 0 {
		fmt.Println("Failed Tests Details:")
		for _, result := range results {
			if !result.Passed {
				fmt.Printf("\n%s:\n", result.Test)
				if result.Error != "" {
					fmt.Printf("  Error: %s\n", result.Error)
				}
			}
		}
		os.Exit(1)
	}

	fmt.Println("✓ All Docker build tests passed!")
	fmt.Println()
	fmt.Println("Docker Build Test Summary:")
	fmt.Println("  Project: protoc-gen-fk-validator")
	fmt.Println("  Go Version: 1.25")
	fmt.Println("  Dockerfile: Successfully builds with Go 1.25")
	fmt.Println("  Binary: Correctly created in Docker image")
	fmt.Println("")
	fmt.Println("✓ Docker image build test completed successfully!")
	fmt.Println()

	os.Exit(0)
}

// printDockerEnvironmentInfo prints Docker environment information
func printDockerEnvironmentInfo() {
	fmt.Println("Docker Environment Information:")

	// Docker version
	cmd := exec.Command("docker", "--version")
	output, err := cmd.Output()
	if err == nil {
		fmt.Printf("  Docker: %s", strings.TrimSpace(string(output)))
	}

	// Check if Docker daemon is running
	cmd = exec.Command("docker", "ps")
	if err := cmd.Run(); err == nil {
		fmt.Println("  Daemon: Running")
	} else {
		fmt.Println("  Daemon: Not running")
	}

	// Docker info
	cmd = exec.Command("docker", "info", "--format={{.OSType}}/{{.Architecture}}")
	output, err = cmd.Output()
	if err == nil {
		fmt.Printf("  Platform: %s\n", strings.TrimSpace(string(output)))
	}

	fmt.Println()
	fmt.Println()
}

// fileExists checks if a file exists
func fileExists(path string) bool {
	_, err := os.Stat(path)
	return err == nil
}
