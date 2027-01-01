#!/bin/bash
set -e

echo "=== Woodpecker CI Pipeline Simulation ==="
echo "Starting pipeline execution at $(date)"
echo

cd ~/sample-app

echo "--- Step: test ---"
docker run --rm -v "$(pwd)":/app -w /app node:22-alpine sh -c "npm ci && npm test"
echo "Step 'test' completed successfully"
echo

echo "--- Step: coverage ---"
docker run --rm -v "$(pwd)":/app -w /app node:22-alpine sh -c "npm ci && npm run test:coverage"
echo "Step 'coverage' completed successfully"
echo

echo "--- Step: notify ---"
docker run --rm alpine:3.22 sh -c "echo 'Pipeline completed successfully'; date"
echo

echo "=== Pipeline Execution Summary ==="
echo "test: PASSED"
echo "coverage: PASSED"
echo "notify: PASSED"
echo "Pipeline finished at $(date)"
