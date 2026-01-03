#!/bin/bash
# Check health of monitoring stack

set -euo pipefail

check_service() {
    local service=$1
    local url=$2
    
    if curl -sf "$url" > /dev/null 2>&1; then
        echo "[OK] $service is healthy"
        return 0
    else
        echo "[FAIL] $service is unhealthy"
        return 1
    fi
}

echo "Checking monitoring stack health..."
echo "======================================"

check_service "Prometheus" "http://localhost:9090/-/healthy"
check_service "Grafana" "http://localhost:3000/api/health"
check_service "Loki" "http://localhost:3100/ready"
check_service "Alertmanager" "http://localhost:9093/-/healthy"
check_service "Node Exporter" "http://localhost:9100/metrics"

echo "======================================"
echo "Docker container status:"
docker-compose ps
