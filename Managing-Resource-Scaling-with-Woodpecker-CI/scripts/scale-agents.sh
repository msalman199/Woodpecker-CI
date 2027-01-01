#!/bin/bash

# Dynamic Agent Scaling Script for Woodpecker CI
# Monitors a simulated queue length and scales agents accordingly

MIN_AGENTS=2
MAX_AGENTS=6
SCALE_UP_THRESHOLD=5
SCALE_DOWN_THRESHOLD=1
CHECK_INTERVAL=30

get_queue_length() {
    # Simulated queue length (in production this would query the Woodpecker API)
    echo $((RANDOM % 11))
}

get_current_agent_count() {
    docker ps --format '{{.Names}}' | grep -c woodpecker-agent
}

scale_up() {
    local current_count=$1
    local new_count=$((current_count + 1))

    if [ "$new_count" -le "$MAX_AGENTS" ]; then
        echo "$(date): Scaling up to $new_count agents"

        cat >> docker-compose.yml << EOL

  woodpecker-agent-$new_count:
    image: woodpeckerci/woodpecker-agent:latest
    container_name: woodpecker-agent-$new_count
    depends_on:
      - woodpecker-server
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
    environment:
      - WOODPECKER_SERVER=woodpecker-server:9000
      - WOODPECKER_AGENT_SECRET=supersecretkey123
      - WOODPECKER_MAX_WORKFLOWS=4
      - WOODPECKER_HOSTNAME=agent-$new_count
    restart: unless-stopped
    networks:
      - woodpecker-network
EOL

        docker-compose up -d woodpecker-agent-$new_count
        echo "$(date): Agent $new_count started successfully"
    else
        echo "$(date): Maximum agent limit ($MAX_AGENTS) reached"
    fi
}

scale_down() {
    local current_count=$1

    if [ "$current_count" -gt "$MIN_AGENTS" ]; then
        echo "$(date): Scaling down from $current_count agents"
        docker-compose stop woodpecker-agent-$current_count
        docker-compose rm -f woodpecker-agent-$current_count
        echo "$(date): Agent $current_count stopped and removed"
    else
        echo "$(date): Minimum agent limit ($MIN_AGENTS) reached"
    fi
}

monitor_and_scale() {
    local iterations=${1:-5}
    for ((i=1; i<=iterations; i++)); do
        queue_length=$(get_queue_length)
        current_agents=$(get_current_agent_count)

        echo "$(date): Queue length: $queue_length, Current agents: $current_agents"

        if [ "$queue_length" -gt "$SCALE_UP_THRESHOLD" ] && [ "$current_agents" -lt "$MAX_AGENTS" ]; then
            scale_up "$current_agents"
        elif [ "$queue_length" -lt "$SCALE_DOWN_THRESHOLD" ] && [ "$current_agents" -gt "$MIN_AGENTS" ]; then
            scale_down "$current_agents"
        else
            echo "$(date): No scaling action needed"
        fi

        sleep "$CHECK_INTERVAL"
    done
}

case "$1" in
    start)
        echo "Starting agent scaling monitor for ${2:-5} cycles..."
        monitor_and_scale "${2:-5}"
        ;;
    status)
        echo "Current agent count: $(get_current_agent_count)"
        echo "Current queue length: $(get_queue_length)"
        ;;
    scale-up)
        current_agents=$(get_current_agent_count)
        scale_up "$current_agents"
        ;;
    scale-down)
        current_agents=$(get_current_agent_count)
        scale_down "$current_agents"
        ;;
    *)
        echo "Usage: $0 {start [cycles]|status|scale-up|scale-down}"
        exit 1
        ;;
esac
