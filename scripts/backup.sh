#!/usr/bin/env bash
set -euo pipefail

# =========================================
# backup.sh - Creates a timestamped dump of the local Postgres DB
# Usage: ./scripts/backup.sh
# =========================================

DB_CONTAINER="devops-assessment-db"
DB_USER="appadmin"
DB_NAME="appdb"

BACKUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/backups"
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/backup_${TIMESTAMP}.sql"

echo "Starting backup of database '${DB_NAME}' from container '${DB_CONTAINER}'..."

docker exec -t "$DB_CONTAINER" pg_dump -U "$DB_USER" -d "$DB_NAME" --format=plain --no-owner > "$BACKUP_FILE"

if [ -s "$BACKUP_FILE" ]; then
    echo "Backup completed successfully: $BACKUP_FILE"
    echo "File size: $(du -h "$BACKUP_FILE" | cut -f1)"
else
    echo "ERROR: Backup file is empty. Something went wrong." >&2
    exit 1
fi
