#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <environment> [revision]"
    echo "Environments: dev, staging, prod"
    echo "If [revision] is omitted, rolls back to the immediately previous revision."
    exit 1
fi

ENVIRONMENT="$1"
REVISION="$2"
CLUSTER="${ENVIRONMENT}-cluster"
CONTEXT="kind-${CLUSTER}"

echo "Deployment history for $ENVIRONMENT (context: $CONTEXT):"
kubectl rollout history deployment/multi-env-app --context $CONTEXT

echo ""
echo "Rolling back deployment in $ENVIRONMENT environment..."

if [ -n "$REVISION" ]; then
    kubectl rollout undo deployment/multi-env-app --context $CONTEXT --to-revision=$REVISION
else
    kubectl rollout undo deployment/multi-env-app --context $CONTEXT
fi

echo "Waiting for rollback to complete..."
kubectl rollout status deployment/multi-env-app --context $CONTEXT --timeout=300s

echo "Rollback completed. Current deployment image:"
kubectl get deployment multi-env-app --context $CONTEXT -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="APP_VERSION")].value}'
echo ""
