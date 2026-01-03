#!/bin/bash
# Restore monitoring stack from backup

set -euo pipefail

if [ $# -eq 0 ]; then
    echo "Usage: $0 <backup-file>"
    ls -lh ./backups/monitoring-backup-*.tar.gz 2>/dev/null || echo "No backups found"
    exit 1
fi

BACKUP_FILE=$1

if [ ! -f "$BACKUP_FILE" ]; then
    echo "Backup file not found: $BACKUP_FILE"
    exit 1
fi

echo "Restoring from $BACKUP_FILE..."

# Stop containers
docker-compose stop

# Extract backup
tar -xzf "$BACKUP_FILE"

# Start containers
docker-compose up -d

echo "Restore complete"
