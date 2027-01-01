#!/bin/bash

set -e

VERSION=${1:-$(date +%Y%m%d-%H%M%S)}
CURRENT_ENV=""
TARGET_ENV=""

echo "Starting blue-green deployment with version: $VERSION"

# Determine current active environment
if docker ps | grep -q app-blue && ! docker ps | grep -q app-green; then
    CURRENT_ENV="blue"
    TARGET_ENV="green"
    TARGET_PORT=3002
elif docker ps | grep -q app-green && ! docker ps | grep -q app-blue; then
    CURRENT_ENV="green"
    TARGET_ENV="blue"
    TARGET_PORT=3001
else
    echo "Both or neither environments are active. Defaulting current=blue, target=green."
    CURRENT_ENV="blue"
    TARGET_ENV="green"
    TARGET_PORT=3002
fi

echo "Current environment: $CURRENT_ENV"
echo "Target environment: $TARGET_ENV"

echo "Building application version $VERSION..."
docker build -t blue-green-app:$VERSION .

echo "Deploying to $TARGET_ENV environment..."
docker-compose stop app-$TARGET_ENV 2>/dev/null || true
docker-compose rm -f app-$TARGET_ENV 2>/dev/null || true

APP_VERSION=$VERSION docker-compose up -d app-$TARGET_ENV

echo "Waiting for $TARGET_ENV environment to be ready..."
sleep 10

echo "Performing health check on $TARGET_ENV environment..."
for i in {1..30}; do
    if curl -f http://localhost:$TARGET_PORT/health > /dev/null 2>&1; then
        echo "Health check passed!"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "Health check failed after 30 attempts"
        exit 1
    fi
    sleep 2
done

echo "Switching traffic to $TARGET_ENV environment..."
cp nginx-$TARGET_ENV.conf nginx.conf
docker-compose restart nginx

sleep 5
echo "Verifying traffic switch..."
RESPONSE=$(curl -s http://localhost:8080/ | jq -r '.environment')
if [ "$RESPONSE" = "$TARGET_ENV" ]; then
    echo "Traffic successfully switched to $TARGET_ENV environment"
else
    echo "Traffic switch verification failed"
    exit 1
fi

echo "Stopping old $CURRENT_ENV environment..."
docker-compose stop app-$CURRENT_ENV

echo "Blue-green deployment completed successfully!"
echo "Active environment: $TARGET_ENV"
echo "Application version: $VERSION"
