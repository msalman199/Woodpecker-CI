#!/usr/bin/env python3
"""Simple application that generates build artifacts."""
import json
import os
from datetime import datetime

def create_build_info():
    build_info = {
        "build_time": datetime.now().isoformat(),
        "version": "1.0.0",
        "environment": "production",
        "commit": os.environ.get("CI_COMMIT_SHA", "local"),
        "branch": os.environ.get("CI_COMMIT_BRANCH", "main")
    }
    with open("build-info.json", "w") as f:
        json.dump(build_info, f, indent=2)
    print("build-info.json created")

def create_test_report():
    test_report = {
        "total_tests": 10,
        "passed": 8,
        "failed": 2,
        "coverage": "85%",
        "timestamp": datetime.now().isoformat()
    }
    with open("test-report.json", "w") as f:
        json.dump(test_report, f, indent=2)
    print("test-report.json created")

if __name__ == "__main__":
    create_build_info()
    create_test_report()
    print("Application artifacts generated")
