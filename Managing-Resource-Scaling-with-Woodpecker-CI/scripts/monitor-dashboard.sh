#!/bin/bash

# Resource Monitoring Dashboard for Woodpecker CI
REFRESH_INTERVAL=5
LOG_FILE="monitoring_$(date +%Y%m%d_%H%M%S).log"

display_header() {
    clear
    echo "========================================================"
    echo "    Woodpecker CI Resource Scaling Monitor"
    echo "========================================================"
    echo "Refresh Interval: ${REFRESH_INTERVAL}s | Log: $LOG_FILE"
    echo "Press Ctrl+C to exit"
    echo "========================================================"
    echo ""
}

get_woodpecker_stats() {
    echo "WOODPECKER CI STATUS:"
    echo "--------------------"

    if curl -s -f http://localhost:8000/healthz > /dev/null 2>&1; then
        echo "Server Status: RUNNING"
    else
        echo "Server Status: DOWN"
    fi

    AGENT_COUNT=$(docker ps --format '{{.Names}}' | grep -c woodpecker-agent)
    echo "Active Agents: $AGENT_COUNT"

    echo ""
    echo "CONTAINER RESOURCE USAGE:"
    echo "------------------------"
    docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}" | grep -E "NAME|woodpecker"

    echo ""
}

get_system_stats() {
    echo "SYSTEM RESOURCE USAGE:"
    echo "---------------------"

    local cpu_usage
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    echo "CPU Usage: ${cpu_usage}%"

    local memory_info=$(free | grep Mem)
    local total_mem=$(echo "$memory_info" | awk '{print $2}')
    local used_mem=$(echo "$memory_info" | awk '{print $3}')
    local memory_percent=$(echo "scale=1; $used_mem * 100 / $total_mem" | bc)
    local used_gb=$(echo "scale=1; $used_mem / 1024 / 1024" | bc)
    local total_gb=$(echo "scale=1; $total_mem / 1024 / 1024" | bc)
    echo "Memory Usage: ${memory_percent}% (${used_gb}GB / ${total_gb}GB)"

    local disk_usage=$(df -h / | awk 'NR==2 {print $5}')
    echo "Disk Usage: $disk_usage"

    local load_avg=$(uptime | awk -F'load average:' '{print $2}')
    echo "Load Average:${load_avg}"

    echo ""
}

get_docker_stats() {
    echo "DOCKER SYSTEM INFO:"
    echo "------------------"

    local running_containers=$(docker ps -q | wc -l)
    local total_containers=$(docker ps -aq | wc -l)
    local images_count=$(docker images -q | wc -l)

    echo "Running Containers: $running_containers"
    echo "Total Containers: $total_containers"
    echo "Images: $images_count"

    echo ""
    echo "Docker Disk Usage:"
    docker system df

    echo ""
}

log_metrics() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
    local memory_info=$(free | grep Mem)
    local total_mem=$(echo "$memory_info" | awk '{print $2}')
    local used_mem=$(echo "$memory_info" | awk '{print $3}')
    local memory_percent=$(echo "scale=1; $used_mem * 100 / $total_mem" | bc)
    local agent_count=$(docker ps --format '{{.Names}}' | grep -c woodpecker-agent)

    echo "${timestamp},cpu=${cpu_usage}%,memory=${memory_percent}%,agents=${agent_count}" >> "$LOG_FILE"
}

run_dashboard() {
    local cycles=${1:-3}
    for ((i=1; i<=cycles; i++)); do
        display_header
        get_woodpecker_stats
        get_system_stats
        get_docker_stats
        log_metrics
        sleep "$REFRESH_INTERVAL"
    done
    echo "Dashboard run complete. Metrics logged to $LOG_FILE"
}

case "$1" in
    run)
        run_dashboard "${2:-3}"
        ;;
    log-once)
        log_metrics
        echo "Logged one metrics entry to $LOG_FILE"
        cat "$LOG_FILE"
        ;;
    *)
        echo "Usage: $0 {run [cycles]|log-once}"
        exit 1
        ;;
esac
