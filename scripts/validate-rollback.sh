#!/bin/bash

ENVIRONMENT=$1
VERSION=$2

if [ -z "$ENVIRONMENT" ] || [ -z "$VERSION" ]; then
    echo "Error: Environment and version must be specified"
    exit 1
fi

echo "Validating rollback request..."
echo "Environment: $ENVIRONMENT"
echo "Target version: $VERSION"

if [ ! -d "deployments/$ENVIRONMENT" ]; then
    echo "Error: Environment $ENVIRONMENT not found"
    exit 1
fi

if [ ! -f "deployments/$ENVIRONMENT/history.json" ]; then
    echo "Warning: No deployment history found, proceeding with rollback"
else
    if ! jq -e --arg v "$VERSION" 'any(.[]; .version == $v)' deployments/$ENVIRONMENT/history.json > /dev/null; then
        echo "Warning: Version $VERSION not found in deployment history"
    fi
fi

echo "Rollback validation completed successfully"
