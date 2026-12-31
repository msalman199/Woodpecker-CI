#!/bin/bash

echo "Validating Woodpecker CI Pipeline Configuration..."

# Check if .woodpecker.yml exists
if [ ! -f ".woodpecker.yml" ]; then
    echo "Error: .woodpecker.yml file not found!"
    exit 1
fi

# Basic YAML syntax validation
if command -v python3 &> /dev/null; then
    python3 -c "
import yaml
import sys

try:
    with open('.woodpecker.yml', 'r') as file:
        yaml.safe_load(file)
    print('✓ YAML syntax is valid')
except yaml.YAMLError as e:
    print(f'✗ YAML syntax error: {e}')
    sys.exit(1)
"
else
    echo "Python3 not available for YAML validation"
fi

# Check required sections
echo "Checking pipeline structure..."

if grep -q "steps:" .woodpecker.yml; then
    echo "✓ Steps section found"
else
    echo "✗ Steps section missing"
fi

if grep -q "docker-build:" .woodpecker.yml; then
    echo "✓ Docker build step found"
else
    echo "✗ Docker build step missing"
fi

if grep -q "plugins/docker" .woodpecker.yml; then
    echo "✓ Docker plugin configured"
else
    echo "✗ Docker plugin not configured"
fi

echo "Pipeline validation completed!"
