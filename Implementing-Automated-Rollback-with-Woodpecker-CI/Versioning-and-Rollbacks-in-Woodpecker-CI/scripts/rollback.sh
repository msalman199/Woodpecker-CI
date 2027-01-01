#!/bin/bash

ENVIRONMENT=$1
VERSION=$2

if [ -z "$ENVIRONMENT" ] || [ -z "$VERSION" ]; then
    echo "Error: Environment and version must be specified"
    exit 1
fi

echo "Executing rollback..."
echo "Environment: $ENVIRONMENT"
echo "Target version: $VERSION"

mkdir -p deployments/$ENVIRONMENT

cat > deployments/$ENVIRONMENT/current.json << JSON
{
  "version": "$VERSION",
  "environment": "$ENVIRONMENT",
  "timestamp": "$(date -Iseconds)",
  "status": "rolled-back"
}
JSON

if [ ! -f "deployments/$ENVIRONMENT/history.json" ]; then
    echo "[]" > deployments/$ENVIRONMENT/history.json
fi

TEMP_FILE=$(mktemp)
jq --arg v "$VERSION" --arg env "$ENVIRONMENT" --arg ts "$(date -Iseconds)" \
  '. += [{"version": $v, "environment": $env, "timestamp": $ts, "action": "rollback", "status": "completed"}]' \
  deployments/$ENVIRONMENT/history.json > "$TEMP_FILE" && mv "$TEMP_FILE" deployments/$ENVIRONMENT/history.json

echo "Rollback execution completed"
