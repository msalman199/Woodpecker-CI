#!/bin/bash

clear
echo "=========================================="
echo "    Woodpecker CI Pipeline Dashboard     "
echo "=========================================="
echo

# Woodpecker Services Status
echo "🔧 Woodpecker Services:"
if systemctl is-active --quiet woodpecker-server; then
    echo "  ✅ Server: Running"
else
    echo "  ❌ Server: Stopped"
fi

if systemctl is-active --quiet woodpecker-agent; then
    echo "  ✅ Agent: Running"
else
    echo "  ❌ Agent: Stopped"
fi
echo

# Docker Status
echo "🐳 Docker Status:"
if systemctl is-active --quiet docker; then
    echo "  ✅ Docker: Running"
    echo "  📊 Images: $(docker images -q | wc -l) total"
    echo "  📦 Containers: $(docker ps -q | wc -l) running, $(docker ps -aq | wc -l) total"
else
    echo "  ❌ Docker: Stopped"
fi
echo

# Registry Status
echo "📚 Registry Status:"
if docker ps | grep -q local-registry; then
    echo "  ✅ Local Registry: Running on port 5000"
    CATALOG=$(curl -s http://localhost:5000/v2/_catalog 2>/dev/null)
    if [ $? -eq 0 ]; then
        echo "  📋 Repositories: $(echo $CATALOG | grep -o '"[^"]*"' | wc -l)"
    fi
else
    echo "  ❌ Local Registry: Stopped"
fi
echo

# Application Images
echo "🏗️  Built Images:"
docker images --format "  {{.Repository}}:{{.Tag}} ({{.Size}})" | grep woodpecker-docker-app
echo

# Recent Pipeline Activity (simulated)
echo "📈 Recent Activity:"
echo "  ⏰ Last build: $(date)"
echo "  🎯 Target: woodpecker-docker-app"
echo "  📝 Commit: $(cd ~/woodpecker-docker-lab && git rev-parse --short HEAD 2>/dev/null || echo 'N/A')"
echo

echo "=========================================="
echo "Dashboard updated: $(date)"
echo "=========================================="
