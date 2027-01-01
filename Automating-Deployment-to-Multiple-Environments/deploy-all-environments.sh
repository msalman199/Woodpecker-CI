#!/bin/bash
set -e

ENVIRONMENTS=("dev" "staging" "prod")
PORTS=(8081 8082 8083)
CLUSTERS=("dev-cluster" "staging-cluster" "prod-cluster")

echo "Starting multi-environment deployment..."

for i in "${!ENVIRONMENTS[@]}"; do
    ENV="${ENVIRONMENTS[$i]}"
    PORT="${PORTS[$i]}"
    CLUSTER="${CLUSTERS[$i]}"
    CONTEXT="kind-${CLUSTER}"

    echo "========================================="
    echo "Deploying to $ENV environment..."
    echo "========================================="

    docker build -t multi-env-app:$ENV .
    kind load docker-image multi-env-app:$ENV --name $CLUSTER
    kubectl apply -f k8s-manifests/$ENV/deployment.yaml --context $CONTEXT
    kubectl rollout status deployment/multi-env-app --context $CONTEXT --timeout=300s

    echo "Waiting for $ENV service to respond on port $PORT..."
    READY=false
    for attempt in $(seq 1 10); do
        if curl -sf http://localhost:$PORT/health > /dev/null; then
            echo "$ENV environment is healthy!"
            READY=true
            break
        fi
        echo "Attempt $attempt: $ENV not ready yet, retrying..."
        sleep 5
    done

    if [ "$READY" = false ]; then
        echo "ERROR: $ENV environment did not become healthy in time"
        exit 1
    fi

    echo "$ENV deployment completed!"
    echo ""
done

echo "All environments deployed successfully!"
