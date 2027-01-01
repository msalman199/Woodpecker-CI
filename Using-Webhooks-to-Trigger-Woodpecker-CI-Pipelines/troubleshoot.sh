#!/bin/bash

echo "Woodpecker CI Troubleshooting Tool"
echo "=================================="

# Check Docker
echo "1. Checking Docker installation..."
if command -v docker &> /dev/null; then
    echo "✓ Docker is installed: $(docker --version)"
    if systemctl is-active --quiet docker; then
        echo "✓ Docker service is running"
    else
        echo "✗ Docker service is not running"
        echo "  Fix: sudo systemctl start docker"
    fi
else
    echo "✗ Docker is not installed"
    echo "  Fix: sudo apt install docker.io"
fi

# Check Docker Compose
echo ""
echo "2. Checking Docker Compose..."
if command -v docker-compose &> /dev/null; then
    echo "✓ Docker Compose is installed: $(docker-compose --version)"
else
    echo "✗ Docker Compose is not installed"
    echo "  Fix: sudo apt install docker-compose"
fi

# Check Woodpecker services
echo ""
echo "3. Checking Woodpecker CI services..."
cd ~/woodpecker-ci
if [ -f docker-compose.yml ]; then
    echo "✓ Docker Compose configuration found"
    
    # Check if services are running
    if docker-compose ps | grep -q "Up"; then
        echo "✓ Woodpecker services are running"
    else
        echo "✗ Woodpecker services are not running"
        echo "  Fix: docker-compose up -d"
    fi
else
    echo "✗ Docker Compose configuration not found"
    echo "  Fix: Create docker-compose.yml file"
fi

# Check network connectivity
echo ""
echo "4. Checking network connectivity..."
if curl -s -o /dev/null -w "%{http_code}" http://localhost:8000 | grep -q "200\|302"; then
    echo "✓ Woodpecker server is accessible"
else
    echo "✗ Woodpecker server is not accessible"
    echo "  Fix: Check if services are running and ports are not blocked"
fi

# Check repository configuration
echo ""
echo "5. Checking repository configuration..."
cd ~/test-repo
if [ -d .woodpecker ]; then
    echo "✓ Woodpecker configuration directory found"
    if [ -f .woodpecker/ci.yml ] || [ -f .woodpecker/advanced-ci.yml ]; then
        echo "✓ Pipeline configuration found"
    else
        echo "✗ No pipeline configuration found"
        echo "  Fix: Create .woodpecker/ci.yml file"
    fi
else
    echo "✗ Woodpecker configuration directory not found"
    echo "  Fix: Create .woodpecker directory and configuration files"
fi

# Check Python environment
echo ""
echo "6. Checking Python environment..."
if command -v python3 &> /dev/null; then
    echo "✓ Python 3 is installed: $(python3 --version)"
else
    echo "✗ Python 3 is not installed"
    echo "  Fix: sudo apt install python3"
fi

echo ""
echo "Troubleshooting completed!"
