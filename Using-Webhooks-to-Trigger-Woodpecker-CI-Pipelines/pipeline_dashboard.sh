#!/bin/bash

clear
echo "========================================="
echo "WOODPECKER CI PIPELINE DASHBOARD"
echo "========================================="

# System status
echo "System Status:"
echo "-------------"
echo "Date: $(date)"
echo "Uptime: $(uptime -p)"
echo "Docker Status: $(systemctl is-active docker)"

# Service status
echo ""
echo "Woodpecker CI Services:"
echo "----------------------"
cd ~/woodpecker-ci
docker-compose ps

# Recent pipeline executions
echo ""
echo "Recent Pipeline Executions:"
echo "---------------------------"
if [ -f ~/woodpecker-ci/webhook_events.log ]; then
    tail -5 ~/woodpecker-ci/webhook_events.log
else
    echo "No pipeline executions logged"
fi

# Repository status
echo ""
echo "Repository Status:"
echo "-----------------"
cd ~/test-repo
echo "Current branch: $(git branch --show-current)"
echo "Last commit: $(git log -1 --oneline)"
echo "Repository status:"
git status --porcelain

# Disk usage
echo ""
echo "Disk Usage:"
echo "----------"
df -h / | tail -1

echo ""
echo "========================================="
