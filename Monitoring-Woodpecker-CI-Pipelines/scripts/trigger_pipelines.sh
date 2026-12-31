#!/bin/bash

echo "=== Pipeline Execution and Monitoring Script ==="

PROJECT_DIR="$HOME/woodpecker-monitoring-lab/sample-project"
LOG_DIR="$HOME/woodpecker-monitoring-lab/logs"

mkdir -p "$LOG_DIR"

trigger_pipeline() {
    local run_number=$1
    echo "--- Triggering Pipeline Run #$run_number ---"

    cd "$PROJECT_DIR"
    echo "# Pipeline run $run_number - $(date)" >> README.md
    git add README.md
    git commit -m "Trigger pipeline run #$run_number"

    echo "$(date -Iseconds): Pipeline run #$run_number triggered" >> "$LOG_DIR/pipeline_triggers.log"
    echo "Pipeline run #$run_number triggered successfully"
    echo ""
}

monitor_pipelines() {
    echo "=== Monitoring Pipeline Execution ==="

    echo "Active Woodpecker containers:"
    docker ps --filter "name=woodpecker" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    echo ""

    if [ -f "$HOME/woodpecker-monitoring-lab/scripts/webhook.log" ]; then
        echo "Recent webhook notifications:"
        tail -n 10 "$HOME/woodpecker-monitoring-lab/scripts/webhook.log" | \
            jq -r '.timestamp + " - " + (.data.status // "unknown")'
        echo ""
    fi

    echo "System resource usage:"
    echo "CPU: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)% used"
    echo "Memory: $(free | grep Mem | awk '{printf("%.1f%% used\n", $3/$2 * 100.0)}')"
    echo "Disk: $(df -h / | awk 'NR==2{printf "%s used\n", $5}')"
    echo ""
}

echo "Starting pipeline monitoring demonstration..."
echo ""

for i in 1 2 3 4 5; do
    trigger_pipeline $i
    sleep 5
done

echo "All pipeline runs triggered. Monitoring execution..."
echo ""

for i in 1 2 3; do
    monitor_pipelines
    sleep 15
done

echo "Pipeline monitoring demonstration completed!"
