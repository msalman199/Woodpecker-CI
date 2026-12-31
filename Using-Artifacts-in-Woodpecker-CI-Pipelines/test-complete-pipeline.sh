#!/bin/bash
set -e

WORKDIR=$(pwd)
STAGING="$WORKDIR/.artifact-staging"
LOG="$WORKDIR/pipeline-run.log"

pass_count=0
fail_count=0

log() { echo "$1" | tee -a "$LOG"; }

# restore_artifacts copies only previously staged artifact paths into the
# current job workspace, mimicking Woodpecker's real behavior.
restore_artifacts() {
    if [ -d "$STAGING" ] && [ "$(ls -A "$STAGING" 2>/dev/null)" ]; then
        cp -r "$STAGING"/* "$WORKDIR"/ 2>/dev/null || true
    fi
}

# stage_artifacts copies the given paths (space separated glob-safe list)
# out of the workspace into the staging area for the NEXT job to consume.
stage_artifacts() {
    mkdir -p "$STAGING"
    for pattern in "$@"; do
        for f in $pattern; do
            if [ -e "$f" ]; then
                mkdir -p "$STAGING/$(dirname "$f")"
                cp -r "$f" "$STAGING/$f" 2>/dev/null || cp -r "$f" "$STAGING/$(dirname "$f")/"
            fi
        done
    done
}

check() {
    local description="$1"
    local path="$2"
    if [ -e "$path" ]; then
        log "  PASS: $description ($path present)"
        pass_count=$((pass_count+1))
    else
        log "  FAIL: $description ($path missing)"
        fail_count=$((fail_count+1))
    fi
}

echo "=== COMPLETE PIPELINE SIMULATION ===" | tee "$LOG"
log "Cleaning up previous run artifacts..."
rm -rf artifacts/ build/ final-package/ deployment-logs/ "$STAGING"
rm -f *.json *.tar.gz "$LOG"
touch "$LOG"

# ---------- Job 1: prepare ----------
log ""
log "Running JOB 1: prepare"
python3 app.py >> "$LOG" 2>&1
mkdir -p artifacts/source
cp *.json artifacts/source/
cp app.py build.sh artifacts/source/
check "prepare produced build-info.json" "build-info.json"
check "prepare produced artifacts/source dir" "artifacts/source/build-info.json"
stage_artifacts "artifacts/source" "build-info.json" "test-report.json"

# ---------- Job 2: build ----------
log ""
log "Running JOB 2: build"
rm -f *.json ; rm -rf artifacts   # simulate a clean isolated workspace
restore_artifacts
check "build received prepare's artifacts/source" "artifacts/source/build-info.json"
chmod +x build.sh
./build.sh >> "$LOG" 2>&1
mkdir -p artifacts/build
cp -r build/* artifacts/build/
cp *.json artifacts/build/
check "build produced build/app-binary" "build/app-binary"
check "build produced artifacts/build/build-info.json" "artifacts/build/build-info.json"
stage_artifacts "artifacts/build" "build"

# ---------- Job 3: test ----------
log ""
log "Running JOB 3: test"
rm -rf artifacts build *.json
restore_artifacts
check "test received build's artifacts/build" "artifacts/build/build-info.json"
mkdir -p artifacts/test
python3 -c "
import json, os
d = json.load(open('artifacts/build/build-info.json'))
r = {'unit_tests': {'passed': 15, 'failed': 0}, 'coverage': '92%', 'tested_version': d['version']}
os.makedirs('artifacts/test', exist_ok=True)
json.dump(r, open('artifacts/test/test-results.json', 'w'), indent=2)
" >> "$LOG" 2>&1
check "test produced artifacts/test/test-results.json" "artifacts/test/test-results.json"
stage_artifacts "artifacts/test"

# ---------- Job 4: security-scan ----------
log ""
log "Running JOB 4: security-scan"
rm -rf artifacts build
restore_artifacts
check "security-scan received test's artifacts/test" "artifacts/test/test-results.json"
mkdir -p artifacts/security
python3 -c "
import json, os
r = {'critical': 0, 'high': 1, 'medium': 3, 'low': 5, 'status': 'passed_with_warnings'}
os.makedirs('artifacts/security', exist_ok=True)
json.dump(r, open('artifacts/security/security-report.json', 'w'), indent=2)
" >> "$LOG" 2>&1
check "security-scan produced artifacts/security/security-report.json" "artifacts/security/security-report.json"
stage_artifacts "artifacts/security"

# ---------- Job 5: package ----------
log ""
log "Running JOB 5: package"
restore_artifacts
check "package sees artifacts/source from job 1" "artifacts/source/build-info.json"
check "package sees artifacts/test from job 3" "artifacts/test/test-results.json"
check "package sees artifacts/security from job 4" "artifacts/security/security-report.json"
mkdir -p final-package
cp -r artifacts/* final-package/ 2>/dev/null || true
find final-package -type f > final-package/MANIFEST.txt
tar -czf complete-application.tar.gz final-package/
check "package produced complete-application.tar.gz" "complete-application.tar.gz"
stage_artifacts "complete-application.tar.gz" "final-package"

# ---------- Job 6: deploy ----------
log ""
log "Running JOB 6: deploy"
rm -rf artifacts final-package
restore_artifacts
check "deploy received package's tarball" "complete-application.tar.gz"
tar -xzf complete-application.tar.gz
mkdir -p deployment-logs
echo "Deployment completed at $(date)" > deployment-logs/deploy.log
check "deploy produced deployment-logs/deploy.log" "deployment-logs/deploy.log"

log ""
log "=== PIPELINE SUMMARY ==="
log "Checks passed: $pass_count"
log "Checks failed: $fail_count"

if [ "$fail_count" -eq 0 ]; then
    log "RESULT: ALL ARTIFACTS PASSED CORRECTLY ACROSS ALL 6 JOBS"
    exit 0
else
    log "RESULT: ARTIFACT PASSING FAILURES DETECTED"
    exit 1
fi
