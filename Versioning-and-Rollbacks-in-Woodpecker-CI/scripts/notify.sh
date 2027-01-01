#!/bin/bash

MESSAGE=$1

if [ -z "$MESSAGE" ]; then
    echo "Error: Message must be specified"
    exit 1
fi

echo "=== NOTIFICATION ==="
echo "Timestamp: $(date)"
echo "Message: $MESSAGE"
echo "==================="

mkdir -p logs
echo "$(date -Iseconds): $MESSAGE" >> logs/notifications.log

echo "Notification sent and logged"
