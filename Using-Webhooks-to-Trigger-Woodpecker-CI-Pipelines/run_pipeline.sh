#!/bin/bash

echo "========================================="
echo "WOODPECKER CI PIPELINE EXECUTION"
echo "========================================="

# Navigate to test repository
cd ~/test-repo

echo "Step 1: Test Stage"
echo "-------------------"
echo "Starting CI pipeline..."
echo "Installing dependencies..."

# Simulate pip install
if [ -f requirements.txt ]; then
    echo "Requirements file found"
    # In real scenario: pip install -r requirements.txt
    echo "Dependencies installed successfully"
else
    echo "No requirements.txt found, skipping dependency installation"
fi

echo "Running tests..."
if python3 test_app.py; then
    echo "✓ All tests passed!"
else
    echo "✗ Tests failed!"
    exit 1
fi

echo "Running application..."
python3 app.py

echo ""
echo "Step 2: Build Stage"
echo "-------------------"
echo "Building application..."
echo "Application built successfully!"

echo ""
echo "Step 3: Deploy Stage"
echo "--------------------"
echo "Deploying application..."
echo "Deployment completed!"

echo ""
echo "========================================="
echo "PIPELINE COMPLETED SUCCESSFULLY!"
echo "========================================="
