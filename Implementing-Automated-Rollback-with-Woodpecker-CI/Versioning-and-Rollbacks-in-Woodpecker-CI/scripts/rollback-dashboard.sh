#!/bin/bash

ENVIRONMENT=${1:-"all"}

echo "=================================="
echo "    ROLLBACK DASHBOARD"
echo "=================================="
echo "Timestamp: $(date)"
echo "Environment: $ENVIRONMENT"
echo "=================================="

if [ "$ENVIRONMENT" = "all" ]; then
    ENVIRONMENTS=("production" "staging")
else
    ENVIRONMENTS=("$ENVIRONMENT")
fi

for env in "${ENVIRONMENTS[@]}"; do
    if [ -d "deployments/$env" ]; then
        echo ""
        echo "--- $env Environment ---"

        if [ -f "deployments/$env/current.json" ]; then
            echo "Current Deployment:"
            jq -r '"  Version: " + .version + " | Status: " + .status + " | Time: " + .timestamp' deployments/$env/current.json
        else
            echo "  No current deployment found"
        fi

        if [ -f "deployments/$env/history.json" ]; then
            echo ""
            echo "Recent Deployments:"
            jq -r '.[-5:] | reverse | .[] | "  " + .timestamp + " | " + .action + " | " + .version + " | " + .status' deployments/$env/history.json
        else
            echo "  No deployment history found"
        fi

        if [ -d "deployments/$env/backups" ]; then
            BACKUP_COUNT=$(ls deployments/$env/backups/ | wc -l)
            echo ""
            echo "Backups Available: $BACKUP_COUNT"
        else
            echo ""
            echo "Backups Available: 0"
        fi
    else
        echo ""
        echo "--- $env Environment ---"
        echo "  Environment not found"
    fi
done

echo ""
echo "--- Pipeline Information ---"
echo "Current Pipeline Version: $(git describe --tags --exact-match HEAD 2>/dev/null || echo 'No tag')"
echo "Available Pipeline Versions:"
git tag -l "v*" | sort -V | tail -5 | sed 's/^/  /'
