#!/bin/bash

echo "=== Pipeline Failure Analysis Script ==="
echo "Analyzing failed pipelines and generating troubleshooting report..."

LOG_DIR="$HOME/woodpecker-monitoring-lab/logs"
REPORT_DIR="$HOME/woodpecker-monitoring-lab/reports"
WEBHOOK_LOG="$HOME/woodpecker-monitoring-lab/scripts/webhook.log"

mkdir -p "$REPORT_DIR"

analyze_docker_logs() {
    echo "--- Analyzing Docker Container Logs ---"

    echo "Woodpecker Server Logs (last 50 lines):"
    docker logs --tail 50 woodpecker-server 2>&1 | \
        grep -Ei "(error|fail)" || echo "No errors found in server logs"
    echo ""

    echo "Woodpecker Agent Logs (last 50 lines):"
    docker logs --tail 50 woodpecker-agent 2>&1 | \
        grep -Ei "(error|fail)" || echo "No errors found in agent logs"
    echo ""
}

analyze_webhook_logs() {
    echo "--- Analyzing Webhook Notifications ---"

    if [ -f "$WEBHOOK_LOG" ]; then
        local total_events
        total_events=$(wc -l < "$WEBHOOK_LOG")
        echo "Total webhook events recorded: $total_events"

        local success_count
        local failure_count
        success_count=$(grep -c '"status": *"success"' "$WEBHOOK_LOG" || true)
        failure_count=$(grep -c '"status": *"failure"' "$WEBHOOK_LOG" || true)

        echo "Success notifications: $success_count"
        echo "Failure notifications: $failure_count"
        echo ""

        echo "Most recent failure events:"
        grep '"status": *"failure"' "$WEBHOOK_LOG" | tail -n 5 || echo "No failure events found"
    else
        echo "No webhook log found at $WEBHOOK_LOG"
        echo "Make sure the webhook-receiver container is running and has received events."
    fi
    echo ""
}

generate_report() {
    local report_file="$REPORT_DIR/failure_analysis_$(date +%Y%m%d_%H%M%S).txt"

    {
        echo "Woodpecker CI Pipeline Failure Analysis Report"
        echo "Generated: $(date -Iseconds)"
        echo "================================================"
        echo ""
        analyze_docker_logs
        analyze_webhook_logs
        echo "--- Recommended Next Steps ---"
        echo "1. Cross-reference failure timestamps with docker logs to isolate the failing stage."
        echo "2. Check the security-scan and test-unit steps first, since they contain randomized failures."
        echo "3. Re-run the pipeline manually from the Woodpecker UI to confirm the failure is reproducible."
        echo "4. If failures cluster around resource usage, correlate with node-exporter metrics in Grafana."
    } > "$report_file"

    echo "Report generated at: $report_file"
}

analyze_docker_logs
analyze_webhook_logs
generate_report

echo "Pipeline failure analysis completed!"
