#!/bin/bash

CYCLES=${1:-5}
INTERVAL=${2:-5}

echo "Blue-Green Deployment Monitor"
echo "Running $CYCLES check cycles, ${INTERVAL}s apart"
echo "============================="

for cycle in $(seq 1 $CYCLES); do
    echo ""
    echo "Cycle $cycle/$CYCLES - $(date)"
    echo "-----------------------------"

    echo "Load Balancer (http://localhost:8080):"
    LB_RESPONSE=$(curl -s http://localhost:8080/health 2>/dev/null)
    if [ $? -eq 0 ] && [ -n "$LB_RESPONSE" ]; then
        echo "  Status: UP"
        echo "  Environment: $(echo "$LB_RESPONSE" | jq -r '.environment')"
        echo "  Version: $(echo "$LB_RESPONSE" | jq -r '.version')"
    else
        echo "  Status: DOWN"
    fi

    echo "Blue Environment (http://localhost:3001):"
    BLUE_RESPONSE=$(curl -s http://localhost:3001/health 2>/dev/null)
    if [ $? -eq 0 ] && [ -n "$BLUE_RESPONSE" ]; then
        echo "  Status: UP"
        echo "  Version: $(echo "$BLUE_RESPONSE" | jq -r '.version')"
    else
        echo "  Status: DOWN"
    fi

    echo "Green Environment (http://localhost:3002):"
    GREEN_RESPONSE=$(curl -s http://localhost:3002/health 2>/dev/null)
    if [ $? -eq 0 ] && [ -n "$GREEN_RESPONSE" ]; then
        echo "  Status: UP"
        echo "  Version: $(echo "$GREEN_RESPONSE" | jq -r '.version')"
    else
        echo "  Status: DOWN"
    fi

    echo "Running Containers:"
    docker ps --format "table {{.Names}}\t{{.Status}}" | grep -E "(app-|nginx-)" || true

    if [ $cycle -lt $CYCLES ]; then
        sleep $INTERVAL
    fi
done

echo ""
echo "Monitoring complete after $CYCLES cycles."
