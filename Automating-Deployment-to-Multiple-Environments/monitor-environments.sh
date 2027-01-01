#!/bin/bash

ENVIRONMENTS=("dev" "staging" "prod")
PORTS=(8081 8082 8083)
CLUSTERS=("dev-cluster" "staging-cluster" "prod-cluster")

echo "Multi-Environment Status Report"
echo "==============================="
echo ""

for i in "${!ENVIRONMENTS[@]}"; do
    ENV="${ENVIRONMENTS[$i]}"
    PORT="${PORTS[$i]}"
    CLUSTER="${CLUSTERS[$i]}"
    CONTEXT="kind-${CLUSTER}"

    echo "Environment: $ENV"
    echo "Cluster: $CLUSTER"
    echo "Port: $PORT"

    if kind get clusters | grep -qx "$CLUSTER"; then
        echo "Cluster status: running"
    else
        echo "Cluster status: NOT running"
        echo ""
        continue
    fi

    TOTAL_PODS=$(kubectl get pods --context $CONTEXT -l app=multi-env-app --no-headers 2>/dev/null | wc -l)
    RUNNING_PODS=$(kubectl get pods --context $CONTEXT -l app=multi-env-app --no-headers 2>/dev/null | grep -c "Running" || true)
    echo "Pods: $RUNNING_PODS/$TOTAL_PODS running"

    if kubectl get service multi-env-app-service --context $CONTEXT > /dev/null 2>&1; then
        echo "Service: available"
    else
        echo "Service: NOT available"
    fi

    if curl -sf http://localhost:$PORT/health > /dev/null; then
        echo "Application health: healthy"
        curl -s http://localhost:$PORT/ | jq '.'
    else
        echo "Application health: NOT responding"
    fi

    echo ""
done
