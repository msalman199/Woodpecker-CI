#!/bin/bash

set -e

echo "Starting rollback process..."

if docker ps | grep -q app-blue && ! docker ps | grep -q app-green; then
    CURRENT_ENV="blue"
    ROLLBACK_ENV="green"
elif docker ps | grep -q app-green && ! docker ps | grep -q app-blue; then
    CURRENT_ENV="green"
    ROLLBACK_ENV="blue"
else
    echo "Cannot determine current environment for rollback"
    exit 1
fi

echo "Current environment: $CURRENT_ENV"
echo "Rolling back to: $ROLLBACK_ENV"

echo "Starting $ROLLBACK_ENV environment..."
docker-compose start app-$ROLLBACK_ENV

sleep 10

ROLLBACK_PORT=$([ "$ROLLBACK_ENV" = "blue" ] && echo "3001" || echo "3002")
echo "Performing health check on $ROLLBACK_ENV environment..."
for i in {1..30}; do
    if curl -f http://localhost:$ROLLBACK_PORT/health > /dev/null 2>&1; then
        echo "Health check passed!"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "Health check failed after 30 attempts"
        exit 1
    fi
    sleep 2
done

echo "Switching traffic back to $ROLLBACK_ENV environment..."
cp nginx-$ROLLBACK_ENV.conf nginx.conf
docker-compose restart nginx

sleep 5
echo "Verifying rollback..."
RESPONSE=$(curl -s http://localhost:8080/ | jq -r '.environment')
if [ "$RESPONSE" = "$ROLLBACK_ENV" ]; then
    echo "Rollback successful! Traffic switched to $ROLLBACK_ENV environment"
else
    echo "Rollback verification failed"
    exit 1
fi

echo "Stopping $CURRENT_ENV environment..."
docker-compose stop app-$CURRENT_ENV

echo "Rollback completed successfully!"
echo "Active environment: $ROLLBACK_ENV"
