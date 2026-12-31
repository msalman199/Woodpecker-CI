#!/bin/bash
set -e

echo "=== Starting Woodpecker CI Pipeline v2.0 ==="
COMMIT_SHA=$(git rev-parse HEAD)
echo "Commit SHA: $COMMIT_SHA"

echo "=== Step 1: Building Updated Docker Image ==="
docker build -t sample-app:$COMMIT_SHA .
docker tag sample-app:$COMMIT_SHA sample-app:latest

echo "=== Step 2: Loading Updated Image to Kind Cluster ==="
kind load docker-image sample-app:latest --name woodpecker-cluster

echo "=== Step 3: Deploying Updated Version to Kubernetes ==="
export KUBECONFIG=~/.kube-woodpecker/config
echo "Current deployment status:"
kubectl get deployment sample-app -n woodpecker-apps

kubectl apply -f k8s-deployment.yaml

echo "Monitoring rolling update..."
kubectl rollout status deployment/sample-app -n woodpecker-apps --timeout=300s

echo "Updated deployment status:"
kubectl get deployment sample-app -n woodpecker-apps
kubectl get pods -n woodpecker-apps -l app=sample-app

echo "=== Step 4: Verifying Updated Deployment ==="
sleep 20
kubectl get pods -n woodpecker-apps -l app=sample-app -o wide

kubectl port-forward service/sample-app-service 8083:80 -n woodpecker-apps &
PORT_FORWARD_PID=$!
sleep 5

echo "Testing updated application..."
curl -s http://localhost:8083 | grep -E "(Version|Updated)"

kill $PORT_FORWARD_PID 2>/dev/null

echo "=== Updated Pipeline Completed Successfully ==="
