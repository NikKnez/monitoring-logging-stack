#!/bin/bash
# Backup monitoring stack data

set -euo pipefail

BACKUP_DIR="./backups"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_FILE="$BACKUP_DIR/monitoring-backup-$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "Creating backup..."

# Stop containers
docker-compose stop

# Create backup
tar -czf "$BACKUP_FILE" \
  prometheus/prometheus.yml \
  prometheus/rules/ \
  grafana/dashboards/ \
  loki/loki-config.yml \
  alertmanager/alertmanager.yml

echo "Backup created: $BACKUP_FILE"

# Start containers
docker-compose start

# Keep only last 7 backups
ls -t "$BACKUP_DIR"/monitoring-backup-*.tar.gz | tail -n +8 | xargs -r rm

echo "Backup complete"
