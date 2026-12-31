#!/bin/bash
set -euo pipefail

echo "=== Local Secret Handling Validation ==="
echo

# Simulate the secrets Woodpecker would inject as environment variables
export DB_HOST="lab-db.internal"
export DB_USER="lab_app_user"
export DB_PASSWORD="Lab-Training-Passw0rd!"
export API_KEY="lab-dummy-api-key-0001"

echo "Step 1: Running application with simulated secrets"
OUTPUT=$(python3 app.py)
echo "$OUTPUT"
echo

echo "Step 2: Confirming sensitive values are not present in output"
FAIL=0
if echo "$OUTPUT" | grep -q "Lab-Training-Passw0rd!"; then
    echo "FAIL: DB_PASSWORD value leaked into output"
    FAIL=1
else
    echo "PASS: DB_PASSWORD not present in output"
fi

if echo "$OUTPUT" | grep -q "lab-dummy-api-key-0001"; then
    echo "FAIL: API_KEY value leaked into output"
    FAIL=1
else
    echo "PASS: API_KEY not present in output"
fi

echo
echo "Step 3: Confirming non-sensitive values ARE present (sanity check)"
if echo "$OUTPUT" | grep -q "lab-db.internal"; then
    echo "PASS: DB_HOST correctly passed through"
else
    echo "FAIL: DB_HOST missing from output"
    FAIL=1
fi

echo
if [[ "$FAIL" -eq 0 ]]; then
    echo "RESULT: All secret handling checks passed"
else
    echo "RESULT: One or more secret handling checks failed"
    exit 1
fi
