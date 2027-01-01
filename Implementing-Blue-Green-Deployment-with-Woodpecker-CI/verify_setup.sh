#!/bin/bash

echo "Blue-Green Deployment Verification"
echo "=================================="

echo "1. Docker containers:"
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "2. Load Balancer health and identity:"
curl -s http://localhost:8080/health | jq '.'
curl -s http://localhost:8080/ | jq '.message, .version, .environment'

echo ""
echo "3. Individual environment checks:"
echo "  Blue:"
curl -s http://localhost:3001/health 2>/dev/null | jq '.' || echo "    Status: DOWN"
echo "  Green:"
curl -s http://localhost:3002/health 2>/dev/null | jq '.' || echo "    Status: DOWN"

echo ""
echo "4. Active Nginx upstream:"
docker exec nginx-lb grep -A 2 "upstream backend" /etc/nginx/nginx.conf

echo ""
echo "5. Pipeline definition present:"
test -f .woodpecker/pipeline.yml && echo "  .woodpecker/pipeline.yml: FOUND" || echo "  .woodpecker/pipeline.yml: MISSING"

echo ""
echo "Verification completed!"
