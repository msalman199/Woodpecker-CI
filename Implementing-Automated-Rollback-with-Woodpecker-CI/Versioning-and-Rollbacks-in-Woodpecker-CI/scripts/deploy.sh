#!/bin/bash
set -e

ENVIRONMENT=$1
VERSION=$2

if [ -z "$ENVIRONMENT" ] || [ -z "$VERSION" ]; then
    echo "Usage: $0 <environment> <version>"
    exit 1
fi

echo "Deploying to $ENVIRONMENT environment"
echo "Version: $VERSION"
echo "Timestamp: $(date)"

mkdir -p deployments/$ENVIRONMENT

cat > deployments/$ENVIRONMENT/current.json << JSON
{
  "version": "$VERSION",
  "environment": "$ENVIRONMENT",
  "timestamp": "$(date -Iseconds)",
  "status": "deployed"
}
JSON

if [ ! -f "deployments/$ENVIRONMENT/history.json" ]; then
    echo "[]" > deployments/$ENVIRONMENT/history.json
fi

TEMP_FILE=$(mktemp)
jq --arg v "$VERSION" --arg env "$ENVIRONMENT" --arg ts "$(date -Iseconds)" \
  '. += [{"version": $v, "environment": $env, "timestamp": $ts, "action": "deploy", "status": "completed"}]' \
  deployments/$ENVIRONMENT/history.json > "$TEMP_FILE" && mv "$TEMP_FILE" deployments/$ENVIRONMENT/history.json

echo "Deployment completed successfully"
