#!/usr/bin/env python3
import subprocess
import os
import sys

# Change to the project directory
project_dir = "/app/job-worker-4fff2b3c/protoc-gen-fk-validator"
os.chdir(project_dir)

print(f"Working directory: {os.getcwd()}")
print(f"Running: go mod tidy")
print("-" * 50)

try:
    # Run go mod tidy
    result = subprocess.run(
        ["go", "mod", "tidy"],
        cwd=project_dir,
        capture_output=True,
        text=True,
        timeout=60
    )

    print("STDOUT:")
    print(result.stdout if result.stdout else "(empty)")
    print()
    print("STDERR:")
    print(result.stderr if result.stderr else "(empty)")
    print()
    print(f"Return code: {result.returncode}")

    if result.returncode == 0:
        print("\n✓ go mod tidy completed successfully")
    else:
        print(f"\n✗ go mod tidy failed with return code {result.returncode}")
        sys.exit(result.returncode)

except subprocess.TimeoutExpired:
    print("ERROR: Command timed out after 60 seconds")
    sys.exit(1)
except FileNotFoundError:
    print("ERROR: 'go' command not found. Go may not be installed or not in PATH.")
    sys.exit(1)
except Exception as e:
    print(f"ERROR: {type(e).__name__}: {e}")
    sys.exit(1)
