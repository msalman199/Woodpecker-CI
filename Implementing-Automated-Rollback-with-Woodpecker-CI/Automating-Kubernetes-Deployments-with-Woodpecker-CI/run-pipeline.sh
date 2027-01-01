#!/bin/bash
set -e

echo "=== Starting Woodpecker CI Pipeline Simulation ==="
echo "Commit SHA: $(git rev-parse HEAD)"

echo "=== Step 1: Building Docker Image ==="
docker build -t sample-app:$(git rev-parse HEAD) .
docker tag sample-app:$(git rev-parse HEAD) sample-app:latest
echo "Image built successfully"

echo "=== Step 2: Loading Image to Kind Cluster ==="
kind load docker-image sample-app:latest --name woodpecker-cluster
echo "Image loaded to kind cluster"

echo "=== Step 3: Deploying to Kubernetes ==="
export KUBECONFIG=~/.kube-woodpecker/config
kubectl get nodes
kubectl apply -f k8s-deployment.yaml
kubectl rollout status deployment/sample-app -n woodpecker-apps --timeout=300s
kubectl get pods -n woodpecker-apps -l app=sample-app
kubectl get services -n woodpecker-apps

echo "=== Step 4: Verifying Deployment ==="
sleep 15
kubectl get deployment sample-app -n woodpecker-apps
kubectl describe service sample-app-service -n woodpecker-apps

echo "=== Pipeline Completed Successfully ==="
