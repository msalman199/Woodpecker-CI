#!/bin/bash
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}=== Woodpecker CI Pipeline Dashboard ===${NC}"
echo "Generated: $(date)"
echo ""

echo -e "${YELLOW}--- Service Status ---${NC}"
cd ~/woodpecker-lab
if docker compose ps | grep -q "running"; then
    echo -e "${GREEN}Woodpecker services are running${NC}"
else
    echo -e "${RED}Woodpecker services are not running${NC}"
    echo "Run: cd ~/woodpecker-lab && docker compose up -d"
fi
docker compose ps
echo ""

cd ~/sample-project
echo -e "${YELLOW}--- Pipeline Configuration Validity ---${NC}"
for f in .woodpecker/sequential.yml .woodpecker/parallel.yml; do
    if [ -f "$f" ]; then
        if python3 -c "import yaml; yaml.safe_load(open('$f'))" 2>/dev/null; then
            echo -e "${GREEN}Valid:${NC} $f"
        else
            echo -e "${RED}Invalid YAML:${NC} $f"
        fi
    else
        echo -e "${RED}Missing:${NC} $f"
    fi
done
echo ""

echo -e "${YELLOW}--- Execution Time Comparison ---${NC}"
python3 compare_pipelines.py
echo ""

echo -e "${GREEN}Dashboard report complete.${NC}"
