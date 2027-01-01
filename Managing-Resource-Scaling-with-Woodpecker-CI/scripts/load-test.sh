#!/bin/bash

# Load Testing Script for Woodpecker CI Resource Scaling
TEST_REPO_PATH="$HOME/woodpecker-scaling-lab/test-apps/scaling-demo"

simulate_light_load() {
    echo "Simulating light load scenario..."
    for i in {1..3}; do
        echo "Triggering light load commit $i..."
        cd "$TEST_REPO_PATH" || exit 1
        echo "# Light load test $i - $(date)" >> README.md
        git add README.md
        git commit -m "Light load test $i" --quiet
        sleep 5
    done
}

simulate_medium_load() {
    echo "Simulating medium load scenario..."
    for i in {1..6}; do
        echo "Triggering medium load commit $i..."
        cd "$TEST_REPO_PATH" || exit 1
        echo "# Medium load test $i - $(date)" >> README.md
        git add README.md
        git commit -m "Medium load test $i" --quiet
        sleep 3
    done
}

simulate_heavy_load() {
    echo "Simulating heavy load scenario..."
    for i in {1..10}; do
        echo "Triggering heavy load commit $i..."
        cd "$TEST_REPO_PATH" || exit 1
        echo "# Heavy load test $i - $(date)" >> README.md
        git add README.md
        git commit -m "Heavy load test $i" --quiet
        sleep 1
    done
}

case "$1" in
    light) simulate_light_load ;;
    medium) simulate_medium_load ;;
    heavy) simulate_heavy_load ;;
    *)
        echo "Usage: $0 {light|medium|heavy}"
        exit 1
        ;;
esac
