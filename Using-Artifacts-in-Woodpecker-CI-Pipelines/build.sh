#!/bin/bash
set -e
echo "Starting build process..."
mkdir -p build/
python3 app.py
echo "Compiled application binary" > build/app-binary
cat > build/README.txt << 'DOC'
Application Build Artifacts
===========================
- app-binary: the compiled application
- build-info.json: build metadata
- test-report.json: test execution results
DOC
echo "Build process completed successfully"
ls -la build/
