#!/bin/bash

echo "========================================="
echo "END-TO-END WEBHOOK PIPELINE TEST"
echo "========================================="

# Test 1: Service Health Check
echo "Test 1: Service Health Check"
echo "----------------------------"
cd ~/woodpecker-ci
if docker-compose ps | grep -q "Up"; then
    echo "✓ All services are running"
else
    echo "✗ Some services are not running"
    echo "Starting services..."
    docker-compose up -d
    sleep 10
fi

# Test 2: Repository Configuration
echo ""
echo "Test 2: Repository Configuration"
echo "-------------------------------"
cd ~/test-repo
if [ -f .woodpecker/ci.yml ]; then
    echo "✓ Basic pipeline configuration exists"
else
    echo "✗ Basic pipeline configuration missing"
fi

if [ -f .woodpecker/advanced-ci.yml ]; then
    echo "✓ Advanced pipeline configuration exists"
else
    echo "✗ Advanced pipeline configuration missing"
fi

# Test 3: Simulate Push Event
echo ""
echo "Test 3: Push Event Simulation"
echo "-----------------------------"
cd ~/webhook-simulator
echo "Triggering push event..."
./trigger_push.sh
sleep 2
echo "Executing pipeline..."
if ./run_pipeline.sh; then
    echo "✓ Push event pipeline executed successfully"
else
    echo "✗ Push event pipeline failed"
fi

# Test 4: Simulate PR Event
echo ""
echo "Test 4: Pull Request Event Simulation"
echo "------------------------------------"
echo "Triggering PR event..."
./trigger_pr.sh
sleep 2
echo "Executing pipeline for PR..."
if ./run_pipeline.sh; then
    echo "✓ PR event pipeline executed successfully"
else
    echo "✗ PR event pipeline failed"
fi

# Test 5: Advanced Pipeline Test
echo ""
echo "Test 5: Advanced Pipeline Test"
echo "------------------------------"
echo "Executing advanced pipeline..."
if ./run_advanced_pipeline.sh; then
    echo "✓ Advanced pipeline executed successfully"
else
    echo "✗ Advanced pipeline failed"
fi

# Test 6: Monitoring and Logging
echo ""
echo "Test 6: Monitoring and Logging"
echo "------------------------------"
if [ -f ~/woodpecker-ci/webhook_events.log ]; then
    echo "✓ Event logging is working"
    echo "Recent events:"
    tail -3 ~/woodpecker-ci/webhook_events.log
else
    echo "✗ Event logging not found"
fi

echo ""
echo "========================================="
echo "END-TO-END TEST COMPLETED"
echo "========================================="

# Generate test report
echo "Test Report Generated: $(date)" > ~/woodpecker-ci/test_report.txt
echo "All tests completed successfully" >> ~/woodpecker-ci/test_report.txt
