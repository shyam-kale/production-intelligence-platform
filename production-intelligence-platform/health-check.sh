#!/usr/bin/env bash
# Health check script for Production Intelligence Platform

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "Production Intelligence Platform - Health Check"
echo "================================================"
echo ""

# Check if containers are running
echo "Checking Docker containers..."
if ! docker-compose ps | grep -q "Up"; then
    echo -e "${RED}✗ No containers running${NC}"
    echo "Run: docker-compose up -d"
    exit 1
fi

# Check MySQL
echo -n "MySQL: "
if docker-compose ps mysql | grep -q "healthy"; then
    echo -e "${GREEN}✓ Healthy${NC}"
else
    echo -e "${RED}✗ Unhealthy${NC}"
fi

# Check Backend
echo -n "Backend: "
if curl -sf http://localhost:8080/actuator/health > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Healthy${NC}"
else
    echo -e "${RED}✗ Unhealthy${NC}"
fi

# Check Frontend
echo -n "Frontend: "
if curl -sf http://localhost/ > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Healthy${NC}"
else
    echo -e "${RED}✗ Unhealthy${NC}"
fi

echo ""
echo "Access URLs:"
echo "  Frontend:  http://localhost"
echo "  Backend:   http://localhost:8080"
echo "  Health:    http://localhost:8080/actuator/health"
