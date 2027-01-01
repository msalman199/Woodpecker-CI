#!/bin/bash

ENVIRONMENT=$1
EXPECTED_VERSION=$2

if [ -z "$ENVIRONMENT" ] || [ -z "$EXPECTED_VERSION" ]; then
    echo "Error: Environment and expected version must be specified"
    exit 1
fi

echo "Verifying deployment..."
echo "Environment: $ENVIRONMENT"
echo "Expected version: $EXPECTED_VERSION"

if [ -f "deployments/$ENVIRONMENT/current.json" ]; then
    CURRENT_VERSION=$(jq -r '.version' deployments/$ENVIRONMENT/current.json)

    if [ "$CURRENT_VERSION" = "$EXPECTED_VERSION" ]; then
        echo "Verification successful: Current version ($CURRENT_VERSION) matches expected version ($EXPECTED_VERSION)"
        exit 0
    else
        echo "Verification failed: Current version ($CURRENT_VERSION) does not match expected version ($EXPECTED_VERSION)"
        exit 1
    fi
else
    echo "Verification failed: No current deployment found"
    exit 1
fi
